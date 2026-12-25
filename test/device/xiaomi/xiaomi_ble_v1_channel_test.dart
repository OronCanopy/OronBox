import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/device/xiaomi/protocol/crypto/miwear_crypto.dart';
import 'package:oronbox/src/device/xiaomi/protocol/transport/xiaomi_ble_v1_channel.dart';
import 'package:oronbox/src/device/xiaomi/utils/auth_utils.dart';

Uint8List bytes(List<int> value) => Uint8List.fromList(value);
Future<void> flush() => Future<void>.delayed(Duration.zero);

void main() {
  final keys = XiaomiAuthKeys(
    encKey: bytes(List.generate(16, (i) => i)),
    decKey: bytes(List.generate(16, (i) => 16 + i)),
    encNonce: bytes([1, 2, 3, 4]),
    decNonce: bytes([5, 6, 7, 8]),
  );
  late XiaomiBleV1Channel channel;
  late List<Uint8List> writes;
  late List<Uint8List> payloads;
  late List<Object> failures;

  XiaomiBleV1Channel create({bool upload = false, Duration? timeout}) {
    return XiaomiBleV1Channel(
      write: (frame) async => writes.add(frame),
      maxWriteLength: () => 20,
      keys: () => keys,
      onPayload: payloads.add,
      onFailure: (error, _) => failures.add(error),
      incrementNonce: !upload,
      timeout: timeout ?? const Duration(seconds: 5),
    );
  }

  setUp(() {
    writes = [];
    payloads = [];
    failures = [];
    channel = create();
  });
  tearDown(() => channel.close());

  test('binding fragments retain unauth type 2 and await final ACK', () async {
    final sent = channel.send(
      bytes(List.generate(40, (i) => i)),
      encrypt: false,
    );
    var complete = false;
    unawaited(sent.then((_) => complete = true));
    await flush();
    expect(writes.single, [0, 0, 0, 2, 3, 0]);
    channel.add(bytes([0, 0, 1, 1]));
    await flush();
    expect(writes.skip(1).map((e) => e.length), [20, 20, 6]);
    expect(complete, isFalse);
    channel.add(bytes([0, 0, 1, 0]));
    await sent;
    expect(failures, isEmpty);
  });

  test(
    'command nonce starts at one and increments per encrypted command',
    () async {
      for (var counter = 1; counter <= 2; counter++) {
        final sent = channel.send(bytes([8, counter]), encrypt: true);
        await flush();
        final frame = writes.last;
        expect(frame.take(6), [0, 0, 2, 1, counter, 0]);
        final nonce = bytes([1, 2, 3, 4, 0, 0, 0, 0, counter, 0, 0, 0]);
        expect(
          aes128CcmDecrypt(
            keys.encKey,
            nonce,
            bytes([]),
            bytes(frame.sublist(6)),
          ),
          [8, counter],
        );
        channel.add(bytes([0, 0, 3, 0]));
        await sent;
      }
    },
  );

  test('a completed receive still lets a lost ACK time out', () async {
    channel.close();
    channel = create(timeout: const Duration(milliseconds: 50));
    final sent = channel.send(bytes([1]), encrypt: false);
    final result = expectLater(sent, throwsA(isA<TimeoutException>()));
    await flush();
    channel
      ..add(bytes([0, 0, 0, 2, 2, 0]))
      ..add(bytes([1, 0, 8]))
      ..add(bytes([2, 0, 9]));
    expect(payloads.single, [8, 9]);
    await result.timeout(const Duration(seconds: 2));
  });

  test('upload uses nonce zero without a command counter prefix', () async {
    channel.close();
    channel = create(upload: true);
    final sent = channel.send(bytes([1, 2, 3]), encrypt: true);
    await flush();
    final frame = writes.single;
    expect(frame.take(4), [0, 0, 2, 1]);
    final nonce = bytes([1, 2, 3, 4, 0, 0, 0, 0, 0, 0, 0, 0]);
    expect(
      aes128CcmDecrypt(keys.encKey, nonce, bytes([]), bytes(frame.sublist(4))),
      [1, 2, 3],
    );
    channel.add(bytes([0, 0, 3, 0]));
    await sent;
  });

  test(
    'encrypted command counter precedes the entire fragmented ciphertext',
    () async {
      final data = bytes(List.generate(40, (i) => i));
      final sent = channel.send(data, encrypt: true);
      await flush();
      expect(writes.single, [0, 0, 0, 1, 3, 0]);
      channel.add(bytes([0, 0, 1, 1]));
      await flush();
      final payload = bytes([
        for (final chunk in writes.skip(1)) ...chunk.skip(2),
      ]);
      expect(payload.take(2), [1, 0]);
      final nonce = bytes([1, 2, 3, 4, 0, 0, 0, 0, 1, 0, 0, 0]);
      expect(
        aes128CcmDecrypt(
          keys.encKey,
          nonce,
          bytes([]),
          bytes(payload.sublist(2)),
        ),
        data,
      );
      final original = writes[2];
      channel.add(bytes([0, 0, 1, 5, 2, 0]));
      await flush();
      expect(writes.last, original);
      channel.add(bytes([0, 0, 1, 0]));
      await sent;
    },
  );

  test(
    'incoming fragments accept type 2, duplicates and out of order',
    () async {
      channel.add(bytes([0, 0, 0, 2, 3, 0]));
      channel.add(bytes([3, 0, 30]));
      channel.add(bytes([1, 0, 10]));
      channel.add(bytes([1, 0, 10]));
      expect(payloads, isEmpty);
      channel.add(bytes([2, 0, 20]));
      await flush();
      expect(payloads.single, [10, 20, 30]);
      expect(writes, [
        [0, 0, 1, 1],
        [0, 0, 1, 0],
      ]);
    },
  );

  test(
    'device replies decrypt at nonce zero without stripping a counter',
    () async {
      final nonce = bytes([5, 6, 7, 8, 0, 0, 0, 0, 0, 0, 0, 0]);
      final encrypted = aes128CcmEncrypt(
        keys.decKey,
        nonce,
        bytes([]),
        bytes([8, 3, 16, 1]),
      );
      channel.add(bytes([0, 0, 2, 1, ...encrypted]));
      await flush();
      expect(payloads.single, [8, 3, 16, 1]);
      expect(writes.single, [0, 0, 3, 0]);
    },
  );

  test('bad authentication tag is rejected without delivering plaintext', () {
    channel.add(bytes([0, 0, 2, 1, 1, 2, 3, 4, 5, 6]));
    expect(payloads, isEmpty);
    expect(failures, hasLength(1));
  });

  test('a peer NACK fails active and queued writes', () async {
    final active = channel.send(bytes([1]), encrypt: false);
    final queued = channel.send(bytes([2]), encrypt: false);
    final assertions = [
      expectLater(active, throwsStateError),
      expectLater(queued, throwsStateError),
    ];
    await flush();
    channel.add(bytes([0, 0, 3, 1]));
    await Future.wait(assertions);
    expect(writes, hasLength(1));
    expect(failures, hasLength(1));
  });

  test(
    'timeout fails the channel instead of leaving its queue blocked',
    () async {
      channel.close();
      channel = create(timeout: const Duration(milliseconds: 10));
      await expectLater(
        channel.send(bytes([1]), encrypt: false),
        throwsA(isA<TimeoutException>()),
      );
      expect(failures, hasLength(1));
      await expectLater(
        channel.send(bytes([2]), encrypt: false),
        throwsStateError,
      );
    },
  );

  test('closing cancels pending ACKs and partial receive timers', () async {
    final active = channel.send(bytes([1]), encrypt: false);
    final assertion = expectLater(active, throwsStateError);
    channel.add(bytes([0, 0, 0, 2, 2, 0]));
    channel.add(bytes([1, 0, 3]));
    channel.close();
    await assertion;
    expect(payloads, isEmpty);
  });
}
