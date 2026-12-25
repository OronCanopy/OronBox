import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/device/core/ble_requirement.dart';
import 'package:oronbox/src/device/core/connect_type.dart';
import 'package:oronbox/src/device/core/device_profile.dart';

void main() {
  test('Band 8 discovery and renamed variants select the BLE V1 profile', () {
    for (final name in [
      'Xiaomi Smart Band 8 A1B2',
      '小米手环8',
      'Xiaomi Smart Band 8',
    ]) {
      final profile = DeviceRegistry.resolveIdentity(name: name);
      expect(profile.preferredConnectType, ConnectType.ble);
      expect(
        profile.bleRequiredCharacteristics,
        xiaomiBleV1RequiredCharacteristics,
      );
      expect(profile.bleAttemptPair, isFalse);
    }
    for (final codename in ['m66', 'm66nfc', 'm66dsn', 'miwear.watch.m66']) {
      expect(
        DeviceRegistry.resolveIdentity(name: 'renamed', codename: codename).id,
        'xiaomi-band-8',
      );
    }
  });

  test('Band 8 Pro and newer bands keep their existing profiles', () {
    for (final name in [
      'Xiaomi Smart Band 8 Pro A1B2',
      'Xiaomi Smart Band 9 A1B2',
      'Xiaomi Smart Band 10 A1B2',
    ]) {
      expect(
        DeviceRegistry.resolveIdentity(name: name).preferredConnectType,
        ConnectType.spp,
      );
    }
    expect(
      DeviceRegistry.resolve('Xiaomi Smart Band 8 Active A1B2').id,
      isNot('xiaomi-band-8'),
    );
  });
}
