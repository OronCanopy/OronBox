import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/features/accounts/models/oplus_business_authorization.dart';

void main() {
  OPlusBusinessAuthorization token(Map<String, Object?> lifetimes) =>
      OPlusBusinessAuthorization.fromSdkResponse(
        {
          'v3BizTokenResp': {
            'accessToken': 'fixture-access',
            'idToken': 'fixture-id',
            'refreshToken': 'fixture-refresh',
            ...lifetimes,
          },
        },
        userId: 'fixture-user',
        deviceId: 'fixture-device',
      );

  test('uses millisecond expiration and second-based refresh advance at the boundary', () {
    final value = token({
      'accessTokenExp': 100000,
      'refreshTokenExp': 200000,
      'accessTokenRfAdv': 2,
    });
    expect(value.usableAt(DateTime.fromMillisecondsSinceEpoch(97999)), true);
    expect(value.usableAt(DateTime.fromMillisecondsSinceEpoch(98000)), false);
  });

  test('missing and zero bounds require refreshing the SDK cache', () {
    final missing = token({});
    final zero = token({'accessTokenExp': 0, 'refreshTokenExp': 0});
    expect(missing.accessExpiresAtMs, isNull);
    expect(zero.accessExpiresAtMs, 0);
    expect(missing.usableAt(DateTime.now()), false);
    expect(zero.usableAt(DateTime.now()), false);
  });

  test('retains the negative lifetime sentinel handled by the SDK', () {
    final value = token({'accessTokenExp': -1, 'refreshTokenExp': -1});
    expect(value.accessExpiresAtMs, -1);
    expect(value.usableAt(DateTime.now()), true);
  });

  test(
    'rejects malformed lifetime values without returning credentials in errors',
    () {
      expect(
        () => token({'accessTokenExp': 'fixture-private-value'}),
        throwsA(
          isA<FormatException>().having(
            (e) => e.toString(),
            'sanitized',
            isNot(contains('fixture-private-value')),
          ),
        ),
      );
    },
  );
}
