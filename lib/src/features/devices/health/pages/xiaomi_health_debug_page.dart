import 'dart:async';

import 'package:oronbox/src/app/utils/byte_size.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:segmented_list/segmented_list.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/utils/picked_file.dart';
import 'package:oronbox/src/app/widgets/sys_app_bar.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';
import 'package:oronbox/src/app/widgets/app_scaffold_messenger.dart';
import 'package:oronbox/src/app/widgets/app_state_view.dart';
import 'package:oronbox/src/app/widgets/page_container.dart';
import 'package:oronbox/src/core/logging/logging_service.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:oronbox/src/features/devices/health/health_store.dart';

class HealthActivityFilesPage extends ConsumerStatefulWidget {
  const HealthActivityFilesPage({super.key});

  @override
  ConsumerState<HealthActivityFilesPage> createState() =>
      _HealthActivityFilesPageState();
}

class _HealthActivityFilesPageState
    extends ConsumerState<HealthActivityFilesPage> {
  static const _filesPerPage = 30;
  final _log = getLogger('HealthDebugPage');
  List<DeviceActivityFiles> _devices = const [];
  String? _error;
  String? _exportingId;
  bool _loading = false;
  bool _filterCurrentDeviceOnly = true;
  int _page = 0;
  bool get _busy => _loading || _exportingId != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_load());
    });
  }

  Future<void> _load() async {
    if (mounted) setState(() => _loading = true);
    try {
      final devices = await HealthStore.listActivityFiles();
      if (!mounted) return;
      setState(() {
        _devices = devices;
        _error = null;
      });
    } catch (error) {
      _log.warning('Health activity operation failed', error);
      if (mounted) {
        setState(
          () => _error = AppLocalizations.of(context)!.appDataLoadFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _export(
    DeviceActivityFiles device,
    HealthActivityFile file,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _exportingId = file.path;
      _error = null;
    });
    try {
      final bytes = await HealthStore.exportActivityZip(
        deviceId: device.deviceId,
        fileId: file.id,
      );
      final saved = await FilePicker.saveFile(
        dialogTitle: l10n.deviceHealthDebugExport,
        fileName: 'activity-files-${file.id}.zip',
        mimeType: 'application/zip',
        bytes: bytes,
      );
      if (!mounted) return;
      if (saved == null) return;
      _log.info('Exported ${device.kind} activity file');
      appScaffoldMessengerOf(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.deviceHealthDebugExported(
              saved.scheme == 'file' ? saved.toFilePath() : saved.toString(),
            ),
          ),
        ),
      );
    } catch (error) {
      _log.warning('Health activity export failed', error);
      if (mounted) {
        setState(() {
          _error = l10n.appDataExportFailed;
        });
      }
    } finally {
      if (mounted) setState(() => _exportingId = null);
    }
  }

  Future<void> _importFiles() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final picked = await pickFileData(
        type: FileType.custom,
        allowedExtensions: const ['zip'],
        dialogTitle: l10n.deviceHealthDebugImport,
        loadBytes: true,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (bytes == null || bytes.isEmpty) {
        throw const FormatException('Selected file is empty');
      }
      final imported = await HealthStore.importActivityZip(bytes);
      if (!mounted) return;
      await _load();
      if (!mounted) return;
      final code = imported.deviceCode?.trim();
      appScaffoldMessengerOf(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.deviceHealthDebugImported(
              code == null || code.isEmpty ? '—' : code,
              imported.count,
            ),
          ),
        ),
      );
    } catch (error) {
      _log.warning('Health activity import failed', error);
      if (mounted) {
        setState(() {
          _error = l10n.appDataLoadFailed;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _delete(
    DeviceActivityFiles device,
    HealthActivityFile file,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(file.id),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted)
      await _changeFiles(
        () => HealthStore.deleteActivityFiles(
          deviceId: device.deviceId,
          fileId: file.id,
        ),
      );
  }

  Future<void> _changeFiles(Future<void> Function() action) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await action();
      if (mounted) await _load();
    } catch (error) {
      _log.warning('Activity file update failed', error);
      if (mounted) {
        setState(
          () => _error = AppLocalizations.of(context)!.appDataUpdateFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentDevice = ref.watch(deviceManagerProvider).currentDevice;
    final currentDeviceId = currentDevice?.addr;
    final visibleDevices = _filterCurrentDeviceOnly && currentDeviceId != null
        ? _devices.where((s) => s.deviceId == currentDeviceId).toList()
        : _devices;

    final files =
        [
          for (final device in visibleDevices)
            for (final file in device.files) (device, file),
        ]..sort(
          (a, b) => (b.$2.timestamp?.millisecondsSinceEpoch ?? 0).compareTo(
            a.$2.timestamp?.millisecondsSinceEpoch ?? 0,
          ),
        );
    final pageCount = (files.length / _filesPerPage).ceil();
    if (pageCount > 0 && _page >= pageCount) _page = pageCount - 1;
    final pageFiles = files
        .skip(_page * _filesPerPage)
        .take(_filesPerPage)
        .toList(growable: false);
    final groups = <String, List<(DeviceActivityFiles, HealthActivityFile)>>{};
    for (final item in pageFiles) {
      final key = '${item.$1.deviceId}|${_activityDayKey(item.$1, item.$2)}';
      (groups[key] ??= <(DeviceActivityFiles, HealthActivityFile)>[]).add(item);
    }
    return Scaffold(
      appBar: SysAppBar(
        secondary: true,
        title: Text(l10n.deviceHealthDebugSnapshots),
        actions: [
          if (currentDeviceId != null && _devices.isNotEmpty)
            TextButton(
              onPressed: () => setState(() {
                _filterCurrentDeviceOnly = !_filterCurrentDeviceOnly;
                _page = 0;
              }),
              child: Text(
                _filterCurrentDeviceOnly
                    ? l10n.all
                    : (currentDevice?.name ??
                          currentDevice?.addr ??
                          l10n.pairedDevices),
              ),
            ),
        ],
      ),
      body: SegmentedList(
        maxWidth: StyleConstants.pageMaxWidth,
        contentPadding: EdgeInsets.only(
          top: 8,
          bottom: bottomContentPadding(context, extra: 16),
        ),
        sections: [
          SegmentedSection(
            tiles: [
              SegmentedTile(
                leading: const Icon(Icons.file_download_outlined),
                title: Text(l10n.deviceHealthDebugImport),
                description: Text(l10n.deviceHealthDebugImportDescription),
                enabled: !_busy,
                onPressed: (_) => _importFiles(),
              ),
            ],
          ),
          if (_error != null)
            SegmentedSection(
              tiles: [
                SegmentedTile(
                  leading: const Icon(Icons.error_outline),
                  title: Text(l10n.deviceHealthLoadFailed),
                  description: Text(_error!),
                  enabled: false,
                ),
              ],
            ),
          if (files.isEmpty)
            SegmentedSection(
              tiles: [
                CustomSegmentedTile(
                  child: (_) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: EmptyStateView(
                      compact: true,
                      icon: Icons.inbox_outlined,
                      title: l10n.deviceHealthDebugNoSnapshots,
                      message: l10n.deviceHealthDebugSnapshotsDescription,
                    ),
                  ),
                ),
              ],
            ),
          if (files.isNotEmpty) ...[
            for (final group in groups.entries)
              SegmentedSection(
                title: Text(
                  _groupTitle(
                    group.value.first.$1,
                    group.value.first.$2,
                    currentDeviceId == null || !_filterCurrentDeviceOnly,
                  ),
                ),
                tiles: [
                  for (final (device, file) in group.value)
                    SegmentedTile(
                      leading: const Icon(Icons.insert_drive_file_outlined),
                      title: Text(file.id),
                      description: Text(
                        [
                          if (file.timestamp != null)
                            _fileDate(file, device.kind),
                          formatBytes(file.bytes),
                        ].join(' · '),
                      ),
                      trailing: _actions(device, file),
                    ),
                ],
              ),
            if (pageCount > 1)
              SegmentedSection(
                tiles: [
                  CustomSegmentedTile(
                    child: (_) => Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton(
                          onPressed: _page == 0
                              ? null
                              : () => setState(() => _page--),
                          child: Text(l10n.deviceHealthFilesPreviousPage),
                        ),
                        Text('${_page + 1} / $pageCount'),
                        TextButton(
                          onPressed: _page + 1 >= pageCount
                              ? null
                              : () => setState(() => _page++),
                          child: Text(l10n.deviceHealthFilesNextPage),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }

  Widget _actions(DeviceActivityFiles device, HealthActivityFile file) {
    final l10n = AppLocalizations.of(context)!;
    final exporting = _exportingId == (file.path);
    final busy = _busy;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: busy ? null : () => _export(device, file),
          icon: exporting
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.file_upload_outlined),
          tooltip: l10n.deviceHealthDebugExportTooltip,
        ),
        IconButton(
          onPressed: busy ? null : () => _delete(device, file),
          icon: const Icon(Icons.delete_outline),
          tooltip: l10n.delete,
        ),
      ],
    );
  }
}

String _activityDayKey(DeviceActivityFiles device, HealthActivityFile file) {
  if (file.timestamp == null) return 'unknown';
  final value = file.timestamp!;
  final date = device.kind == 'oplus'
      ? value.add(
          Duration(
            minutes:
                int.parse(file.id.substring(8, 10), radix: 16).toSigned(8) * 15,
          ),
        )
      : value.toLocal();
  return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

String _groupTitle(
  DeviceActivityFiles device,
  HealthActivityFile file,
  bool includeDevice,
) {
  final day = _activityDayKey(device, file);
  if (!includeDevice) return day;
  return '${device.deviceCode?.isNotEmpty == true ? device.deviceCode : device.deviceId} · $day';
}

String _fileDate(HealthActivityFile file, String kind) {
  final value = file.timestamp!;
  if (kind == 'oplus') {
    final zone =
        int.parse(file.id.substring(8, 10), radix: 16).toSigned(8) * 15;
    final date = value.add(Duration(minutes: zone));
    return '${date.year}/${date.month}/${date.day}';
  }
  final local = value.toLocal();
  return '${local.year}/${local.month}/${local.day} '
      '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
}
