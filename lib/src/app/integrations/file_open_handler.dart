import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/router/app_router.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/app/utils/picked_file.dart';
import 'package:oronbox/src/app/widgets/app_scaffold_messenger.dart';
import 'package:oronbox/src/app/window/desktop_window.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';
import 'package:oronbox/src/core/storage/managed_temporary_files.dart';
import 'package:oronbox/src/device/core/device_state.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:oronbox/src/features/plugins/domain/plugin_package.dart';
import 'package:oronbox/src/features/plugins/widgets/plugin_install_confirmation.dart';
import 'package:oronbox/src/features/resources/widgets/resource_install_confirmation.dart';
import 'package:oronbox/src/host/application_host_provider.dart';

/// File extensions the app claims as "open with" targets. Content is still
/// detected from the package itself before installation.
const handledFileExtensions = <String>{
  'rpk',
  'pkg',
  'bin',
  'face',
  'zpk',
  'mwz',
  'abp',
  'canopus',
  'crpack',
  'zip',
  'tar',
};

class FileOpenHandler extends ConsumerStatefulWidget {
  const FileOpenHandler({super.key, required this.child});

  final Widget child;

  static Future<void> pick(
    BuildContext context, {
    bool pluginsOnly = false,
  }) async {
    final handler = context.findAncestorStateOfType<_FileOpenHandlerState>()!;
    final files = await pickFilesData(
      type: pluginsOnly ? FileType.custom : FileType.any,
      allowedExtensions: pluginsOnly ? const ['abp', 'zip'] : null,
      allowMultiple: true,
      loadBytes: shouldLoadPickedFileData,
    );
    await handler._schedule(
      files.map((file) => file.xFile),
      pluginsOnly: pluginsOnly,
    );
  }

  @override
  ConsumerState<FileOpenHandler> createState() => _FileOpenHandlerState();
}

class _FileOpenHandlerState extends ConsumerState<FileOpenHandler> {
  static const _channel = MethodChannel('org.oroncanopy.oronbox/file_open');
  final Set<String> _activeOpeningPaths = {};
  StreamSubscription<List<String>>? _launchArgumentsSubscription;
  bool _dragging = false;

  Future<void> _tail = Future.value();

  @override
  void initState() {
    super.initState();
    _channel.setMethodCallHandler(_handleCall);
    _launchArgumentsSubscription = primaryLaunchArguments.listen((args) {
      unawaited(
        _schedule([
          for (final path in args)
            if (!path.startsWith('-') &&
                !path.contains('://') &&
                _extensionOf(path).isNotEmpty)
              XFile(path),
        ]),
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || kIsWeb) return;
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _takeFiles();
        return;
      }
      final initial = await _channel.invokeMethod<String>('getInitialFile');
      if (initial != null) await _schedule([XFile(initial)]);
    });
  }

  @override
  void dispose() {
    _channel.setMethodCallHandler(null);
    _launchArgumentsSubscription?.cancel();
    super.dispose();
  }

  Future<void> _handleCall(MethodCall call) async {
    if (call.method == 'filesReady') await _takeFiles();
    if (call.method == 'openFile') {
      await _schedule([XFile(call.arguments as String)]);
    }
  }

  Future<void> _takeFiles() async {
    final batches = await _channel.invokeListMethod<List>('takeFiles');
    for (final batch in batches!) {
      unawaited(
        _schedule([
          for (final path in batch.cast<String?>())
            path == null ? null : XFile(path),
        ]),
      );
    }
  }

  Future<void> _schedule(Iterable<XFile?> files, {bool pluginsOnly = false}) {
    final batch = files
        .where(
          (file) =>
              file == null ||
              file.path.isEmpty ||
              _activeOpeningPaths.add(file.path),
        )
        .toList();
    if (batch.isEmpty) return _tail;
    return _tail = _tail.then((_) async {
      try {
        if (mounted && rootNavigatorKey.currentContext == null) {
          await WidgetsBinding.instance.endOfFrame;
        }
        if (!mounted) return;
        final context = rootNavigatorKey.currentContext;
        if (context == null || !context.mounted) return;
        if (batch.contains(null)) {
          _message(AppLocalizations.of(context)!.selectedFileReadFailed);
        }
        await _installFiles(batch.nonNulls, context, pluginsOnly);
      } catch (error) {
        if (mounted) {
          _message(localizedErrorMessage(AppLocalizations.of(context)!, error));
        }
      } finally {
        for (final file in batch.nonNulls) {
          _activeOpeningPaths.remove(file.path);
          await ManagedTemporaryFiles.releaseImport(file.path);
        }
      }
    });
  }

  void _message(String message) {
    if (mounted) {
      appScaffoldMessengerOf(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<bool> _offerToPlugin(
    XFile file,
    BuildContext context,
    String? device,
  ) async {
    final host = ref.read(applicationHostProvider);
    final list = await host.execute(
      OronBoxCommand(
        method: 'plugin.fileHandlers',
        params: {'name': file.name},
      ),
    );
    if (!list.ok) throw list.error!;
    final handlers = (list.value as List).cast<Map>();
    if (handlers.isEmpty) return false;
    if (!context.mounted) return true;
    final l10n = AppLocalizations.of(context)!;
    if (device == null ||
        ref.read(deviceManagerProvider).protocolState != ProtocolState.ready) {
      _message(l10n.errorDeviceNotReady);
      return true;
    }
    final id = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.chooseFilePlugin),
        content: SizedBox(
          width: 360,
          child: ListView(
            shrinkWrap: true,
            children: [
              Text(file.name),
              for (final handler in handlers)
                ListTile(
                  title: Text(handler['name'] as String),
                  subtitle: Text(handler['id'] as String),
                  onTap: () => Navigator.pop(context, handler['id']),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.resourceInstallCancel),
          ),
        ],
      ),
    );
    if (id == null || !context.mounted) return true;
    final result = await host.execute(
      OronBoxCommand(
        method: 'plugin.resourceInstall',
        params: {'plugin': id, 'file': file, 'device': device},
      ),
    );
    if (!result.ok) throw result.error!;
    final outcome = result.value as Map;
    switch (outcome['kind']) {
      case 'pass':
        return false;
      case 'unavailable':
        _message(l10n.resourceInstallPluginUnavailable);
      case 'disconnected':
        _message(l10n.errorDeviceNotReady);
      case 'redeem':
        if (context.mounted) context.go('/plugins/${Uri.encodeComponent(id)}');
        _message(outcome['message'] as String);
      case 'failed':
        _message(outcome['message'] as String);
    }
    return true;
  }

  Future<void> _installFiles(
    Iterable<XFile> files,
    BuildContext context,
    bool pluginsOnly,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final resources = <XFile>[];
    final device = pluginsOnly
        ? null
        : ref.read(deviceManagerProvider).currentDevice?.addr;
    for (final file in files) {
      if (!context.mounted) return;
      try {
        final ext = _extensionOf(file.name);
        if (pluginsOnly || ext == 'zip' || ext == 'abp') {
          if (await confirmLocalPluginInstall(
            context,
            ref.read(applicationHostProvider),
            file,
            allowResourceZip: !pluginsOnly && ext == 'zip',
          )) {
            continue;
          }
        } else if (!handledFileExtensions.contains(ext) &&
            await _offerToPlugin(file, context, device)) {
          continue;
        }
        resources.add(file);
      } catch (error) {
        if (!context.mounted) return;
        if (error is PluginFormatRetired ||
            error is CommandError && error.code == 'plugin_format_retired') {
          await showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(l10n.pluginErrorTitle),
              content: Text(l10n.pluginRetiredInstallNotice),
              actions: [
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.close),
                ),
              ],
            ),
          );
          continue;
        }
        _message(localizedErrorMessage(l10n, error));
      }
    }
    if (!context.mounted || resources.isEmpty) return;
    final enqueued = await confirmAndEnqueueResourceFiles(
      context: context,
      ref: ref,
      files: resources,
      deviceId: device,
      onError: (error) => _message(localizedErrorMessage(l10n, error)),
    );
    if (!context.mounted || enqueued == 0) return;
    _message(l10n.queueAddedFiles(enqueued));
  }

  static String _extensionOf(String path) {
    final name = path.split(RegExp(r'[/\\]')).last;
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) return '';
    return name.substring(dot + 1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) => DropTarget(
    onDragEntered: (_) => setState(() => _dragging = true),
    onDragExited: (_) => setState(() => _dragging = false),
    onDragDone: (detail) async {
      setState(() => _dragging = false);
      await _schedule(detail.files);
    },
    child: Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_dragging)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary
                      .withValues(alpha: 0.12),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(
                    StyleConstants.radiusLarge,
                  ),
                ),
                child: Center(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.upload_file,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            AppLocalizations.of(context)!.queueDragToInstall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
