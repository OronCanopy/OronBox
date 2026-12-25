import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/services/ble_gatt_driver.dart';
import 'package:oronbox/src/core/services/default_bluetooth_platform.dart';
import 'package:oronbox/src/core/services/rfcomm_driver.dart';
import 'package:oronbox/src/device/core/bluetooth_platform.dart';

void main() {
  test('requests native RFCOMM permission before BLE permission', () async {
    final calls = <String>[];
    final platform = DefaultBluetoothPlatform(
      _FakeBleGattDriver(calls),
      _FakeRfcommDriver(calls),
    );

    await platform.requestPermissions();

    expect(calls, ['rfcomm', 'ble']);
    await platform.dispose();
  });
  test('secondary bearer preserves the primary; a default connection replaces both', () async {
    final calls = <String>[];
    final primary = _FakeRfcommDriver(calls),
        secondary = _FakeRfcommDriver(calls);
    final platform = DefaultBluetoothPlatform(
      _FakeBleGattDriver(calls),
      primary,
      secondaryRfcomm: secondary,
    );
    const address = '01:23:45:67:89:AB';
    await platform.connect(
      address,
      'Fixture',
      const BluetoothConnectOptions(connectType: ConnectType.spp),
    );
    final first = primary.links.single;
    await platform.connect(
      address,
      'Fixture',
      const BluetoothConnectOptions(
        connectType: ConnectType.spp,
        sppSecondary: true,
      ),
    );
    expect(first.disposed, false);
    expect(secondary.links.single.disposed, false);
    await platform.cancelPendingSppConnection(secondaryOnly: true);
    expect(primary.disconnects, 0);
    expect(secondary.disconnects, 1);
    await platform.connect(
      address,
      'Other brand',
      const BluetoothConnectOptions(connectType: ConnectType.spp),
    );
    expect(first.disposed, true);
    expect(secondary.links.single.disposed, true);
    expect(primary.links.last.disposed, false);
    await platform.disconnect(address.toLowerCase());
    expect(primary.links.last.disposed, true);
    await platform.dispose();
  });
}

class _FakeBleGattDriver extends BleGattDriver {
  _FakeBleGattDriver(this.calls);

  final List<String> calls;

  @override
  Stream<BluetoothEndpoint> get scanStream => const Stream.empty();

  @override
  Future<void> requestPermissions() async {
    calls.add('ble');
  }

  @override
  Future<List<BluetoothEndpoint>> stopScan() async => [];
}

class _FakeRfcommDriver implements RfcommDriver {
  _FakeRfcommDriver(this.calls);

  final List<String> calls;
  final links = <_Connection>[];
  int disconnects = 0;

  @override
  Stream<BluetoothEndpoint> get scanStream => const Stream.empty();

  @override
  Future<void> requestPermissions() async {
    calls.add('rfcomm');
  }

  @override
  Future<RfcommConnection> connect(
    String deviceId,
    String deviceName, {
    String? serviceUuid,
    List<int> fallbackChannels = const [5, 1],
    bool removeBond = false,
  }) async {
    final link = _Connection();
    links.add(link);
    return link;
  }

  @override
  Future<void> disconnect() async {
    disconnects++;
  }

  @override
  Future<void> send(Uint8List data) async {}

  @override
  Future<void> startScan({
    Duration timeout = const Duration(seconds: 15),
  }) async {}

  @override
  Future<List<BluetoothEndpoint>> stopScan() async => const [];
}

class _Connection extends Fake implements RfcommConnection {
  bool disposed = false;
  @override
  Future<void> dispose() async {
    disposed = true;
  }
}
