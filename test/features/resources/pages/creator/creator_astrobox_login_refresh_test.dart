import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/webview/app_webview_page.dart';
import 'package:oronbox/src/app/webview/app_webview_session.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/features/resources/application/creator/creator_workspace_controller.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_overview_page.dart';
import 'package:oronbox/src/host/application_host_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_all/webview_all.dart';

import '../../../../support/test_webview_platform.dart';

class _Host implements OronBoxCommandBus {
  bool signedIn = false;
  int grantsAfterLogin = 0;
  @override
  Stream<CommandEvent> get events => const Stream.empty();
  @override
  Future<CommandResult> execute(OronBoxCommand command) async {
    switch (command.method) {
      case 'creator.overview':
        return CommandResult.success(
          signedIn
              ? {
                  'overview': {'todayDownloads': 8, 'weekDownloads': 16},
                  'distributionsAccessible': true,
                }
              : {'loginRequired': true},
        );
      case 'creator.astrobox.start':
        return CommandResult.success({
          'authorization_url': 'https://example.com/login',
          'callback': 'oronbox://oauth/astrobox',
        });
      case 'creator.astrobox.login':
        signedIn = true;
        return CommandResult.success({});
      case 'creator.grants':
        if (signedIn) grantsAfterLogin++;
        return CommandResult.success(
          signedIn ? {'astrobox_creator_name': 'Test creator'} : {},
        );
      case 'creator.list':
        return CommandResult.success({'resources': []});
      case 'creator.devices':
        return CommandResult.success({'devices': []});
    }
    return CommandResult.success({});
  }

  @override
  Future<void> close() async {}
}

void main() {
  testWidgets(
    'overview login refreshes shared creator grants before updating statistics',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await SharedPrefsService.instance.init();
      final platform = TestWebViewPlatform()
        ..interceptOnLoad = 'oronbox://oauth/astrobox?code=test';
      WebViewPlatform.instance = platform;
      final host = _Host();
      final container = ProviderContainer(
        overrides: [applicationHostProvider.overrideWithValue(host)],
      );
      addTearDown(container.dispose);
      container.read(creatorWorkspaceProvider);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(body: CreatorOverviewPage()),
          ),
          GoRoute(
            path: '/accounts/authorize',
            builder: (_, state) =>
                AppWebViewPage(session: state.extra! as AppWebViewSession),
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
        tester.element(find.byType(CreatorOverviewPage)),
      )!;
      await tester.tap(find.text(l10n.creatorConnect));
      await tester.pumpAndSettle();
      expect(host.signedIn, isTrue);
      expect(host.grantsAfterLogin, 1);
      expect(
        container
            .read(creatorWorkspaceProvider)
            .grants['astrobox_creator_name'],
        'Test creator',
      );
      expect(find.text('8'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
