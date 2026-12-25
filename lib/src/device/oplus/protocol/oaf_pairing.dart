import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'generated/oaf_pairing.pb.dart' as pb;
import 'oaf_ukey2.dart';

/// Owns one pairing attempt. The caller owns the link and its cancellation.
class OafPairing {
  OafPairing({
    required List<int> localDeviceId,
    required this.exchange,
    this.authenticationCode,
    OafUkey2? ukey2,
  }) : _localId = Uint8List.fromList(localDeviceId),
       _ukey2 = ukey2 ?? OafUkey2() {
    if (_localId.length != 6) {
      throw ArgumentError('Invalid OAF local device ID');
    }
  }

  final Uint8List _localId;
  final OafUkey2 _ukey2;
  final Future<Uint8List> Function(
    int characteristic,
    Uint8List request,
    Duration timeout,
  )
  exchange;
  final Future<List<int>> Function(int mode)? authenticationCode;
  bool _started = false;
  static const _timeout = Duration(seconds: 30);

  static List<int> _random(int length) {
    final random = Random.secure();
    return List.generate(length, (_) => random.nextInt(256));
  }

  Future<Map<int, pb.KscRecord>> pair({required String phoneName}) async {
    if (_started) throw StateError('OAF pairing already started');
    _started = true;
    final name = utf8.encode(phoneName);
    if (name.length > 255) throw ArgumentError('OAF phone name too long');
    final initialized = await exchange(
      1,
      Uint8List.fromList([0, 0, 0, 0, 0, 0, name.length, ...name]),
      _timeout,
    );
    if (initialized.length < 7 ||
        initialized[0] != 1 ||
        initialized[1] != 0 ||
        initialized[2] != 0 ||
        initialized[5] != 0 ||
        ![1, 2].contains(initialized[6])) {
      throw const FormatException('OAF pairing initialization rejected');
    }
    final confirmSeconds = initialized.length >= 9
        ? (initialized[7] << 8) | initialized[8]
        : 30;
    final confirmTimeout = confirmSeconds > 0
        ? Duration(seconds: confirmSeconds)
        : _timeout;
    final serverInit = await exchange(
      0x1001,
      Uint8List.fromList([16, ..._ukey2.start()]),
      _timeout,
    );
    if (serverInit.isEmpty || serverInit[0] != 17) {
      throw const FormatException('Invalid OAF key exchange response');
    }
    final result = _ukey2.finish(serverInit.sublist(1));
    final finish = await exchange(
      0x1001,
      Uint8List.fromList([
        18,
        ...result.cipher.encrypt([..._localId, ..._random(10)]),
        ...result.finished,
      ]),
      confirmTimeout,
    );
    final response = result.cipher.decrypt(finish);
    if (response.length != 16 || response[0] != 19) {
      throw const FormatException('Invalid OAF device confirmation');
    }
    final flags = (response[1] << 8) | response[2];
    final remoteId = response.sublist(9, 15);
    final conclusion = response[15];
    if (conclusion == 3 || conclusion == 4) {
      final getCode = authenticationCode;
      if (getCode == null) {
        throw UnsupportedError('OAF authentication input required');
      }
      final code = await getCode(conclusion);
      if (code.isEmpty || code.length > 150) {
        throw ArgumentError('Invalid OAF authentication input');
      }
      final authenticated = result.cipher.decrypt(
        await exchange(
          0x1002,
          result.cipher.encrypt([4, code.length, ...code]),
          _timeout,
        ),
      );
      if (authenticated.length != 16 ||
          authenticated[0] != 5 ||
          authenticated[1] & 0x80 == 0) {
        throw const FormatException('OAF authentication rejected');
      }
    } else if (conclusion != 1) {
      throw const FormatException('OAF device refused pairing');
    }
    final types = [
      for (final bit in [0x8000, 0x4000, 0x2000, 0x1000])
        if (flags & bit != 0) bit,
    ];
    if (types.isEmpty) throw const FormatException('Missing OAF KSC types');
    List<int>? previousSalt;
    for (var attempt = 0; attempt < 3; attempt++) {
      final records = {
        for (final type in types)
          type: pb.KscRecord(
            localDeviceId: _localId,
            remoteDeviceId: remoteId,
            alias: _random(6),
            ksc: _random(16),
          ),
      };
      final packet = [
        12,
        (flags >> 8) & 0xf0,
        for (final record in records.values) ...[
          ...record.ksc,
          ...record.alias,
        ],
      ];
      final reply = result.cipher.decrypt(
        await exchange(0x1004, result.cipher.encrypt(packet), _timeout),
      );
      if (reply.length != 16 || reply[0] != 13) {
        throw const FormatException('Invalid OAF KSC response');
      }
      final salt = reply.sublist(3);
      if (previousSalt != null && _same(previousSalt, salt)) {
        throw const FormatException('Repeated OAF KSC response');
      }
      previousSalt = salt;
      if (reply[1] == 0) return records;
      if (reply[1] & ~((flags >> 8) & 0xf0) != 0) {
        throw const FormatException('Invalid OAF KSC result');
      }
    }
    throw StateError('OAF KSC aliases rejected');
  }

  static bool _same(List<int> a, List<int> b) {
    var difference = a.length ^ b.length;
    for (var i = 0; i < a.length && i < b.length; i++) {
      difference |= a[i] ^ b[i];
    }
    return difference == 0;
  }
}
