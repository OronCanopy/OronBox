import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/services/private_app_state.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/features/accounts/models/oplus_account_session.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_session_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/memory_secure_storage.dart';
import '../../../support/test_credential_files.dart';

Map<String, Object?> loginResponse({String user = 'test-user'}) => {
  'ssoid': user,
  'deviceId': 'test-phone',
  'accountToken': {
    'idToken': 'fixture-id-token',
    'accessToken': 'fixture-access-token',
    'refreshToken': 'fixture-refresh-token',
  },
  'secondaryTokenMap': {'test.wear.business': 'fixture-business-token'},
  'countryCode': 'CN',
  'userName': 'Test user',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(useTestCredentialFiles);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPrefsService.instance.init();
    await SharedPrefsService.instance.reload();
    PrivateAppState.instanceForTesting = PrivateAppState(
      secureStorage: MemorySecureStorage(),
    );
    await PrivateAppState.instance.initialize();
  });

  test('persists validated login results across store instances', () async {
    const store = OPlusAccountSessionStore();
    final accepted = await store.acceptLoginResponse(loginResponse());
    PrivateAppState.instanceForTesting = PrivateAppState(
      secureStorage: MemorySecureStorage(),
    );
    final restored = await const OPlusAccountSessionStore().load();
    expect(restored?.toJson(), accepted.toJson());
    expect(
      restored?.secondaryTokenForPackage('test.wear.business'),
      'fixture-business-token',
    );
    expect(restored?.secondaryTokenForPackage('other.business'), isNull);
    expect(restored.toString(), isNot(contains('fixture-')));
  });

  for (final field in ['ssoid', 'deviceId', 'accountToken']) {
    test('rejects missing $field without replacing a valid session', () async {
      const store = OPlusAccountSessionStore();
      await store.acceptLoginResponse(loginResponse());
      final incomplete = loginResponse(user: 'new-user')..remove(field);
      await expectLater(
        store.acceptLoginResponse(incomplete),
        throwsFormatException,
      );
      expect((await store.load())?.userId, 'test-user');
    });
  }

  for (final field in ['idToken', 'accessToken', 'refreshToken']) {
    for (final value in [null, '', '   ', 123]) {
      test('rejects invalid account $field value $value', () {
        final response = loginResponse();
        response['accountToken'] = {
          'idToken': 'fixture-id-token',
          'accessToken': 'fixture-access-token',
          'refreshToken': 'fixture-refresh-token',
          field: value,
        };
        expect(
          () => OPlusAccountSession.fromLoginResponse(response),
          throwsFormatException,
        );
      });
    }
  }

  test('rejects malformed business tokens without disclosing contents', () {
    final response = loginResponse()
      ..['secondaryTokenMap'] = {'test.wear.business': 123};
    expect(
      () => OPlusAccountSession.fromLoginResponse(response),
      throwsFormatException,
    );
  });

  test('logout leaves Xiaomi and Huami credentials intact', () async {
    final private = PrivateAppState.instance;
    await private.update({PrivateAppState.miToken: 'xiaomi-fixture'});
    await private.update({PrivateAppState.huamiToken: 'huami-fixture'});
    const store = OPlusAccountSessionStore();
    await store.acceptLoginResponse(loginResponse());
    await store.clear();
    expect(await store.load(), isNull);
    expect(private.readString(PrivateAppState.miToken), 'xiaomi-fixture');
    expect(private.readString(PrivateAppState.huamiToken), 'huami-fixture');
  });

  test('preserves renewal credentials and supports the SDK ticket alias', () {
    for (final field in ['userToken', 'refreshTicket']) {
      final response = loginResponse()
        ..['primaryToken'] = 'fixture-primary-token'
        ..[field] = 'fixture-refresh-ticket';
      final session = OPlusAccountSession.fromLoginResponse(response);
      final restored = OPlusAccountSession.fromLoginResponse(session.toJson());
      expect(restored.primaryToken, 'fixture-primary-token');
      expect(restored.refreshTicket, 'fixture-refresh-ticket');
    }
  });

  test('stale authorization failures cannot erase a newer login', () async {
    const store = OPlusAccountSessionStore();
    final old = await store.acceptLoginResponse(loginResponse());
    await store.acceptLoginResponse(loginResponse(user: 'replacement-user'));
    expect(await store.invalidate(old), isFalse);
    final replacement = await store.load();
    expect(replacement?.userId, 'replacement-user');
    expect(await store.invalidate(replacement!), isTrue);
    expect(await store.load(), isNull);
  });

  test('invalid stored response fails without silently signing out', () async {
    await PrivateAppState.instance.update({
      PrivateAppState.oplusToken: '{"accountToken":"invalid-fixture"}',
    });
    await expectLater(
      const OPlusAccountSessionStore().load(),
      throwsFormatException,
    );
    expect(
      PrivateAppState.instance.readString(PrivateAppState.oplusToken),
      contains('invalid-fixture'),
    );
  });
}
