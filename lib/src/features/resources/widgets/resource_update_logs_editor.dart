import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/widgets/dialog_helper.dart';
import 'package:oronbox/src/features/resources/domain/community_resource.dart';

Future<List<ResourceUpdateLog>?> showResourceUpdateLogsEditor(
  BuildContext context,
  List<ResourceUpdateLog> initial,
) => OronBoxDialog.show<List<ResourceUpdateLog>>(
  context: context,
  builder: (context) => _UpdateLogsDialog(initial: initial),
);

class _UpdateLogsDialog extends StatefulWidget {
  const _UpdateLogsDialog({required this.initial});
  final List<ResourceUpdateLog> initial;
  @override
  State<_UpdateLogsDialog> createState() => _UpdateLogsDialogState();
}

class _UpdateLogsDialogState extends State<_UpdateLogsDialog> {
  late final rows = [
    for (final entry in widget.initial) _UpdateLogFields(entry),
  ];
  final retired = <_UpdateLogFields>[];
  @override
  void dispose() {
    for (final row in [...rows, ...retired]) {
      row.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.resourceUpdateLogs),
      content: SizedBox(
        width: 420,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 400),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final row in rows)
                  Padding(
                    key: ObjectKey(row),
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: row.version,
                                decoration: InputDecoration(
                                  labelText: l10n.version,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              tooltip: l10n.delete,
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => setState(() {
                                rows.remove(row);
                                retired.add(row);
                              }),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: row.content,
                          minLines: 3,
                          maxLines: 8,
                          decoration: InputDecoration(
                            labelText: l10n.resourceUpdateLogs,
                          ),
                        ),
                      ],
                    ),
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => setState(
                      () => rows.add(
                        _UpdateLogFields(
                          const ResourceUpdateLog(version: '', content: ''),
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.add),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, [
            for (final row in rows)
              if (row.version.text.trim().isNotEmpty ||
                  row.content.text.trim().isNotEmpty)
                ResourceUpdateLog(
                  version: row.version.text.trim(),
                  content: row.content.text.trim(),
                ),
          ]),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _UpdateLogFields {
  _UpdateLogFields(ResourceUpdateLog entry)
    : version = TextEditingController(text: entry.version),
      content = TextEditingController(text: entry.content);
  final TextEditingController version;
  final TextEditingController content;
  void dispose() {
    version.dispose();
    content.dispose();
  }
}
