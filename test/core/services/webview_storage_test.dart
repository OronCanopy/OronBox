import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:oronbox/src/app/webview/app_webview_session.dart';
import 'package:oronbox/src/core/errors/platform_capability_error.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/core/services/webview_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_all/webview_all.dart';

import '../../support/test_webview_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TestWebViewPlatform platform;
  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
          const BasicMessageChannel<Object?>(
            'com.abandoft.pigeon.webview_all_android.WebView.setWebContentsDebuggingEnabled',
            StandardMessageCodec(),
          ),
          (message) async => <Object?>[null],
        );
    SharedPreferences.setMockInitialValues({});
    await SharedPrefsService.instance.init();
    await SharedPrefsService.instance.reload();
    platform = TestWebViewPlatform();
    WebViewPlatform.instance = platform;
  });

  Future<AppWebViewSession> open(String owner) async {
    final session = AppWebViewSession({
      'url': 'https://same.test',
      'storage-scope': owner,
    });
    await session.initialize();
    addTearDown(session.close);
    return session;
  }

  test('login children and later logins retain the same brand store', () async {
    final parent = await open('account:oplus');
    final name = platform.controllers.last.params.profileName!;
    platform.profileCookies[name]!.values = const [
      WebViewCookie(name: 'session', value: 'fixture', domain: 'same.test'),
    ];
    final child = await open('account:oplus');
    expect(await child.invoke('cookies', 'https://same.test'), isNotEmpty);
    await child.close();
    await parent.close();
    final later = await open('account:oplus');
    expect(platform.controllers.last.params.profileName, name);
    expect(await later.invoke('cookies', 'https://same.test'), isNotEmpty);
  });

  test(
    'brands and plugins do not share storage even on the same origin',
    () async {
      await open('account:oplus');
      final first = platform.controllers.last.params.profileName!;
      platform.profileCookies[first]!.values = const [
        WebViewCookie(name: 'session', value: 'fixture', domain: 'same.test'),
      ];
      for (final owner in ['account:xiaomi', 'plugin:a', 'plugin:b']) {
        final session = await open(owner);
        expect(platform.controllers.last.params.profileName, isNot(first));
        expect(await session.invoke('cookies', 'https://same.test'), isEmpty);
      }
      expect(
        platform.controllers.map((c) => c.params.profileName).toSet(),
        hasLength(4),
      );
    },
  );

  test('concurrent openings choose one persistent brand environment', () async {
    await Future.wait(List.generate(3, (_) => open('account:oplus')));
    expect(
      platform.controllers.map((c) => c.params.profileName).toSet(),
      hasLength(1),
    );
  });

  test('unsupported isolation never opens the shared store', () async {
    platform.profilesSupported = false;
    await expectLater(
      open('account:oplus'),
      throwsA(isA<PlatformCapabilityError>()),
    );
    expect(platform.controllers, isEmpty);
    expect(platform.anchors, isEmpty);
  });

  test('clear closes views and retires stores pending deletion', () async {
    final parent = await open('account:oplus');
    final child = await open('account:oplus');
    final old = platform.controllers.last.params.profileName!;
    platform.profiles.outcome = WebViewProfileDeletionStatus.requiresRestart;
    expect(await AppWebViewSession.clearCache(), isTrue);
    expect(parent.closed && child.closed, isTrue);
    expect(platform.controllers.every((c) => c.closes == 1), isTrue);
    await open('account:oplus');
    expect(platform.controllers.last.params.profileName, isNot(old));
    platform.profiles.outcome = WebViewProfileDeletionStatus.deleted;
    await WebViewStorage.retryCleanup();
    expect(platform.profiles.deletions, contains(old));
    expect(
      platform.profiles.deletions.where((name) => name == old).length,
      greaterThan(1),
    );
  });

  test('failed deletion is not reported as successful cleanup', () async {
    await open('plugin:a');
    platform.profiles.outcome = WebViewProfileDeletionStatus.failed;
    await expectLater(
      AppWebViewSession.clearCache(),
      throwsA(isA<PlatformCapabilityError>()),
    );
    expect(platform.profiles.deletions, isNotEmpty);
  });
}
