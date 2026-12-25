import 'package:oronbox/src/app/utils/byte_size.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oronbox/src/core/errors/platform_capability_error.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/app/widgets/smooth_linear_progress_indicator.dart';
import 'package:oronbox/src/core/javascript/python_runtime_assets.dart';

import '../application/plugin_runtime_download.dart';

Future<bool>? _pending;
Future<bool> ensurePythonPluginRuntime(BuildContext context) async {
  if (kIsWeb) {
    throw const PlatformCapabilityError(
      'Python plugin runtime is unavailable in the browser',
    );
  }
  if (await PythonRuntimeAssets.installed()) return true;
  if (!context.mounted) return false;
  if (_pending case final pending?) return pending;
  ProviderScope.containerOf(
    context,
    listen: false,
  ).read(pluginRuntimeDownloadProvider.notifier).reset();
  return _pending ??= showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PluginRuntimeDownloadDialog(),
  ).then((value) => value == true).whenComplete(() => _pending = null);
}

class PluginRuntimeDownloadDialog extends ConsumerWidget {
  const PluginRuntimeDownloadDialog({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(pluginRuntimeDownloadProvider);
    final controller = ref.read(pluginRuntimeDownloadProvider.notifier);
    return PopScope(
      canPop: !state.running,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) controller.cancel();
      },
      child: AlertDialog(
        title: Text(l10n.pluginPythonDownloadTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (state.error case final error?) ...[
                Icon(
                  Icons.error_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 8),
                Text(l10n.pluginRuntimeDownloadFailed),
                const SizedBox(height: 4),
                Text(localizedErrorMessage(l10n, error)),
              ] else if (state.running) ...[
                SmoothLinearProgressIndicator(
                  value: state.preparing
                      ? null
                      : state.received / PythonRuntimeAssets.bytes,
                ),
                const SizedBox(height: 8),
                Text(
                  state.preparing
                      ? l10n.pluginRuntimePreparing
                      : l10n.updateDownloading,
                ),
                if (!state.preparing)
                  Text(
                    '${formatBytes(state.received)} / ${formatBytes(PythonRuntimeAssets.bytes)}',
                  ),
              ] else
                Text(l10n.pluginPythonDownloadMessage),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              controller.cancel();
              Navigator.pop(context, false);
            },
            child: Text(l10n.cancel),
          ),
          if (!state.running)
            FilledButton(
              onPressed: () async {
                if (await controller.download() && context.mounted) {
                  Navigator.pop(context, true);
                }
              },
              child: Text(state.error == null ? l10n.download : l10n.retry),
            ),
        ],
      ),
    );
  }
}
