import 'dart:ui';

import 'package:oronbox/src/core/models/bt_models.dart';
import 'package:oronbox/src/device/core/device_profile.dart';
import 'package:oronbox/src/device/xiaomi/xiaomi_device_catalog.dart';
import 'package:oronbox/src/device/core/device_kind.dart';

extension DeviceRecordPresentation on DeviceRecord {
  bool get showEngineeringRestart {
    if (kind != null && kind != DeviceKind.xiaomi) return false;
    final named = normalizeXiaomiWearableIdentity(name);
    final code = codename?.trim();
    if (code == null || code.isEmpty) return named?.codename == 'n67';
    return normalizeXiaomiWearableIdentity(code)?.codename == 'n67' &&
        (named == null || named.codename == 'n67');
  }

  String illustrationAsset() => profile.illustrationAsset;

  String localizedName([Locale? locale]) => profile.kind == DeviceKind.xiaomi
      ? xiaomiDisplayNameForIdentity(
          name: name,
          codename: codename,
          locale: locale,
        )
      : name;
}

extension BTDeviceInfoPresentation on BTDeviceInfo {
  DeviceProfile get profile =>
      DeviceRegistry.resolveIdentity(name: name, kind: kind);
  String illustrationAsset() => profile.illustrationAsset;

  String localizedName([Locale? locale]) => profile.kind == DeviceKind.xiaomi
      ? xiaomiDisplayNameForIdentity(name: name, locale: locale)
      : name;
}
