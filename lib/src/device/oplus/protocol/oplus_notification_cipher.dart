import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

class OPlusNotificationCipher {
  OPlusNotificationCipher() {
    final source = Random.secure();
    final random = FortunaRandom()
      ..seed(
        KeyParameter(
          Uint8List.fromList(List.generate(32, (_) => source.nextInt(256))),
        ),
      );
    final generator = ECKeyGenerator()
      ..init(ParametersWithRandom(ECKeyGeneratorParameters(_curve), random));
    final pair = generator.generateKeyPair();
    _private = pair.privateKey;
    final point = pair.publicKey.Q!;
    publicKey = Uint8List.fromList([
      ..._bytes(point.x!.toBigInteger()!),
      ..._bytes(point.y!.toBigInteger()!),
    ]);
  }
  static final _curve = ECCurve_secp256r1();
  late final ECPrivateKey _private;
  late final Uint8List publicKey;
  static Uint8List _bytes(BigInt value) {
    final out = Uint8List(32);
    for (var i = 31; i >= 0; i--) {
      out[i] = (value & BigInt.from(255)).toInt();
      value >>= 8;
    }
    return out;
  }

  Uint8List agree(Uint8List peer) {
    if (peer.length != 64) {
      throw const FormatException('Invalid notification public key');
    }
    final point = _curve.curve.decodePoint(Uint8List.fromList([4, ...peer]));
    if (point == null || point.isInfinity) {
      throw const FormatException('Invalid notification curve point');
    }
    final agreement = ECDHBasicAgreement()..init(_private);
    return _bytes(agreement.calculateAgreement(ECPublicKey(point, _curve)));
  }

  static Uint8List encodeCode(Uint8List secret, Uint8List text) {
    if (secret.length != 32) {
      throw const FormatException('Invalid notification secret');
    }
    final random = Random.secure();
    final iv = Uint8List.fromList(
      List.generate(16, (_) => random.nextInt(256)),
    );
    final cipher = CTRStreamCipher(AESEngine())
      ..init(true, ParametersWithIV(KeyParameter(secret.sublist(0, 16)), iv));
    return Uint8List.fromList([...iv, ...cipher.process(text)]);
  }
}
