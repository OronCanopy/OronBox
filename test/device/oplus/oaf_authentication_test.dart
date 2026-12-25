import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/device/oplus/protocol/oaf_authentication.dart';

Uint8List hex(String text) => Uint8List.fromList([
  for (var i = 0; i < text.length; i += 2)
    int.parse(text.substring(i, i + 2), radix: 16),
]);

OafAuthentication authentication() => OafAuthentication(
  deviceId: List.generate(6, (i) => i),
  alias: List.generate(6, (i) => i + 6),
  ksc: List.generate(32, (i) => i),
  challenge: List.generate(8, (i) => i),
  elapsedSeconds: 0x01020304,
);

void main() {
  test('matches v1 wire and MAC byte order and consumes the attempt', () {
    final auth = authentication();
    expect(
      auth.request(),
      hex(
        '100100010203040506070000000001020304be265210c94187cb000102030405060708090a0b',
      ),
    );
    expect(() => auth.cipher, throwsStateError);
    final response = hex(
      '11010008090a0b0c0d0e0f000000000000007b2321ede42ee9cb81',
    );
    expect(auth.confirm(response), hex('12010073793f651b2fa218'));
    final cipher = auth.cipher;
    final packet = cipher.encrypt([1, 2, 3]);
    final corrupt = Uint8List.fromList(packet);
    corrupt[packet.length - 1] ^= 1;
    expect(() => cipher.decrypt(corrupt), throwsA(isA<Exception>()));
    expect(cipher.decrypt(packet), [1, 2, 3]);
    expect(() => cipher.decrypt(packet), throwsFormatException);
    expect(() => auth.confirm(response), throwsStateError);
    final invalid = authentication()..request();
    response[26] ^= 1;
    expect(() => invalid.confirm(response), throwsFormatException);
    expect(() => invalid.confirm(response), throwsStateError);
  });
}
