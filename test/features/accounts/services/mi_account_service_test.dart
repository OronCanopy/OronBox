import '../../../support/test_credential_files.dart';

import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:oronbox/src/core/services/private_app_state.dart';
import 'package:oronbox/src/core/storage/app_data_directory_io.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/features/accounts/models/mi_account_models.dart';
import 'package:oronbox/src/features/accounts/services/mi_account_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(useTestCredentialFiles);
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    final root = await Directory.systemTemp.createTemp(
      'oronbox-mi-session-test-',
    );
    PrivateAppState.instanceForTesting = PrivateAppState(
      lock: IoAppDataDirectory(root),
    );
    await PrivateAppState.instance.initialize();
    addTearDown(() async {
      PrivateAppState.instanceForTesting = null;
      await root.delete(recursive: true);
    });
  });

  test('clears the stored Xiaomi session after an HTTP auth failure', () async {
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final response = Response<Object?>(
              requestOptions: options,
              statusCode: 401,
            );
            handler.reject(
              DioException(
                requestOptions: options,
                response: response,
                type: DioExceptionType.badResponse,
              ),
            );
          },
        ),
      );
    final service = MiAccountService(dio: dio);
    final token = _token();
    await service.persistToken(token);

    await expectLater(
      service.fetchBoundDevices(token: token),
      throwsA(
        isA<MiAccountSessionExpired>().having(
          (error) => error.statusCode,
          'statusCode',
          401,
        ),
      ),
    );
    expect(await service.loadStoredToken(), isNull);
  });

  test(
    'refresh and verification preserve the region across account switches',
    () async {
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              if (options.uri.host == 'account.xiaomi.com' &&
                  options.uri.path.endsWith('/serviceLogin')) {
                handler.resolve(
                  Response<String>(
                    requestOptions: options,
                    statusCode: 200,
                    data:
                        '&&&START&&&{"code":0,"userId":"10001",'
                        '"ssecurity":"bmV3LXNlY3VyaXR5",'
                        '"location":"https://account.xiaomi.com/sts",'
                        '"psecurity":"new-psecurity"}',
                  ),
                );
                return;
              }
              if (options.uri.toString() == 'https://account.xiaomi.com/sts') {
                handler.resolve(
                  Response<String>(
                    requestOptions: options,
                    statusCode: 200,
                    headers: Headers.fromMap({
                      'set-cookie': ['serviceToken=new-service-token; Path=/'],
                    }),
                    data: '',
                  ),
                );
                return;
              }
              handler.reject(DioException(requestOptions: options));
            },
          ),
        );
      final service = MiAccountService(dio: dio);
      final token = MiAccountToken.fromJson({
        ..._token().toJson(),
        'region': 'de',
      })!;
      await service.persistToken(token);

      final refreshed = await service.refreshToken(token: token);

      expect(refreshed.region, MiAccountRegion.de);
      expect(refreshed.ssecurity, 'bmV3LXNlY3VyaXR5');
      expect(refreshed.serviceToken, 'new-service-token');
      expect(refreshed.passToken, token.passToken);
      expect(
        (await service.loadStoredToken())?.serviceToken,
        'new-service-token',
      );
      final verified = await service.completeTwoFactorLogin(
        challenge: MiAccountTwoFactorRequired(
          url: 'https://account.xiaomi.com/verify',
          deviceId: 'fixture',
        ),
        cookieHeader: 'passInfo=auth-end',
        region: MiAccountRegion.sg,
      );
      expect(verified.region, MiAccountRegion.sg);
      final switched = MiAccountToken.fromJson({
        ...token.toJson(),
        'region': 'sg',
      })!;
      await service.persistToken(switched);
      await service.refreshToken(token: token);
      await service.invalidateStoredToken(token);
      expect((await service.loadStoredToken())?.toJson(), switched.toJson());
    },
  );

  test(
    'does not clear a newer Xiaomi session after an old request fails',
    () async {
      final service = MiAccountService();
      final oldToken = _token();
      const newToken = MiAccountToken(
        userId: '10002',
        deviceId: 'device-new',
        ssecurity: 'bmV3LXNlY3VyaXR5',
        serviceToken: 'new-service-token',
        cUserId: 'new-c-user-id',
        passToken: 'new-pass-token',
        psecurity: 'new-psecurity',
      );
      await service.persistToken(newToken);

      await service.invalidateStoredToken(oldToken);

      expect((await service.loadStoredToken())?.toJson(), newToken.toJson());
    },
  );

  test('passport login uses Xiaomi metadata and the returned STS location', () async {
    final requests = <RequestOptions>[];
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            handler.resolve(
              Response<String>(
                requestOptions: options,
                statusCode: 200,
                data: switch (requests.length) {
                  1 => '&&&START&&&{"code":70016,"_sign":"test","qs":"%3Fsid%3Dtest","callback":"https://sts.example.com/callback"}',
                  2 => '{"code":0,"userId":"123","ssecurity":"c2VjdXJpdHk=","location":"https://sts.example.com/complete"}',
                  _ => '',
                },
                headers: Headers.fromMap({
                  if (requests.length == 3)
                    'set-cookie': ['serviceToken=test; Path=/'],
                }),
              ),
            );
          },
        ),
      );
    final service = MiAccountService(dio: dio);
    final account = await service.login(
      username: 'user',
      password: 'fixture',
      region: MiAccountRegion.sg,
    );
    expect(requests.map((r) => r.uri.toString()), [
      'https://account.xiaomi.com/pass/serviceLogin?sid=miothealth&_json=true',
      'https://account.xiaomi.com/pass/serviceLoginAuth2',
      'https://sts.example.com/complete',
    ]);
    expect(requests[1].data['qs'], '%3Fsid%3Dtest');
    expect(requests[1].data['callback'], 'https://sts.example.com/callback');
    expect(account.region, MiAccountRegion.sg);
  });

  test(
    'incomplete login metadata stops before submitting credentials',
    () async {
      final requests = <String>[];
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              requests.add(options.method);
              handler.resolve(
                Response<String>(
                  requestOptions: options,
                  data: '{"_sign":"test"}',
                  statusCode: 200,
                ),
              );
            },
          ),
        );
      await expectLater(
        MiAccountService(dio: dio).login(
          username: 'user',
          password: 'fixture',
          region: MiAccountRegion.us,
        ),
        throwsFormatException,
      );
      expect(requests, ['GET']);
    },
  );

  test(
    'health requests use the selected Mi Fitness server and region tag',
    () async {
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              handler.reject(DioException(requestOptions: options));
            },
          ),
        );
      final service = MiAccountService(dio: dio);
      for (final (region, tag) in [
        ('cn', 'cn'),
        ('de', 'de'),
        ('ru', 'ru'),
        ('us', 'us'),
        ('tw', 'sg'),
        ('in', 'i2'),
      ]) {
        final token = MiAccountToken.fromJson({
          ..._token().toJson(),
          'region': region,
        })!;
        final host = tag == 'cn' ? 'hlth.io.mi.com' : '$tag.hlth.io.mi.com';
        final routed = throwsA(
          isA<DioException>()
              .having((e) => e.requestOptions.uri.host, 'health host', host)
              .having(
                (e) => e.requestOptions.headers['region_tag'],
                'region_tag',
                tag,
              ),
        );
        await expectLater(service.fetchBoundDevices(token: token), routed);
        await expectLater(
          service.requestDeviceBinding(
            token: token,
            step: 'hello',
            data: const {},
          ),
          routed,
        );
        await expectLater(
          service.fetchAgpsFileUrl(
            token: token,
            source: 'test',
            type: 1,
            online: true,
            days: 1,
            model: 'test',
          ),
          routed,
        );
      }
      expect(MiAccountRegion.fromTag('sgp'), MiAccountRegion.sg);
      expect(() => MiAccountRegion.fromTag('unknown'), throwsFormatException);
    },
  );

  test('MiAccountToken preserves region across JSON serialization', () {
    const token = MiAccountToken(
      userId: '10001',
      deviceId: 'device-id',
      ssecurity: _tokenValue,
      serviceToken: 'service-token',
      cUserId: 'c-user-id',
      passToken: 'pass-token',
      psecurity: 'psecurity',
      region: MiAccountRegion.de,
    );

    final json = token.toJson();
    expect(json['region'], 'de');

    final restored = MiAccountToken.fromJson(json);
    expect(restored, isNotNull);
    expect(restored!.region, MiAccountRegion.de);
  });
}

const _tokenValue = 'c2VjdXJpdHk=';

MiAccountToken _token() => const MiAccountToken(
  userId: '10001',
  deviceId: 'device-id',
  ssecurity: _tokenValue,
  serviceToken: 'service-token',
  cUserId: 'c-user-id',
  passToken: 'pass-token',
  psecurity: 'psecurity',
);
