import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/host/application_host_provider.dart';
import 'package:oronbox/src/app/widgets/dialog_helper.dart';

import 'creator_overview_page.dart';
import 'creator_astrobox_login_dialog.dart';

import 'package:oronbox/src/core/constants/style_constants.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:segmented_list/segmented_list.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/modal/unofficial_build_dialog.dart';
import 'package:oronbox/src/app/widgets/sys_app_bar.dart';
import 'package:oronbox/src/app/widgets/stable_fab.dart';
import 'package:oronbox/src/features/accounts/application/host_accounts.dart';
import 'package:oronbox/src/features/messages/application/message_center.dart';
import 'package:oronbox/src/features/resources/application/creator/creator_workspace_controller.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_resource_list.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_review_list_page.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_shared.dart';

class CreatorCenterPage extends ConsumerStatefulWidget {
  const CreatorCenterPage({
    super.key,
    this.initialTab = 3,
    this.initialReviewFilter,
  });
  final int initialTab;
  final String? initialReviewFilter;

  @override
  ConsumerState<CreatorCenterPage> createState() => _CreatorCenterPageState();
}

class _CreatorCenterPageState extends ConsumerState<CreatorCenterPage> {
  int get _tab => widget.initialTab;
  var _authorizingBandBbs = false;
  var _tabRefreshRevision = 0;
  var _authorizingGitHub = false;

  Future<void> _refresh(CreatorWorkspaceController controller) async {
    await Future.wait([
      controller.refresh(),
      ref.read(hostAccountsProvider.notifier).refresh(),
    ]);
  }

  void _handleBack() {
    if (_tab == 3) {
      context.pop();
    } else {
      context.replace('/resources/creator');
    }
  }

  void _switchTab(int index, {String? reviewFilter}) {
    final targetTab = [3, 1, 2][index];
    if (targetTab == _tab && reviewFilter == null) return;
    final location = switch (targetTab) {
      3 => '/resources/creator',
      1 => '/resources/creator/resources',
      _ =>
        '/resources/creator/reviews${reviewFilter == null ? '' : '?filter=${Uri.encodeComponent(reviewFilter)}'}',
    };
    context.replace(location);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(creatorWorkspaceProvider);
    final controller = ref.read(creatorWorkspaceProvider.notifier);
    final bandBbs = ref.watch(hostAccountsProvider).bandbbs;
    final l10n = AppLocalizations.of(context)!;
    final unread =
        state.grants['astrobox_creator_name']?.toString().isNotEmpty == true
        ? ref.watch(creatorInboxUnreadProvider).asData?.value ?? 0
        : 0;
    ref.listen(
      hostAccountsProvider.select((value) => value.bandbbs.isSignedIn),
      (previous, current) {
        if (previous != current && current) {
          unawaited(_refresh(controller));
        }
      },
    );
    return PopScope(
      canPop: _tab == 3,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        appBar: SysAppBar(
          secondary: true,
          leading: BackButton(onPressed: _handleBack),
          title: Text(l10n.creatorCenter),
          actions: [
            IconButton(
              tooltip: l10n.refresh,
              icon: const Icon(Icons.refresh),
              onPressed: _tab == 1 && state.loading
                  ? null
                  : () => setState(() => _tabRefreshRevision++),
            ),
            IconButton(
              tooltip: l10n.notifications,
              icon: unread > 0
                  ? Badge(
                      label: Text('$unread'),
                      child: const Icon(Icons.notifications_none_outlined),
                    )
                  : const Icon(Icons.notifications_none_outlined),
              onPressed: () async {
                await context.push('/resources/creator/inbox');
                if (mounted) ref.invalidate(creatorInboxUnreadProvider);
              },
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: [3, 1, 2].indexOf(_tab),
          onDestinationSelected: _switchTab,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.insights_outlined),
              selectedIcon: const Icon(Icons.insights),
              label: l10n.creatorOverview,
            ),
            NavigationDestination(
              icon: const Icon(Icons.apps_outlined),
              selectedIcon: const Icon(Icons.apps),
              label: l10n.resources,
            ),
            NavigationDestination(
              icon: const Icon(Icons.edit_outlined),
              selectedIcon: const Icon(Icons.edit),
              label: l10n.creatorReviewTab,
            ),
          ],
        ),
        body: _tab == 3
            ? CreatorOverviewPage(refreshRevision: _tabRefreshRevision)
            : _tab == 2
            ? CreatorReviewListPage(
                embedded: true,
                initialFilter: widget.initialReviewFilter,
                refreshRevision: _tabRefreshRevision,
              )
            : Stack(
                children: [
                  CreatorResourceList(
                    state: state,
                    controller: controller,
                    onRefresh: () => _refresh(controller),
                    refreshRevision: _tabRefreshRevision,
                    topContent: SegmentedSection(
                      margin: EdgeInsetsDirectional.zero,
                      tiles: _accountTiles(
                        l10n: l10n,
                        state: state,
                        bandBbs: bandBbs,
                        onAuthorizeBandBbs: () => _authorizeBandBbs(controller),
                        onConnectGitHub: () => _authorizeGitHub(controller),
                        bandBbsBusy: _authorizingBandBbs,
                        githubBusy: _authorizingGitHub,
                      ),
                    ),
                    onOpen: (workspace) {
                      context.push(
                        '/resources/creator/resources/${workspace.resource.id}',
                      );
                    },
                    bottomPadding: 80,
                  ),
                  Positioned(
                    right: StyleConstants.pagePadding,
                    bottom: StyleConstants.pagePadding,
                    child: StableExtendedFab(
                      key: const ValueKey('creator-new-resource'),
                      heroTag: 'creator-new-resource',
                      onPressed: state.loading
                          ? null
                          : () => _openCreateWizard(context, controller),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.creatorNewResource),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _authorizeBandBbs(CreatorWorkspaceController controller) async {
    if (_authorizingBandBbs) return;
    if (!await ensureOfficialFeature(context, OfficialFeature.bandBbsPublish)) {
      return;
    }
    if (!mounted) return;
    setState(() => _authorizingBandBbs = true);
    try {
      final account = ref.read(hostAccountsProvider).bandbbs;
      if (!account.isSignedIn) {
        await ref.read(hostAccountsProvider.notifier).startBandBbsLogin();
      } else {
        await ref
            .read(hostAccountsProvider.notifier)
            .startBandBbsPublishingAuthorization();
      }
      await controller.refresh();
    } catch (error) {
      if (mounted) showCreatorFailure(context, error);
    } finally {
      if (mounted) setState(() => _authorizingBandBbs = false);
    }
  }

  Future<void> _authorizeGitHub(CreatorWorkspaceController controller) async {
    if (_authorizingGitHub) return;
    setState(() => _authorizingGitHub = true);
    try {
      await authorizeCreatorGitHub(context, controller);
    } catch (error) {
      controller.finishAuthorization();
      if (mounted) showCreatorFailure(context, error);
    } finally {
      if (mounted) setState(() => _authorizingGitHub = false);
    }
  }

  Future<void> _signOut(String provider, String name) async {
    final l10n = AppLocalizations.of(context)!;
    final accepted = await OronBoxDialog.show<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.accountSignOutTitle(name)),
        content: Text(l10n.accountSignOutMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.bandBbsLogout),
          ),
        ],
      ),
    );
    if (accepted != true || !mounted) return;
    try {
      final result = await ref
          .read(applicationHostProvider)
          .execute(OronBoxCommand(method: 'creator.$provider.disconnect'));
      if (!result.ok) throw result.error!;
      await ref.read(creatorWorkspaceProvider.notifier).refresh();
    } catch (error) {
      if (mounted) showCreatorFailure(context, error);
    }
  }

  List<AbstractSegmentedTile> _accountTiles({
    required AppLocalizations l10n,
    required CreatorWorkspaceState state,
    required HostAccount bandBbs,
    required VoidCallback onAuthorizeBandBbs,
    required VoidCallback onConnectGitHub,
    required bool bandBbsBusy,
    required bool githubBusy,
  }) {
    final bandBbsReady = state.grants['bandbbs_publish'] == true;
    final github = state.grants['github_login']?.toString() ?? '';
    return [
      SegmentedTile.navigation(
        leading: const CreatorBrandLogo(
          asset: 'assets/images/brands/astrobox.svg',
          label: 'AstroBox',
        ),
        title: Text(l10n.creatorAstroBoxAccount),
        description: Text(
          state.grants['astrobox_creator_name']?.toString().isNotEmpty == true
              ? state.grants['astrobox_creator_name'].toString()
              : l10n.creatorAstroBoxAccountDescription,
        ),
        onPressed: (_) async {
          if (state.grants['astrobox_creator_name']?.toString().isNotEmpty ==
              true) {
            await _signOut('astrobox', 'AstroBox');
            return;
          }
          try {
            await showCreatorAstroBoxLogin(context);
          } catch (error) {
            if (mounted) showCreatorFailure(context, error);
          }
        },
      ),
      SegmentedTile.navigation(
        leading: const CreatorBrandLogo(
          asset: 'assets/images/brands/github.svg',
          label: 'GitHub',
        ),
        title: const Text('GitHub'),
        description: Text(
          github.isNotEmpty
              ? l10n.creatorGitHubOwnPublishReady
              : l10n.creatorGitHubOwnPublishMissing,
        ),
        value: githubBusy
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : (github.isEmpty ? Text(l10n.creatorConnect) : null),
        onPressed: githubBusy
            ? null
            : (_) {
                if (github.isNotEmpty) {
                  _signOut('github', 'GitHub');
                } else {
                  onConnectGitHub();
                }
              },
        enabled: !githubBusy,
      ),
      SegmentedTile.navigation(
        leading: const CreatorBrandLogo(
          asset: 'assets/images/brands/bandbbs.svg',
          label: 'BandBBS',
        ),
        title: Text(l10n.bandbbs),
        description: Text(
          bandBbsReady
              ? l10n.creatorBandBbsWriteReady
              : l10n.creatorBandBbsWriteMissing,
        ),
        value: bandBbsBusy
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : (!bandBbsReady ? Text(l10n.creatorAuthorize) : null),
        onPressed: bandBbsBusy ? null : (_) => onAuthorizeBandBbs(),
        enabled: !bandBbsBusy,
      ),
    ];
  }

  Future<void> _openCreateWizard(
    BuildContext context,
    CreatorWorkspaceController controller,
  ) async {
    await context.push('/resources/creator/resources/create');
    if (context.mounted) await _refresh(controller);
  }
}
