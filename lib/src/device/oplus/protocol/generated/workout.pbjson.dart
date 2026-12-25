// This is a generated file - do not edit.
//
// Generated from workout.proto.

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

@$core.Deprecated('Use fileNameDataDescriptor instead')
const FileNameData$json = {
  '1': 'FileNameData',
  '2': [
    {'1': 'start_time', '3': 1, '4': 1, '5': 13, '10': 'startTime'},
    {'1': 'end_time', '3': 2, '4': 1, '5': 13, '10': 'endTime'},
    {'1': 'file_name', '3': 3, '4': 3, '5': 9, '10': 'fileName'},
    {'1': 'more_data', '3': 4, '4': 1, '5': 8, '10': 'moreData'},
    {'1': 'file_type', '3': 5, '4': 1, '5': 12, '10': 'fileType'},
  ],
};

/// Descriptor for `FileNameData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fileNameDataDescriptor = $convert.base64Decode(
    'CgxGaWxlTmFtZURhdGESHQoKc3RhcnRfdGltZRgBIAEoDVIJc3RhcnRUaW1lEhkKCGVuZF90aW'
    '1lGAIgASgNUgdlbmRUaW1lEhsKCWZpbGVfbmFtZRgDIAMoCVIIZmlsZU5hbWUSGwoJbW9yZV9k'
    'YXRhGAQgASgIUghtb3JlRGF0YRIbCglmaWxlX3R5cGUYBSABKAxSCGZpbGVUeXBl');

@$core.Deprecated('Use stringRequestDescriptor instead')
const StringRequest$json = {
  '1': 'StringRequest',
  '2': [
    {'1': 'value', '3': 1, '4': 1, '5': 9, '10': 'value'},
  ],
};

/// Descriptor for `StringRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List stringRequestDescriptor = $convert
    .base64Decode('Cg1TdHJpbmdSZXF1ZXN0EhQKBXZhbHVlGAEgASgJUgV2YWx1ZQ==');

@$core.Deprecated('Use fileRequestDescriptor instead')
const FileRequest$json = {
  '1': 'FileRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'uri', '3': 2, '4': 1, '5': 9, '10': 'uri'},
    {'1': 'service_id', '3': 3, '4': 1, '5': 13, '10': 'serviceId'},
  ],
};

/// Descriptor for `FileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fileRequestDescriptor = $convert.base64Decode(
    'CgtGaWxlUmVxdWVzdBISCgRuYW1lGAEgASgJUgRuYW1lEhAKA3VyaRgCIAEoCVIDdXJpEh0KCn'
    'NlcnZpY2VfaWQYAyABKA1SCXNlcnZpY2VJZA==');

@$core.Deprecated('Use packetIndexDataDescriptor instead')
const PacketIndexData$json = {
  '1': 'PacketIndexData',
  '2': [
    {'1': 'pack_total', '3': 1, '4': 1, '5': 13, '10': 'packTotal'},
    {'1': 'start_timestamp', '3': 2, '4': 1, '5': 13, '10': 'startTimestamp'},
    {'1': 'max_day_cnt', '3': 3, '4': 1, '5': 13, '10': 'maxDayCnt'},
    {'1': 'session_id', '3': 4, '4': 1, '5': 9, '10': 'sessionId'},
  ],
};

/// Descriptor for `PacketIndexData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List packetIndexDataDescriptor = $convert.base64Decode(
    'Cg9QYWNrZXRJbmRleERhdGESHQoKcGFja190b3RhbBgBIAEoDVIJcGFja1RvdGFsEicKD3N0YX'
    'J0X3RpbWVzdGFtcBgCIAEoDVIOc3RhcnRUaW1lc3RhbXASHgoLbWF4X2RheV9jbnQYAyABKA1S'
    'CW1heERheUNudBIdCgpzZXNzaW9uX2lkGAQgASgJUglzZXNzaW9uSWQ=');

@$core.Deprecated('Use packetDataRequestDescriptor instead')
const PacketDataRequest$json = {
  '1': 'PacketDataRequest',
  '2': [
    {'1': 'index', '3': 1, '4': 1, '5': 13, '10': 'index'},
    {'1': 'start_timestamp', '3': 2, '4': 1, '5': 13, '10': 'startTimestamp'},
    {'1': 'session_id', '3': 3, '4': 1, '5': 9, '10': 'sessionId'},
  ],
};

/// Descriptor for `PacketDataRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List packetDataRequestDescriptor = $convert.base64Decode(
    'ChFQYWNrZXREYXRhUmVxdWVzdBIUCgVpbmRleBgBIAEoDVIFaW5kZXgSJwoPc3RhcnRfdGltZX'
    'N0YW1wGAIgASgNUg5zdGFydFRpbWVzdGFtcBIdCgpzZXNzaW9uX2lkGAMgASgJUglzZXNzaW9u'
    'SWQ=');

@$core.Deprecated('Use recoveryPageDescriptor instead')
const RecoveryPage$json = {
  '1': 'RecoveryPage',
  '2': [
    {'1': 'index', '3': 1, '4': 1, '5': 13, '10': 'index'},
    {'1': 'start_time', '3': 2, '4': 1, '5': 13, '10': 'startTime'},
    {
      '1': 'data',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.oplus.workout.RecoveryHeartRate',
      '10': 'data'
    },
  ],
};

/// Descriptor for `RecoveryPage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recoveryPageDescriptor = $convert.base64Decode(
    'CgxSZWNvdmVyeVBhZ2USFAoFaW5kZXgYASABKA1SBWluZGV4Eh0KCnN0YXJ0X3RpbWUYAiABKA'
    '1SCXN0YXJ0VGltZRI0CgRkYXRhGAMgAygLMiAub3BsdXMud29ya291dC5SZWNvdmVyeUhlYXJ0'
    'UmF0ZVIEZGF0YQ==');

@$core.Deprecated('Use workoutDescriptor instead')
const Workout$json = {
  '1': 'Workout',
  '2': [
    {
      '1': 'report',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.oplus.workout.SportRecordReport',
      '10': 'report'
    },
    {
      '1': 'samples',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.oplus.workout.RealtimeDataItem',
      '10': 'samples'
    },
    {
      '1': 'route',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.oplus.workout.GpsDataItem',
      '10': 'route'
    },
    {'1': 'extra', '3': 4, '4': 1, '5': 12, '10': 'extra'},
  ],
};

/// Descriptor for `Workout`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List workoutDescriptor = $convert.base64Decode(
    'CgdXb3Jrb3V0EjgKBnJlcG9ydBgBIAEoCzIgLm9wbHVzLndvcmtvdXQuU3BvcnRSZWNvcmRSZX'
    'BvcnRSBnJlcG9ydBI5CgdzYW1wbGVzGAIgAygLMh8ub3BsdXMud29ya291dC5SZWFsdGltZURh'
    'dGFJdGVtUgdzYW1wbGVzEjAKBXJvdXRlGAMgAygLMhoub3BsdXMud29ya291dC5HcHNEYXRhSX'
    'RlbVIFcm91dGUSFAoFZXh0cmEYBCABKAxSBWV4dHJh');

@$core.Deprecated('Use sportRecordReportDescriptor instead')
const SportRecordReport$json = {
  '1': 'SportRecordReport',
  '2': [
    {'1': 'sport_id', '3': 1, '4': 1, '5': 9, '10': 'sportId'},
    {'1': 'sport_type', '3': 2, '4': 1, '5': 13, '10': 'sportType'},
    {'1': 'sport_name', '3': 3, '4': 1, '5': 9, '10': 'sportName'},
    {'1': 'start_time', '3': 4, '4': 1, '5': 13, '10': 'startTime'},
    {'1': 'end_time', '3': 5, '4': 1, '5': 13, '10': 'endTime'},
    {'1': 'total_steps', '3': 6, '4': 1, '5': 13, '10': 'totalSteps'},
    {'1': 'total_distance', '3': 7, '4': 1, '5': 13, '10': 'totalDistance'},
    {'1': 'total_time', '3': 8, '4': 1, '5': 13, '10': 'totalTime'},
    {'1': 'total_calories', '3': 9, '4': 1, '5': 13, '10': 'totalCalories'},
    {'1': 'total_height', '3': 10, '4': 1, '5': 13, '10': 'totalHeight'},
    {'1': 'avg_heart_rate', '3': 11, '4': 1, '5': 13, '10': 'avgHeartRate'},
    {'1': 'avg_speed', '3': 12, '4': 1, '5': 13, '10': 'avgSpeed'},
    {'1': 'max_speed', '3': 13, '4': 1, '5': 13, '10': 'maxSpeed'},
    {'1': 'avg_frequency', '3': 14, '4': 1, '5': 13, '10': 'avgFrequency'},
    {'1': 'achieve_percent', '3': 15, '4': 1, '5': 13, '10': 'achievePercent'},
    {'1': 'time_zone', '3': 16, '4': 1, '5': 9, '10': 'timeZone'},
    {'1': 'extra', '3': 17, '4': 1, '5': 9, '10': 'extra'},
  ],
};

/// Descriptor for `SportRecordReport`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sportRecordReportDescriptor = $convert.base64Decode(
    'ChFTcG9ydFJlY29yZFJlcG9ydBIZCghzcG9ydF9pZBgBIAEoCVIHc3BvcnRJZBIdCgpzcG9ydF'
    '90eXBlGAIgASgNUglzcG9ydFR5cGUSHQoKc3BvcnRfbmFtZRgDIAEoCVIJc3BvcnROYW1lEh0K'
    'CnN0YXJ0X3RpbWUYBCABKA1SCXN0YXJ0VGltZRIZCghlbmRfdGltZRgFIAEoDVIHZW5kVGltZR'
    'IfCgt0b3RhbF9zdGVwcxgGIAEoDVIKdG90YWxTdGVwcxIlCg50b3RhbF9kaXN0YW5jZRgHIAEo'
    'DVINdG90YWxEaXN0YW5jZRIdCgp0b3RhbF90aW1lGAggASgNUgl0b3RhbFRpbWUSJQoOdG90YW'
    'xfY2Fsb3JpZXMYCSABKA1SDXRvdGFsQ2Fsb3JpZXMSIQoMdG90YWxfaGVpZ2h0GAogASgNUgt0'
    'b3RhbEhlaWdodBIkCg5hdmdfaGVhcnRfcmF0ZRgLIAEoDVIMYXZnSGVhcnRSYXRlEhsKCWF2Z1'
    '9zcGVlZBgMIAEoDVIIYXZnU3BlZWQSGwoJbWF4X3NwZWVkGA0gASgNUghtYXhTcGVlZBIjCg1h'
    'dmdfZnJlcXVlbmN5GA4gASgNUgxhdmdGcmVxdWVuY3kSJwoPYWNoaWV2ZV9wZXJjZW50GA8gAS'
    'gNUg5hY2hpZXZlUGVyY2VudBIbCgl0aW1lX3pvbmUYECABKAlSCHRpbWVab25lEhQKBWV4dHJh'
    'GBEgASgJUgVleHRyYQ==');

@$core.Deprecated('Use realtimeDataItemDescriptor instead')
const RealtimeDataItem$json = {
  '1': 'RealtimeDataItem',
  '2': [
    {'1': 'time_stamp', '3': 1, '4': 1, '5': 13, '10': 'timeStamp'},
    {'1': 'pace', '3': 2, '4': 1, '5': 13, '10': 'pace'},
    {'1': 'heart_rate', '3': 3, '4': 1, '5': 13, '10': 'heartRate'},
    {'1': 'frequency', '3': 4, '4': 1, '5': 13, '10': 'frequency'},
    {'1': 'elevation', '3': 5, '4': 1, '5': 5, '10': 'elevation'},
    {'1': 'state', '3': 6, '4': 1, '5': 13, '10': 'state'},
    {'1': 'distance', '3': 7, '4': 1, '5': 13, '10': 'distance'},
    {'1': 'stamina', '3': 8, '4': 1, '5': 13, '10': 'stamina'},
    {'1': 'stride', '3': 9, '4': 1, '5': 13, '10': 'stride'},
  ],
};

/// Descriptor for `RealtimeDataItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List realtimeDataItemDescriptor = $convert.base64Decode(
    'ChBSZWFsdGltZURhdGFJdGVtEh0KCnRpbWVfc3RhbXAYASABKA1SCXRpbWVTdGFtcBISCgRwYW'
    'NlGAIgASgNUgRwYWNlEh0KCmhlYXJ0X3JhdGUYAyABKA1SCWhlYXJ0UmF0ZRIcCglmcmVxdWVu'
    'Y3kYBCABKA1SCWZyZXF1ZW5jeRIcCgllbGV2YXRpb24YBSABKAVSCWVsZXZhdGlvbhIUCgVzdG'
    'F0ZRgGIAEoDVIFc3RhdGUSGgoIZGlzdGFuY2UYByABKA1SCGRpc3RhbmNlEhgKB3N0YW1pbmEY'
    'CCABKA1SB3N0YW1pbmESFgoGc3RyaWRlGAkgASgNUgZzdHJpZGU=');

@$core.Deprecated('Use gpsDataItemDescriptor instead')
const GpsDataItem$json = {
  '1': 'GpsDataItem',
  '2': [
    {'1': 'time_stamp', '3': 1, '4': 1, '5': 13, '10': 'timeStamp'},
    {'1': 'latitude', '3': 2, '4': 1, '5': 1, '10': 'latitude'},
    {'1': 'longitude', '3': 3, '4': 1, '5': 1, '10': 'longitude'},
    {'1': 'speed', '3': 4, '4': 1, '5': 13, '10': 'speed'},
    {'1': 'state', '3': 5, '4': 1, '5': 13, '10': 'state'},
    {'1': 'cog', '3': 6, '4': 1, '5': 13, '10': 'cog'},
  ],
};

/// Descriptor for `GpsDataItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List gpsDataItemDescriptor = $convert.base64Decode(
    'CgtHcHNEYXRhSXRlbRIdCgp0aW1lX3N0YW1wGAEgASgNUgl0aW1lU3RhbXASGgoIbGF0aXR1ZG'
    'UYAiABKAFSCGxhdGl0dWRlEhwKCWxvbmdpdHVkZRgDIAEoAVIJbG9uZ2l0dWRlEhQKBXNwZWVk'
    'GAQgASgNUgVzcGVlZBIUCgVzdGF0ZRgFIAEoDVIFc3RhdGUSEAoDY29nGAYgASgNUgNjb2c=');

@$core.Deprecated('Use recoveryHeartRateDescriptor instead')
const RecoveryHeartRate$json = {
  '1': 'RecoveryHeartRate',
  '2': [
    {'1': 'sport_type', '3': 1, '4': 1, '5': 5, '10': 'sportType'},
    {
      '1': 'sports_start_time',
      '3': 2,
      '4': 1,
      '5': 13,
      '10': 'sportsStartTime'
    },
    {'1': 'sports_end_time', '3': 3, '4': 1, '5': 13, '10': 'sportsEndTime'},
    {'1': 'start_time', '3': 4, '4': 1, '5': 13, '10': 'startTime'},
    {'1': 'heart_rate', '3': 5, '4': 1, '5': 12, '10': 'heartRate'},
    {'1': 'offset', '3': 6, '4': 3, '5': 13, '10': 'offset'},
  ],
};

/// Descriptor for `RecoveryHeartRate`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recoveryHeartRateDescriptor = $convert.base64Decode(
    'ChFSZWNvdmVyeUhlYXJ0UmF0ZRIdCgpzcG9ydF90eXBlGAEgASgFUglzcG9ydFR5cGUSKgoRc3'
    'BvcnRzX3N0YXJ0X3RpbWUYAiABKA1SD3Nwb3J0c1N0YXJ0VGltZRImCg9zcG9ydHNfZW5kX3Rp'
    'bWUYAyABKA1SDXNwb3J0c0VuZFRpbWUSHQoKc3RhcnRfdGltZRgEIAEoDVIJc3RhcnRUaW1lEh'
    '0KCmhlYXJ0X3JhdGUYBSABKAxSCWhlYXJ0UmF0ZRIWCgZvZmZzZXQYBiADKA1SBm9mZnNldA==');

@$core.Deprecated('Use sportRecordResponseDescriptor instead')
const SportRecordResponse$json = {
  '1': 'SportRecordResponse',
  '2': [
    {'1': 'sport_id', '3': 1, '4': 1, '5': 9, '10': 'sportId'},
    {'1': 'sport_id_status', '3': 2, '4': 1, '5': 13, '10': 'sportIdStatus'},
  ],
};

/// Descriptor for `SportRecordResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sportRecordResponseDescriptor = $convert.base64Decode(
    'ChNTcG9ydFJlY29yZFJlc3BvbnNlEhkKCHNwb3J0X2lkGAEgASgJUgdzcG9ydElkEiYKD3Nwb3'
    'J0X2lkX3N0YXR1cxgCIAEoDVINc3BvcnRJZFN0YXR1cw==');

@$core.Deprecated('Use sportRecordForIWatchDescriptor instead')
const SportRecordForIWatch$json = {
  '1': 'SportRecordForIWatch',
  '2': [
    {
      '1': 'report',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.oplus.workout.SportRecordReport',
      '10': 'report'
    },
    {
      '1': 'detail_data',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.oplus.workout.SportRecordDetailData',
      '10': 'detailData'
    },
    {
      '1': 'gps_data',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.oplus.workout.SportRecordGpsData',
      '10': 'gpsData'
    },
  ],
};

/// Descriptor for `SportRecordForIWatch`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sportRecordForIWatchDescriptor = $convert.base64Decode(
    'ChRTcG9ydFJlY29yZEZvcklXYXRjaBI4CgZyZXBvcnQYASABKAsyIC5vcGx1cy53b3Jrb3V0Ll'
    'Nwb3J0UmVjb3JkUmVwb3J0UgZyZXBvcnQSRQoLZGV0YWlsX2RhdGEYAiABKAsyJC5vcGx1cy53'
    'b3Jrb3V0LlNwb3J0UmVjb3JkRGV0YWlsRGF0YVIKZGV0YWlsRGF0YRI8CghncHNfZGF0YRgDIA'
    'EoCzIhLm9wbHVzLndvcmtvdXQuU3BvcnRSZWNvcmRHcHNEYXRhUgdncHNEYXRh');

@$core.Deprecated('Use sportRecordDetailDataDescriptor instead')
const SportRecordDetailData$json = {
  '1': 'SportRecordDetailData',
  '2': [
    {
      '1': 'timestamp',
      '3': 1,
      '4': 3,
      '5': 4,
      '8': {'2': true},
      '10': 'timestamp',
    },
    {
      '1': 'state',
      '3': 2,
      '4': 3,
      '5': 13,
      '8': {'2': true},
      '10': 'state',
    },
    {
      '1': 'pace',
      '3': 3,
      '4': 3,
      '5': 13,
      '8': {'2': true},
      '10': 'pace',
    },
    {
      '1': 'heart_rate',
      '3': 4,
      '4': 3,
      '5': 13,
      '8': {'2': true},
      '10': 'heartRate',
    },
    {
      '1': 'frequency',
      '3': 5,
      '4': 3,
      '5': 13,
      '8': {'2': true},
      '10': 'frequency',
    },
    {
      '1': 'elevation',
      '3': 6,
      '4': 3,
      '5': 5,
      '8': {'2': true},
      '10': 'elevation',
    },
    {
      '1': 'distance',
      '3': 7,
      '4': 3,
      '5': 13,
      '8': {'2': true},
      '10': 'distance',
    },
    {
      '1': 'stride',
      '3': 8,
      '4': 3,
      '5': 13,
      '8': {'2': true},
      '10': 'stride',
    },
  ],
};

/// Descriptor for `SportRecordDetailData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sportRecordDetailDataDescriptor = $convert.base64Decode(
    'ChVTcG9ydFJlY29yZERldGFpbERhdGESIAoJdGltZXN0YW1wGAEgAygEQgIQAVIJdGltZXN0YW'
    '1wEhgKBXN0YXRlGAIgAygNQgIQAVIFc3RhdGUSFgoEcGFjZRgDIAMoDUICEAFSBHBhY2USIQoK'
    'aGVhcnRfcmF0ZRgEIAMoDUICEAFSCWhlYXJ0UmF0ZRIgCglmcmVxdWVuY3kYBSADKA1CAhABUg'
    'lmcmVxdWVuY3kSIAoJZWxldmF0aW9uGAYgAygFQgIQAVIJZWxldmF0aW9uEh4KCGRpc3RhbmNl'
    'GAcgAygNQgIQAVIIZGlzdGFuY2USGgoGc3RyaWRlGAggAygNQgIQAVIGc3RyaWRl');

@$core.Deprecated('Use sportRecordGpsDataDescriptor instead')
const SportRecordGpsData$json = {
  '1': 'SportRecordGpsData',
  '2': [
    {
      '1': 'timestamp',
      '3': 1,
      '4': 3,
      '5': 4,
      '8': {'2': true},
      '10': 'timestamp',
    },
    {
      '1': 'latitude',
      '3': 2,
      '4': 3,
      '5': 5,
      '8': {'2': true},
      '10': 'latitude',
    },
    {
      '1': 'longitude',
      '3': 3,
      '4': 3,
      '5': 5,
      '8': {'2': true},
      '10': 'longitude',
    },
    {
      '1': 'state',
      '3': 4,
      '4': 3,
      '5': 13,
      '8': {'2': true},
      '10': 'state',
    },
    {
      '1': 'speed',
      '3': 5,
      '4': 3,
      '5': 2,
      '8': {'2': true},
      '10': 'speed',
    },
  ],
};

/// Descriptor for `SportRecordGpsData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sportRecordGpsDataDescriptor = $convert.base64Decode(
    'ChJTcG9ydFJlY29yZEdwc0RhdGESIAoJdGltZXN0YW1wGAEgAygEQgIQAVIJdGltZXN0YW1wEh'
    '4KCGxhdGl0dWRlGAIgAygFQgIQAVIIbGF0aXR1ZGUSIAoJbG9uZ2l0dWRlGAMgAygFQgIQAVIJ'
    'bG9uZ2l0dWRlEhgKBXN0YXRlGAQgAygNQgIQAVIFc3RhdGUSGAoFc3BlZWQYBSADKAJCAhABUg'
    'VzcGVlZA==');
