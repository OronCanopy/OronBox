import 'dart:async';
import 'dart:typed_data';

import 'package:oronbox/src/device/core/ble_requirement.dart';
import 'package:oronbox/src/device/core/system.dart';
import 'package:oronbox/src/device/core/transport.dart';
import 'package:oronbox/src/device/xiaomi/protocol/transport/xiaomi_ble_v1_channel.dart';
import 'package:oronbox/src/device/xiaomi/utils/auth_utils.dart';

class XiaomiBleV1Session extends System {
  XiaomiBleV1Session({
    required this.transport,
    required this.keys,
    required this.onCommand,
    required this.onActivity,
    required this.onFailure,
    required this.onOutgoing,
  });

  final CharacteristicTransport transport;
  final XiaomiAuthKeys? Function() keys;
  final void Function(Uint8List) onCommand;
  final void Function(Uint8List) onActivity;
  final void Function(Object, StackTrace) onFailure;
  final void Function(Uint8List) onOutgoing;
  final _channels = <BleRequiredCharacteristic, XiaomiBleV1Channel>{};
  final _subscriptions = <StreamSubscription<Uint8List>>[];
  StreamSubscription<bool>? _connection;
  bool _closed = false;

  Future<void> start() async {
    if (_closed) throw StateError('BLE V1 session closed');
    if (_channels.isNotEmpty) {
      throw StateError('BLE V1 session already started');
    }
    for (final characteristic in xiaomiBleV1RequiredCharacteristics) {
      _channels[characteristic] = XiaomiBleV1Channel(
        write: (frame) async {
          if (_closed) throw StateError('BLE V1 session closed');
          onOutgoing(frame);
          await transport.sendToCharacteristic(
            frame,
            characteristic,
            withResponse: false,
          );
        },
        maxWriteLength: () => transport.maxWriteLength ?? 20,
        keys: keys,
        incrementNonce: characteristic != xiaomiBleV1Upload,
        onPayload: (payload) {
          if (_closed) return;
          if (characteristic == xiaomiBleV1CommandRead) onCommand(payload);
          if (characteristic == xiaomiBleV1Activity) onActivity(payload);
        },
        onFailure: _fail,
      );
    }
    _connection = transport.connectionState.listen((connected) {
      if (!connected) {
        _fail(StateError('BLE V1 disconnected'), StackTrace.current);
      }
    }, onError: (Object error, StackTrace stack) => _fail(error, stack));
    try {
      // 51 is already subscribed by BleTransport and dispatched via onData.
      for (final characteristic in xiaomiBleV1RequiredCharacteristics.skip(1)) {
        final channel = _channels[characteristic]!;
        final subscription = await transport.subscribeToCharacteristic(
          characteristic,
          channel.add,
        );
        if (subscription != null) {
          if (_closed) {
            await subscription.cancel();
          } else {
            _subscriptions.add(subscription);
          }
        }
        if (_closed) throw StateError('BLE V1 session closed');
      }
    } catch (error, stack) {
      _fail(error, stack);
      await dispose();
      rethrow;
    }
  }

  @override
  void onData(Uint8List data) => _channels[xiaomiBleV1CommandRead]?.add(data);

  Future<void> sendCommand(Uint8List bytes, {required bool encrypt}) =>
      _send(xiaomiBleV1CommandWrite, bytes, encrypt: encrypt);

  Future<void> sendUpload(Uint8List bytes) =>
      _send(xiaomiBleV1Upload, bytes, encrypt: true);

  Future<void> _send(
    BleRequiredCharacteristic characteristic,
    Uint8List bytes, {
    required bool encrypt,
  }) {
    final channel = _channels[characteristic];
    if (_closed || channel == null) {
      return Future.error(StateError('BLE V1 session not available'));
    }
    return channel.send(bytes, encrypt: encrypt);
  }

  void _fail(Object error, StackTrace stack) {
    if (_closed) return;
    _closed = true;
    for (final channel in _channels.values) {
      channel.close(error);
    }
    onFailure(error, stack);
  }

  @override
  Future<void> dispose() async {
    _closed = true;
    for (final channel in _channels.values) {
      channel.close();
    }
    await _connection?.cancel();
    _connection = null;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
  }
}
