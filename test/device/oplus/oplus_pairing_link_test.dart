import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/device/core/bluetooth_platform.dart';
import 'package:oronbox/src/device/core/connect_type.dart';
import 'package:oronbox/src/device/oplus/oplus_pairing_link.dart';

class _Connection extends Fake implements BluetoothConnection {}

class _Platform extends Fake implements BluetoothPlatform {
  BluetoothConnectOptions? last;
  @override
  Future<BluetoothConnection> connect(
    String address,
    String name,
    BluetoothConnectOptions options,
  ) async {
    last = options;
    return _Connection();
  }
}

void main() {
  const spp = BluetoothEndpoint(
    name: 'arbitrary',
    address: 'node',
    connectType: ConnectType.spp,
    serviceUuids: ['AAFF'],
  );
  const ble = BluetoothEndpoint(
    name: 'another',
    address: 'node',
    connectType: ConnectType.ble,
    serviceUuids: ['0000afaf-0000-1000-8000-00805f9b34fb'],
  );
  test('recognizes pairing services independently of device names', () {
    expect(OPlusPairingLink.advertisesPairing(spp), isTrue);
    expect(OPlusPairingLink.advertisesPairing(ble), isTrue);
    expect(
      OPlusPairingLink.advertisesPairing(
        const BluetoothEndpoint(
          name: 'arbitrary',
          address: 'node',
          connectType: ConnectType.spp,
        ),
      ),
      isFalse,
    );
  });
  test(
    'applies bond removal only to Classic pairing',
    () async {
      final platform = _Platform();
      final link = OPlusPairingLink(platform);
      for (final type in [6, 8]) {
        await link.open(spp, connectionType: type);
        expect(platform.last!.sppRemoveBond, isFalse);
        expect(platform.last!.sppFallbackChannels, isEmpty);
        expect(
          platform.last!.sppServiceUuid,
          '0000aaff-0000-1000-8000-00805f9b34fb',
        );
      }
      await link.open(ble, connectionType: 7, removeBond: true);
      expect(platform.last!.sppRemoveBond, isFalse);
      expect(
        platform.last!.bleRequiredCharacteristics.single.serviceUuid,
        ble.serviceUuids.single,
      );
    },
  );
  test('does not connect to a mismatched or unrecognized node', () {
    final platform = _Platform();
    final link = OPlusPairingLink(platform);
    expect(() => link.open(ble, connectionType: 8), throwsArgumentError);
    expect(() => link.open(spp, connectionType: 99), throwsUnsupportedError);
    expect(platform.last, isNull);
  });
}
