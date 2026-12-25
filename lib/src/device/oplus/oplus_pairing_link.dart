import 'package:oronbox/src/device/core/ble_requirement.dart';
import 'package:oronbox/src/device/core/bluetooth_platform.dart';
import 'package:oronbox/src/device/core/connect_type.dart';

/// OAF's first-pair carrier. Opening it does not establish a business session.
class OPlusPairingLink {
  const OPlusPairingLink(this.bluetooth);

  final BluetoothPlatform bluetooth;
  static const _bleService = '0000afaf-0000-1000-8000-00805f9b34fb';
  static const _rfcommService = '0000aaff-0000-1000-8000-00805f9b34fb';

  static bool advertisesPairing(BluetoothEndpoint endpoint) {
    final service = endpoint.connectType == ConnectType.ble
        ? _bleService
        : _rfcommService;
    return endpoint.serviceUuids.any((uuid) {
      final normalized = uuid.trim().toLowerCase();
      return normalized == service || normalized == service.substring(4, 8);
    });
  }

  // Connection types come from the identified main module, not the broadcast name.
  Future<BluetoothConnection> open(
    BluetoothEndpoint endpoint, {
    required int connectionType,
    bool removeBond = false,
  }) {
    final options = switch (connectionType) {
      6 || 8 => BluetoothConnectOptions(
        connectType: ConnectType.spp,
        sppServiceUuid: _rfcommService,
        sppFallbackChannels: const [],
        sppRemoveBond: removeBond,
      ),
      7 => const BluetoothConnectOptions(
        connectType: ConnectType.ble,
        bleAttemptPair: false,
        bleDesiredMtu: 512,
        bleServiceDiscoveryDelay: Duration(milliseconds: 50),
        bleRequiredCharacteristics: [
          BleRequiredCharacteristic(
            serviceUuid: _bleService,
            characteristicUuid: '00000001-0000-1000-8000-00805f9b34fb',
          ),
        ],
      ),
      _ => throw UnsupportedError('Unsupported OAF connection type'),
    };
    if (endpoint.address.trim().isEmpty ||
        endpoint.connectType != options.connectType) {
      throw ArgumentError('Incompatible OAF endpoint');
    }
    return bluetooth.connect(endpoint.address, endpoint.name, options);
  }
}
