import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_all/webview_all.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/app/widgets/app_state_view.dart';
import 'package:oronbox/src/host/application_host_provider.dart';
import 'package:oronbox/src/app/router/app_page_transitions.dart';

import '../application/plugin_web_session.dart';

class PluginWebContent extends ConsumerStatefulWidget {
  const PluginWebContent({
    super.key,
    required this.pluginId,
    required this.onNavigation,
  });
  final String pluginId;
  final void Function(String, VoidCallback?) onNavigation;
  @override
  ConsumerState<PluginWebContent> createState() => _PluginWebContentState();
}

class _PluginWebContentState extends ConsumerState<PluginWebContent> {
  late PluginWebSession _session;
  @override
  void initState() {
    super.initState();
    _open();
  }

  void _open() {
    _session = PluginWebSession(
      id: widget.pluginId,
      host: ref.read(applicationHostProvider),
    );
    _session.addListener(_changed);
    unawaited(_session.open());
  }

  void _changed() {
    if (!mounted) return;
    widget.onNavigation(
      _session.title,
      _session.canGoBack ? _session.back : null,
    );
    setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final insets = MediaQuery.viewPaddingOf(context);
    _session.setInsets({
      'top': 0,
      'right': insets.right,
      'bottom': insets.bottom,
      'left': insets.left,
    });
  }

  @override
  void dispose() {
    _session.removeListener(_changed);
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_session.error case final error?) {
      final l10n = AppLocalizations.of(context)!;
      return ErrorStateView(
        message: localizedErrorMessage(l10n, error),
        retryLabel: l10n.retry,
        onRetry: () {
          _session.removeListener(_changed);
          _session.dispose();
          setState(_open);
        },
      );
    }
    final view = _session.view;
    if (view == null || !view.ready) {
      return const Center(child: CircularProgressIndicator());
    }
    return NotificationListener<AppBackGestureProgressNotification>(
      onNotification: (notification) {
        _session.previewBack(
          notification.progress,
          cancelled: notification.cancelled,
        );
        return false;
      },
      child: WebViewWidget(controller: view.controller),
    );
  }
}
