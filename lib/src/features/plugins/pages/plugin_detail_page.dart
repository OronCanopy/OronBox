import 'dart:async';

import 'package:oronbox/src/app/widgets/app_scaffold_messenger.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/app/widgets/sys_app_bar.dart';
import 'package:oronbox/src/app/widgets/page_container.dart';
import 'package:oronbox/src/app/widgets/app_state_view.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';
import 'package:oronbox/src/host/application_host_provider.dart';
import 'package:oronbox/src/app/window/desktop_window.dart';
import 'package:oronbox/src/features/plugins/widgets/plugin_ui_tree.dart';

import '../widgets/plugin_icon.dart';
import '../widgets/plugin_runtime_download_dialog.dart';
import '../widgets/plugin_web_content.dart';
import 'plugin_management_page.dart';

class PluginDetailPage extends ConsumerStatefulWidget {
  const PluginDetailPage({
    super.key,
    required this.pluginId,
    this.embedded = false,
    this.allowDetach = true,
    this.onClose,
    this.onRemoved,
  });

  final String pluginId;
  final bool embedded;
  final bool allowDetach;
  final VoidCallback? onClose;
  final FutureOr<void> Function()? onRemoved;

  @override
  ConsumerState<PluginDetailPage> createState() => _PluginDetailPageState();
}

class PluginUiRouteArgs {
  const PluginUiRouteArgs({required this.nodes, required this.title});
  final Object? nodes;
  final String title;
}

class _PluginDetailPageState extends ConsumerState<PluginDetailPage> {
  late final OronBoxCommandBus _host;
  late final String _viewId;
  StreamSubscription<CommandEvent>? _events;
  Map<String, Object?>? _plugin;
  Object? _nodes;
  Object? _error;
  String _webTitle = '';
  VoidCallback? _webBack;
  bool _attached = false;
  bool _viewVisible = true;
  GoRouter? _router;
  bool _pageRouteOpen = false;
  bool _loadingFeatures = true;
  int _detailRevision = 0;
  int _uiRevision = 0;
  bool _opening = false;
  Future<void>? _detailRefresh;

  @override
  void initState() {
    super.initState();
    _viewId =
        '${DateTime.now().microsecondsSinceEpoch}-${identityHashCode(this)}';
    _host = ref.read(applicationHostProvider);
    _events = _host.events.listen(_handleEvent);
    unawaited(_load());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = GoRouter.maybeOf(context);
    if (!identical(_router, router)) {
      _router?.routeInformationProvider.removeListener(_routeChanged);
      _router = router;
      _router?.routeInformationProvider.addListener(_routeChanged);
    }
    _routeChanged();
  }

  void _routeChanged() {
    final uri = _router?.routeInformationProvider.value.uri;
    if (uri == null) return;
    final pluginPath = '/plugins/${Uri.encodeComponent(widget.pluginId)}';
    final visible =
        uri.path == pluginPath ||
        uri.path.startsWith('$pluginPath/') ||
        (widget.embedded && uri.path == '/plugins');
    if (_viewVisible == visible) return;
    _viewVisible = visible;
    if (_attached) {
      unawaited(_setViewVisibility(visible));
    } else if (visible && _plugin != null && _plugin?['enabled'] != false) {
      unawaited(_openFeatures());
    }
  }

  Future<void> _setViewVisibility(bool visible) async {
    try {
      await _execute(
        OronBoxCommand(
          method: 'plugin.view.visibility',
          params: {'id': widget.pluginId, 'view': _viewId, 'visible': visible},
        ),
      );
      if (mounted && visible) await _refreshDetail();
    } catch (error) {
      if (error is CommandError && error.code == 'cancelled') return;
      if (mounted && visible) setState(() => _error = error);
    }
  }

  @override
  void dispose() {
    _router?.routeInformationProvider.removeListener(_routeChanged);
    _events?.cancel();
    if (_attached) {
      unawaited(
        _host.execute(
          OronBoxCommand(
            method: 'plugin.view.detach',
            params: {'id': widget.pluginId, 'view': _viewId},
          ),
        ),
      );
    }
    super.dispose();
  }

  Future<void> _load() async {
    await _refreshDetail();
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted ||
        !_viewVisible ||
        _plugin == null ||
        _plugin!['safeMode'] == true ||
        _plugin!['retired'] == true ||
        _plugin!['enabled'] == false) {
      return;
    }
    await _openFeatures();
  }

  Future<void> _refreshDetail() => _detailRefresh = _fetchDetail();

  Future<void> _fetchDetail() async {
    final revision = ++_detailRevision;
    final uiRevision = _uiRevision;
    try {
      final detail = (await _execute(
        OronBoxCommand(method: 'plugin.get', params: {'id': widget.pluginId}),
      ) as Map).cast<String, Object?>();
      if (!mounted) return;
      // Callers rely on the newest state, not on a superseded response.
      if (revision != _detailRevision) return await _detailRefresh;
      setState(() {
        _plugin = detail;
        _error = null;
        if (detail case {'state': 'failed', 'failure': final Map failure}) {
          _error = CommandError(
            failure['code'] as String,
            failure['message'] as String,
          );
        }
        if (uiRevision == _uiRevision && detail.containsKey('ui')) {
          _nodes = detail['ui'];
        }
        if (detail['enabled'] == false || detail['state'] != 'running') {
          _nodes = null;
          _webTitle = '';
          _webBack = null;
        }
      });
      if (!widget.allowDetach) {
        await setSecondaryWindowTitle(detail['name']?.toString() ?? '');
        await setSecondaryWindowIcon(detail['icon']?.toString());
      }
    } catch (error) {
      if (mounted && revision == _detailRevision) {
        setState(() => _error = error);
      }
    }
  }

  Future<void> _openFeatures() async {
    if (!mounted ||
        !_viewVisible ||
        _opening ||
        _plugin?['safeMode'] == true ||
        _plugin?['retired'] == true) {
      return;
    }
    _opening = true;
    setState(() {
      _loadingFeatures = true;
      _error = null;
    });
    try {
      if (_plugin?['runtime'] == 'python') {
        if (!await ensurePythonPluginRuntime(context)) {
          if (mounted) {
            setState(
              () => _error = const CommandError(
                'plugin_python_runtime_missing',
                '',
              ),
            );
          }
          return;
        }
        if (!mounted || !_viewVisible) return;
      }
      _attached = true;
      await _execute(
        OronBoxCommand(
          method: 'plugin.view.attach',
          params: {
            'id': widget.pluginId,
            'view': _viewId,
            'visible': _viewVisible,
          },
        ),
      );
      if (!mounted) return;
      await _refreshDetail();
    } catch (error) {
      if (!mounted) return;
      if (error is CommandError && error.code == 'cancelled') {
        await _refreshDetail();
      } else {
        setState(() => _error = error);
      }
    } finally {
      _opening = false;
      if (mounted) setState(() => _loadingFeatures = false);
    }
  }

  void _handleEvent(CommandEvent event) {
    if (event.event == 'plugin.safeMode') {
      unawaited(
        !_attached && event.data['enabled'] == false
            ? _load()
            : _refreshDetail(),
      );
      return;
    }
    if (event.data['id']?.toString() != widget.pluginId) return;
    if (event.event == 'plugin.state') {
      unawaited(_refreshDetail());
    } else if (event.event == 'plugin.ui') {
      if (event.data['page'] == true) {
        if (!_pageRouteOpen &&
            mounted &&
            ModalRoute.of(context)?.isCurrent != false) {
          unawaited(_openNodePage(event.data['nodes']));
        }
      } else if (mounted) {
        _uiRevision++;
        setState(() {
          _nodes = event.data['nodes'];
        });
      }
    }
  }

  Future<void> _openNodePage(Object? nodes) async {
    if (!mounted || _pageRouteOpen) return;
    _pageRouteOpen = true;
    final title =
        _plugin?['name']?.toString() ??
        AppLocalizations.of(context)!.pluginFeatures;
    try {
      if (GoRouter.maybeOf(context) case final router?) {
        await router.push<void>(
          '/plugins/${Uri.encodeComponent(widget.pluginId)}/page',
          extra: PluginUiRouteArgs(nodes: nodes, title: title),
        );
      } else {
        await Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => PluginUiPage(
              pluginId: widget.pluginId,
              preview: nodes,
              title: title,
            ),
          ),
        );
      }
    } finally {
      _pageRouteOpen = false;
    }
  }

  Future<void> _openManagement() async {
    final bool? removed;
    if (GoRouter.maybeOf(context) case final router?) {
      removed = await router.push<bool>(
        '/plugins/${Uri.encodeComponent(widget.pluginId)}/manage',
      );
    } else {
      removed = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => PluginManagementPage(pluginId: widget.pluginId),
        ),
      );
    }
    if (!mounted) return;
    if (removed == true) {
      await _managementRemoved();
      return;
    }
    await _refreshDetail();
    if (mounted && _plugin?['enabled'] != false && !_attached) {
      await _openFeatures();
    }
  }

  Future<void> _managementRemoved() async {
    await widget.onRemoved?.call();
    if (!mounted) return;
    if (widget.embedded) {
      widget.onClose?.call();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(true);
    } else {
      await closeSecondaryWindow();
    }
  }

  Future<void> _invoke(String callback, [Object? value]) async {
    try {
      await _execute(
        OronBoxCommand(
          method: 'plugin.invoke',
          params: {
            'id': widget.pluginId,
            'callback': callback,
            if (value != null) 'value': value,
          },
        ),
      );
    } catch (error) {
      if (error is CommandError && error.code == 'cancelled') return;
      if (mounted) {
        appScaffoldMessengerOf(context).showSnackBar(
          SnackBar(
            content: Text(
              localizedErrorMessage(AppLocalizations.of(context)!, error),
            ),
          ),
        );
      }
    }
  }

  Widget _features() {
    final l10n = AppLocalizations.of(context)!;
    if (_plugin?['safeMode'] == true) {
      return EmptyStateView(
        icon: Icons.shield_outlined,
        title: l10n.pluginSafeModeTitle,
      );
    }
    if (_plugin?['enabled'] == false) {
      return EmptyStateView(
        icon: Icons.extension_off_outlined,
        title: l10n.pluginDisabled,
      );
    }
    if (_error != null) {
      return ErrorStateView(
        message: localizedErrorMessage(l10n, _error),
        onRetry: _plugin == null ? _load : _openFeatures,
      );
    }
    if (_loadingFeatures ||
        _plugin == null ||
        const {
          'updating',
          'starting',
          'suspended',
        }.contains(_plugin?['state'])) {
      return const Center(child: LoadingIndicator());
    }
    if (_plugin?['state'] == 'stopped') {
      return EmptyStateView(
        icon: Icons.stop_circle_outlined,
        title: l10n.pluginStopped,
      );
    }
    if (_plugin?['apiLevel'] == 5 &&
        _plugin?['webEntry'] != null &&
        _attached) {
      return PluginWebContent(
        key: ValueKey('${widget.pluginId}:${_plugin?['webGeneration']}'),
        pluginId: widget.pluginId,
        onNavigation: (title, back) {
          if (!mounted || title == _webTitle && back == _webBack) return;
          setState(() {
            _webTitle = title;
            _webBack = back;
          });
        },
      );
    }
    return PluginUITree(
      root: _nodes,
      onInvoke: _invoke,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: StyleConstants.pagePadding,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final plugin = _plugin;
    if (plugin?['retired'] == true) {
      return PluginManagementPage(
        pluginId: widget.pluginId,
        embedded: widget.embedded,
        onClose: widget.onClose,
        onRemoved: _managementRemoved,
      );
    }
    return PopScope(
      canPop: _webBack == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _webBack?.call();
      },
      child: Scaffold(
        appBar: SysAppBar(
          secondary: !widget.embedded,
          fullWindow: !widget.allowDetach,
          automaticallyImplyLeading: !widget.embedded,
          leading: _webBack == null
              ? null
              : IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: _webBack,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                ),
          title: Row(
            children: [
              if (plugin != null) ...[
                PluginIcon(
                  base64: plugin['icon']?.toString(),
                  path: plugin['iconPath']?.toString(),
                  size: 30,
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  _webTitle.isNotEmpty
                      ? _webTitle
                      : plugin?['name']?.toString() ?? l10n.pluginFeatures,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: plugin == null ? null : _openManagement,
              icon: const Icon(Icons.info_outline),
              tooltip: l10n.pluginDetails,
            ),
            if (widget.allowDetach && supportsSecondaryWindows)
              IconButton(
                onPressed: _detach,
                icon: const Icon(Icons.open_in_new),
                tooltip: l10n.pluginOpenWindow,
              ),
            if (widget.embedded && widget.onClose != null)
              IconButton(
                onPressed: widget.onClose,
                icon: const Icon(Icons.close),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              ),
          ],
        ),
        body: PluginViewport(pluginId: widget.pluginId, child: _features()),
      ),
    );
  }

  Future<void> _detach() async {
    final opened = await openPluginWindow(widget.pluginId);
    if (!opened || !mounted) return;
    if (widget.embedded) {
      widget.onClose?.call();
    } else {
      context.pop();
    }
  }

  Future<Object?> _execute(OronBoxCommand command) async {
    final result = await _host.execute(command);
    if (!result.ok) throw result.error!;
    return result.value;
  }
}

/// Displays the page tree currently opened by a plugin.
///
/// The host owns the runtime. This page owns its route-local UI subscription
/// and invocation bridge, including when restored directly by GoRouter.
class PluginUiPage extends ConsumerStatefulWidget {
  const PluginUiPage({
    super.key,
    required this.pluginId,
    this.preview,
    this.title = '',
  });

  final String pluginId;
  final Object? preview;
  final String title;

  @override
  ConsumerState<PluginUiPage> createState() => _PluginUiPageState();
}

class _PluginUiPageState extends ConsumerState<PluginUiPage> {
  late final OronBoxCommandBus _host;
  StreamSubscription<CommandEvent>? _events;
  Object? _nodes;
  Object? _error;
  String? _pluginName;
  int _uiRevision = 0;

  @override
  void initState() {
    super.initState();
    _host = ref.read(applicationHostProvider);
    _nodes = widget.preview;
    _pluginName = widget.title.isEmpty ? null : widget.title;
    _events = _host.events.listen(_handleEvent);
    if (_nodes == null || _pluginName == null) {
      unawaited(_load());
    }
  }

  @override
  void dispose() {
    _events?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final detail = (await _execute(
        OronBoxCommand(method: 'plugin.get', params: {'id': widget.pluginId}),
      ) as Map).cast<String, Object?>();
      final page = detail['page'];
      if (!mounted) return;
      setState(() {
        _pluginName ??= detail['name']?.toString();
        _nodes ??= page ?? const <Object?>[];
        _error = null;
      });
    } catch (error) {
      if (mounted && _nodes == null) setState(() => _error = error);
    }
  }

  void _handleEvent(CommandEvent event) {
    if (event.event == 'plugin.safeMode' ||
        event.event == 'plugin.state' && event.data['id'] == widget.pluginId) {
      unawaited(_checkSession());
      return;
    }
    if (event.event != 'plugin.ui' ||
        event.data['id']?.toString() != widget.pluginId ||
        event.data['page'] != true ||
        !mounted) {
      return;
    }
    _uiRevision++;
    setState(() {
      _nodes = event.data['nodes'];
      _error = null;
    });
  }

  Future<void> _checkSession() async {
    final revision = _uiRevision;
    final result = await _host.execute(
      OronBoxCommand(method: 'plugin.get', params: {'id': widget.pluginId}),
    );
    if (!mounted || revision != _uiRevision || result.value is! Map) return;
    final detail = result.value as Map;
    if (detail['state'] != 'running' || detail['page'] == null) {
      if (ModalRoute.of(context)?.isCurrent == true) {
        await Navigator.of(context).maybePop();
      }
    } else {
      setState(() => _nodes = detail['page']);
    }
  }

  Future<void> _invoke(String callback, [Object? value]) async {
    try {
      await _execute(
        OronBoxCommand(
          method: 'plugin.invoke',
          params: {
            'id': widget.pluginId,
            'callback': callback,
            if (value != null) 'value': value,
          },
        ),
      );
    } catch (error) {
      if (!mounted || error is CommandError && error.code == 'cancelled') {
        return;
      }
      appScaffoldMessengerOf(context).showSnackBar(
        SnackBar(
          content: Text(
            localizedErrorMessage(AppLocalizations.of(context)!, error),
          ),
        ),
      );
    }
  }

  Future<Object?> _execute(OronBoxCommand command) async {
    final result = await _host.execute(command);
    if (!result.ok) throw result.error!;
    return result.value;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = _pluginName ?? l10n.pluginFeatures;
    final body = _nodes == null && _error == null
        ? const Center(child: LoadingIndicator())
        : _error != null && _nodes == null
        ? ErrorStateView(
            message: localizedErrorMessage(l10n, _error),
            onRetry: _load,
          )
        : PluginUITree(
            root: _nodes,
            onInvoke: _invoke,
            contentPadding: EdgeInsets.fromLTRB(
              StyleConstants.pagePadding,
              StyleConstants.pagePadding,
              StyleConstants.pagePadding,
              bottomContentPadding(context, extra: StyleConstants.pagePadding),
            ),
          );
    return Scaffold(
      appBar: SysAppBar(secondary: true, title: Text(title)),
      body: body,
    );
  }
}
