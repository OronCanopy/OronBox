import 'dart:async';
import 'dart:collection';
import 'dart:typed_data';

import 'package:oronbox/src/device/xiaomi/protocol/crypto/miwear_crypto.dart';
import 'package:oronbox/src/device/xiaomi/utils/auth_utils.dart';

enum _Ack { single, start, finish }

/// BLE V1 frames live on individual GATT characteristics, without SAR/L2.
/// Command counters are outbound-only; uploads and device replies use nonce 0.
class XiaomiBleV1Channel {
  XiaomiBleV1Channel({
    required this.write,
    required this.maxWriteLength,
    required this.keys,
    required this.onPayload,
    required this.onFailure,
    this.incrementNonce = true,
    this.timeout = const Duration(seconds: 5),
  });

  final Future<void> Function(Uint8List) write;
  final int Function() maxWriteLength;
  final XiaomiAuthKeys? Function() keys;
  final void Function(Uint8List) onPayload;
  final void Function(Object, StackTrace) onFailure;
  final bool incrementNonce;
  final Duration timeout;
  final _queue =
      Queue<({Uint8List data, bool encrypt, Completer<void> done})>();
  final _received = <int, Uint8List>{};
  Completer<void>? _ack;
  Completer<void>? _active;
  _Ack? _phase;
  List<Uint8List> _outgoing = const [];
  int _counter = 1;
  int _expected = 0;
  int _receivedBytes = 0;
  int _retries = 0;
  int _receiveRetries = 0;
  bool _receiveEncrypted = false;
  bool _draining = false;
  bool _closed = false;
  Timer? _receiveTimer;
  Timer? _ackTimer;

  Future<void> send(Uint8List data, {required bool encrypt}) {
    if (_closed) return Future.error(StateError('BLE V1 channel closed'));
    final done = Completer<void>();
    _queue.add((data: Uint8List.fromList(data), encrypt: encrypt, done: done));
    unawaited(_drain());
    return done.future;
  }

  Future<void> _drain() async {
    if (_draining || _closed) return;
    _draining = true;
    try {
      while (_queue.isNotEmpty && !_closed) {
        final job = _queue.removeFirst();
        _active = job.done;
        try {
          await _send(job.data, encrypt: job.encrypt);
          if (!job.done.isCompleted) job.done.complete();
        } catch (error, stack) {
          if (!job.done.isCompleted) job.done.completeError(error, stack);
          _fail(error, stack);
        } finally {
          _active = null;
        }
      }
    } finally {
      _draining = false;
    }
  }

  Future<void> _send(Uint8List data, {required bool encrypt}) async {
    final size = maxWriteLength().clamp(20, 512);
    var payload = data;
    var counter = 0;
    if (encrypt) {
      final auth = keys();
      if (auth == null) throw StateError('BLE V1 authentication required');
      if (incrementNonce) {
        if (_counter > 0xffffffff) throw StateError('BLE V1 nonce exhausted');
        counter = _counter++;
      }
      final nonce = Uint8List(12)..setRange(0, 4, auth.encNonce);
      ByteData.sublistView(nonce).setUint32(8, counter, Endian.little);
      payload = aes128CcmEncrypt(auth.encKey, nonce, Uint8List(0), data);
    }
    final ack = _ack = Completer<void>();
    _armAckTimeout(ack);
    // A disconnect can fail the ACK before the platform write completes.
    unawaited(ack.future.then<void>((_) {}, onError: (Object _) {}));
    _retries = 0;
    try {
      if (payload.length + (encrypt && incrementNonce ? 6 : 4) <= size) {
        _phase = _Ack.single;
        await write(
          Uint8List.fromList([
            0,
            0,
            2,
            encrypt ? 1 : 2,
            if (encrypt && incrementNonce) ...[
              counter & 255,
              (counter >> 8) & 255,
            ],
            ...payload,
          ]),
        ).timeout(timeout);
      } else {
        if (encrypt && incrementNonce) {
          payload = Uint8List.fromList([
            counter & 255,
            (counter >> 8) & 255,
            ...payload,
          ]);
        }
        final count = (payload.length + size - 3) ~/ (size - 2);
        if (count > 0xffff) {
          throw const FormatException('BLE V1 payload too large');
        }
        _outgoing = [
          for (var i = 0; i < count; i++)
            Uint8List.fromList([
              (i + 1) & 255,
              (i + 1) >> 8,
              ...Uint8List.sublistView(
                payload,
                i * (size - 2),
                ((i + 1) * (size - 2)).clamp(0, payload.length),
              ),
            ]),
        ];
        _phase = _Ack.start;
        await write(
          Uint8List.fromList([
            0,
            0,
            0,
            encrypt ? 1 : 2,
            count & 255,
            count >> 8,
          ]),
        ).timeout(timeout);
      }
      await ack.future;
    } finally {
      _ackTimer?.cancel();
      _ackTimer = null;
      _ack = null;
      _phase = null;
      _outgoing = const [];
    }
  }

  void add(Uint8List frame) {
    if (_closed) return;
    try {
      if (_ack != null && !_ack!.isCompleted) _armAckTimeout(_ack!);
      if (frame.length < 3) throw const FormatException('Short BLE V1 frame');
      final index = frame[0] | (frame[1] << 8);
      if (index != 0) {
        if (_expected == 0 || index > _expected) return;
        if (frame.length < 3) throw const FormatException('Empty BLE V1 chunk');
        if (!_received.containsKey(index)) {
          final chunk = Uint8List.fromList(frame.sublist(2));
          _received[index] = chunk;
          _receivedBytes += chunk.length;
          if (_receivedBytes > 1024 * 1024) {
            throw const FormatException('BLE V1 receive limit exceeded');
          }
        }
        if (_received.length == _expected) {
          final bytes = BytesBuilder(copy: false);
          for (var i = 1; i <= _expected; i++) {
            bytes.add(_received[i]!);
          }
          final payload = _decode(bytes.takeBytes(), _receiveEncrypted);
          _clearReceive();
          _control([0, 0, 1, 0]);
          onPayload(payload);
        } else {
          _scheduleMissing();
        }
        return;
      }
      if (frame.length < 4) throw const FormatException('Short BLE V1 control');
      switch (frame[2]) {
        case 0:
          if (frame.length != 6 || frame[3] > 2) {
            throw const FormatException('Invalid BLE V1 start');
          }
          if (frame[3] == 1 && keys() == null) {
            throw StateError('Encrypted BLE V1 payload before authentication');
          }
          _clearReceive();
          _expected = frame[4] | (frame[5] << 8);
          if (_expected == 0 || _expected > 8192) {
            throw const FormatException('Invalid BLE V1 chunk count');
          }
          _receiveEncrypted = frame[3] == 1;
          _control([0, 0, 1, 1]);
          _scheduleMissing();
        case 1:
          if (_ack == null || _ack!.isCompleted) return;
          switch (frame[3]) {
            case 0:
              if (_phase == _Ack.finish) _ack!.complete();
            case 1:
              if (_phase != _Ack.start) return;
              _phase = _Ack.finish;
              unawaited(_writeChunks(_outgoing));
            case 2:
              throw StateError('BLE V1 transfer rejected');
            case 5:
              if (_phase != _Ack.finish) return;
              if ((frame.length - 4).isOdd || ++_retries > 3) {
                throw const FormatException('Invalid BLE V1 retry');
              }
              final chunks = <Uint8List>[];
              for (var i = 4; i < frame.length; i += 2) {
                final requested = frame[i] | (frame[i + 1] << 8);
                if (requested == 0 || requested > _outgoing.length) {
                  throw const FormatException('Invalid BLE V1 requested chunk');
                }
                chunks.add(_outgoing[requested - 1]);
              }
              unawaited(_writeChunks(chunks.isEmpty ? _outgoing : chunks));
          }
        case 2:
          if (frame[3] > 2) {
            throw const FormatException('Invalid BLE V1 encryption flag');
          }
          final payload = _decode(
            Uint8List.sublistView(frame, 4),
            frame[3] == 1,
          );
          _control([0, 0, 3, 0]);
          onPayload(payload);
        case 3:
          if (_phase != _Ack.single || _ack == null || _ack!.isCompleted) {
            return;
          }
          if (frame[3] != 0) throw StateError('BLE V1 command rejected');
          _ack!.complete();
        default:
          throw const FormatException('Unknown BLE V1 frame type');
      }
    } catch (error, stack) {
      _fail(error, stack);
    }
  }

  Uint8List _decode(Uint8List payload, bool encrypted) {
    if (!encrypted) return payload;
    final auth = keys();
    if (auth == null) throw StateError('BLE V1 authentication required');
    final nonce = Uint8List(12)..setRange(0, 4, auth.decNonce);
    return aes128CcmDecrypt(auth.decKey, nonce, Uint8List(0), payload);
  }

  Future<void> _writeChunks(List<Uint8List> chunks) async {
    try {
      for (final chunk in chunks) {
        if (_closed) return;
        await write(chunk).timeout(timeout);
      }
    } catch (error, stack) {
      _fail(error, stack);
    }
  }

  void _control(List<int> frame) {
    unawaited(_writeChunks([Uint8List.fromList(frame)]));
  }

  void _scheduleMissing() {
    _receiveTimer?.cancel();
    _receiveTimer = Timer(timeout, () {
      if (_closed || _expected == 0) return;
      if (++_receiveRetries > 3) {
        _fail(
          TimeoutException('BLE V1 incomplete receive'),
          StackTrace.current,
        );
        return;
      }
      final missing = [
        for (var i = 1; i <= _expected; i++)
          if (!_received.containsKey(i)) i,
      ];
      final capacity = (maxWriteLength().clamp(20, 512) - 4) ~/ 2;
      _control([
        0,
        0,
        1,
        5,
        for (final i in missing.take(capacity)) ...[i & 255, i >> 8],
      ]);
      _scheduleMissing();
    });
  }

  void _armAckTimeout(Completer<void> ack) {
    _ackTimer?.cancel();
    _ackTimer = Timer(timeout, () {
      if (identical(_ack, ack) && !ack.isCompleted) {
        ack.completeError(TimeoutException('BLE V1 acknowledgement timed out'));
      }
    });
  }

  void _clearReceive() {
    _receiveTimer?.cancel();
    _receiveTimer = null;
    _received.clear();
    _expected = 0;
    _receivedBytes = 0;
    _receiveRetries = 0;
  }

  void _fail(Object error, StackTrace stack) {
    if (_closed) return;
    close(error);
    onFailure(error, stack);
  }

  void close([Object? reason]) {
    if (_closed) return;
    _closed = true;
    _clearReceive();
    _ackTimer?.cancel();
    _ackTimer = null;
    final error = reason ?? StateError('BLE V1 channel closed');
    if (_active case final active? when !active.isCompleted) {
      active.completeError(error);
    }
    if (_ack case final ack? when !ack.isCompleted) ack.completeError(error);
    while (_queue.isNotEmpty) {
      _queue.removeFirst().done.completeError(error);
    }
  }
}
