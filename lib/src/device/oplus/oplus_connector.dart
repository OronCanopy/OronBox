import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:oronbox/src/device/core/ble_requirement.dart';
import 'package:oronbox/src/device/core/bluetooth_platform.dart';
import 'package:oronbox/src/device/core/connect_type.dart';

import 'models/oplus_cloud_device.dart';
import 'oplus_pairing_link.dart';
import 'oplus_credentials.dart';
import 'oplus_device_factory.dart';
import 'oplus_node_session.dart';
import 'oplus_session_transport.dart';
import 'protocol/generated/oaf_pairing.pb.dart' as pb;
import 'protocol/oaf_pairing.dart';
import 'protocol/oaf_service_protocol.dart';

class OPlusConnector {
  const OPlusConnector(this.bluetooth);
  final BluetoothPlatform bluetooth;

  /// A restored record never falls back to re-pairing after authentication failure.
  Future<OPlusSessionTransport> connect({
    required String address,
    required String name,
    required ConnectType connectType,
    required bool removeBond,
    required OPlusCloudDevice? device,
    pb.KscRecord? credentials,
    required void Function() checkActive,
    required void Function(BluetoothConnection) onConnection,
    required Future<void> Function(pb.KscRecord) savePairing,
  }) async {
    pb.KscRecord? record = credentials;
    if (record == null && device?.linkMetadata.isNotEmpty == true) {
      record = OPlusCredentials.parse(device!.linkMetadata);
    }
    // Reset only the first Classic link, before AAFF pairing or BB15 reconnect.
    final resetOnReconnect =
        record != null && connectType == ConnectType.spp && removeBond;
    if (record == null) {
      final pair = await OPlusPairingLink(bluetooth).open(
        BluetoothEndpoint(
          address: address,
          name: name,
          connectType: connectType,
        ),
        connectionType: connectType == ConnectType.ble ? 7 : 6,
        removeBond: removeBond,
      );
      try {
        checkActive();
        onConnection(pair);
        final random = Random.secure();
        final localId = List.generate(6, (_) => random.nextInt(256));
        final exchange = _PairExchange(pair);
        try {
          final records =
              await OafPairing(
                localDeviceId: localId,
                exchange: (characteristic, request, timeout) {
                  checkActive();
                  return exchange.exchange(characteristic, request, timeout);
                },
              ).pair(phoneName: 'OronBox').catchError((Object error) {
                checkActive();
                throw const OPlusConnectionException('oplus_pairing_failed');
              });
          checkActive();
          // BaseConnectHandler selects BLE material first when both are present.
          record = records[0x8000] ?? records[0x4000];
          if (record == null) {
            throw const FormatException('Missing OAF reconnect key');
          }
          await savePairing(record);
          checkActive();
          if (records.containsKey(0x8000)) {
            await Future<void>.delayed(const Duration(milliseconds: 500));
            checkActive();
          }
        } finally {
          await exchange.dispose();
        }
      } finally {
        await pair.dispose();
      }
    }
    checkActive();
    Future<OPlusSession> open(
      int uuidType, {
      OPlusSession? auxiliary,
      void Function(OPlusSession)? onOpening,
    }) async {
      checkActive();
      final connection = await bluetooth
          .connect(
            address,
            name,
            BluetoothConnectOptions(
              connectType: connectType,
              bleRequiredCharacteristics: [
                OPlusSession.characteristic(uuidType, false),
                OPlusSession.characteristic(uuidType, true),
              ],
              bleDesiredMtu: 247,
              bleAttemptPair: false,
              bleServiceDiscoveryDelay: connectType == ConnectType.ble
                  ? const Duration(milliseconds: 50)
                  : Duration.zero,
              sppSecondary: auxiliary != null,
              sppRemoveBond: uuidType == 1 && resetOnReconnect,
              sppServiceUuid: uuidType == 1
                  ? 'a49ebb15-cb06-495c-9f4f-bb80a90cdf00'
                  : 'a49eaa15-cb06-495c-9f4f-bb80a90cdf00',
              sppFallbackChannels: const [],
            ),
          )
          .catchError((Object error) {
            checkActive();
            throw const OPlusConnectionException('oplus_link_failed');
          });
      OPlusSession? session;
      try {
        checkActive();
        if (auxiliary == null) onConnection(connection);
        session = OPlusSession(
          connection,
          auxiliary: auxiliary,
          uuidType: uuidType,
          linkagePhone: 0,
          colorOsVersion: -1,
          alternateBatteryCommand: false,
        );
        onOpening?.call(session);
        await session.start(record!);
        checkActive();
        if (!session.isReady) throw StateError('OAF session closed');
        await savePairing(record!);
        checkActive();
        return session;
      } catch (error) {
        if (session != null) {
          await session.dispose();
        } else {
          await connection.dispose();
        }
        checkActive();
        if (error is OafServiceUnavailable) rethrow;
        throw OPlusConnectionException(
          session?.failureCode ?? 'oplus_link_failed',
        );
      }
    }

    OPlusSession auxiliary;
    try {
      auxiliary = await open(1);
    } on OafServiceUnavailable {
      return open(0);
    }
    if (connectType != ConnectType.spp) return auxiliary;
    final node = OPlusNodeSession(
      auxiliary,
      (onOpening) => open(0, auxiliary: auxiliary, onOpening: onOpening),
      () => bluetooth.cancelPendingSppConnection(secondaryOnly: true),
    );
    try {
      await node.start();
      checkActive();
      return node;
    } catch (_) {
      await node.dispose();
      rethrow;
    }
  }
}

/// Fast-pair RFCOMM has no length field. Only expected protocol envelopes
/// provide boundaries; never use socket chunk sizes as message boundaries.
class _PairExchange {
  _PairExchange(this.connection) {
    if (connection.connectType == ConnectType.spp) {
      _subscription = connection.incomingData.listen(
        _receive,
        onError: _fail,
        onDone: () => _fail(StateError('Pairing link closed')),
      );
    }
    _state = connection.connectionState.listen((connected) {
      if (!connected) _fail(StateError('Pairing link disconnected'));
    }, onError: _fail);
  }
  final BluetoothConnection connection;
  StreamSubscription<Uint8List>? _subscription;
  late final StreamSubscription<bool> _state;
  final _bleSubscriptions = <String, BleRequiredCharacteristic>{};
  Completer<Uint8List>? _pending;
  final _buffer = <int>[];
  int _type = -1;

  void _receive(Uint8List bytes) {
    try {
      if (_pending == null || _pending!.isCompleted) return;
      _buffer.addAll(bytes);
      if (_buffer.length > 8192) {
        throw const FormatException('OAF pairing input overflow');
      }
      final length = _responseLength();
      if (length != null && _buffer.length >= length) {
        if (_buffer.length != length) {
          throw const FormatException('Unexpected pairing data');
        }
        _pending!.complete(Uint8List.fromList(_buffer));
      }
    } catch (error, stack) {
      _fail(error, stack);
    }
  }

  void _fail(Object error, [StackTrace? stack]) {
    if (_pending?.isCompleted == false) _pending!.completeError(error, stack);
  }

  int? _responseLength() {
    if (_type == 0) return 16;
    if (_type == 18 || _type == 12 || _type == 4) return 16;
    if (_type != 16) throw StateError('Unknown pairing request');
    if (_buffer.isEmpty) return null;
    if (_buffer[0] != 17) throw const FormatException('Invalid UKEY2 response');
    // Ukey2Message has type (varint) and message_data (length-delimited).
    if (_buffer.length < 4) return null;
    if (_buffer[1] != 8 || _buffer[2] != 3 || _buffer[3] != 18) {
      throw const FormatException('Invalid UKEY2 envelope');
    }
    var length = 0;
    for (var i = 4; i < _buffer.length && i < 8; i++) {
      length |= (_buffer[i] & 127) << ((i - 4) * 7);
      if (_buffer[i] < 128) return i + 1 + length;
    }
    if (_buffer.length >= 8) {
      throw const FormatException('Invalid UKEY2 length');
    }
    return null;
  }

  Future<Uint8List> exchange(
    int characteristic,
    Uint8List request,
    Duration timeout,
  ) async {
    if (_pending != null) throw StateError('Concurrent OAF pairing request');
    _type = characteristic == 1
        ? 0
        : characteristic == 0x1001
        ? request.first
        : 12;
    _buffer.clear();
    final pending = _pending = Completer<Uint8List>();
    final target = BleRequiredCharacteristic(
      serviceUuid: '0000afaf-0000-1000-8000-00805f9b34fb',
      characteristicUuid:
          '0000${characteristic.toRadixString(16).padLeft(4, '0')}-0000-1000-8000-00805f9b34fb',
    );
    try {
      if (connection.connectType == ConnectType.ble) {
        final key = '${target.serviceUuid}/${target.characteristicUuid}';
        if (!_bleSubscriptions.containsKey(key)) {
          await connection.subscribe(characteristic: target, onData: _receive);
          _bleSubscriptions[key] = target;
        }
      }
      final result = await Future.wait<Object?>([
        pending.future,
        connection.send(
          request,
          characteristic: connection.connectType == ConnectType.ble
              ? target
              : null,
          withResponse: connection.connectType == ConnectType.ble,
        ),
      ], eagerError: true).timeout(timeout);
      return result.first! as Uint8List;
    } finally {
      _pending = null;
      _buffer.clear();
    }
  }

  Future<void> dispose() async {
    _fail(StateError('Pairing cancelled'));
    for (final target in _bleSubscriptions.values.toList().reversed) {
      try {
        await connection.unsubscribe(characteristic: target);
      } catch (_) {}
    }
    _bleSubscriptions.clear();
    await _subscription?.cancel();
    await _state.cancel();
  }
}
