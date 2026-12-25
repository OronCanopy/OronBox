import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:pointycastle/export.dart';
import 'package:pointycastle/ecc/ecc_fp.dart' as fp;

import 'generated/oaf_pairing.pb.dart' as pb;

/// Initiator for the vendor's UKEY2 variant (ClientFinished includes an IV).
class OafUkey2 {
  OafUkey2({SecureRandom? random}) : _random = random ?? _secureRandom() {
    final generator = ECKeyGenerator()
      ..init(ParametersWithRandom(ECKeyGeneratorParameters(_curve), _random));
    final pair = generator.generateKeyPair();
    _privateKey = pair.privateKey;
    _publicKey = pair.publicKey;
    _iv = _random.nextBytes(16);
    final point = _publicKey.Q!;
    final key = pb.PublicKey(
      type: 1,
      ec: pb.EcPublicKey(
        x: _signedCoordinate(point.x!.toBigInteger()!),
        y: _signedCoordinate(point.y!.toBigInteger()!),
      ),
    );
    _finished = pb.UkeyMessage(
      type: 4,
      data: pb.ClientFinished(
        publicKey: key.writeToBuffer(),
        iv: _iv,
      ).writeToBuffer(),
    ).writeToBuffer();
  }

  static final _curve = ECDomainParameters('prime256v1');
  final SecureRandom _random;
  late final ECPrivateKey _privateKey;
  late final ECPublicKey _publicKey;
  late final Uint8List _iv, _finished;
  Uint8List? _init;
  bool _consumed = false;

  static SecureRandom _secureRandom() {
    final random = Random.secure();
    return FortunaRandom()..seed(
      KeyParameter(
        Uint8List.fromList(List.generate(32, (_) => random.nextInt(256))),
      ),
    );
  }

  static Uint8List _unsigned(BigInt value) {
    final bytes = Uint8List(32);
    for (var i = 31; i >= 0; i--) {
      bytes[i] = (value & BigInt.from(255)).toInt();
      value >>= 8;
    }
    return bytes;
  }

  static List<int> _signedCoordinate(BigInt value) {
    final bytes = _unsigned(value);
    var first = 0;
    while (first < 31 && bytes[first] == 0) {
      first++;
    }
    return [if (bytes[first] >= 128) 0, ...bytes.sublist(first)];
  }

  static BigInt _coordinate(List<int> bytes) {
    if (bytes.isEmpty ||
        bytes.length > 33 ||
        bytes.first >= 128 ||
        (bytes.length == 33 && bytes.first != 0)) {
      throw const FormatException('Invalid UKEY2 coordinate');
    }
    return bytes.fold(
      BigInt.zero,
      (value, byte) => (value << 8) | BigInt.from(byte),
    );
  }

  static Uint8List _hkdf(List<int> key, List<int> salt, List<int> info) {
    final extracted = Hmac(sha256, salt).convert(key).bytes;
    return Uint8List.fromList(
      Hmac(sha256, extracted).convert([...info, 1]).bytes,
    );
  }

  Uint8List start() {
    if (_init != null) throw StateError('UKEY2 already started');
    return _init = pb.UkeyMessage(
      type: 2,
      data: pb.ClientInit(
        version: 1,
        random: _random.nextBytes(32),
        commitments: [
          pb.CipherCommitment(
            cipher: 100,
            commitment: sha512.convert(_finished).bytes,
          ),
        ],
        nextProtocol: 'AES_256_CBC-HMAC_SHA256',
      ).writeToBuffer(),
    ).writeToBuffer();
  }

  ({Uint8List finished, Uint8List verification, OafPairCipher cipher}) finish(
    List<int> message,
  ) {
    if (_init == null || _consumed) {
      throw StateError('Unexpected UKEY2 response');
    }
    _consumed = true;
    final envelope = pb.UkeyMessage.fromBuffer(message);
    if (!envelope.hasType() || envelope.type != 3 || !envelope.hasData()) {
      throw const FormatException('Invalid UKEY2 server message');
    }
    final server = pb.ServerInit.fromBuffer(envelope.data);
    if (!server.hasVersion() ||
        server.version != 1 ||
        !server.hasRandom() ||
        server.random.length != 32 ||
        !server.hasCipher() ||
        server.cipher != 100 ||
        !server.hasPublicKey()) {
      throw const FormatException('Invalid UKEY2 server parameters');
    }
    final key = pb.PublicKey.fromBuffer(server.publicKey);
    if (!key.hasType() ||
        key.type != 1 ||
        !key.hasEc() ||
        !key.ec.hasX() ||
        !key.ec.hasY()) {
      throw const FormatException('Invalid UKEY2 public key');
    }
    final x = _coordinate(key.ec.x), y = _coordinate(key.ec.y);
    final curve = _curve.curve as fp.ECCurve;
    final prime = curve.q!;
    if (x >= prime ||
        y >= prime ||
        (y * y -
                    (x * x * x +
                        curve.a!.toBigInteger()! * x +
                        curve.b!.toBigInteger()!)) %
                prime !=
            BigInt.zero) {
      throw const FormatException('Invalid UKEY2 curve point');
    }
    final point = _curve.curve.decodePoint(
      Uint8List.fromList([4, ..._unsigned(x), ..._unsigned(y)]),
    );
    if (point == null || point.isInfinity || !(point * _curve.n)!.isInfinity) {
      throw const FormatException('Invalid UKEY2 curve point');
    }
    final agreement = ECDHBasicAgreement()..init(_privateKey);
    final shared = sha256
        .convert(
          _unsigned(agreement.calculateAgreement(ECPublicKey(point, _curve))),
        )
        .bytes;
    final transcript = [..._init!, ...message];
    final verification = _hkdf(
      shared,
      utf8.encode('UKEY2 v1 auth'),
      transcript,
    );
    final next = _hkdf(shared, utf8.encode('UKEY2 v1 next'), transcript);
    const salt = [
      130,
      170,
      85,
      160,
      211,
      151,
      248,
      131,
      70,
      202,
      28,
      238,
      141,
      57,
      9,
      185,
      95,
      19,
      250,
      125,
      235,
      29,
      74,
      179,
      131,
      118,
      184,
      37,
      109,
      168,
      85,
      16,
    ];
    final clientKey = _hkdf(next, salt, utf8.encode('client'));
    return (
      finished: Uint8List.fromList(_finished),
      verification: Uint8List.fromList(verification.take(2).toList()),
      cipher: OafPairCipher(Uint8List.sublistView(clientKey, 0, 16), _iv),
    );
  }
}

class OafPairCipher {
  OafPairCipher(List<int> key, List<int> iv)
    : _key = Uint8List.fromList(key),
      _iv = Uint8List.fromList(iv) {
    if (_key.length != 16 || _iv.length != 16) {
      throw ArgumentError('Invalid pairing key');
    }
  }
  final Uint8List _key, _iv;

  Uint8List _cbc(bool encrypt, List<int> data) {
    final cipher = CBCBlockCipher(AESEngine())
      ..init(encrypt, ParametersWithIV(KeyParameter(_key), _iv));
    final input = Uint8List.fromList(data), output = Uint8List(data.length);
    for (var offset = 0; offset < input.length; offset += 16) {
      cipher.processBlock(input, offset, output, offset);
    }
    return output;
  }

  Uint8List _ctr(List<int> data, List<int> nonce) {
    final output = Uint8List(data.length);
    for (var offset = 0; offset < data.length; offset += 16) {
      final block = Uint8List(16)..[0] = offset ~/ 16;
      block.setRange(8, 16, nonce);
      final cipher = CTRStreamCipher(AESEngine())
        ..init(true, ParametersWithIV(KeyParameter(_key), _iv));
      final mask = cipher.process(block);
      for (var i = 0; i < 16 && offset + i < data.length; i++) {
        output[offset + i] = data[offset + i] ^ mask[i];
      }
    }
    return output;
  }

  Uint8List encrypt(List<int> data) {
    if (data.length == 16) return _cbc(true, data);
    if (data.isEmpty || data.length > 4096) {
      throw ArgumentError('Invalid pairing payload');
    }
    final random = Random.secure();
    final nonce = List.generate(8, (_) => random.nextInt(256));
    final encrypted = _ctr(data, nonce);
    final mac = Hmac(
      sha256,
      _key,
    ).convert([...nonce, ...encrypted]).bytes.take(8);
    return Uint8List.fromList([...mac, ...nonce, ...encrypted]);
  }

  Uint8List decrypt(List<int> data) {
    if (data.length == 16) return _cbc(false, data);
    if (data.length < 17 || data.length > 4112) {
      throw const FormatException('Invalid pairing payload');
    }
    final nonce = data.sublist(8, 16), encrypted = data.sublist(16);
    final mac = Hmac(sha256, _key).convert([...nonce, ...encrypted]).bytes;
    var difference = 0;
    for (var i = 0; i < 8; i++) {
      difference |= mac[i] ^ data[i];
    }
    if (difference != 0) throw const FormatException('Invalid pairing MAC');
    return _ctr(encrypted, nonce);
  }
}
