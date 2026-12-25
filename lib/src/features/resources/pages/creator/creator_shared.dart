import 'package:oronbox/src/features/accounts/services/account_authorization_webview.dart';
import 'package:oronbox/src/core/constants/oronbox_server.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:oronbox/src/app/widgets/dialog_helper.dart';

import 'package:oronbox/src/app/widgets/app_scaffold_messenger.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/modal/unofficial_build_dialog.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/features/resources/application/creator/creator_workspace_controller.dart';
import 'package:oronbox/src/features/resources/domain/creator_workspace.dart';

const creatorStateOrder = [
  'draft',
  'pending',
  'reviewing',
  'needs_changes',
  'publishing',
  'external_review',
  'fixed_pending_review',
  'failed',
  'approved',
  'published',
  'rejected',
  'delisted',
  'suspended',
  'frozen',
  'superseded',
];

String creatorWorkspaceState(CreatorWorkspace workspace) {
  if (workspace.resource.isDelisted) return 'delisted';
  if (workspace.resource.isFrozen) return 'frozen';
  if (workspace.resource.isSuspended) return 'suspended';
  if (workspace.revisions.isEmpty) return 'draft';
  if (workspace.latestRevision?.state == 'draft') return 'draft';
  final review = workspace.review?['state']?.toString();
  if (review == 'pending' ||
      review == 'reviewing' ||
      review == 'fixed_pending_review') {
    return 'pending';
  }
  if (review == 'rejected' ||
      review == 'needs_changes' ||
      review == 'changes_requested') {
    return 'rejected';
  }
  if (workspace.publications.any(
    (publication) => publication['state'] == 'failed',
  )) {
    return 'failed';
  }
  if (workspace.publications.any(
    (publication) =>
        publication['state'] == 'reviewing' &&
        (publication['status_detail'] as Map?)?['review_state'] ==
            'fixed_waiting',
  )) {
    return 'fixed_pending_review';
  }
  if (workspace.publications.any(
    (publication) =>
        publication['state'] == 'waiting_external_review' ||
        publication['state'] == 'external_fixed_waiting' ||
        (publication['state'] == 'reviewing' &&
            (publication['status_detail'] as Map?)?['review_state'] !=
                'changes_requested'),
  )) {
    return 'external_review';
  }
  if (workspace.publications.any(
    (publication) =>
        publication['state'] == 'external_changes_requested' ||
        (publication['state'] == 'reviewing' &&
            (publication['status_detail'] as Map?)?['review_state'] ==
                'changes_requested'),
  )) {
    return 'needs_changes';
  }
  if (workspace.publications.any(
    (publication) =>
        publication['state'] == 'dispatching' ||
        publication['state'] == 'running' ||
        (review == 'approved' && publication['state'] == 'pending'),
  )) {
    return 'publishing';
  }
  if (workspace.publications.any(
    (publication) => publication['state'] == 'published',
  )) {
    return 'published';
  }
  return review == 'approved'
      ? 'approved'
      : workspace.latestRevision?.state == 'published'
      ? 'published'
      : 'draft';
}

String creatorStateLabel(AppLocalizations l10n, String state) =>
    switch (state) {
      'delisted' => l10n.resourceDelisted,
      'draft' => l10n.drafts,
      'suspended' => l10n.creatorStateSuspended,
      'frozen' => l10n.creatorStateFrozen,
      'pending' || 'submitted' => l10n.pendingReview,
      'reviewing' => l10n.creatorStateReviewing,
      'publishing' || 'dispatching' => l10n.creatorStatePublishing,
      'external_review' ||
      'waiting_external_review' => l10n.creatorStateExternalReview,
      'approved' => l10n.creatorStateApproved,
      'rejected' => l10n.creatorReviewRejected,
      'needs_changes' ||
      'changes_requested' ||
      'external_changes_requested' => l10n.creatorReviewChangesRequested,
      'fixed_pending_review' ||
      'external_fixed_waiting' => l10n.creatorReviewFixedPending,
      'closed' => l10n.creatorReviewClosed,
      'published' => l10n.published,
      'failed' => l10n.creatorStateFailed,
      'superseded' => l10n.creatorStateSuperseded,
      'cancelled' => l10n.creatorStateCancelled,
      _ => state,
    };

String creatorOperationLabel(
  AppLocalizations l10n,
  CreatorOperation? operation,
) => switch (operation) {
  CreatorOperation.refreshing => l10n.creatorOperationRefreshing,
  CreatorOperation.creating => l10n.creatorOperationCreating,
  CreatorOperation.saving => l10n.creatorOperationSaving,
  CreatorOperation.publishing => l10n.creatorOperationSubmitting,
  CreatorOperation.deleting => l10n.creatorOperationDeleting,
  CreatorOperation.authorizing => l10n.creatorOperationAuthorizing,
  null => l10n.creatorOperationWorking,
};

String creatorTargetLabel(AppLocalizations l10n, String target) =>
    switch (target) {
      'oronbox' => l10n.oronBox,
      'bandbbs' => l10n.bandbbs,
      'astrobox' => l10n.astroBox,
      _ => target,
    };

String creatorKindLabel(AppLocalizations l10n, CreatorResourceKind kind) =>
    switch (kind) {
      CreatorResourceKind.watchface => l10n.watchface,
      CreatorResourceKind.canopus => l10n.module,
      CreatorResourceKind.quickApp => l10n.quickApp,
      CreatorResourceKind.resPack => l10n.resourceTypeResPack,
    };

String creatorWorkspaceTitle(CreatorWorkspace workspace) {
  final latest = workspace.latestRevision;
  if (latest != null && latest.name.isNotEmpty) return latest.name;
  if (workspace.resource.draftName.isNotEmpty) {
    return workspace.resource.draftName;
  }
  return workspace.resource.slug;
}

String creatorReviewNote(CreatorWorkspace workspace) =>
    workspace.review?['note']?.toString().trim() ?? '';

CreatorMedia? creatorThumbnailMedia(CreatorWorkspace workspace) {
  CreatorMedia? preview;
  for (final media in workspace.media) {
    if (media.role == 'icon' && media.sha256.isNotEmpty) return media;
    if (media.role == 'preview' &&
        media.sha256.isNotEmpty &&
        (preview == null || media.position < preview.position)) {
      preview = media;
    }
  }
  return preview;
}

class CreatorResourceThumbnail extends ConsumerStatefulWidget {
  const CreatorResourceThumbnail({
    super.key,
    this.workspace,
    this.resourceId,
    this.media,
    this.kind = CreatorResourceKind.watchface,
    this.controller,
    this.size = 48,
    this.borderRadius = 12,
  });

  final CreatorWorkspace? workspace;
  final String? resourceId;
  final CreatorMedia? media;
  final CreatorResourceKind kind;
  final CreatorWorkspaceController? controller;
  final double size;
  final double borderRadius;

  @override
  ConsumerState<CreatorResourceThumbnail> createState() =>
      _CreatorResourceThumbnailState();
}

class _CreatorResourceThumbnailState
    extends ConsumerState<CreatorResourceThumbnail> {
  Uint8List? _bytes;

  String? get _effectiveResourceId =>
      widget.workspace?.resource.id ?? widget.resourceId;

  CreatorMedia? get _effectiveMedia => widget.workspace != null
      ? creatorThumbnailMedia(widget.workspace!)
      : widget.media;

  CreatorResourceKind get _effectiveKind =>
      widget.workspace?.resource.kind ?? widget.kind;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant CreatorResourceThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.workspace?.resource.id != widget.workspace?.resource.id ||
        oldWidget.resourceId != widget.resourceId ||
        oldWidget.media?.sha256 != widget.media?.sha256 ||
        (oldWidget.workspace != null &&
            widget.workspace != null &&
            creatorThumbnailMedia(oldWidget.workspace!)?.sha256 !=
                creatorThumbnailMedia(widget.workspace!)?.sha256)) {
      _bytes = null;
      _load();
    }
  }

  Future<void> _load() async {
    final resId = _effectiveResourceId;
    final media = _effectiveMedia;
    if (resId == null ||
        resId.isEmpty ||
        media == null ||
        media.sha256.isEmpty) {
      return;
    }
    try {
      final ctrl =
          widget.controller ?? ref.read(creatorWorkspaceProvider.notifier);
      final bytes = await ctrl?.blob(resId, media.sha256);
      if (mounted) setState(() => _bytes = bytes);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bytes = _bytes;
    final radius = BorderRadius.circular(widget.borderRadius);
    if (bytes != null) {
      return SizedBox(
        width: widget.size,
        height: widget.size,
        child: ClipRRect(
          borderRadius: radius,
          child: Image.memory(bytes, fit: BoxFit.cover),
        ),
      );
    }
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: radius,
      ),
      child: Center(
        child: Icon(
          switch (_effectiveKind) {
            CreatorResourceKind.watchface => Icons.watch_outlined,
            CreatorResourceKind.canopus => Icons.memory_outlined,
            CreatorResourceKind.quickApp => Icons.apps_outlined,
            CreatorResourceKind.resPack => Icons.inventory_2_outlined,
          },
          color: colors.onSurfaceVariant,
          size: widget.size * 0.5,
        ),
      ),
    );
  }
}

void showCreatorFailure(BuildContext context, Object error) {
  final l10n = AppLocalizations.of(context)!;
  final messenger = appScaffoldMessengerOf(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(localizedErrorMessage(l10n, error))));
}

class CreatorBrandLogo extends StatelessWidget {
  const CreatorBrandLogo({
    super.key,
    required this.asset,
    required this.label,
    this.size = 24,
  });

  final String asset;
  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      width: size,
      height: size,
      semanticsLabel: label,
      colorFilter: ColorFilter.mode(
        Theme.of(context).colorScheme.onSurface,
        BlendMode.srcIn,
      ),
    );
  }
}

class CreatorOronBoxLogo extends StatelessWidget {
  const CreatorOronBoxLogo({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/images/brands/oronbox.svg',
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(
      Theme.of(context).colorScheme.onSurface,
      BlendMode.srcIn,
    ),
    semanticsLabel: 'OronBox',
  );
}

class CreatorEditorCard extends StatelessWidget {
  const CreatorEditorCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;

  @override
  Widget build(BuildContext context) => Material(
    color: color ?? Theme.of(context).colorScheme.surfaceContainerLow,
    borderRadius: BorderRadius.circular(12),
    clipBehavior: Clip.antiAlias,
    child: Padding(padding: padding ?? const EdgeInsets.all(16), child: child),
  );
}

class CreatorStateBadge extends StatelessWidget {
  const CreatorStateBadge({super.key, required this.state});

  final String state;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (background, foreground) = switch (state) {
      'rejected' ||
      'failed' ||
      'frozen' => (colors.errorContainer, colors.onErrorContainer),
      'pending' => (colors.tertiaryContainer, colors.onTertiaryContainer),
      'published' ||
      'approved' => (colors.primaryContainer, colors.onPrimaryContainer),
      _ => (colors.surfaceContainerHighest, colors.onSurfaceVariant),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        creatorStateLabel(AppLocalizations.of(context)!, state),
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: foreground),
      ),
    );
  }
}

class CreatorModerationNotice extends StatelessWidget {
  const CreatorModerationNotice({super.key, required this.resource});

  final CreatorResource resource;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final (icon, message) = switch ((
      resource.moderationState,
      resource.moderationBy,
    )) {
      ('frozen', _) => (Icons.ac_unit_outlined, l10n.creatorFrozenNotice),
      ('suspended', 'admin') => (
        Icons.gpp_maybe_outlined,
        l10n.creatorSuspendedByAdminNotice,
      ),
      _ => (Icons.visibility_off_outlined, l10n.creatorSuspendedByOwnerNotice),
    };
    return Card(
      color: resource.isFrozen
          ? colors.errorContainer
          : colors.surfaceContainerHigh,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 20,
              color: resource.isFrozen
                  ? colors.onErrorContainer
                  : colors.onSurfaceVariant,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    creatorStateLabel(l10n, resource.moderationState),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: resource.isFrozen
                          ? colors.onErrorContainer
                          : colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: resource.isFrozen
                          ? colors.onErrorContainer
                          : colors.onSurfaceVariant,
                    ),
                  ),
                  if (resource.moderationReason.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        l10n.creatorModerationReason(resource.moderationReason),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: resource.isFrozen
                              ? colors.onErrorContainer
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CreatorSectionTitle extends StatelessWidget {
  const CreatorSectionTitle({
    super.key,
    required this.icon,
    required this.title,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 10),
      Text(
        title,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
    ],
  );
}

class CreatorBottomBar extends StatelessWidget {
  const CreatorBottomBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        left: false,
        right: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(children: children),
        ),
      ),
    );
  }
}

/// First-time publishing rules; shown before the very first resource create.
class CreatorReviewFeedback extends StatelessWidget {
  const CreatorReviewFeedback({super.key, required this.review});

  final Map<String, Object?> review;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final state = review['state']?.toString() ?? '';
    final note = review['note']?.toString().trim() ?? '';
    final rejected = state == 'rejected';
    return Card(
      color: rejected ? colors.errorContainer : colors.secondaryContainer,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              rejected ? Icons.feedback_outlined : Icons.fact_check_outlined,
              color: rejected
                  ? colors.onErrorContainer
                  : colors.onSecondaryContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rejected
                        ? l10n.creatorReviewRejected
                        : l10n.creatorReviewState(
                            creatorStateLabel(l10n, state),
                          ),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (note.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      '${l10n.reviewNote}: $note',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> authorizeCreatorGitHub(
  BuildContext context,
  CreatorWorkspaceController controller,
) async {
  // OAuth needs the server; Device Flow talks to GitHub directly.
  final oauth = OfficialFeature.gitHubLogin.available;
  if (kIsWeb &&
      !await ensureOfficialFeature(context, OfficialFeature.gitHubLogin)) {
    return;
  }
  if (!context.mounted) return;
  String? flowId;
  try {
    final l10n = AppLocalizations.of(context)!;
    final method = await OronBoxDialog.show<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.creatorGitHubLogin),
        content: Text(l10n.creatorChooseLoginMethod),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          if (!kIsWeb)
            TextButton(
              onPressed: () => Navigator.pop(context, 'device'),
              child: const Text('Device Flow'),
            ),
          if (oauth)
            FilledButton(
              onPressed: () => Navigator.pop(context, 'oauth'),
              child: const Text('OAuth'),
            ),
        ],
      ),
    );
    if (method == null || !context.mounted) return;
    final started = await controller.startGitHubAuthorization(method: method);
    flowId = started['flow_id'] as String;
    if (!context.mounted) return;
    final code = started['user_code']?.toString() ?? '';
    if (code.isNotEmpty) {
      final proceed = await OronBoxDialog.show<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.creatorGitHubDeviceCode),
          content: SelectableText(
            code,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: code));
                if (context.mounted) Navigator.pop(context, true);
              },
              child: Text(l10n.creatorCopyAndContinue),
            ),
          ],
        ),
      );
      if (proceed != true || !context.mounted) return;
    }
    final uri = Uri.tryParse(started['authorization_url']?.toString() ?? '');
    if (uri == null) throw StateError('githubAuthorizationFailed');
    if (method == 'oauth' && !kIsWeb) {
      final callback = await openAccountAuthorizationWebView(
        context,
        title: l10n.creatorGitHubLogin,
        account: 'github',
        url: uri.toString(),
        callbacks: [
          '$oronBoxServerBaseUrl/auth/success',
          '$oronBoxServerBaseUrl/auth/failed',
        ],
      );
      if (callback == null || !context.mounted) return;
    } else if (method == 'device' &&
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw StateError('githubAuthorizationFailed');
    }
    if (!context.mounted) return;
    Object? failure;
    var active = true, begun = false;
    final deadline = DateTime.now().add(
      Duration(seconds: (started['expires_in'] as num?)?.toInt() ?? 900),
    );
    try {
      await OronBoxDialog.show<void>(
        context: context,
        builder: (dialogContext) {
          if (!begun) {
            begun = true;
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              try {
                while (active &&
                    dialogContext.mounted &&
                    DateTime.now().isBefore(deadline)) {
                  await Future<void>.delayed(const Duration(seconds: 2));
                  if (!active || !dialogContext.mounted) return;
                  if (await controller.pollGitHubAuthorization(
                    flowId!,
                    method: method,
                  )) {
                    if (active && dialogContext.mounted) {
                      Navigator.pop(dialogContext);
                    }
                    return;
                  }
                }
                if (active) throw StateError('githubAuthorizationTimedOut');
              } catch (error) {
                failure = error;
                if (active && dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              }
            });
          }
          return AlertDialog(
            title: Text(l10n.creatorGitHubLogin),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.creatorAuthorizationWaiting),
                if (code.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SelectableText(code),
                ],
                const SizedBox(height: 16),
                const Center(child: CircularProgressIndicator()),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(l10n.cancel),
              ),
              if (kIsWeb)
                FilledButton(
                  onPressed: () => launchUrl(uri, webOnlyWindowName: '_blank'),
                  child: Text(l10n.creatorGitHubLogin),
                ),
            ],
          );
        },
      );
    } finally {
      active = false;
    }
    if (failure != null) throw failure!;
  } finally {
    if (flowId != null) {
      try {
        await controller.cancelGitHubAuthorization(flowId);
      } catch (_) {
        /* Expired transactions are also removed by the server. */
      }
    }
    controller.finishAuthorization();
  }
}
