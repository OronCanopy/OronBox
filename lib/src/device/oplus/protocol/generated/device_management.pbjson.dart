// This is a generated file - do not edit.
//
// Generated from device_management.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use deviceInfoRequestDescriptor instead')
const DeviceInfoRequest$json = {
  '1': 'DeviceInfoRequest',
  '2': [
    {'1': 'device_bt_mac', '3': 1, '4': 1, '5': 9, '10': 'deviceBtMac'},
    {
      '1': 'device_phone_number',
      '3': 4,
      '4': 1,
      '5': 9,
      '10': 'devicePhoneNumber'
    },
    {'1': 'linkage_phone', '3': 12, '4': 1, '5': 5, '10': 'linkagePhone'},
    {'1': 'color_os_version', '3': 14, '4': 1, '5': 5, '10': 'colorOsVersion'},
  ],
};

/// Descriptor for `DeviceInfoRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deviceInfoRequestDescriptor = $convert.base64Decode(
    'ChFEZXZpY2VJbmZvUmVxdWVzdBIiCg1kZXZpY2VfYnRfbWFjGAEgASgJUgtkZXZpY2VCdE1hYx'
    'IuChNkZXZpY2VfcGhvbmVfbnVtYmVyGAQgASgJUhFkZXZpY2VQaG9uZU51bWJlchIjCg1saW5r'
    'YWdlX3Bob25lGAwgASgFUgxsaW5rYWdlUGhvbmUSKAoQY29sb3Jfb3NfdmVyc2lvbhgOIAEoBV'
    'IOY29sb3JPc1ZlcnNpb24=');

@$core.Deprecated('Use connectDeviceInfoDescriptor instead')
const ConnectDeviceInfo$json = {
  '1': 'ConnectDeviceInfo',
  '2': [
    {'1': 'device_type', '3': 2, '4': 1, '5': 5, '10': 'deviceType'},
    {'1': 'device_bt_mac', '3': 5, '4': 1, '5': 9, '10': 'deviceBtMac'},
    {'1': 'imei', '3': 6, '4': 1, '5': 9, '10': 'imei'},
    {'1': 'software_version', '3': 7, '4': 1, '5': 9, '10': 'softwareVersion'},
    {'1': 'serial', '3': 9, '4': 1, '5': 9, '10': 'serial'},
    {'1': 'model', '3': 10, '4': 1, '5': 9, '10': 'model'},
    {'1': 'name', '3': 11, '4': 1, '5': 9, '10': 'name'},
    {'1': 'hardware_version', '3': 13, '4': 1, '5': 9, '10': 'hardwareVersion'},
    {'1': 'manufacturer', '3': 14, '4': 1, '5': 9, '10': 'manufacturer'},
    {'1': 'ble_mac', '3': 15, '4': 1, '5': 9, '10': 'bleMac'},
    {'1': 'bluetooth_name', '3': 17, '4': 1, '5': 9, '10': 'bluetoothName'},
    {'1': 'project_id', '3': 18, '4': 1, '5': 9, '10': 'projectId'},
    {'1': 'sku', '3': 16, '4': 1, '5': 9, '10': 'sku'},
    {'1': 'board_id', '3': 19, '4': 1, '5': 9, '10': 'boardId'},
    {'1': 'os_version', '3': 20, '4': 1, '5': 9, '10': 'osVersion'},
    {'1': 'ota_version', '3': 21, '4': 1, '5': 9, '10': 'otaVersion'},
    {'1': 'guid', '3': 23, '4': 1, '5': 9, '10': 'guid'},
    {'1': 'ssoid', '3': 24, '4': 1, '5': 9, '10': 'ssoid'},
    {'1': 'oaf_model_id', '3': 22, '4': 1, '5': 9, '10': 'oafModelId'},
  ],
};

/// Descriptor for `ConnectDeviceInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List connectDeviceInfoDescriptor = $convert.base64Decode(
    'ChFDb25uZWN0RGV2aWNlSW5mbxIfCgtkZXZpY2VfdHlwZRgCIAEoBVIKZGV2aWNlVHlwZRIiCg'
    '1kZXZpY2VfYnRfbWFjGAUgASgJUgtkZXZpY2VCdE1hYxISCgRpbWVpGAYgASgJUgRpbWVpEikK'
    'EHNvZnR3YXJlX3ZlcnNpb24YByABKAlSD3NvZnR3YXJlVmVyc2lvbhIWCgZzZXJpYWwYCSABKA'
    'lSBnNlcmlhbBIUCgVtb2RlbBgKIAEoCVIFbW9kZWwSEgoEbmFtZRgLIAEoCVIEbmFtZRIpChBo'
    'YXJkd2FyZV92ZXJzaW9uGA0gASgJUg9oYXJkd2FyZVZlcnNpb24SIgoMbWFudWZhY3R1cmVyGA'
    '4gASgJUgxtYW51ZmFjdHVyZXISFwoHYmxlX21hYxgPIAEoCVIGYmxlTWFjEiUKDmJsdWV0b290'
    'aF9uYW1lGBEgASgJUg1ibHVldG9vdGhOYW1lEh0KCnByb2plY3RfaWQYEiABKAlSCXByb2plY3'
    'RJZBIQCgNza3UYECABKAlSA3NrdRIZCghib2FyZF9pZBgTIAEoCVIHYm9hcmRJZBIdCgpvc192'
    'ZXJzaW9uGBQgASgJUglvc1ZlcnNpb24SHwoLb3RhX3ZlcnNpb24YFSABKAlSCm90YVZlcnNpb2'
    '4SEgoEZ3VpZBgXIAEoCVIEZ3VpZBIUCgVzc29pZBgYIAEoCVIFc3NvaWQSIAoMb2FmX21vZGVs'
    'X2lkGBYgASgJUgpvYWZNb2RlbElk');

@$core.Deprecated('Use batteryRequestDescriptor instead')
const BatteryRequest$json = {
  '1': 'BatteryRequest',
  '2': [
    {'1': 'device_bt_mac', '3': 1, '4': 1, '5': 9, '10': 'deviceBtMac'},
  ],
};

/// Descriptor for `BatteryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List batteryRequestDescriptor = $convert.base64Decode(
    'Cg5CYXR0ZXJ5UmVxdWVzdBIiCg1kZXZpY2VfYnRfbWFjGAEgASgJUgtkZXZpY2VCdE1hYw==');

@$core.Deprecated('Use batteryInfoDescriptor instead')
const BatteryInfo$json = {
  '1': 'BatteryInfo',
  '2': [
    {'1': 'percent', '3': 1, '4': 1, '5': 5, '10': 'percent'},
    {'1': 'device_mac', '3': 2, '4': 1, '5': 9, '10': 'deviceMac'},
    {'1': 'charging', '3': 3, '4': 1, '5': 5, '10': 'charging'},
  ],
};

/// Descriptor for `BatteryInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List batteryInfoDescriptor = $convert.base64Decode(
    'CgtCYXR0ZXJ5SW5mbxIYCgdwZXJjZW50GAEgASgFUgdwZXJjZW50Eh0KCmRldmljZV9tYWMYAi'
    'ABKAlSCWRldmljZU1hYxIaCghjaGFyZ2luZxgDIAEoBVIIY2hhcmdpbmc=');

@$core.Deprecated('Use aboutWatchDescriptor instead')
const AboutWatch$json = {
  '1': 'AboutWatch',
  '2': [
    {'1': 'storage_size', '3': 8, '4': 1, '5': 9, '10': 'storageSize'},
  ],
};

/// Descriptor for `AboutWatch`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List aboutWatchDescriptor = $convert.base64Decode(
    'CgpBYm91dFdhdGNoEiEKDHN0b3JhZ2Vfc2l6ZRgIIAEoCVILc3RvcmFnZVNpemU=');

@$core.Deprecated('Use bindKeyDescriptor instead')
const BindKey$json = {
  '1': 'BindKey',
  '2': [
    {'1': 'bind_key', '3': 1, '4': 1, '5': 9, '10': 'bindKey'},
    {'1': 'secret_bind_key', '3': 2, '4': 1, '5': 9, '10': 'secretBindKey'},
  ],
};

/// Descriptor for `BindKey`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List bindKeyDescriptor = $convert.base64Decode(
    'CgdCaW5kS2V5EhkKCGJpbmRfa2V5GAEgASgJUgdiaW5kS2V5EiYKD3NlY3JldF9iaW5kX2tleR'
    'gCIAEoCVINc2VjcmV0QmluZEtleQ==');

@$core.Deprecated('Use watchModeInfoDescriptor instead')
const WatchModeInfo$json = {
  '1': 'WatchModeInfo',
  '2': [
    {'1': 'work_mode', '3': 1, '4': 1, '5': 5, '10': 'workMode'},
    {'1': 'request_seq', '3': 2, '4': 1, '5': 5, '10': 'requestSeq'},
    {'1': 'replay_seq', '3': 3, '4': 1, '5': 5, '10': 'replaySeq'},
    {'1': 'phone_type', '3': 4, '4': 1, '5': 5, '10': 'phoneType'},
    {'1': 'paring_sequence', '3': 5, '4': 1, '5': 5, '10': 'paringSequence'},
    {'1': 'phone_mac', '3': 6, '4': 1, '5': 12, '10': 'phoneMac'},
  ],
};

/// Descriptor for `WatchModeInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List watchModeInfoDescriptor = $convert.base64Decode(
    'Cg1XYXRjaE1vZGVJbmZvEhsKCXdvcmtfbW9kZRgBIAEoBVIId29ya01vZGUSHwoLcmVxdWVzdF'
    '9zZXEYAiABKAVSCnJlcXVlc3RTZXESHQoKcmVwbGF5X3NlcRgDIAEoBVIJcmVwbGF5U2VxEh0K'
    'CnBob25lX3R5cGUYBCABKAVSCXBob25lVHlwZRInCg9wYXJpbmdfc2VxdWVuY2UYBSABKAVSDn'
    'BhcmluZ1NlcXVlbmNlEhsKCXBob25lX21hYxgGIAEoDFIIcGhvbmVNYWM=');

@$core.Deprecated('Use phoneDisplayDescriptor instead')
const PhoneDisplay$json = {
  '1': 'PhoneDisplay',
  '2': [
    {'1': 'width', '3': 1, '4': 1, '5': 5, '10': 'width'},
    {'1': 'height', '3': 2, '4': 1, '5': 5, '10': 'height'},
  ],
};

/// Descriptor for `PhoneDisplay`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List phoneDisplayDescriptor = $convert.base64Decode(
    'CgxQaG9uZURpc3BsYXkSFAoFd2lkdGgYASABKAVSBXdpZHRoEhYKBmhlaWdodBgCIAEoBVIGaG'
    'VpZ2h0');

@$core.Deprecated('Use batteryNotificationDescriptor instead')
const BatteryNotification$json = {
  '1': 'BatteryNotification',
  '2': [
    {'1': 'timestamp', '3': 2, '4': 1, '5': 13, '10': 'timestamp'},
    {'1': 'type', '3': 3, '4': 1, '5': 5, '10': 'type'},
  ],
};

/// Descriptor for `BatteryNotification`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List batteryNotificationDescriptor = $convert.base64Decode(
    'ChNCYXR0ZXJ5Tm90aWZpY2F0aW9uEhwKCXRpbWVzdGFtcBgCIAEoDVIJdGltZXN0YW1wEhIKBH'
    'R5cGUYAyABKAVSBHR5cGU=');

@$core.Deprecated('Use storageCapacityDescriptor instead')
const StorageCapacity$json = {
  '1': 'StorageCapacity',
  '2': [
    {'1': 'remaining_mb', '3': 1, '4': 1, '5': 5, '10': 'remainingMb'},
  ],
};

/// Descriptor for `StorageCapacity`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List storageCapacityDescriptor = $convert.base64Decode(
    'Cg9TdG9yYWdlQ2FwYWNpdHkSIQoMcmVtYWluaW5nX21iGAEgASgFUgtyZW1haW5pbmdNYg==');

@$core.Deprecated('Use timeDisplayDescriptor instead')
const TimeDisplay$json = {
  '1': 'TimeDisplay',
  '2': [
    {'1': 'clock', '3': 1, '4': 1, '5': 13, '10': 'clock'},
    {'1': 'date', '3': 2, '4': 1, '5': 13, '10': 'date'},
  ],
};

/// Descriptor for `TimeDisplay`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List timeDisplayDescriptor = $convert.base64Decode(
    'CgtUaW1lRGlzcGxheRIUCgVjbG9jaxgBIAEoDVIFY2xvY2sSEgoEZGF0ZRgCIAEoDVIEZGF0ZQ'
    '==');

@$core.Deprecated('Use timePreferenceDescriptor instead')
const TimePreference$json = {
  '1': 'TimePreference',
  '2': [
    {'1': 'command', '3': 1, '4': 1, '5': 13, '10': 'command'},
    {
      '1': 'profile',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.oplus.dm.TimeProfile',
      '10': 'profile'
    },
  ],
};

/// Descriptor for `TimePreference`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List timePreferenceDescriptor = $convert.base64Decode(
    'Cg5UaW1lUHJlZmVyZW5jZRIYCgdjb21tYW5kGAEgASgNUgdjb21tYW5kEi8KB3Byb2ZpbGUYBS'
    'ABKAsyFS5vcGx1cy5kbS5UaW1lUHJvZmlsZVIHcHJvZmlsZQ==');

@$core.Deprecated('Use timeProfileDescriptor instead')
const TimeProfile$json = {
  '1': 'TimeProfile',
  '2': [
    {
      '1': 'gmt',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.oplus.dm.GmtRequest',
      '10': 'gmt'
    },
    {
      '1': 'system',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.oplus.dm.SystemTime',
      '10': 'system'
    },
  ],
};

/// Descriptor for `TimeProfile`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List timeProfileDescriptor = $convert.base64Decode(
    'CgtUaW1lUHJvZmlsZRImCgNnbXQYASABKAsyFC5vcGx1cy5kbS5HbXRSZXF1ZXN0UgNnbXQSLA'
    'oGc3lzdGVtGAIgASgLMhQub3BsdXMuZG0uU3lzdGVtVGltZVIGc3lzdGVt');

@$core.Deprecated('Use gmtRequestDescriptor instead')
const GmtRequest$json = {
  '1': 'GmtRequest',
  '2': [
    {'1': 'time', '3': 1, '4': 1, '5': 13, '10': 'time'},
    {'1': 'old_time', '3': 2, '4': 1, '5': 13, '10': 'oldTime'},
  ],
};

/// Descriptor for `GmtRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List gmtRequestDescriptor = $convert.base64Decode(
    'CgpHbXRSZXF1ZXN0EhIKBHRpbWUYASABKA1SBHRpbWUSGQoIb2xkX3RpbWUYAiABKA1SB29sZF'
    'RpbWU=');

@$core.Deprecated('Use gmtResponseDescriptor instead')
const GmtResponse$json = {
  '1': 'GmtResponse',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 13, '10': 'type'},
    {'1': 'time', '3': 2, '4': 1, '5': 13, '10': 'time'},
    {'1': 'old_time', '3': 3, '4': 1, '5': 13, '10': 'oldTime'},
  ],
};

/// Descriptor for `GmtResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List gmtResponseDescriptor = $convert.base64Decode(
    'CgtHbXRSZXNwb25zZRISCgR0eXBlGAEgASgNUgR0eXBlEhIKBHRpbWUYAiABKA1SBHRpbWUSGQ'
    'oIb2xkX3RpbWUYAyABKA1SB29sZFRpbWU=');

@$core.Deprecated('Use systemTimeDescriptor instead')
const SystemTime$json = {
  '1': 'SystemTime',
  '2': [
    {'1': 'time', '3': 1, '4': 1, '5': 13, '10': 'time'},
    {'1': 'old_time', '3': 2, '4': 1, '5': 13, '10': 'oldTime'},
    {'1': 'offset_minutes', '3': 3, '4': 1, '5': 17, '10': 'offsetMinutes'},
    {'1': 'previous_minutes', '3': 4, '4': 1, '5': 17, '10': 'previousMinutes'},
    {'1': 'type', '3': 5, '4': 1, '5': 13, '10': 'type'},
    {'1': 'zone', '3': 6, '4': 1, '5': 9, '10': 'zone'},
  ],
};

/// Descriptor for `SystemTime`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List systemTimeDescriptor = $convert.base64Decode(
    'CgpTeXN0ZW1UaW1lEhIKBHRpbWUYASABKA1SBHRpbWUSGQoIb2xkX3RpbWUYAiABKA1SB29sZF'
    'RpbWUSJQoOb2Zmc2V0X21pbnV0ZXMYAyABKBFSDW9mZnNldE1pbnV0ZXMSKQoQcHJldmlvdXNf'
    'bWludXRlcxgEIAEoEVIPcHJldmlvdXNNaW51dGVzEhIKBHR5cGUYBSABKA1SBHR5cGUSEgoEem'
    '9uZRgGIAEoCVIEem9uZQ==');

@$core.Deprecated('Use zoneOffsetsDescriptor instead')
const ZoneOffsets$json = {
  '1': 'ZoneOffsets',
  '2': [
    {
      '1': 'city',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.oplus.dm.ZoneOffset',
      '10': 'city'
    },
  ],
};

/// Descriptor for `ZoneOffsets`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List zoneOffsetsDescriptor = $convert.base64Decode(
    'Cgtab25lT2Zmc2V0cxIoCgRjaXR5GAEgAygLMhQub3BsdXMuZG0uWm9uZU9mZnNldFIEY2l0eQ'
    '==');

@$core.Deprecated('Use zoneOffsetDescriptor instead')
const ZoneOffset$json = {
  '1': 'ZoneOffset',
  '2': [
    {'1': 'zone', '3': 1, '4': 1, '5': 9, '10': 'zone'},
    {'1': 'offset_seconds', '3': 2, '4': 1, '5': 5, '10': 'offsetSeconds'},
    {'1': 'transition', '3': 3, '4': 1, '5': 13, '10': 'transition'},
    {
      '1': 'transition_offset',
      '3': 4,
      '4': 1,
      '5': 5,
      '10': 'transitionOffset'
    },
    {'1': 'transition_end', '3': 5, '4': 1, '5': 13, '10': 'transitionEnd'},
  ],
};

/// Descriptor for `ZoneOffset`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List zoneOffsetDescriptor = $convert.base64Decode(
    'Cgpab25lT2Zmc2V0EhIKBHpvbmUYASABKAlSBHpvbmUSJQoOb2Zmc2V0X3NlY29uZHMYAiABKA'
    'VSDW9mZnNldFNlY29uZHMSHgoKdHJhbnNpdGlvbhgDIAEoDVIKdHJhbnNpdGlvbhIrChF0cmFu'
    'c2l0aW9uX29mZnNldBgEIAEoBVIQdHJhbnNpdGlvbk9mZnNldBIlCg50cmFuc2l0aW9uX2VuZB'
    'gFIAEoDVINdHJhbnNpdGlvbkVuZA==');

@$core.Deprecated('Use pullAppRequestDescriptor instead')
const PullAppRequest$json = {
  '1': 'PullAppRequest',
  '2': [
    {'1': 'app_name', '3': 1, '4': 2, '5': 9, '10': 'appName'},
    {'1': 'win_name', '3': 2, '4': 2, '5': 9, '10': 'winName'},
  ],
};

/// Descriptor for `PullAppRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pullAppRequestDescriptor = $convert.base64Decode(
    'Cg5QdWxsQXBwUmVxdWVzdBIZCghhcHBfbmFtZRgBIAIoCVIHYXBwTmFtZRIZCgh3aW5fbmFtZR'
    'gCIAIoCVIHd2luTmFtZQ==');

@$core.Deprecated('Use pullAppResponseDescriptor instead')
const PullAppResponse$json = {
  '1': 'PullAppResponse',
  '2': [
    {'1': 'result', '3': 1, '4': 1, '5': 5, '10': 'result'},
  ],
};

/// Descriptor for `PullAppResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pullAppResponseDescriptor = $convert
    .base64Decode('Cg9QdWxsQXBwUmVzcG9uc2USFgoGcmVzdWx0GAEgASgFUgZyZXN1bHQ=');

@$core.Deprecated('Use findDeviceDescriptor instead')
const FindDevice$json = {
  '1': 'FindDevice',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 5, '10': 'status'},
  ],
};

/// Descriptor for `FindDevice`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List findDeviceDescriptor =
    $convert.base64Decode('CgpGaW5kRGV2aWNlEhYKBnN0YXR1cxgBIAEoBVIGc3RhdHVz');

@$core.Deprecated('Use settingsItemDescriptor instead')
const SettingsItem$json = {
  '1': 'SettingsItem',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 5, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'state', '3': 3, '4': 1, '5': 5, '10': 'state'},
  ],
};

/// Descriptor for `SettingsItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List settingsItemDescriptor = $convert.base64Decode(
    'CgxTZXR0aW5nc0l0ZW0SDgoCaWQYASABKAVSAmlkEhIKBG5hbWUYAiABKAlSBG5hbWUSFAoFc3'
    'RhdGUYAyABKAVSBXN0YXRl');

@$core.Deprecated('Use settingsCenterDescriptor instead')
const SettingsCenter$json = {
  '1': 'SettingsCenter',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.oplus.dm.SettingsItem',
      '10': 'data'
    },
  ],
};

/// Descriptor for `SettingsCenter`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List settingsCenterDescriptor = $convert.base64Decode(
    'Cg5TZXR0aW5nc0NlbnRlchIqCgRkYXRhGAEgAygLMhYub3BsdXMuZG0uU2V0dGluZ3NJdGVtUg'
    'RkYXRh');

@$core.Deprecated('Use commonErrorDescriptor instead')
const CommonError$json = {
  '1': 'CommonError',
  '2': [
    {'1': 'error_code', '3': 1, '4': 1, '5': 5, '10': 'errorCode'},
  ],
};

/// Descriptor for `CommonError`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List commonErrorDescriptor = $convert.base64Decode(
    'CgtDb21tb25FcnJvchIdCgplcnJvcl9jb2RlGAEgASgFUgllcnJvckNvZGU=');
