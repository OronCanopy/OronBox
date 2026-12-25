import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/widgets/smooth_linear_progress_indicator.dart';
import 'package:oronbox/src/core/logging/file_log_sink.dart';

class LogExportDialog extends StatefulWidget {
  const LogExportDialog({super.key, required this.export, this.deviceProgress});
  final Future<PendingLogExport?> export;
  final Widget? deviceProgress;
  @override
  State<LogExportDialog> createState() => _LogExportDialogState();
}

class _LogExportDialogState extends State<LogExportDialog> {
  bool _busy = false;
  bool? _failedShare;

  LogExport? _saved;
  final _savedAdditional = <String>{};
  Future<void> _access(PendingLogExport file, bool share) async {
    setState(() {
      _busy = true;
      _failedShare = null;
    });
    bool ok;
    try {
      if (share) {
        ok = await sharePendingLog(file);
      } else {
        _saved ??= await saveDeviceLogFile(file.name, file.bytes);
        if (_saved != null) {
          for (final extra in file.additional.entries) {
            if (_savedAdditional.contains(extra.key)) continue;
            if (await saveDeviceLogFile(extra.key, extra.value) == null) {
              throw StateError('Log export failed');
            }
            _savedAdditional.add(extra.key);
          }
        }
        final saved = _saved;
        ok = saved != null && await accessLogExport(saved, share: false);
      }
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!ok) _failedShare = share;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<PendingLogExport?>(
      future: widget.export,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return widget.deviceProgress ??
              PopScope(
                canPop: false,
                child: AlertDialog(
                  title: Text(l10n.settingsLogsExporting),
                  content: const SmoothLinearProgressIndicator(value: null),
                ),
              );
        }
        final file = snapshot.data;
        final share =
            !kIsWeb &&
            const {
              TargetPlatform.android,
              TargetPlatform.iOS,
              TargetPlatform.macOS,
            }.contains(defaultTargetPlatform);
        final cancel = TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        );
        if (file == null) {
          return AlertDialog(
            title: Text(
              snapshot.hasError
                  ? l10n.appDataExportFailed
                  : l10n.settingsAboutLogsEmpty,
            ),
            actions: [cancel],
          );
        }
        final path = file.name;
        return AlertDialog(
          title: Text(l10n.settingsLogsExportSuccess),
          content: Text(switch (_failedShare) {
            true => l10n.settingsLogsShareFailed,
            false =>
              _saved == null
                  ? l10n.appDataExportFailed
                  : l10n.settingsLogsFileOpenFailed,
            null => l10n.settingsDeviceLogsSaved(path),
          }),
          actions: [
            cancel,
            if (share)
              TextButton(
                onPressed: _busy ? null : () => _access(file, false),
                child: Text(l10n.settingsLogsSaveAndOpen),
              ),
            FilledButton(
              onPressed: _busy ? null : () => _access(file, share),
              child: Text(
                share ? l10n.settingsLogsShare : l10n.settingsLogsSaveAndOpen,
              ),
            ),
          ],
        );
      },
    );
  }
}
