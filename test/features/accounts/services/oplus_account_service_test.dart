import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/services/build_capabilities.dart';
import 'package:oronbox/src/core/services/private_app_state.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/features/accounts/models/oplus_account_session.dart';
import 'package:oronbox/src/features/accounts/models/oplus_business_authorization.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_sdk_client.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_sdk_context.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_service.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_session_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/memory_secure_storage.dart';
import '../../../support/oplus_sdk_test_server.dart';
import '../../../support/test_credential_files.dart';

class _Sdk extends OPlusAccountSdkClient {
  int authorizations = 0;
  int renewals = 0;
  final started = Completer<void>();
  Future<OPlusBusinessAuthorization> Function(
    OPlusAccountSession,
    OPlusAccountSdkContext,
  )?
  onAuthorize;
  Future<OPlusAccountSession> Function(OPlusAccountSession)? onRefresh;

  @override
  Future<Map<String, Object?>> initialize(
    OPlusAccountSdkContext context,
  ) async => {'version': 1};

  @override
  Future<OPlusBusinessAuthorization> authorize(
    OPlusAccountSession session,
    OPlusAccountSdkContext context,
  ) async {
    authorizations++;
    if (!started.isCompleted) started.complete();
    return onAuthorize?.call(session, context) ?? oplusTestBusiness(session);
  }

  @override
  Future<OPlusAccountSession> refresh(
    OPlusAccountSession session,
    OPlusAccountSdkContext context,
  ) async {
    renewals++;
    return onRefresh?.call(session) ?? session;
  }
}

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

  OPlusAccountService open(_Sdk sdk) {
    final service = OPlusAccountService(client: sdk);
    addTearDown(service.dispose);
    return service;
  }

  test('does not report signed in until the business grant has succeeded and persisted', () async {
    final sdk = _Sdk();
    final service = open(sdk);
    final challenge = await service.startLogin();
    final pending = Completer<OPlusBusinessAuthorization>();
    sdk.onAuthorize = (session, context) => pending.future;
    final signingIn = service.completeLogin(
      challenge['attemptId']! as String,
      oplusTestLogin(),
    );
    await sdk.started.future;
    expect(service.status['signedIn'], false);
    expect(await const OPlusAccountSessionStore().load(), isNull);
    pending.complete(
      oplusTestBusiness(
        OPlusAccountSession.fromLoginResponse(oplusTestLogin()),
      ),
    );
    expect((await signingIn)['signedIn'], true);
    final restored = open(_Sdk());
    await restored.restore();
    expect(restored.status['userId'], 'fixture-user');
    expect(restored.status['signedIn'], true);
  });

  test('an unreadable stored session allows signing in again', () async {
    await PrivateAppState.instance.update({PrivateAppState.oplusToken: '{'});
    final service = open(_Sdk());
    await service.restore();
    expect(service.status['signedIn'], false);
    expect(
      PrivateAppState.instance.readString(PrivateAppState.oplusToken),
      '{',
    );
    final challenge = await service.startLogin();
    final result = await service.completeLogin(
      challenge['attemptId']! as String,
      oplusTestLogin(),
    );
    expect(result['signedIn'], true);
  });

  test('a build without OPlus keys keeps saved credentials unused', () async {
    final signedIn = open(_Sdk());
    final challenge = await signedIn.startLogin();
    await signedIn.completeLogin(
      challenge['attemptId']! as String,
      oplusTestLogin(),
    );
    final previous = BuildCapabilities.debugOverride;
    addTearDown(() => BuildCapabilities.debugOverride = previous);
    BuildCapabilities.debugOverride = const BuildCapabilities(
      oronBoxServer: true,
    );
    final service = open(_Sdk());
    await service.restore();
    expect(service.status['signedIn'], false);
    await expectLater(
      service.startLogin(),
      throwsA(isA<UnofficialBuildException>()),
    );
    expect(await const OPlusAccountSessionStore().load(), isNotNull);
  });

  test(
    'failed business authorization never persists a shape-valid login response',
    () async {
      final sdk = _Sdk()
        ..onAuthorize = (_, _) async => throw const OPlusAccountException(
          'oplus_account_authorization_failed',
          serverCode: 403,
        );
      final service = open(sdk);
      final challenge = await service.startLogin();
      await expectLater(
        service.completeLogin(
          challenge['attemptId']! as String,
          oplusTestLogin(),
        ),
        throwsA(isA<OPlusAccountException>()),
      );
      expect(service.status['signedIn'], false);
      expect(await const OPlusAccountSessionStore().load(), isNull);
    },
  );

  test(
    'signing out during an in-flight grant prevents late session resurrection',
    () async {
      final sdk = _Sdk();
      final service = open(sdk);
      final challenge = await service.startLogin();
      final pending = Completer<OPlusBusinessAuthorization>();
      sdk.onAuthorize = (_, _) => pending.future;
      final signingIn = service.completeLogin(
        challenge['attemptId']! as String,
        oplusTestLogin(),
      );
      final rejected = expectLater(
        signingIn,
        throwsA(
          isA<OPlusAccountException>().having(
            (e) => e.code,
            'code',
            'cancelled',
          ),
        ),
      );
      await sdk.started.future;
      await service.signOut();
      pending.complete(
        oplusTestBusiness(
          OPlusAccountSession.fromLoginResponse(oplusTestLogin()),
        ),
      );
      await rejected;
      expect(await const OPlusAccountSessionStore().load(), isNull);
      expect(service.status['signedIn'], false);
    },
  );

  test('a newer login attempt invalidates an earlier completion', () async {
    final sdk = _Sdk();
    final service = open(sdk);
    final old = await service.startLogin();
    final current = await service.startLogin();
    await expectLater(
      service.completeLogin(old['attemptId']! as String, oplusTestLogin()),
      throwsA(
        isA<OPlusAccountException>().having((e) => e.code, 'code', 'cancelled'),
      ),
    );
    expect(sdk.authorizations, 0);
    expect(
      (await service.completeLogin(
        current['attemptId']! as String,
        oplusTestLogin(),
      ))['signedIn'],
      true,
    );
  });

  test('duplicate completions cannot issue overlapping grants', () async {
    final sdk = _Sdk();
    final service = open(sdk);
    final challenge = await service.startLogin();
    final pending = Completer<OPlusBusinessAuthorization>();
    sdk.onAuthorize = (_, _) => pending.future;
    final signingIn = service.completeLogin(
      challenge['attemptId']! as String,
      oplusTestLogin(),
    );
    await sdk.started.future;
    await expectLater(
      service.completeLogin(
        challenge['attemptId']! as String,
        oplusTestLogin(),
      ),
      throwsA(
        isA<OPlusAccountException>().having((e) => e.code, 'code', 'conflict'),
      ),
    );
    expect(sdk.authorizations, 1);
    pending.complete(
      oplusTestBusiness(
        OPlusAccountSession.fromLoginResponse(oplusTestLogin()),
      ),
    );
    expect((await signingIn)['signedIn'], true);
  });

  test('refreshes an expired primary token once and authorizes using its new device identity', () async {
    final sdk = _Sdk();
    final service = open(sdk);
    final challenge = await service.startLogin();
    sdk.onAuthorize = (session, context) async {
      if (sdk.authorizations == 1)
        throw const OPlusAccountException(
          'oplus_account_authorization_failed',
          serverCode: 4045,
        );
      expect(session.idToken, 'renewed-fixture-id');
      expect(context.deviceId, 'renewed-fixture-device');
      return oplusTestBusiness(session);
    };
    sdk.onRefresh = (session) async => OPlusAccountSession.fromLoginResponse({
      ...session.toJson(),
      'deviceId': 'renewed-fixture-device',
      'accountToken': {
        'idToken': 'renewed-fixture-id',
        'accessToken': 'renewed-fixture-access',
        'refreshToken': 'renewed-fixture-refresh',
      },
    });
    expect(
      (await service.completeLogin(
        challenge['attemptId']! as String,
        oplusTestLogin(),
      ))['signedIn'],
      true,
    );
    expect(sdk.renewals, 1);
    expect(sdk.authorizations, 2);
    expect(
      (await const OPlusAccountSessionStore().load())?.deviceId,
      'renewed-fixture-device',
    );
  });

  test('cached authorization avoids a new browser login and logout preserves other brands', () async {
    final sdk = _Sdk();
    final service = open(sdk);
    final challenge = await service.startLogin();
    await service.completeLogin(
      challenge['attemptId']! as String,
      oplusTestLogin(),
    );
    expect((await service.startLogin())['signedIn'], true);
    expect(sdk.authorizations, 1);
    await PrivateAppState.instance.update({
      PrivateAppState.miToken: 'fixture-xiaomi',
    });
    await PrivateAppState.instance.update({
      PrivateAppState.huamiToken: 'fixture-huami',
    });
    final store = const OPlusAccountSessionStore();
    final before = await store.installationId(packageName: 'fixture.package');
    await service.signOut();
    expect(
      PrivateAppState.instance.readString(PrivateAppState.miToken),
      'fixture-xiaomi',
    );
    expect(
      PrivateAppState.instance.readString(PrivateAppState.huamiToken),
      'fixture-huami',
    );
    expect(await store.installationId(packageName: 'fixture.package'), before);
  });
}
