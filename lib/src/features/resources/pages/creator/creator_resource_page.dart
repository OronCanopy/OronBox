import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/widgets/app_state_view.dart';

import 'creator_delisted_resource_view.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:oronbox/src/app/widgets/sys_app_bar.dart';
import 'package:oronbox/src/features/resources/application/creator/creator_workspace_controller.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_editor_page.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_shared.dart';

class CreatorResourcePage extends ConsumerStatefulWidget {
  const CreatorResourcePage({super.key, this.resourceId});
  final String? resourceId;

  @override
  ConsumerState<CreatorResourcePage> createState() =>
      _CreatorResourcePageState();
}

class _CreatorResourcePageState extends ConsumerState<CreatorResourcePage> {
  Future<bool>? _openFuture;
  bool _openFailed = false;

  void _open() {
    _openFailed = false;
    _openFuture = ref
        .read(creatorWorkspaceProvider.notifier)
        .openResource(widget.resourceId!);
    _openFuture!.then((found) {
      if (mounted) setState(() => _openFailed = !found);
    });
  }

  @override
  void initState() {
    super.initState();
    if (widget.resourceId != null) {
      _open();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(creatorWorkspaceProvider);
    final controller = ref.read(creatorWorkspaceProvider.notifier);
    final workspace = state.selected;
    final openingDifferentResource =
        widget.resourceId != null &&
        workspace?.resource.id != widget.resourceId;
    if (openingDifferentResource) {
      final l10n = AppLocalizations.of(context)!;
      return Scaffold(
        appBar: SysAppBar(secondary: true, title: Text(l10n.creatorCenter)),
        body: _openFailed
            ? ErrorStateView(
                message: state.error ?? l10n.errorOperationFailed,
                onRetry: () => setState(_open),
              )
            : const Center(child: CircularProgressIndicator()),
      );
    }
    if (workspace == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/resources/creator/resources');
      });
      return const SizedBox.shrink();
    }
    return Scaffold(
      appBar: SysAppBar(
        secondary: true,
        title: Text(
          creatorWorkspaceTitle(workspace),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: workspace.resource.isDelisted
          ? CreatorDelistedResourceView(
              workspace: workspace,
              controller: controller,
            )
          : CreatorEditorView(
              key: ValueKey(
                '${workspace.resource.id}:${workspace.latestRevision?.id ?? 'new'}',
              ),
              workspace: workspace,
              state: state,
              controller: controller,
              ref: ref,
            ),
    );
  }
}
