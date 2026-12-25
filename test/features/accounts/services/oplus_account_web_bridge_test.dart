import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_web_bridge.dart';

Map<String, Object?> _login() => {
  'ssoid': 'fixture-user',
  'deviceId': 'fixture-device',
  'accountToken': {
    'idToken': 'fixture-id-token',
    'accessToken': 'fixture-access-token',
    'refreshToken': 'fixture-refresh-token',
  },
};

OPlusAccountWebBridge _bridge() => OPlusAccountWebBridge(
  clientHeaders: {'X-Context-Country': 'CN'},
  clientContext: {'languageTag': 'zh-CN'},
  envInfo: 'fixture-environment',
  apiDomain: Uri.parse('https://account.example.test/'),
)..begin();

void main() {
  test('object-valued SDK login response completes automatic login', () async {
    final bridge = _bridge();
    expect(
      bridge.handle([
        'accountExternalSdk.setToken',
        {'loginResp': _login()},
      ])['code'],
      0,
    );
    expect(
      bridge.handle([
        'vip.onFinish',
        {'nextAction': 'login_success', 'loginResp': _login()},
      ])['code'],
      0,
    );
    final session = await bridge.result;
    expect(session?.userId, 'fixture-user');
    expect(session?.accessToken, 'fixture-access-token');
  });

  test(
    'official toast callbacks display errors without completing login',
    () async {
      final messages = <String>[];
      final bridge = OPlusAccountWebBridge(
        clientHeaders: const {},
        clientContext: const {},
        envInfo: 'fixture',
        apiDomain: Uri.parse('https://account.example.test/'),
        onToast: messages.add,
      )..begin();
      expect(
        bridge.handle([
          'vip.makeToast',
          {'content': '请检查登录信息'},
        ])['code'],
        0,
      );
      expect(
        bridge.handle([
          'common.toast',
          {'message': '请稍后重试'},
        ])['code'],
        0,
      );
      expect(
        bridge.handle([
          'common.toast',
          {'message': 1},
        ])['code'],
        2,
      );
      expect(messages, ['请检查登录信息', '请稍后重试']);
      var finished = false;
      final result = bridge.result.then((session) {
        finished = true;
        return session;
      });
      await Future<void>.value();
      expect(finished, false);
      bridge.cancel();
      expect(await result, isNull);
      bridge.handle([
        'vip.makeToast',
        {'content': 'late'},
      ]);
      expect(messages, hasLength(2));
    },
  );

  test('H5 headers exclude the native-only field rejected by CORS', () {
    final bridge = OPlusAccountWebBridge(
      clientHeaders: {
        'X-Biz-Version-Code': 'fixture-version',
        'X-Biz-AppId': 'fixture-app',
      },
      clientContext: const {},
      envInfo: 'fixture',
      apiDomain: Uri.parse('https://client-uc.heytapmobi.com/'),
    )..begin();
    final result = bridge.handle(['account.getClientHeader']);
    expect(result['data'], {'X-Biz-AppId': 'fixture-app'});
    bridge.cancel();
  });

  test(
    'valid login is returned after the SDK finishes its native callbacks',
    () async {
      final bridge = _bridge();
      var completed = false;
      final result = bridge.result.then((value) {
        completed = true;
        return value;
      });
      expect(
        bridge.handle([
          'accountExternalSdk.setToken',
          {'loginResp': jsonEncode(_login())},
        ])['code'],
        0,
      );
      await Future<void>.value();
      expect(completed, isFalse);
      expect(bridge.handle(['common.close'])['code'], 0);
      expect((await result)?.userId, 'fixture-user');
      expect(bridge.handle(['common.close'])['code'], 1);
    },
  );

  test(
    'onFinish can carry the login result without a preceding setToken',
    () async {
      final bridge = _bridge();
      bridge.handle([
        'vip.onFinish',
        {'nextAction': 'login_success', 'loginResp': jsonEncode(_login())},
      ]);
      expect((await bridge.result)?.deviceId, 'fixture-device');
    },
  );

  test('malformed callbacks cannot complete a successful login', () async {
    for (final value in [null, '{}', '{', <String, Object?>{}, '[]', 123]) {
      final bridge = _bridge();
      expect(
        bridge.handle([
          'accountExternalSdk.setToken',
          {'loginResp': value},
        ])['code'],
        1,
      );
      bridge.handle(['common.close']);
      expect(await bridge.result, isNull);
    }
  });

  test('rejected replacement removes an earlier pending login', () async {
    final bridge = _bridge();
    bridge.handle([
      'accountExternalSdk.setToken',
      {'loginResp': jsonEncode(_login())},
    ]);
    bridge.handle([
      'accountExternalSdk.setToken',
      {'loginResp': '{}'},
    ]);
    bridge.handle(['common.close']);
    expect(await bridge.result, isNull);
  });

  test(
    'SDK invalidation and failure finishes discard pending credentials',
    () async {
      for (final event in [
        ['accountExternalSdk.invalidToken'],
        [
          'vip.onFinish',
          {'nextAction': 'toast'},
        ],
      ]) {
        final bridge = _bridge();
        bridge.handle([
          'accountExternalSdk.setToken',
          {'loginResp': jsonEncode(_login())},
        ]);
        bridge.handle(event);
        bridge.handle(['common.close']);
        expect(await bridge.result, isNull);
      }
    },
  );

  test(
    'closing the browser cancels login and rejects later callbacks',
    () async {
      final bridge = _bridge();
      bridge.cancel();
      bridge.cancel();
      expect(await bridge.result, isNull);
      expect(
        bridge.handle([
          'accountExternalSdk.setToken',
          {'loginResp': jsonEncode(_login())},
        ])['code'],
        1,
      );
    },
  );

  test('unknown methods report unsupported without echoing input', () {
    final bridge = _bridge();
    final response = bridge.handle([
      'unknown.method',
      {'secret': 'fixture-secret'},
    ]);
    expect(response['code'], 1);
    expect(response.toString(), isNot(contains('fixture-secret')));
    bridge.cancel();
  });

  test('a bridge cannot own two login attempts', () {
    final bridge = _bridge();
    expect(bridge.begin, throwsStateError);
    bridge.cancel();
    expect(bridge.begin, throwsStateError);
  });

  test('provides the SDK installation identifier without an account token', () {
    final bridge = OPlusAccountWebBridge(
      clientHeaders: {},
      clientContext: {'GUID': 'fixture-installation'},
      envInfo: 'fixture-environment',
      apiDomain: Uri.parse('https://account.example.test/'),
    )..begin();
    expect(bridge.handle(['account.get_duid'])['data'], {
      'X-Client-DUID': 'fixture-installation',
    });
    expect(bridge.handle(['vip.getToken'])['code'], 1);
    expect(bridge.handle(['account.getIdToken'])['code'], 1);
    bridge.cancel();
  });

  test('bootstrap rejects non-HTTPS and non-origin targets', () {
    for (final value in [
      'http://account.test',
      'https:account.test',
      'https://account.test/path',
      'https://account.test?query=1',
    ]) {
      expect(
        () => OPlusAccountWebBridge.bootstrap({value}),
        throwsArgumentError,
      );
    }
  });

  test('accepts Map<Object?, Object?> loginResp from desktop window codecs', () async {
    final bridge = _bridge();
    final codecLoginResp = <Object?, Object?>{
      'ssoid': '123456',
      'deviceId': 'fixture-device',
      'accountToken': <Object?, Object?>{
        'idToken': 'fixture-id',
        'accessToken': 'fixture-access',
        'refreshToken': 'fixture-refresh',
      },
      'secondaryTokenMap': <Object?, Object?>{
        'com.example.pkg': 'fixture-secondary',
      },
    };
    expect(
      bridge.handle([
        'accountExternalSdk.setToken',
        {'loginResp': codecLoginResp},
      ])['code'],
      0,
    );
    expect(
      bridge.handle([
        'vip.onFinish',
        {'nextAction': 'login_success', 'loginResp': codecLoginResp},
      ])['code'],
      0,
    );
    final session = await bridge.result;
    expect(session?.userId, '123456');
    expect(session?.accessToken, 'fixture-access');
    expect(session?.secondaryTokenForPackage('com.example.pkg'), 'fixture-secondary');
  });
}
