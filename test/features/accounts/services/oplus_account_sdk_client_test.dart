import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/features/accounts/models/oplus_account_session.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_sdk_client.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_sdk_context.dart';

import '../../../support/oplus_sdk_test_server.dart';

void main() {
  const context = OPlusAccountSdkContext(
    installationId: 'fixture-installation',
    deviceId: 'fixture-device',
    locale: 'zh-CN',
    timeZone: 'GMT+08:00',
    model: '',
  );
  final session = OPlusAccountSession.fromLoginResponse(oplusTestLogin());

  test('initializes, encrypts and authenticates the business authorization request', () async {
    final server = OPlusSdkTestServer();
    final dio = Dio(
      BaseOptions(baseUrl: OPlusAccountSdkContext.apiDomain.toString()),
    )..httpClientAdapter = server;
    final client = OPlusAccountSdkClient(
      dio: dio,
      publicKey: OPlusSdkTestServer.pair.publicKey,
    );
    addTearDown(client.close);
    server.onRequest = (request) {
      if (request.options.uri.path.endsWith('/system-configurations')) {
        expect(request.body, {'configType': 'OPEN_SDK', 'version': 0});
        return {
          'code': 200,
          'data': {'version': 1},
        };
      }
      expect(request.options.uri.path, '/authorization/v1/token/authorize');
      expect(request.options.headers['X-AcIdToken'], 'fixture-id');
      expect(
        jsonDecode(request.body['envInfo']! as String),
        containsPair('deviceId', 'fixture-device'),
      );
      expect(
        (jsonDecode(request.body['envInfo']! as String) as Map)['pkgName'],
        'com.oplus.account.open.sdk',
      );
      expect(
        (jsonDecode(request.body['envInfo']! as String) as Map)['appId'],
        '31288517',
      );
      return {'code': 200, 'data': oplusTestBusinessResponse()};
    };
    final business = await client.authorize(session, context);
    expect(business.accessToken, 'fixture-business-access');
    expect(business.userId, 'fixture-user');
    await client.authorize(session, context);
    expect(
      server.requests.where(
        (r) => r.options.uri.path.endsWith('/system-configurations'),
      ),
      hasLength(1),
    );
  });

  test(
    'handles the SDK public-key rotation response before retrying',
    () async {
      final server = OPlusSdkTestServer(rotateKey: true);
      final dio = Dio(
        BaseOptions(baseUrl: OPlusAccountSdkContext.apiDomain.toString()),
      )..httpClientAdapter = server;
      final client = OPlusAccountSdkClient(dio: dio);
      addTearDown(client.close);
      server.onRequest = (request) => {
        'code': 200,
        'data': request.options.uri.path.endsWith('/system-configurations')
            ? {'version': 1}
            : oplusTestBusinessResponse(),
      };
      expect(
        (await client.authorize(session, context)).accessToken,
        'fixture-business-access',
      );
      expect(server.wireRequests, hasLength(3));
    },
  );

  test('refreshes primary credentials with all SDK renewal headers', () async {
    final server = OPlusSdkTestServer();
    final dio = Dio(
      BaseOptions(baseUrl: OPlusAccountSdkContext.apiDomain.toString()),
    )..httpClientAdapter = server;
    final client = OPlusAccountSdkClient(
      dio: dio,
      publicKey: OPlusSdkTestServer.pair.publicKey,
    );
    addTearDown(client.close);
    final login = OPlusAccountSession.fromLoginResponse({
      ...oplusTestLogin(),
      'primaryToken': 'fixture-primary',
      'userToken': 'fixture-ticket',
    });
    server.onRequest = (request) {
      if (request.options.uri.path.endsWith('/system-configurations')) {
        return {
          'code': 200,
          'data': {'version': 1},
        };
      }
      expect(request.options.uri.path, '/authorization/v1/token/refresh');
      expect(request.options.headers['X-AcRefreshToken'], 'fixture-refresh');
      expect(request.options.headers['X-AcPrimaryToken'], 'fixture-primary');
      expect(request.options.headers['X-AcRefreshTicket'], 'fixture-ticket');
      expect(request.body['ssoid'], 'fixture-user');
      return {
        'code': 200,
        'data': {
          'deviceId': 'new-fixture-device',
          'v3TokenResp': {
            'idToken': 'new-fixture-id',
            'accessToken': 'new-fixture-access',
            'refreshToken': 'new-fixture-refresh',
          },
        },
      };
    };
    final renewed = await client.refresh(login, context);
    expect(renewed.deviceId, 'new-fixture-device');
    expect(renewed.accessToken, 'new-fixture-access');
    expect(renewed.refreshTicket, 'fixture-ticket');
  });

  test(
    'reports an SDK failure without reflecting server text or credentials',
    () async {
      final server = OPlusSdkTestServer();
      final dio = Dio(
        BaseOptions(baseUrl: OPlusAccountSdkContext.apiDomain.toString()),
      )..httpClientAdapter = server;
      final client = OPlusAccountSdkClient(
        dio: dio,
        publicKey: OPlusSdkTestServer.pair.publicKey,
      );
      addTearDown(client.close);
      server.onRequest = (_) => {
        'code': 4043,
        'error': {'message': 'fixture-private-token'},
      };
      await expectLater(
        client.authorize(session, context),
        throwsA(
          isA<OPlusAccountException>()
              .having((error) => error.expired, 'expired', true)
              .having(
                (error) => error.toString(),
                'sanitized',
                isNot(contains('fixture-private-token')),
              ),
        ),
      );
    },
  );
}
