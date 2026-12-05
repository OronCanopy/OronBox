import 'dart:async';

import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:segmented_list/segmented_list.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/app/widgets/page_container.dart';
import 'package:oronbox/src/app/widgets/sys_app_bar.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';
import 'package:oronbox/src/device/xiaomi/engineering/engineering_operations.dart';
import 'package:oronbox/src/features/settings/application/engineering_operation_labels.dart';
import 'package:oronbox/src/features/settings/application/engineering_tools_controller.dart';

class MiWearEngineeringOperationPage extends ConsumerStatefulWidget {
  const MiWearEngineeringOperationPage({super.key, required this.operationId});
  final String operationId;
  @override
  ConsumerState<MiWearEngineeringOperationPage> createState() =>
      _MiWearEngineeringOperationPageState();
}

class _MiWearEngineeringOperationPageState
    extends ConsumerState<MiWearEngineeringOperationPage> {
  final _parameter = TextEditingController();
  final _timeout = TextEditingController(text: '10');
  bool _useParameter = false;
  Object? _error;

  EngineeringOperation? get _operation => engineeringOperations
      .where((operation) => operation.id == widget.operationId)
      .firstOrNull;

  @override
  void initState() {
    super.initState();
    final operation = _operation;
    _useParameter = operation?.parameter == EngineeringParameter.required;
    _parameter.text = operation?.choices.firstOrNull ?? '';
  }

  @override
  void didUpdateWidget(covariant MiWearEngineeringOperationPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.operationId != widget.operationId) {
      _useParameter = _operation?.parameter == EngineeringParameter.required;
      _parameter.text = _operation?.choices.firstOrNull ?? '';
      _error = null;
    }
  }

  Future<void> _downloadLog() async {
    final controller = ref.read(engineeringToolsProvider.notifier);
    try {
      final bytes = await controller.download('/data/log.tar.gz');
      if (mounted) {
        await FilePicker.saveFile(fileName: 'log.tar.gz', bytes: bytes);
      }
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  void dispose() {
    _parameter.dispose();
    _timeout.dispose();
    super.dispose();
  }

  Future<void> _execute(EngineeringOperation operation) async {
    setState(() => _error = null);
    final seconds = int.tryParse(_timeout.text);
    if (seconds == null || seconds < 0) {
      setState(
        () => _error = AppLocalizations.of(context)!.engineeringInvalidWait,
      );
      return;
    }
    try {
      await ref
          .read(engineeringToolsProvider.notifier)
          .execute(
            operation,
            _useParameter ? _parameter.text : null,
            timeoutSeconds: seconds,
          );
    } catch (error) {
      if (mounted) {
        setState(() => _error = error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final operation = _operation;
    final state = ref.watch(engineeringToolsProvider);
    final result = state.results[widget.operationId];
    if (operation == null) {
      return Scaffold(
        appBar: SysAppBar(
          secondary: true,
          title: Text(l10n.engineeringMoreActions),
        ),
        body: Center(child: Text(l10n.engineeringNoMatches)),
      );
    }
    final error = _error ?? result?.error;
    final failureOutput = _error is CommandError
        ? (_error as CommandError).details?.toString()
        : null;
    final liveOutput = state.session['operation'] == 'command'
        ? state.session['reply']?.toString()
        : null;
    return Scaffold(
      appBar: SysAppBar(
        secondary: true,
        title: Text(engineeringOperationTitle(l10n, operation)),
      ),
      body: SegmentedList(
        maxWidth: StyleConstants.pageMaxWidth,
        contentPadding: EdgeInsets.only(
          top: 8,
          bottom: bottomContentPadding(context, extra: 16),
        ),
        sections: [
          CustomSegmentedSection(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (operation.related.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final related in [operation, ...operation.related])
                          TextButton(
                            onPressed: state.busy || related.id == operation.id
                                ? null
                                : () => context.replace(
                                    '/settings/labs/miwear-engineering/more/operations/${Uri.encodeComponent(related.id)}',
                                  ),
                            child: Text(
                              engineeringOperationTitle(l10n, related),
                            ),
                          ),
                      ],
                    ),
                  SelectableText(operation.command),
                  if (!state.connected) Text(l10n.engineeringConnectionError),
                  if (operation.parameter != EngineeringParameter.required)
                    Row(
                      children: [
                        Expanded(child: Text(l10n.engineeringUseParameter)),
                        Switch(
                          value: _useParameter,
                          onChanged: state.busy
                              ? null
                              : (value) =>
                                    setState(() => _useParameter = value),
                        ),
                      ],
                    ),
                  if (_useParameter && operation.choices.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final choice in operation.choices)
                          TextButton(
                            onPressed: state.busy
                                ? null
                                : () =>
                                      setState(() => _parameter.text = choice),
                            child: Text(
                              engineeringChoiceLabel(l10n, operation, choice),
                            ),
                          ),
                      ],
                    ),
                  if (_useParameter) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _parameter,
                      enabled: !state.busy,
                      minLines: 1,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: engineeringParameterLabel(l10n, operation),
                        hintText: l10n.engineeringParameterHint,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: _timeout,
                    enabled: !state.busy,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.engineeringWaitSeconds,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilledButton(
                        onPressed: state.connected && !state.busy
                            ? () => _execute(operation)
                            : null,
                        child: Text(
                          state.busy
                              ? l10n.engineeringExecuting
                              : l10n.engineeringExecute,
                        ),
                      ),
                      if (state.busy)
                        TextButton(
                          onPressed: () => unawaited(
                            ref.read(engineeringToolsProvider.notifier).stop(),
                          ),
                          child: Text(l10n.engineeringStopDisconnect),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          CustomSegmentedSection(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (error != null)
                    Text(
                      localizedErrorMessage(l10n, error),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.engineeringOutput,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      if (result != null ||
                          failureOutput != null ||
                          liveOutput != null)
                        IconButton(
                          tooltip: l10n.copy,
                          onPressed: () => Clipboard.setData(
                            ClipboardData(
                              text:
                                  '${result?.request ?? operation.encode(_useParameter ? _parameter.text : null)}\n${liveOutput?.isNotEmpty == true ? liveOutput : failureOutput ?? result?.output ?? ''}',
                            ),
                          ),
                          icon: const Icon(Icons.copy),
                        ),
                    ],
                  ),
                  if (result?.value != null && !state.busy) ...[
                    SelectableText(result!.value!),
                    const SizedBox(height: 8),
                  ],
                  SelectableText(
                    liveOutput?.isNotEmpty == true
                        ? liveOutput!
                        : failureOutput ??
                              result?.output ??
                              (error == null ? l10n.engineeringNoResult : ''),
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(fontFamily: 'monospace'),
                  ),
                  if (result != null && result.output.isEmpty && error == null)
                    Text(l10n.engineeringRequestSent),
                  if (operation.name == 'LOGZIP' &&
                      result != null &&
                      result.error == null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: state.connected && !state.busy
                            ? _downloadLog
                            : null,
                        child: Text(l10n.engineeringDownloadLogs),
                      ),
                    ),
                  if (operation.name == 'MIC_FILE' && result?.value != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: state.busy
                            ? null
                            : () {
                                final path = result!.value!;
                                final slash = path.lastIndexOf('/');
                                context.push(
                                  Uri(
                                    path: '/settings/labs/miwear-engineering/more/files',
                                    queryParameters: {
                                      'path': slash > 0
                                          ? path.substring(0, slash)
                                          : '/',
                                    },
                                  ).toString(),
                                );
                              },
                        child: Text(l10n.engineeringRecordingFiles),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
