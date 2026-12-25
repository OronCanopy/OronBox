import 'package:oronbox/src/device/core/device_kind.dart';
import 'package:oronbox/src/core/models/bt_models.dart';
import 'package:oronbox/src/device/core/connect_type.dart';
import 'package:oronbox/src/device/core/device_profile.dart';
import 'package:oronbox/src/device/xiaomi/xiaomi_device_catalog.dart';
import 'package:oronbox/src/device/zeppos/zeppos_device_catalog.dart';
import 'package:oronbox/src/features/devices/utils/device_address.dart';

typedef DeviceConnectionEndpoint = ({String addr, String name});

final _classicAddressPattern = RegExp(
  r'^[0-9a-fA-F]{2}([:-][0-9a-fA-F]{2}){5}$',
);

bool _isClassicAddress(String value) =>
    _classicAddressPattern.hasMatch(value.trim());

/// Resolves the physical endpoint used to connect a device card.
///
/// A saved device owns an exact address/transport pair. Scanned endpoints are
/// consulted when a device needs a different transport or when a BLE-only
/// identifier must be paired with its classic SPP endpoint.
DeviceConnectionEndpoint? resolveDeviceConnectionEndpoint({
  required DeviceRecord device,
  required bool saved,
  required String connectType,
  required List<BTDeviceInfo> scannedDevices,
}) {
  final normalizedType = connectType.toLowerCase();
  final profile = device.profile;
  final stored = device.connectType.toLowerCase();
  final classic = normalizedType == ConnectType.spp.name;
  final mac = _isClassicAddress(device.addr);
  final direct = (addr: device.addr, name: device.name);
  final transport = saved ? profile.transportFor(stored) : stored;
  if (transport == normalizedType && (!classic || mac)) return direct;
  if (profile.kind == null) return null;

  final candidates = scannedDevices.where(
    (endpoint) =>
        endpoint.connectType.toLowerCase() == normalizedType &&
        (endpoint.kind == null || endpoint.kind == profile.kind) &&
        (!classic || _isClassicAddress(endpoint.addr)),
  );
  for (final endpoint in candidates) {
    if (deviceAddressEquals(endpoint.addr, device.addr)) {
      return (addr: formatDeviceAddress(endpoint.addr), name: endpoint.name);
    }
  }
  if (mac && classic) {
    if (profile.kind == DeviceKind.xiaomi) return direct;
    if (saved && profile.kind == DeviceKind.zepp) {
      final entry = DeviceRegistry.zeppEntry(device.name, device.codename);
      if (entry != null &&
          entry.connectionCapability != ZeppOsConnectionCapability.ble) {
        return direct;
      }
    }
    return null;
  }

  // Only bridge a CoreBluetooth UUID to an unambiguous Classic endpoint.
  if (mac || !classic) return null;
  final code =
      device.codename ??
      (profile.kind == DeviceKind.zepp
          ? zeppOsDeviceForBluetoothName(device.name)?.id
          : profile.kind == DeviceKind.xiaomi
          ? normalizeXiaomiWearableIdentity(device.name)?.codename
          : null);
  if (code == null) return null;
  final match = candidates
      .where(
        (e) => switch (profile.kind) {
          DeviceKind.xiaomi =>
            normalizeXiaomiWearableIdentity(e.name)?.codename == code,
          DeviceKind.zepp => zeppOsDeviceForBluetoothName(e.name)?.id == code,
          _ => false,
        },
      )
      .singleOrNull;
  return match == null
      ? null
      : (addr: formatDeviceAddress(match.addr), name: match.name);
}
