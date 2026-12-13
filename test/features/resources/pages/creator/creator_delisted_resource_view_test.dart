import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/features/resources/application/creator/creator_workspace_controller.dart';
import 'package:oronbox/src/features/resources/domain/creator_workspace.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_delisted_resource_view.dart';

class _Controller extends CreatorWorkspaceController {
  final removals = <bool>[];
  @override
  CreatorWorkspaceState build() => const CreatorWorkspaceState();
  @override
  Future<void> removeCopublication(String id, {required bool delete}) async {
    expect(id, 'sample');
    removals.add(delete);
  }
}

void main() {
  for (final delete in [false, true]) {
    testWidgets(
      'delisted resource ${delete ? 'deletion' : 'unlinking'} requires explicit confirmation',
      (tester) async {
        final controller = _Controller();
        final container = ProviderContainer(
          overrides: [creatorWorkspaceProvider.overrideWith(() => controller)],
        );
        addTearDown(container.dispose);
        container.read(creatorWorkspaceProvider);
        final router = GoRouter(
          initialLocation: '/delisted',
          routes: [
            GoRoute(
              path: '/delisted',
              builder: (_, _) => Scaffold(
                body: CreatorDelistedResourceView(
                  controller: controller,
                  workspace: const CreatorWorkspace(
                    resource: CreatorResource(
                      id: 'sample',
                      slug: 'sample',
                      kind: CreatorResourceKind.quickApp,
                      moderationState: 'delisted',
                    ),
                  ),
                ),
              ),
            ),
            GoRoute(
              path: '/resources/creator/resources',
              builder: (_, _) =>
                  const Scaffold(body: Text('Returned to resources')),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              routerConfig: router,
              locale: const Locale('zh'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(CreatorDelistedResourceView)),
        )!;
        expect(find.text('已下架'), findsOneWidget);
        expect(find.byType(OutlinedButton), findsOneWidget);
        expect(find.byType(FilledButton), findsOneWidget);
        final action = delete ? l10n.delete : l10n.resourceUnlink;
        await tester.tap(
          find.widgetWithText(delete ? FilledButton : OutlinedButton, action),
        );
        await tester.pumpAndSettle();
        expect(controller.removals, isEmpty);
        expect(
          find.text(
            delete
                ? l10n.resourceDeleteLinkedConfirm
                : l10n.resourceUnlinkConfirm,
          ),
          findsOneWidget,
        );
        await tester.tap(find.widgetWithText(TextButton, l10n.cancel));
        await tester.pumpAndSettle();
        expect(controller.removals, isEmpty);
        await tester.tap(
          find.widgetWithText(delete ? FilledButton : OutlinedButton, action),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.widgetWithText(FilledButton, action),
          ),
        );
        await tester.pumpAndSettle();
        expect(controller.removals, [delete]);
        expect(find.text('Returned to resources'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
