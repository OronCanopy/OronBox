import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/widgets/app_state_view.dart';
import 'package:oronbox/src/app/widgets/page_section_switch.dart';
import 'package:oronbox/src/app/widgets/sys_app_bar.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';
import 'package:oronbox/src/core/providers/app_settings_providers.dart';
import 'package:oronbox/src/data/bandbbs/bandbbs_resource_provider.dart';
import 'package:oronbox/src/features/resources/application/resource_catalog_providers.dart';
import 'package:oronbox/src/features/resources/controllers/resource_filter_controller.dart';
import 'package:oronbox/src/features/resources/pages/resource_library_view.dart';

import 'creator/creator_overview_page.dart';

export 'package:oronbox/src/features/resources/pages/resource_library_view.dart'
    show enabledCommunitySources;

class ResourcesPage extends ConsumerWidget {
  const ResourcesPage({super.key, this.creator = false});
  final bool creator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final clean = ref.watch(appSettingsProvider).clean;
    final showExplore = clean.resourceLibraryEnabled && clean.hasResourceSource;
    final showCreator = clean.creatorEnabled;
    if (!showExplore && !showCreator) {
      return Scaffold(
        appBar: SysAppBar(title: Text(l10n.exploreTab)),
        body: EmptyStateView(
          icon: Icons.hide_source_outlined,
          title: l10n.resourceFeaturesDisabledTitle,
          message: l10n.cleanModeDescription,
        ),
      );
    }
    final viewingCreator = showCreator && (creator || !showExplore);
    return Scaffold(
      appBar: SysAppBar(
        title: Text(l10n.exploreTab),
        actions: [
          if (viewingCreator)
            const CreatorOverviewActions()
          else ...[
            const CommunitySourceMenu(),
            IconButton(
              tooltip: l10n.refresh,
              icon: const Icon(Icons.refresh),
              onPressed: () {
                final catalog = ref.read(communityCatalogProvider);
                if (catalog is BandBbsCatalog) {
                  catalog.clearCategoryCache();
                  ref.invalidate(bandbbsCategoryTreeProvider);
                }
                ref.invalidate(communityCatalogDevicesProvider);
                ref.read(resourceRefreshProvider.notifier).refresh();
              },
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          if (showExplore && showCreator)
            SafeArea(
              top: false,
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: StyleConstants.pagePadding,
                ),
                child: PageSectionSwitch(
                  labels: (l10n.resourceLibrary, l10n.creatorCenter),
                  icons: (Icons.library_books_outlined, Icons.create_outlined),
                  index: viewingCreator ? 1 : 0,
                  onChanged: (index) {
                    FocusScope.of(context).unfocus();
                    context.go(
                      index == 1 ? '/resources?tab=creator' : '/resources',
                    );
                  },
                ),
              ),
            )
          else
            const SizedBox(height: StyleConstants.cardSpace),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (showExplore)
                  Visibility(
                    visible: !viewingCreator,
                    maintainState: true,
                    child: const ResourceLibraryView(),
                  ),
                if (viewingCreator) const CreatorOverviewPage(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Keeps the resource card Hero enabled until a pushed detail route has
/// finished its reverse transition.
class ResourceRouteObserver extends RouteObserver<ModalRoute<dynamic>> {
  Route<dynamic>? _lastPoppedRoute;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _lastPoppedRoute = route;
    super.didPop(route, previousRoute);
  }

  Route<dynamic>? takeLastPoppedRoute() {
    final route = _lastPoppedRoute;
    _lastPoppedRoute = null;
    return route;
  }
}

final resourceRouteObserver = ResourceRouteObserver();
