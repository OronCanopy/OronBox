import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/device/core/ble_requirement.dart';
import 'package:oronbox/src/device/core/ble_transport.dart';
import 'package:oronbox/src/device/core/bluetooth_platform.dart';
import 'package:oronbox/src/device/core/connect_type.dart';

void main() {
  test('Band 8 protocol subscribes to 51 and sends through 52', () async {
    final connection = _FakeBluetoothConnection();
    final transport = BleTransport.xiaomiBluetooth(connection, bleV1: true);
    addTearDown(transport.dispose);
    await transport.start();
    await transport.send(Uint8List.fromList([0, 0, 2, 2, 8, 1]));
    expect(
      connection.subscribed.single?.characteristicUuid,
      xiaomiBleV1CommandRead.characteristicUuid,
    );
    expect(
      connection.sent.single?.characteristicUuid,
      xiaomiBleV1CommandWrite.characteristicUuid,
    );
    expect(connection.writeModes, [false]);
  });

  test('explicit write mode overrides the Zepp transport default', () async {
    final connection = _FakeBluetoothConnection();
    final transport = BleTransport.zeppBluetooth(connection);
    const characteristic = BleRequiredCharacteristic(
      serviceUuid: 'service',
      characteristicUuid: 'characteristic',
    );

    await transport.sendToCharacteristic(
      Uint8List.fromList(const [0x13, 0, 0, 1, 0, 0, 0]),
      characteristic,
      withResponse: false,
    );
    await transport.sendToCharacteristic(
      Uint8List.fromList(const [0x01]),
      characteristic,
    );

    expect(connection.writeModes, [false, true]);
  });
}

class _FakeBluetoothConnection implements BluetoothConnection {
  final writeModes = <bool>[];
  final subscribed = <BleRequiredCharacteristic?>[];
  final sent = <BleRequiredCharacteristic?>[];

  @override
  Stream<bool> get connectionState => const Stream.empty();

  @override
  ConnectType get connectType => ConnectType.ble;

  @override
  String get deviceId => 'test-device';

  @override
  String get deviceName => 'test-zepp';

  @override
  Stream<Uint8List> get incomingData => const Stream.empty();

  @override
  int get maxWriteLength => 244;

  @override
  Future<void> dispose() async {}

  @override
  Future<void> send(
    Uint8List data, {
    BleRequiredCharacteristic? characteristic,
    bool withResponse = false,
  }) async {
    writeModes.add(withResponse);
    sent.add(characteristic);
  }

  @override
  Future<void> subscribe({
    BleRequiredCharacteristic? characteristic,
    void Function(Uint8List data)? onData,
  }) async {
    subscribed.add(characteristic);
  }

  @override
  Future<void> unsubscribe({BleRequiredCharacteristic? characteristic}) async {}

  @override
  bool supportsCharacteristic(BleRequiredCharacteristic characteristic) => true;
}
