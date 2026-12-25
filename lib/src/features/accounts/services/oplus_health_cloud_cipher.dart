import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/asn1.dart';
import 'package:pointycastle/export.dart';

/// Health cloud bodies use a 16-byte GCM IV followed by ciphertext and tag.
class OPlusHealthCloudCipher {
  // Public bootstrap material from Health 6.11.10 BuildConfig.
  static const exchangePublicKey =
      'MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAkmcwJhGvjed115encxuO5ppvSgAtoJEgIoKyIKsi5KegedN8UsfyiUfUH0tlwV4xbI161XXSzb4q5ifePLIoPQfTpkDNKpThw6bhWTg0FxyQhvcsUVecPR8+VSHDr+candrGwIAepbKq+H7a4R/HMq/9l3jo+bhEZszhj2eTUHa+46JakPNK0D7+qj4oAVUmPg3wtbccnQ1Dn1CZV/BPacm9p/rhrCa6avdiDtwsKcKgAusEhOA9cY543ofnj7993byy6V++ozlQSzhFZjmX93n0iMbBraXT3rpwNseL6F0zWeNJNwK3X9G5w4vOx9DxOus5ZJ0qPm9GWcEryqMs/QIDAQAB';
  static Uint8List _random(int count) {
    final random = Random.secure();
    return Uint8List.fromList(List.generate(count, (_) => random.nextInt(256)));
  }

  static String exchangeRequest(String publicKey, Map<String, Object?> data) {
    final sequence =
        ASN1Parser(base64Decode(publicKey)).nextObject() as ASN1Sequence;
    final bits = sequence.elements![1] as ASN1BitString;
    final rsa =
        ASN1Parser(Uint8List.fromList(bits.stringValues!)).nextObject()
            as ASN1Sequence;
    final key = RSAPublicKey(
      (rsa.elements![0] as ASN1Integer).integer!,
      (rsa.elements![1] as ASN1Integer).integer!,
    );
    final random = FortunaRandom()..seed(KeyParameter(_random(32)));
    final cipher = PKCS1Encoding(RSAEngine())
      ..init(
        true,
        ParametersWithRandom(PublicKeyParameter<RSAPublicKey>(key), random),
      );
    return base64Encode(
      cipher.process(Uint8List.fromList(utf8.encode(jsonEncode(data)))),
    );
  }

  static String encrypt(String key, Map<String, Object?> data) {
    final iv = _random(16);
    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        true,
        AEADParameters(
          KeyParameter(Uint8List.fromList(utf8.encode(key))),
          128,
          iv,
          Uint8List(0),
        ),
      );
    return base64Encode([
      ...iv,
      ...cipher.process(Uint8List.fromList(utf8.encode(jsonEncode(data)))),
    ]);
  }

  static Object? decrypt(String key, String body) {
    try {
      final bytes = base64Decode(body.replaceAll(RegExp(r'\s'), ''));
      if (bytes.length < 32) throw const FormatException();
      final cipher = GCMBlockCipher(AESEngine())
        ..init(
          false,
          AEADParameters(
            KeyParameter(Uint8List.fromList(utf8.encode(key))),
            128,
            Uint8List.sublistView(bytes, 0, 16),
            Uint8List(0),
          ),
        );
      final value = utf8.decode(
        cipher.process(Uint8List.sublistView(bytes, 16)),
      );
      return jsonDecode(value);
    } on ArgumentError {
      throw const FormatException('Invalid health cloud ciphertext');
    } on InvalidCipherTextException {
      throw const FormatException('Invalid health cloud ciphertext');
    }
  }
}
