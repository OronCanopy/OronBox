import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/features/resources/application/creator/creator_workspace_controller.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_shared.dart';

class _Controller extends CreatorWorkspaceController {
  var starts = 0;
  final cancelled = <String>[];
  @override
  CreatorWorkspaceState build() => const CreatorWorkspaceState();
  @override
  Future<Map<String, Object?>> startGitHubAuthorization({
    String method = 'device',
  }) async {
    starts++;
    return {
      'flow_id': 'flow',
      'user_code': 'CODE',
      'authorization_url': 'https://github.com/login/device',
    };
  }

  @override
  Future<void> cancelGitHubAuthorization(String flowId) async {
    cancelled.add(flowId);
  }
}

void main() {
  testWidgets(
    'GitHub chooser emphasizes OAuth and cancellation releases the flow',
    (tester) async {
      final controller = _Controller();
      final container = ProviderContainer(
        overrides: [creatorWorkspaceProvider.overrideWith(() => controller)],
      );
      addTearDown(container.dispose);
      container.read(creatorWorkspaceProvider);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => authorizeCreatorGitHub(context, controller),
                  child: const Text('登录'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('登录'));
      await tester.pumpAndSettle();
      expect(find.text('GitHub 登录'), findsOneWidget);
      expect(find.text('请选择登录方式'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'OAuth'), findsOneWidget);
      expect(find.byType(Divider), findsNothing);
      await tester.tap(find.text('Device Flow'));
      await tester.pumpAndSettle();
      expect(find.text('CODE'), findsOneWidget);
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(controller.starts, 1);
      expect(controller.cancelled, ['flow']);
    },
  );
}
