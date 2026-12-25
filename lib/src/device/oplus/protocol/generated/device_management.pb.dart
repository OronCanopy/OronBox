// This is a generated file - do not edit.
//
// Generated from device_management.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

/// Observed subset of the phone-side DM payloads. Keep presence for zero values.
class DeviceInfoRequest extends $pb.GeneratedMessage {
  factory DeviceInfoRequest({
    $core.String? deviceBtMac,
    $core.String? devicePhoneNumber,
    $core.int? linkagePhone,
    $core.int? colorOsVersion,
  }) {
    final result = create();
    if (deviceBtMac != null) result.deviceBtMac = deviceBtMac;
    if (devicePhoneNumber != null) result.devicePhoneNumber = devicePhoneNumber;
    if (linkagePhone != null) result.linkagePhone = linkagePhone;
    if (colorOsVersion != null) result.colorOsVersion = colorOsVersion;
    return result;
  }

  DeviceInfoRequest._();

  factory DeviceInfoRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DeviceInfoRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeviceInfoRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'deviceBtMac')
    ..aOS(4, _omitFieldNames ? '' : 'devicePhoneNumber')
    ..aI(12, _omitFieldNames ? '' : 'linkagePhone')
    ..aI(14, _omitFieldNames ? '' : 'colorOsVersion')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeviceInfoRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeviceInfoRequest copyWith(void Function(DeviceInfoRequest) updates) =>
      super.copyWith((message) => updates(message as DeviceInfoRequest))
          as DeviceInfoRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DeviceInfoRequest create() => DeviceInfoRequest._();
  @$core.override
  DeviceInfoRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static DeviceInfoRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeviceInfoRequest>(create);
  static DeviceInfoRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get deviceBtMac => $_getSZ(0);
  @$pb.TagNumber(1)
  set deviceBtMac($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeviceBtMac() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeviceBtMac() => $_clearField(1);

  @$pb.TagNumber(4)
  $core.String get devicePhoneNumber => $_getSZ(1);
  @$pb.TagNumber(4)
  set devicePhoneNumber($core.String value) => $_setString(1, value);
  @$pb.TagNumber(4)
  $core.bool hasDevicePhoneNumber() => $_has(1);
  @$pb.TagNumber(4)
  void clearDevicePhoneNumber() => $_clearField(4);

  @$pb.TagNumber(12)
  $core.int get linkagePhone => $_getIZ(2);
  @$pb.TagNumber(12)
  set linkagePhone($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(12)
  $core.bool hasLinkagePhone() => $_has(2);
  @$pb.TagNumber(12)
  void clearLinkagePhone() => $_clearField(12);

  @$pb.TagNumber(14)
  $core.int get colorOsVersion => $_getIZ(3);
  @$pb.TagNumber(14)
  set colorOsVersion($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(14)
  $core.bool hasColorOsVersion() => $_has(3);
  @$pb.TagNumber(14)
  void clearColorOsVersion() => $_clearField(14);
}

class ConnectDeviceInfo extends $pb.GeneratedMessage {
  factory ConnectDeviceInfo({
    $core.int? deviceType,
    $core.String? deviceBtMac,
    $core.String? imei,
    $core.String? softwareVersion,
    $core.String? serial,
    $core.String? model,
    $core.String? name,
    $core.String? hardwareVersion,
    $core.String? manufacturer,
    $core.String? bleMac,
    $core.String? sku,
    $core.String? bluetoothName,
    $core.String? projectId,
    $core.String? boardId,
    $core.String? osVersion,
    $core.String? otaVersion,
    $core.String? oafModelId,
    $core.String? guid,
    $core.String? ssoid,
  }) {
    final result = create();
    if (deviceType != null) result.deviceType = deviceType;
    if (deviceBtMac != null) result.deviceBtMac = deviceBtMac;
    if (imei != null) result.imei = imei;
    if (softwareVersion != null) result.softwareVersion = softwareVersion;
    if (serial != null) result.serial = serial;
    if (model != null) result.model = model;
    if (name != null) result.name = name;
    if (hardwareVersion != null) result.hardwareVersion = hardwareVersion;
    if (manufacturer != null) result.manufacturer = manufacturer;
    if (bleMac != null) result.bleMac = bleMac;
    if (sku != null) result.sku = sku;
    if (bluetoothName != null) result.bluetoothName = bluetoothName;
    if (projectId != null) result.projectId = projectId;
    if (boardId != null) result.boardId = boardId;
    if (osVersion != null) result.osVersion = osVersion;
    if (otaVersion != null) result.otaVersion = otaVersion;
    if (oafModelId != null) result.oafModelId = oafModelId;
    if (guid != null) result.guid = guid;
    if (ssoid != null) result.ssoid = ssoid;
    return result;
  }

  ConnectDeviceInfo._();

  factory ConnectDeviceInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ConnectDeviceInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConnectDeviceInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aI(2, _omitFieldNames ? '' : 'deviceType')
    ..aOS(5, _omitFieldNames ? '' : 'deviceBtMac')
    ..aOS(6, _omitFieldNames ? '' : 'imei')
    ..aOS(7, _omitFieldNames ? '' : 'softwareVersion')
    ..aOS(9, _omitFieldNames ? '' : 'serial')
    ..aOS(10, _omitFieldNames ? '' : 'model')
    ..aOS(11, _omitFieldNames ? '' : 'name')
    ..aOS(13, _omitFieldNames ? '' : 'hardwareVersion')
    ..aOS(14, _omitFieldNames ? '' : 'manufacturer')
    ..aOS(15, _omitFieldNames ? '' : 'bleMac')
    ..aOS(16, _omitFieldNames ? '' : 'sku')
    ..aOS(17, _omitFieldNames ? '' : 'bluetoothName')
    ..aOS(18, _omitFieldNames ? '' : 'projectId')
    ..aOS(19, _omitFieldNames ? '' : 'boardId')
    ..aOS(20, _omitFieldNames ? '' : 'osVersion')
    ..aOS(21, _omitFieldNames ? '' : 'otaVersion')
    ..aOS(22, _omitFieldNames ? '' : 'oafModelId')
    ..aOS(23, _omitFieldNames ? '' : 'guid')
    ..aOS(24, _omitFieldNames ? '' : 'ssoid')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectDeviceInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectDeviceInfo copyWith(void Function(ConnectDeviceInfo) updates) =>
      super.copyWith((message) => updates(message as ConnectDeviceInfo))
          as ConnectDeviceInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ConnectDeviceInfo create() => ConnectDeviceInfo._();
  @$core.override
  ConnectDeviceInfo createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ConnectDeviceInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConnectDeviceInfo>(create);
  static ConnectDeviceInfo? _defaultInstance;

  @$pb.TagNumber(2)
  $core.int get deviceType => $_getIZ(0);
  @$pb.TagNumber(2)
  set deviceType($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(2)
  $core.bool hasDeviceType() => $_has(0);
  @$pb.TagNumber(2)
  void clearDeviceType() => $_clearField(2);

  @$pb.TagNumber(5)
  $core.String get deviceBtMac => $_getSZ(1);
  @$pb.TagNumber(5)
  set deviceBtMac($core.String value) => $_setString(1, value);
  @$pb.TagNumber(5)
  $core.bool hasDeviceBtMac() => $_has(1);
  @$pb.TagNumber(5)
  void clearDeviceBtMac() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get imei => $_getSZ(2);
  @$pb.TagNumber(6)
  set imei($core.String value) => $_setString(2, value);
  @$pb.TagNumber(6)
  $core.bool hasImei() => $_has(2);
  @$pb.TagNumber(6)
  void clearImei() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get softwareVersion => $_getSZ(3);
  @$pb.TagNumber(7)
  set softwareVersion($core.String value) => $_setString(3, value);
  @$pb.TagNumber(7)
  $core.bool hasSoftwareVersion() => $_has(3);
  @$pb.TagNumber(7)
  void clearSoftwareVersion() => $_clearField(7);

  @$pb.TagNumber(9)
  $core.String get serial => $_getSZ(4);
  @$pb.TagNumber(9)
  set serial($core.String value) => $_setString(4, value);
  @$pb.TagNumber(9)
  $core.bool hasSerial() => $_has(4);
  @$pb.TagNumber(9)
  void clearSerial() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get model => $_getSZ(5);
  @$pb.TagNumber(10)
  set model($core.String value) => $_setString(5, value);
  @$pb.TagNumber(10)
  $core.bool hasModel() => $_has(5);
  @$pb.TagNumber(10)
  void clearModel() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get name => $_getSZ(6);
  @$pb.TagNumber(11)
  set name($core.String value) => $_setString(6, value);
  @$pb.TagNumber(11)
  $core.bool hasName() => $_has(6);
  @$pb.TagNumber(11)
  void clearName() => $_clearField(11);

  @$pb.TagNumber(13)
  $core.String get hardwareVersion => $_getSZ(7);
  @$pb.TagNumber(13)
  set hardwareVersion($core.String value) => $_setString(7, value);
  @$pb.TagNumber(13)
  $core.bool hasHardwareVersion() => $_has(7);
  @$pb.TagNumber(13)
  void clearHardwareVersion() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get manufacturer => $_getSZ(8);
  @$pb.TagNumber(14)
  set manufacturer($core.String value) => $_setString(8, value);
  @$pb.TagNumber(14)
  $core.bool hasManufacturer() => $_has(8);
  @$pb.TagNumber(14)
  void clearManufacturer() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.String get bleMac => $_getSZ(9);
  @$pb.TagNumber(15)
  set bleMac($core.String value) => $_setString(9, value);
  @$pb.TagNumber(15)
  $core.bool hasBleMac() => $_has(9);
  @$pb.TagNumber(15)
  void clearBleMac() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.String get sku => $_getSZ(10);
  @$pb.TagNumber(16)
  set sku($core.String value) => $_setString(10, value);
  @$pb.TagNumber(16)
  $core.bool hasSku() => $_has(10);
  @$pb.TagNumber(16)
  void clearSku() => $_clearField(16);

  @$pb.TagNumber(17)
  $core.String get bluetoothName => $_getSZ(11);
  @$pb.TagNumber(17)
  set bluetoothName($core.String value) => $_setString(11, value);
  @$pb.TagNumber(17)
  $core.bool hasBluetoothName() => $_has(11);
  @$pb.TagNumber(17)
  void clearBluetoothName() => $_clearField(17);

  @$pb.TagNumber(18)
  $core.String get projectId => $_getSZ(12);
  @$pb.TagNumber(18)
  set projectId($core.String value) => $_setString(12, value);
  @$pb.TagNumber(18)
  $core.bool hasProjectId() => $_has(12);
  @$pb.TagNumber(18)
  void clearProjectId() => $_clearField(18);

  @$pb.TagNumber(19)
  $core.String get boardId => $_getSZ(13);
  @$pb.TagNumber(19)
  set boardId($core.String value) => $_setString(13, value);
  @$pb.TagNumber(19)
  $core.bool hasBoardId() => $_has(13);
  @$pb.TagNumber(19)
  void clearBoardId() => $_clearField(19);

  @$pb.TagNumber(20)
  $core.String get osVersion => $_getSZ(14);
  @$pb.TagNumber(20)
  set osVersion($core.String value) => $_setString(14, value);
  @$pb.TagNumber(20)
  $core.bool hasOsVersion() => $_has(14);
  @$pb.TagNumber(20)
  void clearOsVersion() => $_clearField(20);

  @$pb.TagNumber(21)
  $core.String get otaVersion => $_getSZ(15);
  @$pb.TagNumber(21)
  set otaVersion($core.String value) => $_setString(15, value);
  @$pb.TagNumber(21)
  $core.bool hasOtaVersion() => $_has(15);
  @$pb.TagNumber(21)
  void clearOtaVersion() => $_clearField(21);

  @$pb.TagNumber(22)
  $core.String get oafModelId => $_getSZ(16);
  @$pb.TagNumber(22)
  set oafModelId($core.String value) => $_setString(16, value);
  @$pb.TagNumber(22)
  $core.bool hasOafModelId() => $_has(16);
  @$pb.TagNumber(22)
  void clearOafModelId() => $_clearField(22);

  @$pb.TagNumber(23)
  $core.String get guid => $_getSZ(17);
  @$pb.TagNumber(23)
  set guid($core.String value) => $_setString(17, value);
  @$pb.TagNumber(23)
  $core.bool hasGuid() => $_has(17);
  @$pb.TagNumber(23)
  void clearGuid() => $_clearField(23);

  @$pb.TagNumber(24)
  $core.String get ssoid => $_getSZ(18);
  @$pb.TagNumber(24)
  set ssoid($core.String value) => $_setString(18, value);
  @$pb.TagNumber(24)
  $core.bool hasSsoid() => $_has(18);
  @$pb.TagNumber(24)
  void clearSsoid() => $_clearField(24);
}

class BatteryRequest extends $pb.GeneratedMessage {
  factory BatteryRequest({
    $core.String? deviceBtMac,
  }) {
    final result = create();
    if (deviceBtMac != null) result.deviceBtMac = deviceBtMac;
    return result;
  }

  BatteryRequest._();

  factory BatteryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory BatteryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BatteryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'deviceBtMac')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BatteryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BatteryRequest copyWith(void Function(BatteryRequest) updates) =>
      super.copyWith((message) => updates(message as BatteryRequest))
          as BatteryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static BatteryRequest create() => BatteryRequest._();
  @$core.override
  BatteryRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static BatteryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BatteryRequest>(create);
  static BatteryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get deviceBtMac => $_getSZ(0);
  @$pb.TagNumber(1)
  set deviceBtMac($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeviceBtMac() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeviceBtMac() => $_clearField(1);
}

class BatteryInfo extends $pb.GeneratedMessage {
  factory BatteryInfo({
    $core.int? percent,
    $core.String? deviceMac,
    $core.int? charging,
  }) {
    final result = create();
    if (percent != null) result.percent = percent;
    if (deviceMac != null) result.deviceMac = deviceMac;
    if (charging != null) result.charging = charging;
    return result;
  }

  BatteryInfo._();

  factory BatteryInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory BatteryInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BatteryInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'percent')
    ..aOS(2, _omitFieldNames ? '' : 'deviceMac')
    ..aI(3, _omitFieldNames ? '' : 'charging')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BatteryInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BatteryInfo copyWith(void Function(BatteryInfo) updates) =>
      super.copyWith((message) => updates(message as BatteryInfo))
          as BatteryInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static BatteryInfo create() => BatteryInfo._();
  @$core.override
  BatteryInfo createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static BatteryInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BatteryInfo>(create);
  static BatteryInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get percent => $_getIZ(0);
  @$pb.TagNumber(1)
  set percent($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPercent() => $_has(0);
  @$pb.TagNumber(1)
  void clearPercent() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get deviceMac => $_getSZ(1);
  @$pb.TagNumber(2)
  set deviceMac($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDeviceMac() => $_has(1);
  @$pb.TagNumber(2)
  void clearDeviceMac() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get charging => $_getIZ(2);
  @$pb.TagNumber(3)
  set charging($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCharging() => $_has(2);
  @$pb.TagNumber(3)
  void clearCharging() => $_clearField(3);
}

class AboutWatch extends $pb.GeneratedMessage {
  factory AboutWatch({
    $core.String? storageSize,
  }) {
    final result = create();
    if (storageSize != null) result.storageSize = storageSize;
    return result;
  }

  AboutWatch._();

  factory AboutWatch.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AboutWatch.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AboutWatch',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aOS(8, _omitFieldNames ? '' : 'storageSize')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AboutWatch clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AboutWatch copyWith(void Function(AboutWatch) updates) =>
      super.copyWith((message) => updates(message as AboutWatch)) as AboutWatch;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AboutWatch create() => AboutWatch._();
  @$core.override
  AboutWatch createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static AboutWatch getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AboutWatch>(create);
  static AboutWatch? _defaultInstance;

  @$pb.TagNumber(8)
  $core.String get storageSize => $_getSZ(0);
  @$pb.TagNumber(8)
  set storageSize($core.String value) => $_setString(0, value);
  @$pb.TagNumber(8)
  $core.bool hasStorageSize() => $_has(0);
  @$pb.TagNumber(8)
  void clearStorageSize() => $_clearField(8);
}

/// DM service 1, command 99, same schema in both directions.
class BindKey extends $pb.GeneratedMessage {
  factory BindKey({
    $core.String? bindKey,
    $core.String? secretBindKey,
  }) {
    final result = create();
    if (bindKey != null) result.bindKey = bindKey;
    if (secretBindKey != null) result.secretBindKey = secretBindKey;
    return result;
  }

  BindKey._();

  factory BindKey.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory BindKey.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BindKey',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'bindKey')
    ..aOS(2, _omitFieldNames ? '' : 'secretBindKey')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BindKey clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BindKey copyWith(void Function(BindKey) updates) =>
      super.copyWith((message) => updates(message as BindKey)) as BindKey;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static BindKey create() => BindKey._();
  @$core.override
  BindKey createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static BindKey getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<BindKey>(create);
  static BindKey? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get bindKey => $_getSZ(0);
  @$pb.TagNumber(1)
  set bindKey($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasBindKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearBindKey() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get secretBindKey => $_getSZ(1);
  @$pb.TagNumber(2)
  set secretBindKey($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSecretBindKey() => $_has(1);
  @$pb.TagNumber(2)
  void clearSecretBindKey() => $_clearField(2);
}

class WatchModeInfo extends $pb.GeneratedMessage {
  factory WatchModeInfo({
    $core.int? workMode,
    $core.int? requestSeq,
    $core.int? replaySeq,
    $core.int? phoneType,
    $core.int? paringSequence,
    $core.List<$core.int>? phoneMac,
  }) {
    final result = create();
    if (workMode != null) result.workMode = workMode;
    if (requestSeq != null) result.requestSeq = requestSeq;
    if (replaySeq != null) result.replaySeq = replaySeq;
    if (phoneType != null) result.phoneType = phoneType;
    if (paringSequence != null) result.paringSequence = paringSequence;
    if (phoneMac != null) result.phoneMac = phoneMac;
    return result;
  }

  WatchModeInfo._();

  factory WatchModeInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory WatchModeInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WatchModeInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'workMode')
    ..aI(2, _omitFieldNames ? '' : 'requestSeq')
    ..aI(3, _omitFieldNames ? '' : 'replaySeq')
    ..aI(4, _omitFieldNames ? '' : 'phoneType')
    ..aI(5, _omitFieldNames ? '' : 'paringSequence')
    ..a<$core.List<$core.int>>(
        6, _omitFieldNames ? '' : 'phoneMac', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchModeInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchModeInfo copyWith(void Function(WatchModeInfo) updates) =>
      super.copyWith((message) => updates(message as WatchModeInfo))
          as WatchModeInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static WatchModeInfo create() => WatchModeInfo._();
  @$core.override
  WatchModeInfo createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static WatchModeInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WatchModeInfo>(create);
  static WatchModeInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get workMode => $_getIZ(0);
  @$pb.TagNumber(1)
  set workMode($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWorkMode() => $_has(0);
  @$pb.TagNumber(1)
  void clearWorkMode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get requestSeq => $_getIZ(1);
  @$pb.TagNumber(2)
  set requestSeq($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRequestSeq() => $_has(1);
  @$pb.TagNumber(2)
  void clearRequestSeq() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get replaySeq => $_getIZ(2);
  @$pb.TagNumber(3)
  set replaySeq($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReplaySeq() => $_has(2);
  @$pb.TagNumber(3)
  void clearReplaySeq() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get phoneType => $_getIZ(3);
  @$pb.TagNumber(4)
  set phoneType($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPhoneType() => $_has(3);
  @$pb.TagNumber(4)
  void clearPhoneType() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get paringSequence => $_getIZ(4);
  @$pb.TagNumber(5)
  set paringSequence($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasParingSequence() => $_has(4);
  @$pb.TagNumber(5)
  void clearParingSequence() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.List<$core.int> get phoneMac => $_getN(5);
  @$pb.TagNumber(6)
  set phoneMac($core.List<$core.int> value) => $_setBytes(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPhoneMac() => $_has(5);
  @$pb.TagNumber(6)
  void clearPhoneMac() => $_clearField(6);
}

class PhoneDisplay extends $pb.GeneratedMessage {
  factory PhoneDisplay({
    $core.int? width,
    $core.int? height,
  }) {
    final result = create();
    if (width != null) result.width = width;
    if (height != null) result.height = height;
    return result;
  }

  PhoneDisplay._();

  factory PhoneDisplay.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PhoneDisplay.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PhoneDisplay',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'width')
    ..aI(2, _omitFieldNames ? '' : 'height')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PhoneDisplay clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PhoneDisplay copyWith(void Function(PhoneDisplay) updates) =>
      super.copyWith((message) => updates(message as PhoneDisplay))
          as PhoneDisplay;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PhoneDisplay create() => PhoneDisplay._();
  @$core.override
  PhoneDisplay createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static PhoneDisplay getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PhoneDisplay>(create);
  static PhoneDisplay? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get width => $_getIZ(0);
  @$pb.TagNumber(1)
  set width($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWidth() => $_has(0);
  @$pb.TagNumber(1)
  void clearWidth() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get height => $_getIZ(1);
  @$pb.TagNumber(2)
  set height($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHeight() => $_has(1);
  @$pb.TagNumber(2)
  void clearHeight() => $_clearField(2);
}

class BatteryNotification extends $pb.GeneratedMessage {
  factory BatteryNotification({
    $core.int? timestamp,
    $core.int? type,
  }) {
    final result = create();
    if (timestamp != null) result.timestamp = timestamp;
    if (type != null) result.type = type;
    return result;
  }

  BatteryNotification._();

  factory BatteryNotification.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory BatteryNotification.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BatteryNotification',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aI(2, _omitFieldNames ? '' : 'timestamp', fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'type')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BatteryNotification clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BatteryNotification copyWith(void Function(BatteryNotification) updates) =>
      super.copyWith((message) => updates(message as BatteryNotification))
          as BatteryNotification;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static BatteryNotification create() => BatteryNotification._();
  @$core.override
  BatteryNotification createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static BatteryNotification getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BatteryNotification>(create);
  static BatteryNotification? _defaultInstance;

  @$pb.TagNumber(2)
  $core.int get timestamp => $_getIZ(0);
  @$pb.TagNumber(2)
  set timestamp($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(2)
  $core.bool hasTimestamp() => $_has(0);
  @$pb.TagNumber(2)
  void clearTimestamp() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get type => $_getIZ(1);
  @$pb.TagNumber(3)
  set type($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(3)
  $core.bool hasType() => $_has(1);
  @$pb.TagNumber(3)
  void clearType() => $_clearField(3);
}

class StorageCapacity extends $pb.GeneratedMessage {
  factory StorageCapacity({
    $core.int? remainingMb,
  }) {
    final result = create();
    if (remainingMb != null) result.remainingMb = remainingMb;
    return result;
  }

  StorageCapacity._();

  factory StorageCapacity.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory StorageCapacity.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StorageCapacity',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'remainingMb')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StorageCapacity clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StorageCapacity copyWith(void Function(StorageCapacity) updates) =>
      super.copyWith((message) => updates(message as StorageCapacity))
          as StorageCapacity;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static StorageCapacity create() => StorageCapacity._();
  @$core.override
  StorageCapacity createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static StorageCapacity getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StorageCapacity>(create);
  static StorageCapacity? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get remainingMb => $_getIZ(0);
  @$pb.TagNumber(1)
  set remainingMb($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRemainingMb() => $_has(0);
  @$pb.TagNumber(1)
  void clearRemainingMb() => $_clearField(1);
}

class TimeDisplay extends $pb.GeneratedMessage {
  factory TimeDisplay({
    $core.int? clock,
    $core.int? date,
  }) {
    final result = create();
    if (clock != null) result.clock = clock;
    if (date != null) result.date = date;
    return result;
  }

  TimeDisplay._();

  factory TimeDisplay.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory TimeDisplay.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TimeDisplay',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'clock', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'date', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TimeDisplay clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TimeDisplay copyWith(void Function(TimeDisplay) updates) =>
      super.copyWith((message) => updates(message as TimeDisplay))
          as TimeDisplay;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static TimeDisplay create() => TimeDisplay._();
  @$core.override
  TimeDisplay createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static TimeDisplay getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TimeDisplay>(create);
  static TimeDisplay? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get clock => $_getIZ(0);
  @$pb.TagNumber(1)
  set clock($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasClock() => $_has(0);
  @$pb.TagNumber(1)
  void clearClock() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get date => $_getIZ(1);
  @$pb.TagNumber(2)
  set date($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDate() => $_has(1);
  @$pb.TagNumber(2)
  void clearDate() => $_clearField(2);
}

class TimePreference extends $pb.GeneratedMessage {
  factory TimePreference({
    $core.int? command,
    TimeProfile? profile,
  }) {
    final result = create();
    if (command != null) result.command = command;
    if (profile != null) result.profile = profile;
    return result;
  }

  TimePreference._();

  factory TimePreference.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory TimePreference.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TimePreference',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'command', fieldType: $pb.PbFieldType.OU3)
    ..aOM<TimeProfile>(5, _omitFieldNames ? '' : 'profile',
        subBuilder: TimeProfile.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TimePreference clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TimePreference copyWith(void Function(TimePreference) updates) =>
      super.copyWith((message) => updates(message as TimePreference))
          as TimePreference;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static TimePreference create() => TimePreference._();
  @$core.override
  TimePreference createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static TimePreference getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TimePreference>(create);
  static TimePreference? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get command => $_getIZ(0);
  @$pb.TagNumber(1)
  set command($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCommand() => $_has(0);
  @$pb.TagNumber(1)
  void clearCommand() => $_clearField(1);

  @$pb.TagNumber(5)
  TimeProfile get profile => $_getN(1);
  @$pb.TagNumber(5)
  set profile(TimeProfile value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasProfile() => $_has(1);
  @$pb.TagNumber(5)
  void clearProfile() => $_clearField(5);
  @$pb.TagNumber(5)
  TimeProfile ensureProfile() => $_ensure(1);
}

class TimeProfile extends $pb.GeneratedMessage {
  factory TimeProfile({
    GmtRequest? gmt,
    SystemTime? system,
  }) {
    final result = create();
    if (gmt != null) result.gmt = gmt;
    if (system != null) result.system = system;
    return result;
  }

  TimeProfile._();

  factory TimeProfile.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory TimeProfile.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TimeProfile',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aOM<GmtRequest>(1, _omitFieldNames ? '' : 'gmt',
        subBuilder: GmtRequest.create)
    ..aOM<SystemTime>(2, _omitFieldNames ? '' : 'system',
        subBuilder: SystemTime.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TimeProfile clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TimeProfile copyWith(void Function(TimeProfile) updates) =>
      super.copyWith((message) => updates(message as TimeProfile))
          as TimeProfile;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static TimeProfile create() => TimeProfile._();
  @$core.override
  TimeProfile createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static TimeProfile getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TimeProfile>(create);
  static TimeProfile? _defaultInstance;

  @$pb.TagNumber(1)
  GmtRequest get gmt => $_getN(0);
  @$pb.TagNumber(1)
  set gmt(GmtRequest value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasGmt() => $_has(0);
  @$pb.TagNumber(1)
  void clearGmt() => $_clearField(1);
  @$pb.TagNumber(1)
  GmtRequest ensureGmt() => $_ensure(0);

  @$pb.TagNumber(2)
  SystemTime get system => $_getN(1);
  @$pb.TagNumber(2)
  set system(SystemTime value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasSystem() => $_has(1);
  @$pb.TagNumber(2)
  void clearSystem() => $_clearField(2);
  @$pb.TagNumber(2)
  SystemTime ensureSystem() => $_ensure(1);
}

class GmtRequest extends $pb.GeneratedMessage {
  factory GmtRequest({
    $core.int? time,
    $core.int? oldTime,
  }) {
    final result = create();
    if (time != null) result.time = time;
    if (oldTime != null) result.oldTime = oldTime;
    return result;
  }

  GmtRequest._();

  factory GmtRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GmtRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GmtRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'time', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'oldTime', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GmtRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GmtRequest copyWith(void Function(GmtRequest) updates) =>
      super.copyWith((message) => updates(message as GmtRequest)) as GmtRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GmtRequest create() => GmtRequest._();
  @$core.override
  GmtRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GmtRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GmtRequest>(create);
  static GmtRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get time => $_getIZ(0);
  @$pb.TagNumber(1)
  set time($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTime() => $_has(0);
  @$pb.TagNumber(1)
  void clearTime() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get oldTime => $_getIZ(1);
  @$pb.TagNumber(2)
  set oldTime($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOldTime() => $_has(1);
  @$pb.TagNumber(2)
  void clearOldTime() => $_clearField(2);
}

class GmtResponse extends $pb.GeneratedMessage {
  factory GmtResponse({
    $core.int? type,
    $core.int? time,
    $core.int? oldTime,
  }) {
    final result = create();
    if (type != null) result.type = type;
    if (time != null) result.time = time;
    if (oldTime != null) result.oldTime = oldTime;
    return result;
  }

  GmtResponse._();

  factory GmtResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GmtResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GmtResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'type', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'time', fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'oldTime', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GmtResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GmtResponse copyWith(void Function(GmtResponse) updates) =>
      super.copyWith((message) => updates(message as GmtResponse))
          as GmtResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GmtResponse create() => GmtResponse._();
  @$core.override
  GmtResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GmtResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GmtResponse>(create);
  static GmtResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get type => $_getIZ(0);
  @$pb.TagNumber(1)
  set type($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get time => $_getIZ(1);
  @$pb.TagNumber(2)
  set time($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTime() => $_has(1);
  @$pb.TagNumber(2)
  void clearTime() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get oldTime => $_getIZ(2);
  @$pb.TagNumber(3)
  set oldTime($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOldTime() => $_has(2);
  @$pb.TagNumber(3)
  void clearOldTime() => $_clearField(3);
}

class SystemTime extends $pb.GeneratedMessage {
  factory SystemTime({
    $core.int? time,
    $core.int? oldTime,
    $core.int? offsetMinutes,
    $core.int? previousMinutes,
    $core.int? type,
    $core.String? zone,
  }) {
    final result = create();
    if (time != null) result.time = time;
    if (oldTime != null) result.oldTime = oldTime;
    if (offsetMinutes != null) result.offsetMinutes = offsetMinutes;
    if (previousMinutes != null) result.previousMinutes = previousMinutes;
    if (type != null) result.type = type;
    if (zone != null) result.zone = zone;
    return result;
  }

  SystemTime._();

  factory SystemTime.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SystemTime.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SystemTime',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'time', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'oldTime', fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'offsetMinutes',
        fieldType: $pb.PbFieldType.OS3)
    ..aI(4, _omitFieldNames ? '' : 'previousMinutes',
        fieldType: $pb.PbFieldType.OS3)
    ..aI(5, _omitFieldNames ? '' : 'type', fieldType: $pb.PbFieldType.OU3)
    ..aOS(6, _omitFieldNames ? '' : 'zone')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SystemTime clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SystemTime copyWith(void Function(SystemTime) updates) =>
      super.copyWith((message) => updates(message as SystemTime)) as SystemTime;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SystemTime create() => SystemTime._();
  @$core.override
  SystemTime createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SystemTime getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SystemTime>(create);
  static SystemTime? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get time => $_getIZ(0);
  @$pb.TagNumber(1)
  set time($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTime() => $_has(0);
  @$pb.TagNumber(1)
  void clearTime() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get oldTime => $_getIZ(1);
  @$pb.TagNumber(2)
  set oldTime($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOldTime() => $_has(1);
  @$pb.TagNumber(2)
  void clearOldTime() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get offsetMinutes => $_getIZ(2);
  @$pb.TagNumber(3)
  set offsetMinutes($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOffsetMinutes() => $_has(2);
  @$pb.TagNumber(3)
  void clearOffsetMinutes() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get previousMinutes => $_getIZ(3);
  @$pb.TagNumber(4)
  set previousMinutes($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPreviousMinutes() => $_has(3);
  @$pb.TagNumber(4)
  void clearPreviousMinutes() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get type => $_getIZ(4);
  @$pb.TagNumber(5)
  set type($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasType() => $_has(4);
  @$pb.TagNumber(5)
  void clearType() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get zone => $_getSZ(5);
  @$pb.TagNumber(6)
  set zone($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasZone() => $_has(5);
  @$pb.TagNumber(6)
  void clearZone() => $_clearField(6);
}

class ZoneOffsets extends $pb.GeneratedMessage {
  factory ZoneOffsets({
    $core.Iterable<ZoneOffset>? city,
  }) {
    final result = create();
    if (city != null) result.city.addAll(city);
    return result;
  }

  ZoneOffsets._();

  factory ZoneOffsets.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ZoneOffsets.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ZoneOffsets',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..pPM<ZoneOffset>(1, _omitFieldNames ? '' : 'city',
        subBuilder: ZoneOffset.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ZoneOffsets clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ZoneOffsets copyWith(void Function(ZoneOffsets) updates) =>
      super.copyWith((message) => updates(message as ZoneOffsets))
          as ZoneOffsets;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ZoneOffsets create() => ZoneOffsets._();
  @$core.override
  ZoneOffsets createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ZoneOffsets getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ZoneOffsets>(create);
  static ZoneOffsets? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ZoneOffset> get city => $_getList(0);
}

class ZoneOffset extends $pb.GeneratedMessage {
  factory ZoneOffset({
    $core.String? zone,
    $core.int? offsetSeconds,
    $core.int? transition,
    $core.int? transitionOffset,
    $core.int? transitionEnd,
  }) {
    final result = create();
    if (zone != null) result.zone = zone;
    if (offsetSeconds != null) result.offsetSeconds = offsetSeconds;
    if (transition != null) result.transition = transition;
    if (transitionOffset != null) result.transitionOffset = transitionOffset;
    if (transitionEnd != null) result.transitionEnd = transitionEnd;
    return result;
  }

  ZoneOffset._();

  factory ZoneOffset.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ZoneOffset.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ZoneOffset',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'zone')
    ..aI(2, _omitFieldNames ? '' : 'offsetSeconds')
    ..aI(3, _omitFieldNames ? '' : 'transition', fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'transitionOffset')
    ..aI(5, _omitFieldNames ? '' : 'transitionEnd',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ZoneOffset clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ZoneOffset copyWith(void Function(ZoneOffset) updates) =>
      super.copyWith((message) => updates(message as ZoneOffset)) as ZoneOffset;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ZoneOffset create() => ZoneOffset._();
  @$core.override
  ZoneOffset createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ZoneOffset getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ZoneOffset>(create);
  static ZoneOffset? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get zone => $_getSZ(0);
  @$pb.TagNumber(1)
  set zone($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasZone() => $_has(0);
  @$pb.TagNumber(1)
  void clearZone() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get offsetSeconds => $_getIZ(1);
  @$pb.TagNumber(2)
  set offsetSeconds($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOffsetSeconds() => $_has(1);
  @$pb.TagNumber(2)
  void clearOffsetSeconds() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get transition => $_getIZ(2);
  @$pb.TagNumber(3)
  set transition($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTransition() => $_has(2);
  @$pb.TagNumber(3)
  void clearTransition() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get transitionOffset => $_getIZ(3);
  @$pb.TagNumber(4)
  set transitionOffset($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTransitionOffset() => $_has(3);
  @$pb.TagNumber(4)
  void clearTransitionOffset() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get transitionEnd => $_getIZ(4);
  @$pb.TagNumber(5)
  set transitionEnd($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTransitionEnd() => $_has(4);
  @$pb.TagNumber(5)
  void clearTransitionEnd() => $_clearField(5);
}

class PullAppRequest extends $pb.GeneratedMessage {
  factory PullAppRequest({
    $core.String? appName,
    $core.String? winName,
  }) {
    final result = create();
    if (appName != null) result.appName = appName;
    if (winName != null) result.winName = winName;
    return result;
  }

  PullAppRequest._();

  factory PullAppRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PullAppRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PullAppRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aQS(1, _omitFieldNames ? '' : 'appName')
    ..aQS(2, _omitFieldNames ? '' : 'winName');

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PullAppRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PullAppRequest copyWith(void Function(PullAppRequest) updates) =>
      super.copyWith((message) => updates(message as PullAppRequest))
          as PullAppRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PullAppRequest create() => PullAppRequest._();
  @$core.override
  PullAppRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static PullAppRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PullAppRequest>(create);
  static PullAppRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get appName => $_getSZ(0);
  @$pb.TagNumber(1)
  set appName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAppName() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get winName => $_getSZ(1);
  @$pb.TagNumber(2)
  set winName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasWinName() => $_has(1);
  @$pb.TagNumber(2)
  void clearWinName() => $_clearField(2);
}

class PullAppResponse extends $pb.GeneratedMessage {
  factory PullAppResponse({
    $core.int? result,
  }) {
    final result$ = create();
    if (result != null) result$.result = result;
    return result$;
  }

  PullAppResponse._();

  factory PullAppResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PullAppResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PullAppResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'result')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PullAppResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PullAppResponse copyWith(void Function(PullAppResponse) updates) =>
      super.copyWith((message) => updates(message as PullAppResponse))
          as PullAppResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PullAppResponse create() => PullAppResponse._();
  @$core.override
  PullAppResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static PullAppResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PullAppResponse>(create);
  static PullAppResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get result => $_getIZ(0);
  @$pb.TagNumber(1)
  set result($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasResult() => $_has(0);
  @$pb.TagNumber(1)
  void clearResult() => $_clearField(1);
}

class FindDevice extends $pb.GeneratedMessage {
  factory FindDevice({
    $core.int? status,
  }) {
    final result = create();
    if (status != null) result.status = status;
    return result;
  }

  FindDevice._();

  factory FindDevice.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory FindDevice.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FindDevice',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FindDevice clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FindDevice copyWith(void Function(FindDevice) updates) =>
      super.copyWith((message) => updates(message as FindDevice)) as FindDevice;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static FindDevice create() => FindDevice._();
  @$core.override
  FindDevice createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static FindDevice getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FindDevice>(create);
  static FindDevice? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get status => $_getIZ(0);
  @$pb.TagNumber(1)
  set status($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
}

class SettingsItem extends $pb.GeneratedMessage {
  factory SettingsItem({
    $core.int? id,
    $core.String? name,
    $core.int? state,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (state != null) result.state = state;
    return result;
  }

  SettingsItem._();

  factory SettingsItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SettingsItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SettingsItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aI(3, _omitFieldNames ? '' : 'state')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SettingsItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SettingsItem copyWith(void Function(SettingsItem) updates) =>
      super.copyWith((message) => updates(message as SettingsItem))
          as SettingsItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SettingsItem create() => SettingsItem._();
  @$core.override
  SettingsItem createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SettingsItem getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SettingsItem>(create);
  static SettingsItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get state => $_getIZ(2);
  @$pb.TagNumber(3)
  set state($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasState() => $_has(2);
  @$pb.TagNumber(3)
  void clearState() => $_clearField(3);
}

class SettingsCenter extends $pb.GeneratedMessage {
  factory SettingsCenter({
    $core.Iterable<SettingsItem>? data,
  }) {
    final result = create();
    if (data != null) result.data.addAll(data);
    return result;
  }

  SettingsCenter._();

  factory SettingsCenter.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SettingsCenter.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SettingsCenter',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..pPM<SettingsItem>(1, _omitFieldNames ? '' : 'data',
        subBuilder: SettingsItem.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SettingsCenter clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SettingsCenter copyWith(void Function(SettingsCenter) updates) =>
      super.copyWith((message) => updates(message as SettingsCenter))
          as SettingsCenter;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SettingsCenter create() => SettingsCenter._();
  @$core.override
  SettingsCenter createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SettingsCenter getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SettingsCenter>(create);
  static SettingsCenter? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SettingsItem> get data => $_getList(0);
}

class CommonError extends $pb.GeneratedMessage {
  factory CommonError({
    $core.int? errorCode,
  }) {
    final result = create();
    if (errorCode != null) result.errorCode = errorCode;
    return result;
  }

  CommonError._();

  factory CommonError.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CommonError.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CommonError',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.dm'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'errorCode')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CommonError clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CommonError copyWith(void Function(CommonError) updates) =>
      super.copyWith((message) => updates(message as CommonError))
          as CommonError;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CommonError create() => CommonError._();
  @$core.override
  CommonError createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static CommonError getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CommonError>(create);
  static CommonError? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get errorCode => $_getIZ(0);
  @$pb.TagNumber(1)
  set errorCode($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasErrorCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearErrorCode() => $_clearField(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
