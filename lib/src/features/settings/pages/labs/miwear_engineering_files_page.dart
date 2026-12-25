import 'dart:async';

import 'package:oronbox/src/app/utils/byte_size.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:segmented_list/segmented_list.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/app/utils/picked_file.dart';
import 'package:oronbox/src/app/widgets/dialog_helper.dart';
import 'package:oronbox/src/app/widgets/page_container.dart';
import 'package:oronbox/src/app/widgets/sys_app_bar.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';
import 'package:oronbox/src/core/errors/coded_error.dart';
import 'package:oronbox/src/core/storage/managed_temporary_files.dart';
import 'package:oronbox/src/features/settings/application/engineering_tools_controller.dart';

class MiWearEngineeringFilesPage extends ConsumerStatefulWidget {
  const MiWearEngineeringFilesPage({super.key, this.initialPath = '/data'});
  final String initialPath;
  @override
  ConsumerState<MiWearEngineeringFilesPage> createState() =>
      _MiWearEngineeringFilesPageState();
}

class _MiWearEngineeringFilesPageState
    extends ConsumerState<MiWearEngineeringFilesPage> {
  late final _controller = ref.read(engineeringToolsProvider.notifier);
  late String _path = widget.initialPath;
  List<Map<String, Object?>>? _entries;
  Object? _error;
  String? _output;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_open(_path));
  }

  @override
  void dispose() {
    if (_busy) unawaited(_controller.stop().catchError((Object _) {}));
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _output = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) {
        setState(() => _error = error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _load(String path) async {
    final entries = (await _controller.list(path))
        .where((entry) => entry['name'] != '.' && entry['name'] != '..')
        .toList();
    if (!mounted) return;
    setState(() {
      _path = path;
      _entries = entries;
    });
    final location = Uri(
      path: '/settings/labs/miwear-engineering/more/files',
      queryParameters: {'path': path},
    );
    context.replace(location.toString());
  }

  Future<void> _open(String path) => _run(() => _load(path));

  String _join(String name) =>
      '${_path.endsWith('/') ? _path : '$_path/'}$name';

  String get _parent {
    final path = _path.endsWith('/') && _path.length > 1
        ? _path.substring(0, _path.length - 1)
        : _path;
    final slash = path.lastIndexOf('/');
    return slash <= 0 ? '/' : path.substring(0, slash);
  }

  Future<String?> _input(String title, {String initial = ''}) async {
    final input = TextEditingController(text: initial);
    try {
      return await OronBoxDialog.show<String>(
        context: context,
        builder: (context) {
          final l10n = AppLocalizations.of(context)!;
          return AlertDialog(
            title: Text(title),
            content: TextField(
              controller: input,
              autofocus: true,
              onSubmitted: (value) => Navigator.pop(context, value),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, input.text),
                child: Text(l10n.creatorConfirm),
              ),
            ],
          );
        },
      );
    } finally {
      input.dispose();
    }
  }

  Future<void> _createDirectory() async {
    final l10n = AppLocalizations.of(context)!;
    final name = await _input(l10n.engineeringCreateDirectory);
    if (!mounted || name == null) return;
    await _run(() async {
      final output = await _controller.fileCommand('AT^MKDIR', _join(name));
      if (mounted) setState(() => _output = output);
      await _load(_path);
    });
  }

  Future<void> _delete(Map<String, Object?> entry) => _run(() async {
    final output = await _controller.fileCommand(
      'AT^DELETE_DIR',
      entry['path'] as String,
    );
    if (mounted) setState(() => _output = output);
    await _load(_path);
  });

  Future<void> _upload() async {
    final l10n = AppLocalizations.of(context)!;
    await _run(() async {
      final picked = await pickFileData();
      if (picked == null) return;
      try {
        if (!mounted) return;
        final target = await _input(
          l10n.engineeringPath,
          initial: _join(picked.name),
        );
        if (!mounted || target == null) return;
        await _controller.upload(picked.xFile!, target);
        if (!mounted) return;
        setState(() => _output = l10n.engineeringUploaded);
        await _load(_path);
      } finally {
        final path = picked.path;
        if (path != null) await ManagedTemporaryFiles.releaseImport(path);
      }
    });
  }

  Future<void> _download(Map<String, Object?> entry) => _run(() async {
    final data = await _controller.download(entry['path'] as String);
    if (!mounted) return;
    final saved = await FilePicker.saveFile(
      fileName: entry['name'] as String,
      bytes: data,
    );
    if (mounted && saved != null) {
      setState(() => _output = AppLocalizations.of(context)!.engineeringSaved);
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ref.listen(engineeringToolsProvider, (previous, next) {
      if (previous != null &&
          previous.session['generation'] != next.session['generation'] &&
          mounted) {
        setState(() => _entries = null);
      }
    });
    final state = ref.watch(engineeringToolsProvider);
    final enabled = state.connected && !state.busy && !_busy;
    final session = state.session;
    final errorDetails = _error is CodedError
        ? (_error as CodedError).details
        : null;
    return Scaffold(
      appBar: SysAppBar(
        secondary: true,
        title: Text(l10n.engineeringFiles),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            onPressed: enabled ? () => _open(_path) : null,
            icon: const Icon(Icons.refresh),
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
                title: Text(l10n.engineeringPath),
                description: SelectableText(_path),
                enabled: enabled,
                onPressed: (_) async {
                  final path = await _input(
                    l10n.engineeringOpenPath,
                    initial: _path,
                  );
                  if (mounted && path != null) await _open(path);
                },
              ),
              SegmentedTile(
                title: Text(l10n.engineeringParentDirectory),
                enabled: enabled && _path != '/',
                onPressed: (_) => _open(_parent),
              ),
              SegmentedTile(
                title: Text(l10n.engineeringUpload),
                enabled: enabled,
                onPressed: (_) => _upload(),
              ),
              SegmentedTile(
                title: Text(l10n.engineeringCreateDirectory),
                enabled: enabled,
                onPressed: (_) => _createDirectory(),
              ),
            ],
          ),
          if (!state.connected)
            SegmentedSection(
              tiles: [
                SegmentedTile(title: Text(l10n.engineeringConnectionError)),
              ],
            ),
          if (_busy || state.busy)
            SegmentedSection(
              tiles: [
                SegmentedTile(
                  title: LinearProgressIndicator(
                    value:
                        session['operation'] == 'upload' ||
                            session['operation'] == 'download'
                        ? (session['progress'] as num?)?.toDouble()
                        : null,
                  ),
                ),
                SegmentedTile(
                  title: Text(
                    l10n.engineeringTransferProgress(
                      formatBytes(session['sentBytes'] as num? ?? 0),
                      formatBytes(session['totalBytes'] as num? ?? 0),
                    ),
                  ),
                  description: Text(
                    session['operationTarget']?.toString() ?? _path,
                  ),
                ),
                SegmentedTile(
                  title: Text(l10n.engineeringStopDisconnect),
                  onPressed: (_) => _controller.stop(),
                ),
              ],
            ),
          if (_error != null || _output != null)
            CustomSegmentedSection(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null) ...[
                      Text(
                        localizedErrorMessage(l10n, _error!),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      if (errorDetails != null)
                        SelectableText(
                          errorDetails.toString(),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(fontFamily: 'monospace'),
                        ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: enabled ? () => _open(_path) : null,
                          child: Text(l10n.retry),
                        ),
                      ),
                    ],
                    if (_output != null)
                      SelectableText(
                        _output!,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(fontFamily: 'monospace'),
                      ),
                  ],
                ),
              ),
            ),
          if (_entries != null)
            SegmentedSection(
              tiles: [
                if (_entries!.isEmpty)
                  SegmentedTile(title: Text(l10n.engineeringEmptyDirectory)),
                for (final entry in _entries!)
                  SegmentedTile(
                    title: Text(entry['name'] as String),
                    description: Text(
                      entry['type'] == 'file'
                          ? l10n.engineeringFile
                          : l10n.engineeringUnknownEntry,
                    ),
                    enabled: enabled,
                    onPressed: entry['type'] == 'file'
                        ? (_) => _download(entry)
                        : (_) => _open(entry['path'] as String),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: l10n.download,
                          onPressed: enabled ? () => _download(entry) : null,
                          icon: const Icon(Icons.download),
                        ),
                        IconButton(
                          tooltip: l10n.delete,
                          onPressed: enabled ? () => _delete(entry) : null,
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
