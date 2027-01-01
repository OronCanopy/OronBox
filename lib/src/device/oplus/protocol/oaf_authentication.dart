import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:pointycastle/export.dart';

/// Accessory authentication v1, after pairing has produced a KSC.
class OafAuthentication {
  OafAuthentication({
    required List<int> deviceId,
    required List<int> alias,
    required List<int> ksc,
    required int elapsedSeconds,
    List<int>? challenge,
  }) : _deviceId = Uint8List.fromList(deviceId),
       _alias = Uint8List.fromList(alias),
       _ksc = Uint8List.fromList(ksc),
       _time = elapsedSeconds,
       _challenge = Uint8List.fromList(challenge ?? _randomChallenge()) {
    if (_deviceId.length != 6 ||
        _alias.length != 6 ||
        _ksc.isEmpty ||
        _challenge.length != 8 ||
        _time < 0) {
      throw ArgumentError('Invalid OAF authentication parameters');
    }
  }

  final Uint8List _deviceId, _alias, _ksc, _challenge;
  final int _time;
  bool _started = false;
  bool _finished = false;
  OafSessionCipher? _cipher;

  OafSessionCipher get cipher =>
      _cipher ?? (throw StateError('OAF authentication not verified'));

  static List<int> _randomChallenge() {
    final random = Random.secure();
    return List.generate(8, (_) => random.nextInt(256));
  }

  static Uint8List _timestamp(int value, Endian endian) =>
      (ByteData(8)..setUint64(0, value, endian)).buffer.asUint8List();

  Uint8List _mac(List<int> value) => Uint8List.fromList(
    Hmac(sha512, _ksc).convert(value).bytes.take(8).toList(),
  );

  Uint8List request() {
    if (_started) throw StateError('OAF authentication already started');
    _started = true;
    return Uint8List.fromList([
      16,
      1,
      ..._challenge,
      ..._timestamp(_time, Endian.big),
      ..._mac([..._challenge, ..._timestamp(_time, Endian.little)]),
      ..._deviceId,
      ..._alias,
    ]);
  }

  /// A bad response consumes the attempt; retries require a fresh challenge.
  Uint8List confirm(List<int> response) {
    if (!_started || _finished) {
      throw StateError('OAF authentication is not awaiting a response');
    }
    _finished = true;
    if (response.length < 3) {
      throw const FormatException('Truncated OAF authentication header');
    }
    if (response[0] != 17) {
      throw const FormatException('Unexpected OAF authentication message');
    }
    if (response[1] != 1) {
      throw const FormatException('Unsupported OAF authentication version');
    }
    if (response[2] != 0) {
      throw const FormatException('OAF authentication rejected');
    }
    if (response.length != 27) {
      throw const FormatException('Invalid OAF authentication length');
    }
    final serverChallenge = response.sublist(3, 11);
    final serverTime = ByteData.sublistView(
      Uint8List.fromList(response),
      11,
      19,
    ).getUint64(0, Endian.big);
    final expected = _mac([
      ..._challenge,
      ...serverChallenge,
      ..._timestamp(serverTime, Endian.little),
    ]);
    var difference = 0;
    for (var i = 0; i < expected.length; i++) {
      difference |= expected[i] ^ response[19 + i];
    }
    if (difference != 0) {
      throw const FormatException('Invalid OAF authentication proof');
    }
    _cipher = OafSessionCipher._(_ksc, [..._challenge, ...serverChallenge]);
    return Uint8List.fromList([
      18,
      1,
      0,
      ..._mac([...serverChallenge, ..._timestamp(_time, Endian.little)]),
    ]);
  }
}

/// Per-direction counters are scoped to one authenticated connection.
class OafSessionCipher {
  OafSessionCipher._(List<int> key, List<int> challenges)
    : _key = Uint8List.fromList(key),
      _challenges = Uint8List.fromList(challenges);

  final Uint8List _key, _challenges;
  static final _maxCounter = BigInt.parse('7fffffffffffffff', radix: 16);
  BigInt _sent = BigInt.zero;
  BigInt _received = BigInt.zero;

  Uint8List _process(bool encrypt, List<int> counter, List<int> payload) {
    final derived = Uint8List.fromList(
      Hmac(sha512, _key).convert([..._challenges, ...counter]).bytes,
    );
    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        encrypt,
        AEADParameters(
          KeyParameter(Uint8List.sublistView(derived, 0, 16)),
          128,
          Uint8List.sublistView(derived, 16, 28),
          Uint8List.sublistView(derived, 28, 48),
        ),
      );
    return cipher.process(Uint8List.fromList(payload));
  }

  Uint8List encrypt(List<int> payload) {
    if (_sent == _maxCounter) {
      throw StateError('OAF session counter exhausted');
    }
    _sent += BigInt.one;
    final counter = Uint8List(8);
    var value = _sent;
    for (var i = counter.length - 1; i >= 0; i--) {
      counter[i] = (value & BigInt.from(255)).toInt();
      value >>= 8;
    }
    return Uint8List.fromList([
      ...counter,
      ..._process(true, counter, payload),
    ]);
  }

  Uint8List decrypt(List<int> packet) {
    if (packet.length < 24) throw const FormatException('Truncated OAF packet');
    final bytes = Uint8List.fromList(packet);
    var counter = BigInt.zero;
    for (var i = 0; i < 8; i++) {
      counter = (counter << 8) | BigInt.from(bytes[i]);
    }
    if (counter <= _received || counter > _maxCounter) {
      throw const FormatException('Invalid OAF session counter');
    }
    final plain = _process(false, bytes.sublist(0, 8), bytes.sublist(8));
    _received = counter;
    return plain;
  }
}
