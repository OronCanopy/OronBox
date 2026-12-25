import 'package:oronbox/src/device/core/device_kind.dart';
import 'package:oronbox/src/device/core/device_profile.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'bt_models.freezed.dart';
part 'bt_models.g.dart';

enum ChargeStatus { unknown, charging, notCharging, full }

@freezed
abstract class BTDeviceInfo with _$BTDeviceInfo {
  const factory BTDeviceInfo({
    required String name,
    required String addr,
    required String connectType,
    DeviceKind? kind,
    bool? xiaomiRegistered,
  }) = _BTDeviceInfo;

  factory BTDeviceInfo.fromJson(Map<String, dynamic> json) =>
      _$BTDeviceInfoFromJson(json);
}

@freezed
abstract class DeviceRecord with _$DeviceRecord {
  const DeviceRecord._();

  DeviceProfile get profile => DeviceRegistry.resolveIdentity(
    name: name,
    kind: kind,
    codename: codename,
  );

  String? get externalCodename => switch (kind) {
    DeviceKind.zepp when codename != null => 'zepp:$codename',
    DeviceKind.oplus =>
      'oplus:${appDeviceId?.isNotEmpty == true ? appDeviceId : addr}',
    _ => codename,
  };

  const factory DeviceRecord({
    required String name,
    required String addr,
    required String connectType,
    DeviceKind? kind,
    String? authkey,
    String? appDeviceId,
    String? bindingOob,
    String? codename,
    @Default(false) bool disconnected,
    @Default(0) int deviceCapability,
    @Default(0) int deviceCapabilityV2,
  }) = _DeviceRecord;

  factory DeviceRecord.fromJson(Map<String, dynamic> json) =>
      _$DeviceRecordFromJson(DeviceRegistry.decodeRecord(json));
}

@freezed
abstract class ChargeInfo with _$ChargeInfo {
  const factory ChargeInfo({@Default(0) int state, int? timestamp}) =
      _ChargeInfo;

  factory ChargeInfo.fromJson(Map<String, dynamic> json) =>
      _$ChargeInfoFromJson(json);
}

@freezed
abstract class BatteryStatus with _$BatteryStatus {
  const factory BatteryStatus({
    required int capacity,
    @Default(ChargeStatus.unknown) ChargeStatus chargeStatus,
    ChargeInfo? chargeInfo,
  }) = _BatteryStatus;

  factory BatteryStatus.fromJson(Map<String, dynamic> json) =>
      _$BatteryStatusFromJson(json);
}

@freezed
abstract class AppInfo with _$AppInfo {
  const factory AppInfo({
    required String packageName,
    @Default(<int>[]) List<int> fingerprint,
    @Default(0) int versionCode,
    @Default(false) bool canRemove,
    required String appName,
    @Default(false) bool hidden,
    @Default(false) bool persist,
    @Default(false) bool canMore,
    @Default(false) bool inMore,
  }) = _AppInfo;

  factory AppInfo.fromJson(Map<String, dynamic> json) =>
      _$AppInfoFromJson(json);
}

@freezed
abstract class StorageInfo with _$StorageInfo {
  const factory StorageInfo({required int used, required int total}) =
      _StorageInfo;

  factory StorageInfo.fromJson(Map<String, dynamic> json) =>
      _$StorageInfoFromJson(json);
}

@freezed
abstract class SystemInfo with _$SystemInfo {
  const factory SystemInfo({
    required String serialNumber,
    required String firmwareVersion,
    required String imei,
    required String model,
    String? productDevice,
    StorageInfo? storageInfo,
  }) = _SystemInfo;

  factory SystemInfo.fromJson(Map<String, dynamic> json) =>
      _$SystemInfoFromJson(json);
}

@freezed
abstract class WatchfaceInfo with _$WatchfaceInfo {
  const factory WatchfaceInfo({
    required String id,
    required String name,
    @Default(false) bool isCurrent,
    @Default(false) bool canRemove,
    @Default(0) int versionCode,
    @Default(false) bool canEdit,
    @Default('') String backgroundColor,
    @Default('') String backgroundImage,
    @Default('') String style,
    @Default(<String>[]) List<String> backgroundImageList,
  }) = _WatchfaceInfo;

  factory WatchfaceInfo.fromJson(Map<String, dynamic> json) =>
      _$WatchfaceInfoFromJson(json);
}
