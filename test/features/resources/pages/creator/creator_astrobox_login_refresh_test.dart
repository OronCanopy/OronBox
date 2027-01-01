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
import 'package:oronbox/src/features/resources/pages/creator/creator_overview_page.dart';
import 'package:oronbox/src/host/application_host_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_all/webview_all.dart';

import '../../../../support/test_webview_platform.dart';

class _Host implements OronBoxCommandBus {
  bool signedIn = false;
  final login = Completer<void>();
  int starts = 0;
  Map<String, Object?> filters = {};
  @override
  Stream<CommandEvent> get events => const Stream.empty();
  @override
  Future<CommandResult> execute(OronBoxCommand command) async {
    switch (command.method) {
      case 'creator.overview':
        filters = command.params;
        return CommandResult.success(
          signedIn
              ? {
                  'resources': [
                    {'id': 'r1', 'name': 'Orbit'},
                  ],
                  'overview': {'todayDownloads': 8, 'weekDownloads': 16},
                }
              : {'loginRequired': true},
        );
      case 'creator.astrobox.disconnect':
        signedIn = false;
        return const CommandResult.success();
      case 'creator.astrobox.start':
        starts++;
        return CommandResult.success({
          'authorization_url': 'https://example.com/login',
          'callback': 'oronbox://oauth/astrobox',
        });
      case 'creator.astrobox.login':
        await login.future;
        signedIn = true;
        return CommandResult.success({});
    }
    throw UnsupportedError(command.method);
  }

  @override
  Future<void> close() async {}
}

void main() {
  testWidgets('overview prevents duplicate logins and applies both filters', (
    tester,
  ) async {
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
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            appBar: AppBar(actions: const [CreatorOverviewActions()]),
            body: const CreatorOverviewPage(),
          ),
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
    await tester.tap(find.text(l10n.creatorAstroBoxLogin));
    await tester.tap(find.text(l10n.creatorAstroBoxLogin));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(host.starts, 1);
    expect(find.text(l10n.creatorAstroBoxSigningIn), findsOneWidget);
    host.login.complete();
    await tester.pumpAndSettle();
    expect(host.signedIn, isTrue);
    expect(find.text('8'), findsOneWidget);
    await tester.tap(find.text(l10n.creatorPeriodAll));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check), findsOneWidget);
    await tester.tap(find.text(l10n.creatorPeriod7));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.all));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Orbit'));
    await tester.pumpAndSettle();
    expect(host.filters, {'period': '7d', 'resourceId': 'r1'});
    await tester.tap(find.byIcon(Icons.account_circle_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.creatorAstroBoxLogout));
    await tester.pumpAndSettle();
    expect(host.signedIn, isFalse);
    expect(find.text('8'), findsNothing);
    expect(find.text(l10n.creatorAstroBoxLogin), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
