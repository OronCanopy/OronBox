import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Removes an owned root page without popping pages opened above it.
Future<void> closeRootPage(
  GoRouter router,
  TransitionRoute<dynamic> route, [
  Object? result,
]) async {
  if (route.isActive) {
    final page = route.settings as Page<Object?>;
    final configuration = router.routerDelegate.currentConfiguration;
    RouteMatchBase? owned;
    List<RouteMatchBase> removeOwned(List<RouteMatchBase> matches) {
      final remaining = <RouteMatchBase>[];
      for (final match in matches) {
        if (match.pageKey == page.key) {
          owned = match;
        } else if (match is ShellRouteMatch) {
          final children = removeOwned(match.matches);
          if (children.isNotEmpty) {
            remaining.add(
              ShellRouteMatch(
                route: match.route,
                matches: children,
                matchedLocation: match.matchedLocation,
                pageKey: match.pageKey,
                navigatorKey: match.navigatorKey,
              ),
            );
          }
        } else {
          remaining.add(match);
        }
      }
      return remaining;
    }

    // RouteMatchList.remove would also remove pages above the target.
    final remaining = removeOwned(configuration.matches);
    if (owned case final match?) {
      router.restore(
        RouteMatchList(
          matches: remaining,
          uri: configuration.uri,
          pathParameters: configuration.pathParameters,
          extra: configuration.extra,
          error: configuration.error,
        ),
      );
      if (match is ImperativeRouteMatch) match.complete(result);
    }
  }
  await route.completed;
}
