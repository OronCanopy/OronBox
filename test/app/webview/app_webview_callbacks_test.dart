import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/webview/app_webview_page.dart';
import 'package:oronbox/src/app/webview/app_webview_session.dart';
import 'package:oronbox/src/core/errors/platform_capability_error.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_web_bridge.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_web_login.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:webview_platform_interface/webview_platform_interface.dart';

import '../../support/test_webview_platform.dart';

class _Platform extends TestWebViewPlatform {
  bool callbacksSupported = true;

  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) {
    final controller = _Controller(params, this);
    register(controller, params);
    return controller;
  }
}

class _Controller extends TestWebViewController {
  _Controller(super.params, _Platform super.owner);

  Completer<void>? closeGate;

  @override
  Future<void> closeWebViewSession() async {
    await closeGate?.future;
    await super.closeWebViewSession();
  }

  final handlers = <String, WebViewJavaScriptHandlerParams>{};
  final userScripts = <WebViewUserScript>[];

  @override
  Future<String?> getUserAgent() async => agent ?? 'fixture-agent';

  @override
  Future<WebViewJavaScriptCapabilities> getJavaScriptCapabilities({
    WebViewJavaScriptWorld world = WebViewJavaScriptWorld.page,
  }) async => const WebViewJavaScriptCapabilities(
    userScriptInjectionTimes: {WebViewUserScriptInjectionTime.documentStart},
  );

  @override
  Future<bool> addJavaScriptHandler(
    WebViewJavaScriptHandlerParams params,
  ) async {
    if (!(owner as _Platform).callbacksSupported) return false;
    handlers[params.name] = params;
    return true;
  }

  @override
  Future<bool> isUserScriptInjectionSupported(
    WebViewUserScriptInjectionTime injectionTime,
  ) async => injectionTime == WebViewUserScriptInjectionTime.documentStart;

  @override
  Future<String> addUserScript(WebViewUserScript script) async {
    userScripts.add(script);
    return '${userScripts.length}';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
          const BasicMessageChannel<Object?>(
            'com.abandoft.pigeon.webview_all_android.WebView.setWebContentsDebuggingEnabled',
            StandardMessageCodec(),
          ),
          (message) async => <Object?>[null],
        );
  });

  TestWidgetsFlutterBinding.ensureInitialized();
  late _Platform platform;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPrefsService.instance.init();
    await SharedPrefsService.instance.reload();
    platform = _Platform();
    WebViewPlatform.instance = platform;
  });

  Map<String, Object?> options() => {
    'url': 'https://account.example.test/login',
    'ephemeral': true,
    'javascript-handlers': [
      {
        'name': 'Account',
        'origins': ['https://account.example.test'],
      },
    ],
    'document-start-scripts': ['globalThis.fixture = true;'],
    'user-agent-suffix': 'fixture-sdk',
  };

  test(
    'installs callbacks and bootstrap before loading the login page',
    () async {
      final session = AppWebViewSession(
        options(),
        onJavaScriptCall: (name, args, origin) => {'ok': true},
      );
      addTearDown(session.close);
      await session.initialize();
      final controller = platform.controllers.single as _Controller;
      expect(
        controller.userScripts.single.injectionTime,
        WebViewUserScriptInjectionTime.documentStart,
      );
      expect(controller.handlers.keys, ['Account']);
      expect(controller.agent, 'fixture-agent fixture-sdk');
      expect(controller.loads.single.host, 'account.example.test');
    },
  );

  test(
    'untrusted origins, subframes and unknown frame provenance are rejected',
    () async {
      var calls = 0;
      final session = AppWebViewSession(
        options(),
        onJavaScriptCall: (name, args, origin) {
          calls++;
          return {'ok': true};
        },
      );
      addTearDown(session.close);
      await session.initialize();
      final callback =
          (platform.controllers.single as _Controller).handlers['Account']!;
      FutureOr<Object?> invoke(String? origin, bool? main) => callback.onCall(
        WebViewJavaScriptCall(
          arguments: ['fixture'],
          world: WebViewJavaScriptWorld.page,
          cancelled: Completer<void>().future,
          sourceOrigin: origin,
          isMainFrame: main,
        ),
      );
      for (final origin in [
        null,
        'null',
        'https://account.example.test.evil.test',
        'http://account.example.test',
      ]) {
        await expectLater(
          Future.sync(() => invoke(origin, true)),
          throwsStateError,
        );
      }
      for (final frame in [false, null]) {
        await expectLater(
          Future.sync(() => invoke('https://account.example.test', frame)),
          throwsStateError,
        );
      }
      expect(calls, 0);
      expect(await invoke('https://account.example.test', true), {'ok': true});
      expect(calls, 1);
      await session.close();
      await expectLater(
        Future.sync(() => invoke('https://account.example.test', true)),
        throwsStateError,
      );
    },
  );

  test(
    'unsupported restricted callbacks fail before opening the login page',
    () async {
      platform.callbacksSupported = false;
      final session = AppWebViewSession(
        options(),
        onJavaScriptCall: (name, args, origin) => null,
      );
      addTearDown(session.close);
      await expectLater(
        session.initialize(),
        throwsA(isA<PlatformCapabilityError>()),
      );
      expect(platform.controllers.single.loads, isEmpty);
      expect(platform.controllers.single.closes, 1);
    },
  );

  Future<({GoRouter router, BuildContext context})> mount(
    WidgetTester tester,
  ) async {
    late BuildContext context;
    final router = GoRouter(
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => shell,
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (homeContext, state) {
                    context = homeContext;
                    return const Scaffold(body: Text('Home'));
                  },
                ),
                GoRoute(
                  path: '/accounts/authorize',
                  builder: (_, state) => AppWebViewPage(
                    session: state.extra! as AppWebViewSession,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (router: router, context: context);
  }

  OPlusAccountWebBridge bridge() => OPlusAccountWebBridge(
    clientHeaders: {'X-Context-Country': 'CN'},
    clientContext: {'languageTag': 'zh-CN'},
    envInfo: 'fixture-environment',
    apiDomain: Uri.parse('https://api.example.test/'),
  );

  testWidgets('closing a shell page preserves the page above it', (
    tester,
  ) async {
    final home = await mount(tester);
    final parent = AppWebViewSession(
      options(),
      onJavaScriptCall: (_, _, _) => null,
    );
    parent.presentation = home.router.push<void>(
      '/accounts/authorize',
      extra: parent,
    );
    await parent.initialize();
    await tester.pumpAndSettle();
    final child = AppWebViewSession(
      options(),
      onJavaScriptCall: (_, _, _) => null,
    );
    child.presentation = home.router.push<void>(
      '/accounts/authorize',
      extra: child,
    );
    await child.initialize();
    await tester.pumpAndSettle();

    final closed = parent.close();
    await tester.pumpAndSettle();
    await closed;
    expect(parent.closed, isTrue);
    expect(child.closed, isFalse);
    expect(platform.controllers.first.closes, 1);
    expect(platform.controllers.last.closes, 0);
    expect(find.byType(AppWebViewPage), findsOneWidget);

    final childClosed = child.close();
    await tester.pumpAndSettle();
    await childClosed;
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets(
    'OPlus login finishes on the existing authorization route and closes its browser',
    (tester) async {
      final home = await mount(tester);
      final result = openOPlusAccountWebLogin(
        home.context,
        loginUrl: Uri.parse('https://account.example.test/login'),
        bridge: bridge(),
        allowedOrigins: {'https://account.example.test'},
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppWebViewPage), findsOneWidget);
      final controller = platform.controllers.single as _Controller;
      expect(controller.agent, contains('Business/account'));
      expect(controller.agent, contains('isThird/1'));
      expect(controller.agent, contains('deviceType/ANDROID'));
      expect(controller.agent, contains('regionCode/CN'));
      final callback = controller.handlers[OPlusAccountWebBridge.handlerName]!;
      FutureOr<Object?> call(List<Object?> args) => callback.onCall(
        WebViewJavaScriptCall(
          arguments: args,
          world: WebViewJavaScriptWorld.page,
          cancelled: Completer<void>().future,
          sourceOrigin: 'https://account.example.test',
          isMainFrame: true,
        ),
      );
      await call([
        'accountExternalSdk.setToken',
        {
          'loginResp': jsonEncode({
            'ssoid': 'fixture-user',
            'deviceId': 'fixture-device',
            'accountToken': {
              'idToken': 'fixture-id',
              'accessToken': 'fixture-access',
              'refreshToken': 'fixture-refresh',
            },
          }),
        },
      ]);
      await call(['common.close']);
      await tester.pumpAndSettle();
      expect((await result)?.userId, 'fixture-user');
      expect(find.byType(AppWebViewPage), findsNothing);
      expect(find.text('Home'), findsOneWidget);
      expect(controller.closes, 1);
    },
  );

  testWidgets('back cancels OPlus login without retaining its browser', (
    tester,
  ) async {
    final home = await mount(tester);
    final result = openOPlusAccountWebLogin(
      home.context,
      loginUrl: Uri.parse('https://account.example.test/login'),
      bridge: bridge(),
      allowedOrigins: {'https://account.example.test'},
    );
    await tester.pumpAndSettle();
    home.router.pop();
    await tester.pumpAndSettle();
    expect(await result, isNull);
    expect(platform.controllers.single.closes, 1);
  });

  testWidgets(
    'observed account verification returns its result to the parent page',
    (tester) async {
      final home = await mount(tester);
      final login = openOPlusAccountWebLogin(
        home.context,
        loginUrl: Uri.parse('https://account.example.test/login'),
        bridge: bridge(),
        allowedOrigins: {'https://account.example.test'},
      );
      await tester.pumpAndSettle();
      final parent = platform.controllers.first as _Controller;
      FutureOr<Object?> invoke(_Controller controller, List<Object?> args) =>
          controller.handlers[OPlusAccountWebBridge.handlerName]!.onCall(
            WebViewJavaScriptCall(
              arguments: args,
              world: WebViewJavaScriptWorld.page,
              cancelled: Completer<void>().future,
              sourceOrigin: 'https://account.example.test',
              isMainFrame: true,
            ),
          );
      final response = Future.value(
        invoke(parent, [
          'vip.openAndObserveWebview',
          {
            'content': 'https://account.example.test/identify-engine-hybrid?processToken=fixture',
          },
        ]),
      );
      await tester.pumpAndSettle();
      expect(platform.controllers, hasLength(2));
      final child = platform.controllers.last as _Controller;
      expect(child.loads.single.path, '/identify-engine-hybrid');
      expect(child.params.profileName, parent.params.profileName);
      expect(child.params.profileName, isNotNull);
      child.closeGate = Completer<void>();
      var returned = false;
      unawaited(response.then((_) => returned = true));
      await invoke(child, [
        'vip.onFinish',
        {'code': 200, 'ticket': 'fixture-ticket'},
      ]);
      await tester.pumpAndSettle();
      expect(
        returned,
        isTrue,
        reason: 'Verification must reach the parent before native disposal completes',
      );
      child.closeGate!.complete();
      await tester.pumpAndSettle();
      expect(await response, {
        'code': 0,
        'data': {'code': 200, 'ticket': 'fixture-ticket'},
      });
      expect(child.closes, 1);
      expect(parent.closes, 0);
      final loginResponse = <String, Object?>{
        'ssoid': 'fixture-user',
        'deviceId': 'fixture-device',
        'accountToken': {
          'idToken': 'fixture-id',
          'accessToken': 'fixture-access',
          'refreshToken': 'fixture-refresh',
        },
      };
      expect(
        await invoke(parent, [
          'accountExternalSdk.setToken',
          {'loginResp': loginResponse},
        ]),
        {'code': 0},
      );
      await invoke(parent, [
        'vip.onFinish',
        {'nextAction': 'login_success', 'loginResp': loginResponse},
      ]);
      await tester.pumpAndSettle();
      expect((await login)?.accessToken, 'fixture-access');
      expect(find.byType(AppWebViewPage), findsNothing);
      expect(find.text('Home'), findsOneWidget);
      expect(parent.closes, 1);
    },
  );

  testWidgets(
    'back closes only the verification page and rejects untrusted child URLs',
    (tester) async {
      final home = await mount(tester);
      final login = openOPlusAccountWebLogin(
        home.context,
        loginUrl: Uri.parse('https://account.example.test/login'),
        bridge: bridge(),
        allowedOrigins: {'https://account.example.test'},
      );
      await tester.pumpAndSettle();
      final parent = platform.controllers.single as _Controller;
      FutureOr<Object?> invoke(List<Object?> args) =>
          parent.handlers[OPlusAccountWebBridge.handlerName]!.onCall(
            WebViewJavaScriptCall(
              arguments: args,
              world: WebViewJavaScriptWorld.page,
              cancelled: Completer<void>().future,
              sourceOrigin: 'https://account.example.test',
              isMainFrame: true,
            ),
          );
      final rejected = await invoke([
        'vip.openAndObserveWebview',
        {'content': 'https://untrusted.test/verify?ticket=fixture'},
      ]);
      expect((rejected as Map)['code'], 2);
      expect(platform.controllers, hasLength(1));
      final response = Future.value(
        invoke([
          'vip.openAndObserveWebview',
          {'content': 'https://account.example.test/verify'},
        ]),
      );
      await tester.pumpAndSettle();
      home.router.pop();
      await tester.pumpAndSettle();
      expect(await response, {'code': 0, 'data': <String, Object?>{}});
      expect(parent.closes, 0);
      expect(platform.controllers.last.closes, 1);
      await invoke(['common.close']);
      await tester.pumpAndSettle();
      expect(await login, isNull);
    },
  );
  testWidgets('ending the parent login releases an open verification child', (
    tester,
  ) async {
    final home = await mount(tester);
    final login = openOPlusAccountWebLogin(
      home.context,
      loginUrl: Uri.parse('https://account.example.test/login'),
      bridge: bridge(),
      allowedOrigins: {'https://account.example.test'},
    );
    await tester.pumpAndSettle();
    final parent = platform.controllers.single as _Controller;
    FutureOr<Object?> invoke(List<Object?> args) =>
        parent.handlers[OPlusAccountWebBridge.handlerName]!.onCall(
          WebViewJavaScriptCall(
            arguments: args,
            world: WebViewJavaScriptWorld.page,
            cancelled: Completer<void>().future,
            sourceOrigin: 'https://account.example.test',
            isMainFrame: true,
          ),
        );
    final childResult = Future.value(
      invoke([
        'vip.openAndObserveWebview',
        {'content': 'https://account.example.test/verify'},
      ]),
    );
    await tester.pumpAndSettle();
    await invoke(['common.close']);
    await tester.pumpAndSettle();
    expect(await login, isNull);
    expect(await childResult, {'code': 0, 'data': <String, Object?>{}});
    expect(platform.controllers, hasLength(2));
    expect(
      platform.controllers.every((controller) => controller.closes == 1),
      true,
    );
    expect(find.text('Home'), findsOneWidget);
  });
}
