import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/theme/app_theme.dart';
import 'package:oronbox/src/app/widgets/app_state_view.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';

import 'creator_tab_body.dart';

import 'package:oronbox/src/core/constants/style_constants.dart';
import 'package:oronbox/src/features/resources/application/creator/creator_workspace_controller.dart';
import 'package:oronbox/src/features/resources/domain/creator_workspace.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_shared.dart';

class CreatorResourceList extends StatefulWidget {
  const CreatorResourceList({
    super.key,
    required this.state,
    required this.controller,
    required this.onRefresh,
    this.topContent,
    this.onOpen,
    this.selectedResourceIds = const {},
    this.onSelectionChanged,
    this.bottomPadding = 24,
    this.refreshRevision = 0,
  });

  final CreatorWorkspaceState state;
  final CreatorWorkspaceController controller;
  final Future<void> Function() onRefresh;
  final Widget? topContent;
  final ValueChanged<CreatorWorkspace>? onOpen;
  final Set<String> selectedResourceIds;
  final ValueChanged<Set<String>>? onSelectionChanged;
  final double bottomPadding;
  final int refreshRevision;

  @override
  State<CreatorResourceList> createState() => _CreatorResourceListState();
}

class _CreatorResourceListState extends State<CreatorResourceList> {
  final _refreshKey = GlobalKey<RefreshIndicatorState>();
  String _filter = 'all';

  @override
  void didUpdateWidget(covariant CreatorResourceList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.loading &&
        !widget.state.loading &&
        widget.state.error != null &&
        widget.state.resources.isNotEmpty) {
      final error = widget.state.error!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showCreatorFailure(context, error);
      });
    }
    if (oldWidget.refreshRevision != widget.refreshRevision) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !widget.state.loading) _refreshKey.currentState?.show();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = widget.state;
    final entries = state.resources;
    final presentStates = creatorStateOrder
        .where(
          (value) =>
              entries.any((entry) => creatorWorkspaceState(entry) == value),
        )
        .toList();
    if (!presentStates.contains(_filter)) _filter = 'all';
    final visible = _filter == 'all'
        ? entries
        : entries
              .where((entry) => creatorWorkspaceState(entry) == _filter)
              .toList();
    return CreatorTabBody(
      onRefresh: widget.onRefresh,
      refreshKey: _refreshKey,
      bottomPadding: widget.bottomPadding,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.topContent case final top?) top,
          if (entries.isNotEmpty)
            CreatorFilters(
              children: [
                _filterChip(l10n.all, 'all'),
                for (final value in presentStates)
                  _filterChip(creatorStateLabel(l10n, value), value),
              ],
            ),
        ],
      ),
      status: entries.isNotEmpty
          ? null
          : state.loading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
          ? ErrorStateView(
              message: localizedErrorMessage(l10n, state.error),
              onRetry: widget.onRefresh,
            )
          : EmptyStateView(
              icon: Icons.edit_outlined,
              title: l10n.creatorNoResources,
            ),
      sections: [
        for (final entry in visible)
          Padding(
            padding: const EdgeInsets.only(bottom: StyleConstants.cardSpace),
            child: CreatorResourceCard(
              workspace: entry,
              controller: widget.controller,
              selected: widget.selectedResourceIds.contains(entry.resource.id),
              onLongPress: () => _toggleSelection(entry.resource.id),
              onTap: () {
                if (widget.selectedResourceIds.isNotEmpty) {
                  _toggleSelection(entry.resource.id);
                } else {
                  widget.controller.select(entry);
                  widget.onOpen?.call(entry);
                }
              },
            ),
          ),
      ],
    );
  }

  void _toggleSelection(String resourceId) {
    final selected = {...widget.selectedResourceIds};
    selected.contains(resourceId)
        ? selected.remove(resourceId)
        : selected.add(resourceId);
    widget.onSelectionChanged?.call(selected);
  }

  Widget _filterChip(String label, String value) => FilterChip(
    label: Text(label),
    selected: _filter == value,
    showCheckmark: false,
    onSelected: (_) => setState(() => _filter = value),
  );
}

class CreatorResourceCard extends StatelessWidget {
  const CreatorResourceCard({
    super.key,
    required this.workspace,
    required this.controller,
    required this.onTap,
    this.selected = false,
    this.onLongPress,
  });

  final CreatorWorkspace workspace;
  final CreatorWorkspaceController controller;
  final VoidCallback onTap;
  final bool selected;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final state = creatorWorkspaceState(workspace);
    final subtitle = workspace.metadataUnavailable
        ? l10n.creatorMetadataUnavailable
        : workspace.latestRevision?.description ?? '';
    final note = state == 'rejected' ? creatorReviewNote(workspace) : '';
    final supportedDeviceCount = workspace.artifacts
        .expand((artifact) => artifact.devices)
        .toSet()
        .length;
    return Card(
      clipBehavior: Clip.antiAlias,
      color: selected
          ? context.appSelectionContainer.withValues(alpha: .72)
          : colors.surfaceContainerHighest.withValues(alpha: .5),
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          creatorWorkspaceTitle(workspace),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                height: 1.25,
                              ),
                        ),
                        if (subtitle.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: colors.onSurfaceVariant),
                            ),
                          ),
                        if (workspace.resource.updatedAt != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              _creatorResourceTime(
                                workspace.resource.updatedAt!,
                              ),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: colors.onSurfaceVariant),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (selected) ...[
                    Icon(Icons.check_circle, color: colors.primary),
                    const SizedBox(width: 8),
                  ],
                  CreatorStateBadge(state: state),
                  const SizedBox(width: 8),
                  CreatorResourceThumbnail(
                    workspace: workspace,
                    controller: controller,
                    size: 48,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  _CreatorResourceTag(
                    label: creatorKindLabel(l10n, workspace.resource.kind),
                    color: switch (workspace.resource.kind) {
                      CreatorResourceKind.quickApp => colors.error,
                      CreatorResourceKind.resPack => colors.tertiary,
                      CreatorResourceKind.watchface => colors.primary,
                      CreatorResourceKind.canopus => colors.secondary,
                    },
                  ),
                  if (workspace.artifacts.isNotEmpty)
                    _CreatorResourceTag(
                      icon: Icons.folder_zip_outlined,
                      label: l10n.creatorArtifactCount(
                        workspace.artifacts.length,
                      ),
                      color: colors.onSurfaceVariant,
                    ),
                  if (supportedDeviceCount > 0)
                    _CreatorResourceTag(
                      icon: Icons.watch_outlined,
                      label: l10n.creatorCompatibleDeviceCount(
                        supportedDeviceCount,
                      ),
                      color: colors.onSurfaceVariant,
                    ),
                ],
              ),
              if (note.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${l10n.reviewNote}: $note',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.error),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

String _creatorResourceTime(DateTime value) {
  final time = value.toLocal();
  String two(int part) => part.toString().padLeft(2, '0');
  return '${two(time.year % 100)}-${two(time.month)}-${two(time.day)} '
      '${two(time.hour)}:${two(time.minute)}';
}

class _CreatorResourceTag extends StatelessWidget {
  const _CreatorResourceTag({
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
        ],
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
