import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/widgets/dialog_helper.dart';
import 'package:oronbox/src/app/widgets/page_container.dart';
import 'package:oronbox/src/features/resources/application/creator/creator_workspace_controller.dart';
import 'package:oronbox/src/features/resources/domain/creator_workspace.dart';

import 'creator_shared.dart';

class CreatorDelistedResourceView extends StatefulWidget {
  const CreatorDelistedResourceView({
    super.key,
    required this.workspace,
    required this.controller,
  });
  final CreatorWorkspace workspace;
  final CreatorWorkspaceController controller;
  @override
  State<CreatorDelistedResourceView> createState() =>
      _CreatorDelistedResourceViewState();
}

class _CreatorDelistedResourceViewState
    extends State<CreatorDelistedResourceView> {
  bool _busy = false;
  Future<void> _remove({required bool delete}) async {
    final l10n = AppLocalizations.of(context)!;
    final accepted = await OronBoxDialog.show<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(delete ? l10n.delete : l10n.resourceUnlink),
        content: Text(
          delete
              ? l10n.resourceDeleteLinkedConfirm
              : l10n.resourceUnlinkConfirm,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: delete
                ? FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                  )
                : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(delete ? l10n.delete : l10n.resourceUnlink),
          ),
        ],
      ),
    );
    if (accepted != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.controller.removeCopublication(
        widget.workspace.resource.id,
        delete: delete,
      );
      if (mounted) context.go('/resources/creator/resources');
    } catch (error) {
      if (mounted) showCreatorFailure(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final error = widget.workspace.copublication['error']?.toString() ?? '';
    return PageContainer(
      child: ListView(
        children: [
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.cloud_off_outlined),
                      const SizedBox(width: 12),
                      Text(
                        l10n.resourceDelisted,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  if (error.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      error,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: _busy ? null : () => _remove(delete: false),
                        child: Text(l10n.resourceUnlink),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.error,
                          foregroundColor: Theme.of(context)
                              .colorScheme
                              .onError,
                        ),
                        onPressed: _busy ? null : () => _remove(delete: true),
                        child: Text(l10n.delete),
                      ),
                    ],
                  ),
                  if (_busy) ...[
                    const SizedBox(height: 16),
                    const Center(child: CircularProgressIndicator()),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
