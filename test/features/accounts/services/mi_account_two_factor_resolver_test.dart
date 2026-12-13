import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/features/accounts/services/mi_account_two_factor_resolver.dart';

void main() {
  test('identity and incomplete login cookies do not finish verification', () {
    for (final cookies in <Map<String, String>>[
      {},
      {'userId': '123'},
      {'cUserId': 'encoded'},
      {'userId': '123', 'cUserId': 'encoded', 'passToken': ' '},
      {'userId': '123', 'passInfo': 'login-end'},
    ]) {
      expect(miAccountTwoFactorCookieHeader(cookies), isNull);
    }
  });

  test('a credential-bearing result preserves cookies for server login', () {
    expect(
      miAccountTwoFactorCookieHeader({
        'userId': '123',
        'passToken': 'test-token',
        'session': 'test-session',
      }),
      'userId=123; passToken=test-token; session=test-session',
    );
  });

  test('notification auth-end may continue without a new passToken', () {
    expect(
      miAccountTwoFactorCookieHeader({
        'userId': '123',
        'passInfo': 'auth-end',
        'session': 'test-session',
      }),
      'userId=123; passInfo=auth-end; session=test-session',
    );
  });
}
