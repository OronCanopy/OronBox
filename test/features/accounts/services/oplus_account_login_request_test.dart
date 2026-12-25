import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/features/accounts/models/oplus_account_login_request.dart';

Map<String, Object?> request() => {
  'attemptId': 'fixture-attempt',
  'url': 'https://muc.heytap.com/v3/sdk/login',
  'apiDomain': 'https://client-uc.heytapmobi.com/',
  'origins': ['https://muc.heytap.com', 'https://id.heytap.com'],
  'headers': {
    'X-App-AcAppKey': 'fixture-sdk-key',
    'X-Biz-AppId': 'fixture-app',
    'X-Biz-AppKey': 'fixture-biz-key',
    'X-Biz-Package': 'fixture.package',
    'X-App-AcPackage': 'fixture.sdk',
    'X-App-DeviceId': '',
  },
  'context': {'GUID': 'fixture-installation'},
  'environment': jsonEncode({
    'appId': 'fixture-sdk',
    'deviceId': 'fixture-installation',
    'pkgName': 'fixture.sdk',
    'pkgNameSign': 'fixture-signature',
    'envParam': '',
  }),
};

void main() {
  test(
    'preserves an unset pre-login device ID and the SDK environment fallback',
    () {
      final value = OPlusAccountLoginRequest.fromJson(request());
      expect(value.headers['X-App-DeviceId'], '');
      expect((jsonDecode(value.environment) as Map)['envParam'], '');
      expect(
        OPlusAccountLoginRequest.fromJson(value.toJson()).attemptId,
        'fixture-attempt',
      );
    },
  );

  test(
    'a remote host cannot redirect the account bridge to an arbitrary origin',
    () {
      final value = request()
        ..['url'] = 'https://other.example.test/login'
        ..['origins'] = ['https://other.example.test'];
      expect(
        () => OPlusAccountLoginRequest.fromJson(value),
        throwsFormatException,
      );
    },
  );

  test('rejects non-account API destinations before opening a browser', () {
    for (final destination in [
      'https://other.example.test/',
      'http://client-uc.heytapmobi.com/',
      'https://client-uc.heytapmobi.com/?redirect=other',
    ]) {
      expect(
        () => OPlusAccountLoginRequest.fromJson(
          request()..['apiDomain'] = destination,
        ),
        throwsFormatException,
      );
    }
  });

  test(
    'incomplete SDK identity and invalid environment data cannot start login',
    () {
      final noIdentity = request();
      (noIdentity['headers'] as Map).remove('X-Biz-AppId');
      expect(
        () => OPlusAccountLoginRequest.fromJson(noIdentity),
        throwsFormatException,
      );
      expect(
        () => OPlusAccountLoginRequest.fromJson(
          request()..['environment'] = '{}',
        ),
        throwsFormatException,
      );
    },
  );
}
