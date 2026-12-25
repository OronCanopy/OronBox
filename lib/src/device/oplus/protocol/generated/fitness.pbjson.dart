// This is a generated file - do not edit.
//
// Generated from fitness.proto.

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

@$core.Deprecated('Use timeRangeRequestDescriptor instead')
const TimeRangeRequest$json = {
  '1': 'TimeRangeRequest',
  '2': [
    {'1': 'start_timestamp', '3': 1, '4': 1, '5': 13, '10': 'startTimestamp'},
    {'1': 'end_timestamp', '3': 2, '4': 1, '5': 13, '10': 'endTimestamp'},
    {'1': 'support_tlv', '3': 3, '4': 1, '5': 13, '10': 'supportTlv'},
  ],
};

/// Descriptor for `TimeRangeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List timeRangeRequestDescriptor = $convert.base64Decode(
    'ChBUaW1lUmFuZ2VSZXF1ZXN0EicKD3N0YXJ0X3RpbWVzdGFtcBgBIAEoDVIOc3RhcnRUaW1lc3'
    'RhbXASIwoNZW5kX3RpbWVzdGFtcBgCIAEoDVIMZW5kVGltZXN0YW1wEh8KC3N1cHBvcnRfdGx2'
    'GAMgASgNUgpzdXBwb3J0VGx2');

@$core.Deprecated('Use timeItemDescriptor instead')
const TimeItem$json = {
  '1': 'TimeItem',
  '2': [
    {'1': 'data_type', '3': 1, '4': 1, '5': 13, '10': 'dataType'},
    {'1': 'timestamp', '3': 2, '4': 1, '5': 13, '10': 'timestamp'},
  ],
};

/// Descriptor for `TimeItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List timeItemDescriptor = $convert.base64Decode(
    'CghUaW1lSXRlbRIbCglkYXRhX3R5cGUYASABKA1SCGRhdGFUeXBlEhwKCXRpbWVzdGFtcBgCIA'
    'EoDVIJdGltZXN0YW1w');

@$core.Deprecated('Use timeListDescriptor instead')
const TimeList$json = {
  '1': 'TimeList',
  '2': [
    {
      '1': 'items',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.oplus.fitness.TimeItem',
      '10': 'items'
    },
  ],
};

/// Descriptor for `TimeList`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List timeListDescriptor = $convert.base64Decode(
    'CghUaW1lTGlzdBItCgVpdGVtcxgBIAMoCzIXLm9wbHVzLmZpdG5lc3MuVGltZUl0ZW1SBWl0ZW'
    '1z');

@$core.Deprecated('Use fitnessPageDescriptor instead')
const FitnessPage$json = {
  '1': 'FitnessPage',
  '2': [
    {'1': 'more', '3': 1, '4': 1, '5': 8, '10': 'more'},
    {'1': 'start_time', '3': 2, '4': 1, '5': 13, '10': 'startTime'},
    {'1': 'end_time', '3': 3, '4': 1, '5': 13, '10': 'endTime'},
    {'1': 'data', '3': 4, '4': 3, '5': 12, '10': 'data'},
  ],
};

/// Descriptor for `FitnessPage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fitnessPageDescriptor = $convert.base64Decode(
    'CgtGaXRuZXNzUGFnZRISCgRtb3JlGAEgASgIUgRtb3JlEh0KCnN0YXJ0X3RpbWUYAiABKA1SCX'
    'N0YXJ0VGltZRIZCghlbmRfdGltZRgDIAEoDVIHZW5kVGltZRISCgRkYXRhGAQgAygMUgRkYXRh');

@$core.Deprecated('Use activityItemDescriptor instead')
const ActivityItem$json = {
  '1': 'ActivityItem',
  '2': [
    {'1': 'time_offset', '3': 1, '4': 1, '5': 13, '10': 'timeOffset'},
    {'1': 'minute_calorie', '3': 2, '4': 1, '5': 13, '10': 'minuteCalorie'},
    {'1': 'minute_distance', '3': 3, '4': 1, '5': 13, '10': 'minuteDistance'},
    {'1': 'minute_height', '3': 4, '4': 1, '5': 13, '10': 'minuteHeight'},
    {
      '1': 'minute_sport_type',
      '3': 5,
      '4': 1,
      '5': 13,
      '10': 'minuteSportType'
    },
    {'1': 'minute_exercise', '3': 6, '4': 1, '5': 13, '10': 'minuteExercise'},
    {'1': 'minute_step', '3': 7, '4': 1, '5': 13, '10': 'minuteStep'},
    {'1': 'sedentary_state', '3': 8, '4': 1, '5': 13, '10': 'sedentaryState'},
    {'1': 'exercise_amount', '3': 9, '4': 1, '5': 13, '10': 'exerciseAmount'},
  ],
};

/// Descriptor for `ActivityItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List activityItemDescriptor = $convert.base64Decode(
    'CgxBY3Rpdml0eUl0ZW0SHwoLdGltZV9vZmZzZXQYASABKA1SCnRpbWVPZmZzZXQSJQoObWludX'
    'RlX2NhbG9yaWUYAiABKA1SDW1pbnV0ZUNhbG9yaWUSJwoPbWludXRlX2Rpc3RhbmNlGAMgASgN'
    'Ug5taW51dGVEaXN0YW5jZRIjCg1taW51dGVfaGVpZ2h0GAQgASgNUgxtaW51dGVIZWlnaHQSKg'
    'oRbWludXRlX3Nwb3J0X3R5cGUYBSABKA1SD21pbnV0ZVNwb3J0VHlwZRInCg9taW51dGVfZXhl'
    'cmNpc2UYBiABKA1SDm1pbnV0ZUV4ZXJjaXNlEh8KC21pbnV0ZV9zdGVwGAcgASgNUgptaW51dG'
    'VTdGVwEicKD3NlZGVudGFyeV9zdGF0ZRgIIAEoDVIOc2VkZW50YXJ5U3RhdGUSJwoPZXhlcmNp'
    'c2VfYW1vdW50GAkgASgNUg5leGVyY2lzZUFtb3VudA==');

@$core.Deprecated('Use heartRateItemDescriptor instead')
const HeartRateItem$json = {
  '1': 'HeartRateItem',
  '2': [
    {'1': 'time_offset', '3': 1, '4': 1, '5': 13, '10': 'timeOffset'},
    {'1': 'heart_rate', '3': 2, '4': 1, '5': 13, '10': 'heartRate'},
    {'1': 'reliability', '3': 3, '4': 1, '5': 13, '10': 'reliability'},
    {'1': 'type', '3': 4, '4': 1, '5': 13, '10': 'type'},
  ],
};

/// Descriptor for `HeartRateItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List heartRateItemDescriptor = $convert.base64Decode(
    'Cg1IZWFydFJhdGVJdGVtEh8KC3RpbWVfb2Zmc2V0GAEgASgNUgp0aW1lT2Zmc2V0Eh0KCmhlYX'
    'J0X3JhdGUYAiABKA1SCWhlYXJ0UmF0ZRIgCgtyZWxpYWJpbGl0eRgDIAEoDVILcmVsaWFiaWxp'
    'dHkSEgoEdHlwZRgEIAEoDVIEdHlwZQ==');

@$core.Deprecated('Use sleepDataItemV2Descriptor instead')
const SleepDataItemV2$json = {
  '1': 'SleepDataItemV2',
  '2': [
    {'1': 'time_offset', '3': 1, '4': 1, '5': 13, '10': 'timeOffset'},
    {'1': 'state', '3': 2, '4': 1, '5': 13, '10': 'state'},
  ],
};

/// Descriptor for `SleepDataItemV2`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sleepDataItemV2Descriptor = $convert.base64Decode(
    'Cg9TbGVlcERhdGFJdGVtVjISHwoLdGltZV9vZmZzZXQYASABKA1SCnRpbWVPZmZzZXQSFAoFc3'
    'RhdGUYAiABKA1SBXN0YXRl');

@$core.Deprecated('Use spo2ItemDataV2Descriptor instead')
const Spo2ItemDataV2$json = {
  '1': 'Spo2ItemDataV2',
  '2': [
    {'1': 'minute_offset', '3': 1, '4': 1, '5': 13, '10': 'minuteOffset'},
    {
      '1': 'type_second_offset',
      '3': 2,
      '4': 1,
      '5': 12,
      '10': 'typeSecondOffset'
    },
    {'1': 'spo2_rd', '3': 3, '4': 1, '5': 12, '10': 'spo2Rd'},
  ],
};

/// Descriptor for `Spo2ItemDataV2`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List spo2ItemDataV2Descriptor = $convert.base64Decode(
    'Cg5TcG8ySXRlbURhdGFWMhIjCg1taW51dGVfb2Zmc2V0GAEgASgNUgxtaW51dGVPZmZzZXQSLA'
    'oSdHlwZV9zZWNvbmRfb2Zmc2V0GAIgASgMUhB0eXBlU2Vjb25kT2Zmc2V0EhcKB3NwbzJfcmQY'
    'AyABKAxSBnNwbzJSZA==');

@$core.Deprecated('Use sportStatDataV2Descriptor instead')
const SportStatDataV2$json = {
  '1': 'SportStatDataV2',
  '2': [
    {'1': 'timestamp', '3': 1, '4': 1, '5': 13, '10': 'timestamp'},
    {'1': 'total_calorie', '3': 2, '4': 1, '5': 13, '10': 'totalCalorie'},
    {'1': 'total_step', '3': 3, '4': 1, '5': 13, '10': 'totalStep'},
    {'1': 'total_distance', '3': 4, '4': 1, '5': 13, '10': 'totalDistance'},
    {'1': 'total_floor', '3': 5, '4': 1, '5': 13, '10': 'totalFloor'},
    {'1': 'total_exercise', '3': 6, '4': 1, '5': 13, '10': 'totalExercise'},
    {'1': 'activity_count', '3': 7, '4': 1, '5': 13, '10': 'activityCount'},
    {'1': 'static_calorie', '3': 8, '4': 1, '5': 13, '10': 'staticCalorie'},
    {'1': 'sedentary_count', '3': 9, '4': 1, '5': 13, '10': 'sedentaryCount'},
    {'1': 'sedentary_time', '3': 10, '4': 1, '5': 13, '10': 'sedentaryTime'},
    {
      '1': 'total_amount_of_exercise',
      '3': 11,
      '4': 1,
      '5': 13,
      '10': 'totalAmountOfExercise'
    },
    {
      '1': 'total_fragmented_workout_count',
      '3': 17,
      '4': 1,
      '5': 13,
      '10': 'totalFragmentedWorkoutCount'
    },
  ],
};

/// Descriptor for `SportStatDataV2`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sportStatDataV2Descriptor = $convert.base64Decode(
    'Cg9TcG9ydFN0YXREYXRhVjISHAoJdGltZXN0YW1wGAEgASgNUgl0aW1lc3RhbXASIwoNdG90YW'
    'xfY2Fsb3JpZRgCIAEoDVIMdG90YWxDYWxvcmllEh0KCnRvdGFsX3N0ZXAYAyABKA1SCXRvdGFs'
    'U3RlcBIlCg50b3RhbF9kaXN0YW5jZRgEIAEoDVINdG90YWxEaXN0YW5jZRIfCgt0b3RhbF9mbG'
    '9vchgFIAEoDVIKdG90YWxGbG9vchIlCg50b3RhbF9leGVyY2lzZRgGIAEoDVINdG90YWxFeGVy'
    'Y2lzZRIlCg5hY3Rpdml0eV9jb3VudBgHIAEoDVINYWN0aXZpdHlDb3VudBIlCg5zdGF0aWNfY2'
    'Fsb3JpZRgIIAEoDVINc3RhdGljQ2Fsb3JpZRInCg9zZWRlbnRhcnlfY291bnQYCSABKA1SDnNl'
    'ZGVudGFyeUNvdW50EiUKDnNlZGVudGFyeV90aW1lGAogASgNUg1zZWRlbnRhcnlUaW1lEjcKGH'
    'RvdGFsX2Ftb3VudF9vZl9leGVyY2lzZRgLIAEoDVIVdG90YWxBbW91bnRPZkV4ZXJjaXNlEkMK'
    'HnRvdGFsX2ZyYWdtZW50ZWRfd29ya291dF9jb3VudBgRIAEoDVIbdG90YWxGcmFnbWVudGVkV2'
    '9ya291dENvdW50');

@$core.Deprecated('Use heartRateStatDescriptor instead')
const HeartRateStat$json = {
  '1': 'HeartRateStat',
  '2': [
    {'1': 'timestamp', '3': 1, '4': 1, '5': 13, '10': 'timestamp'},
    {
      '1': 'avg_walk_heart_rate',
      '3': 2,
      '4': 1,
      '5': 13,
      '10': 'avgWalkHeartRate'
    },
    {'1': 'rest_heart_rate', '3': 3, '4': 1, '5': 13, '10': 'restHeartRate'},
    {'1': 'sleep_heart_rate', '3': 4, '4': 1, '5': 13, '10': 'sleepHeartRate'},
  ],
};

/// Descriptor for `HeartRateStat`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List heartRateStatDescriptor = $convert.base64Decode(
    'Cg1IZWFydFJhdGVTdGF0EhwKCXRpbWVzdGFtcBgBIAEoDVIJdGltZXN0YW1wEi0KE2F2Z193YW'
    'xrX2hlYXJ0X3JhdGUYAiABKA1SEGF2Z1dhbGtIZWFydFJhdGUSJgoPcmVzdF9oZWFydF9yYXRl'
    'GAMgASgNUg1yZXN0SGVhcnRSYXRlEigKEHNsZWVwX2hlYXJ0X3JhdGUYBCABKA1SDnNsZWVwSG'
    'VhcnRSYXRl');

@$core.Deprecated('Use physicalMentalHealthDataItemDescriptor instead')
const PhysicalMentalHealthDataItem$json = {
  '1': 'PhysicalMentalHealthDataItem',
  '2': [
    {'1': 'minute_offset', '3': 1, '4': 1, '5': 13, '10': 'minuteOffset'},
    {'1': 'type', '3': 2, '4': 1, '5': 13, '10': 'type'},
    {'1': 'hrv', '3': 3, '4': 1, '5': 13, '10': 'hrv'},
    {'1': 'stress_value', '3': 4, '4': 1, '5': 13, '10': 'stressValue'},
    {'1': 'stress_state', '3': 5, '4': 1, '5': 13, '10': 'stressState'},
  ],
};

/// Descriptor for `PhysicalMentalHealthDataItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List physicalMentalHealthDataItemDescriptor = $convert.base64Decode(
    'ChxQaHlzaWNhbE1lbnRhbEhlYWx0aERhdGFJdGVtEiMKDW1pbnV0ZV9vZmZzZXQYASABKA1SDG'
    '1pbnV0ZU9mZnNldBISCgR0eXBlGAIgASgNUgR0eXBlEhAKA2hydhgDIAEoDVIDaHJ2EiEKDHN0'
    'cmVzc192YWx1ZRgEIAEoDVILc3RyZXNzVmFsdWUSIQoMc3RyZXNzX3N0YXRlGAUgASgNUgtzdH'
    'Jlc3NTdGF0ZQ==');

@$core.Deprecated('Use physicalMentalHealthIndexDataItmeDescriptor instead')
const PhysicalMentalHealthIndexDataItme$json = {
  '1': 'PhysicalMentalHealthIndexDataItme',
  '2': [
    {'1': 'day_start_time', '3': 1, '4': 1, '5': 13, '10': 'dayStartTime'},
    {'1': 'avg_hrv', '3': 2, '4': 1, '5': 13, '10': 'avgHrv'},
    {'1': 'avg_stress_value', '3': 3, '4': 1, '5': 13, '10': 'avgStressValue'},
    {'1': 'avg_stress_state', '3': 4, '4': 1, '5': 13, '10': 'avgStressState'},
    {'1': 'achievement_data', '3': 5, '4': 1, '5': 12, '10': 'achievementData'},
  ],
};

/// Descriptor for `PhysicalMentalHealthIndexDataItme`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List physicalMentalHealthIndexDataItmeDescriptor = $convert.base64Decode(
    'CiFQaHlzaWNhbE1lbnRhbEhlYWx0aEluZGV4RGF0YUl0bWUSJAoOZGF5X3N0YXJ0X3RpbWUYAS'
    'ABKA1SDGRheVN0YXJ0VGltZRIXCgdhdmdfaHJ2GAIgASgNUgZhdmdIcnYSKAoQYXZnX3N0cmVz'
    'c192YWx1ZRgDIAEoDVIOYXZnU3RyZXNzVmFsdWUSKAoQYXZnX3N0cmVzc19zdGF0ZRgEIAEoDV'
    'IOYXZnU3RyZXNzU3RhdGUSKQoQYWNoaWV2ZW1lbnRfZGF0YRgFIAEoDFIPYWNoaWV2ZW1lbnRE'
    'YXRh');

@$core.Deprecated('Use breatheRateDetailDataDescriptor instead')
const BreatheRateDetailData$json = {
  '1': 'BreatheRateDetailData',
  '2': [
    {'1': 'minute_offset', '3': 1, '4': 1, '5': 13, '10': 'minuteOffset'},
    {'1': 'breathe_data', '3': 2, '4': 1, '5': 13, '10': 'breatheData'},
  ],
};

/// Descriptor for `BreatheRateDetailData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List breatheRateDetailDataDescriptor = $convert.base64Decode(
    'ChVCcmVhdGhlUmF0ZURldGFpbERhdGESIwoNbWludXRlX29mZnNldBgBIAEoDVIMbWludXRlT2'
    'Zmc2V0EiEKDGJyZWF0aGVfZGF0YRgCIAEoDVILYnJlYXRoZURhdGE=');

@$core.Deprecated('Use sleepStatisticsItemDataV2Descriptor instead')
const SleepStatisticsItemDataV2$json = {
  '1': 'SleepStatisticsItemDataV2',
  '2': [
    {'1': 'date_time', '3': 1, '4': 1, '5': 13, '10': 'dateTime'},
    {'1': 'sleep_score', '3': 2, '4': 1, '5': 13, '10': 'sleepScore'},
    {'1': 'snore_risk', '3': 3, '4': 1, '5': 5, '10': 'snoreRisk'},
    {'1': 'avg_sleep_spo2', '3': 4, '4': 1, '5': 13, '10': 'avgSleepSpo2'},
    {'1': 'sleep_bed_time', '3': 5, '4': 1, '5': 13, '10': 'sleepBedTime'},
    {
      '1': 'sleep_outbed_time',
      '3': 6,
      '4': 1,
      '5': 13,
      '10': 'sleepOutbedTime'
    },
    {'1': 'sleep_duration', '3': 7, '4': 1, '5': 13, '10': 'sleepDuration'},
    {'1': 'sleep_burden', '3': 8, '4': 1, '5': 13, '10': 'sleepBurden'},
    {
      '1': 'sleep_recovery_rate',
      '3': 9,
      '4': 1,
      '5': 13,
      '10': 'sleepRecoveryRate'
    },
    {
      '1': 'sleep_recovery_diff_value',
      '3': 10,
      '4': 1,
      '5': 5,
      '10': 'sleepRecoveryDiffValue'
    },
    {'1': 'hrv_data', '3': 11, '4': 1, '5': 12, '10': 'hrvData'},
    {'1': 'heart_data', '3': 12, '4': 1, '5': 12, '10': 'heartData'},
    {'1': 'breathe_data', '3': 13, '4': 1, '5': 12, '10': 'breatheData'},
    {'1': 'sleep_bed', '3': 14, '4': 3, '5': 12, '10': 'sleepBed'},
    {
      '1': 'heart_rate_warning_label',
      '3': 15,
      '4': 1,
      '5': 9,
      '10': 'heartRateWarningLabel'
    },
  ],
};

/// Descriptor for `SleepStatisticsItemDataV2`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sleepStatisticsItemDataV2Descriptor = $convert.base64Decode(
    'ChlTbGVlcFN0YXRpc3RpY3NJdGVtRGF0YVYyEhsKCWRhdGVfdGltZRgBIAEoDVIIZGF0ZVRpbW'
    'USHwoLc2xlZXBfc2NvcmUYAiABKA1SCnNsZWVwU2NvcmUSHQoKc25vcmVfcmlzaxgDIAEoBVIJ'
    'c25vcmVSaXNrEiQKDmF2Z19zbGVlcF9zcG8yGAQgASgNUgxhdmdTbGVlcFNwbzISJAoOc2xlZX'
    'BfYmVkX3RpbWUYBSABKA1SDHNsZWVwQmVkVGltZRIqChFzbGVlcF9vdXRiZWRfdGltZRgGIAEo'
    'DVIPc2xlZXBPdXRiZWRUaW1lEiUKDnNsZWVwX2R1cmF0aW9uGAcgASgNUg1zbGVlcER1cmF0aW'
    '9uEiEKDHNsZWVwX2J1cmRlbhgIIAEoDVILc2xlZXBCdXJkZW4SLgoTc2xlZXBfcmVjb3Zlcnlf'
    'cmF0ZRgJIAEoDVIRc2xlZXBSZWNvdmVyeVJhdGUSOQoZc2xlZXBfcmVjb3ZlcnlfZGlmZl92YW'
    'x1ZRgKIAEoBVIWc2xlZXBSZWNvdmVyeURpZmZWYWx1ZRIZCghocnZfZGF0YRgLIAEoDFIHaHJ2'
    'RGF0YRIdCgpoZWFydF9kYXRhGAwgASgMUgloZWFydERhdGESIQoMYnJlYXRoZV9kYXRhGA0gAS'
    'gMUgticmVhdGhlRGF0YRIbCglzbGVlcF9iZWQYDiADKAxSCHNsZWVwQmVkEjcKGGhlYXJ0X3Jh'
    'dGVfd2FybmluZ19sYWJlbBgPIAEoCVIVaGVhcnRSYXRlV2FybmluZ0xhYmVs');

@$core.Deprecated('Use sensorOsaItemDataV2Descriptor instead')
const SensorOsaItemDataV2$json = {
  '1': 'SensorOsaItemDataV2',
  '2': [
    {'1': 'time_offset', '3': 1, '4': 1, '5': 13, '10': 'timeOffset'},
    {'1': 'state', '3': 2, '4': 1, '5': 13, '10': 'state'},
  ],
};

/// Descriptor for `SensorOsaItemDataV2`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sensorOsaItemDataV2Descriptor = $convert.base64Decode(
    'ChNTZW5zb3JPc2FJdGVtRGF0YVYyEh8KC3RpbWVfb2Zmc2V0GAEgASgNUgp0aW1lT2Zmc2V0Eh'
    'QKBXN0YXRlGAIgASgNUgVzdGF0ZQ==');

@$core.Deprecated('Use sleepRRIntervalItemDescriptor instead')
const SleepRRIntervalItem$json = {
  '1': 'SleepRRIntervalItem',
  '2': [
    {'1': 'time_stamp', '3': 1, '4': 1, '5': 13, '10': 'timeStamp'},
    {'1': 'data', '3': 2, '4': 1, '5': 12, '10': 'data'},
  ],
};

/// Descriptor for `SleepRRIntervalItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sleepRRIntervalItemDescriptor = $convert.base64Decode(
    'ChNTbGVlcFJSSW50ZXJ2YWxJdGVtEh0KCnRpbWVfc3RhbXAYASABKA1SCXRpbWVTdGFtcBISCg'
    'RkYXRhGAIgASgMUgRkYXRh');

@$core.Deprecated('Use wristTemperatureRecordDescriptor instead')
const WristTemperatureRecord$json = {
  '1': 'WristTemperatureRecord',
  '2': [
    {'1': 'minute_offset', '3': 1, '4': 1, '5': 13, '10': 'minuteOffset'},
    {'1': 'value', '3': 2, '4': 1, '5': 13, '10': 'value'},
    {
      '1': 'baseline_minute_value',
      '3': 3,
      '4': 1,
      '5': 13,
      '10': 'baselineMinuteValue'
    },
  ],
};

/// Descriptor for `WristTemperatureRecord`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List wristTemperatureRecordDescriptor = $convert.base64Decode(
    'ChZXcmlzdFRlbXBlcmF0dXJlUmVjb3JkEiMKDW1pbnV0ZV9vZmZzZXQYASABKA1SDG1pbnV0ZU'
    '9mZnNldBIUCgV2YWx1ZRgCIAEoDVIFdmFsdWUSMgoVYmFzZWxpbmVfbWludXRlX3ZhbHVlGAMg'
    'ASgNUhNiYXNlbGluZU1pbnV0ZVZhbHVl');

@$core.Deprecated('Use wristTemperatureIndexDescriptor instead')
const WristTemperatureIndex$json = {
  '1': 'WristTemperatureIndex',
  '2': [
    {'1': 'time_stamp', '3': 1, '4': 1, '5': 13, '10': 'timeStamp'},
    {'1': 'typical_value', '3': 2, '4': 1, '5': 13, '10': 'typicalValue'},
    {'1': 'confidence', '3': 3, '4': 1, '5': 13, '10': 'confidence'},
    {'1': 'baseline_day', '3': 4, '4': 1, '5': 13, '10': 'baselineDay'},
    {'1': 'symptoms', '3': 5, '4': 1, '5': 13, '10': 'symptoms'},
    {'1': 'behaviors', '3': 6, '4': 1, '5': 13, '10': 'behaviors'},
  ],
};

/// Descriptor for `WristTemperatureIndex`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List wristTemperatureIndexDescriptor = $convert.base64Decode(
    'ChVXcmlzdFRlbXBlcmF0dXJlSW5kZXgSHQoKdGltZV9zdGFtcBgBIAEoDVIJdGltZVN0YW1wEi'
    'MKDXR5cGljYWxfdmFsdWUYAiABKA1SDHR5cGljYWxWYWx1ZRIeCgpjb25maWRlbmNlGAMgASgN'
    'Ugpjb25maWRlbmNlEiEKDGJhc2VsaW5lX2RheRgEIAEoDVILYmFzZWxpbmVEYXkSGgoIc3ltcH'
    'RvbXMYBSABKA1SCHN5bXB0b21zEhwKCWJlaGF2aW9ycxgGIAEoDVIJYmVoYXZpb3Jz');

@$core.Deprecated('Use sunlightItemDescriptor instead')
const SunlightItem$json = {
  '1': 'SunlightItem',
  '2': [
    {'1': 'timestamp', '3': 1, '4': 1, '5': 13, '10': 'timestamp'},
    {'1': 'sunlight_exposed', '3': 2, '4': 1, '5': 13, '10': 'sunlightExposed'},
    {
      '1': 'max_light_intensity',
      '3': 3,
      '4': 1,
      '5': 13,
      '10': 'maxLightIntensity'
    },
  ],
};

/// Descriptor for `SunlightItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sunlightItemDescriptor = $convert.base64Decode(
    'CgxTdW5saWdodEl0ZW0SHAoJdGltZXN0YW1wGAEgASgNUgl0aW1lc3RhbXASKQoQc3VubGlnaH'
    'RfZXhwb3NlZBgCIAEoDVIPc3VubGlnaHRFeHBvc2VkEi4KE21heF9saWdodF9pbnRlbnNpdHkY'
    'AyABKA1SEW1heExpZ2h0SW50ZW5zaXR5');

@$core.Deprecated('Use sunlightStatDescriptor instead')
const SunlightStat$json = {
  '1': 'SunlightStat',
  '2': [
    {'1': 'timestamp', '3': 1, '4': 1, '5': 13, '10': 'timestamp'},
    {
      '1': 'total_sunlight_duration',
      '3': 2,
      '4': 1,
      '5': 13,
      '10': 'totalSunlightDuration'
    },
    {
      '1': 'sunlight_duration_goal',
      '3': 3,
      '4': 1,
      '5': 13,
      '10': 'sunlightDurationGoal'
    },
    {
      '1': 'vitamin_d_percentage',
      '3': 4,
      '4': 1,
      '5': 13,
      '10': 'vitaminDPercentage'
    },
    {
      '1': 'is_valid_sunshine',
      '3': 5,
      '4': 1,
      '5': 13,
      '10': 'isValidSunshine'
    },
  ],
};

/// Descriptor for `SunlightStat`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sunlightStatDescriptor = $convert.base64Decode(
    'CgxTdW5saWdodFN0YXQSHAoJdGltZXN0YW1wGAEgASgNUgl0aW1lc3RhbXASNgoXdG90YWxfc3'
    'VubGlnaHRfZHVyYXRpb24YAiABKA1SFXRvdGFsU3VubGlnaHREdXJhdGlvbhI0ChZzdW5saWdo'
    'dF9kdXJhdGlvbl9nb2FsGAMgASgNUhRzdW5saWdodER1cmF0aW9uR29hbBIwChR2aXRhbWluX2'
    'RfcGVyY2VudGFnZRgEIAEoDVISdml0YW1pbkRQZXJjZW50YWdlEioKEWlzX3ZhbGlkX3N1bnNo'
    'aW5lGAUgASgNUg9pc1ZhbGlkU3Vuc2hpbmU=');

@$core.Deprecated('Use heartRateContentDescriptor instead')
const HeartRateContent$json = {
  '1': 'HeartRateContent',
  '2': [
    {
      '1': 'heart_rate_alarm_type',
      '3': 1,
      '4': 1,
      '5': 13,
      '10': 'heartRateAlarmType'
    },
    {'1': 'heart_rate_type', '3': 2, '4': 1, '5': 13, '10': 'heartRateType'},
    {
      '1': 'heart_rate_value_min',
      '3': 3,
      '4': 1,
      '5': 13,
      '10': 'heartRateValueMin'
    },
    {
      '1': 'heart_rate_value_max',
      '3': 4,
      '4': 1,
      '5': 13,
      '10': 'heartRateValueMax'
    },
    {'1': 'start_time', '3': 5, '4': 1, '5': 13, '10': 'startTime'},
    {'1': 'end_time', '3': 6, '4': 1, '5': 13, '10': 'endTime'},
    {
      '1': 'heart_rate_lowest',
      '3': 7,
      '4': 1,
      '5': 13,
      '10': 'heartRateLowest'
    },
    {
      '1': 'heart_rate_highest',
      '3': 8,
      '4': 1,
      '5': 13,
      '10': 'heartRateHighest'
    },
  ],
};

/// Descriptor for `HeartRateContent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List heartRateContentDescriptor = $convert.base64Decode(
    'ChBIZWFydFJhdGVDb250ZW50EjEKFWhlYXJ0X3JhdGVfYWxhcm1fdHlwZRgBIAEoDVISaGVhcn'
    'RSYXRlQWxhcm1UeXBlEiYKD2hlYXJ0X3JhdGVfdHlwZRgCIAEoDVINaGVhcnRSYXRlVHlwZRIv'
    'ChRoZWFydF9yYXRlX3ZhbHVlX21pbhgDIAEoDVIRaGVhcnRSYXRlVmFsdWVNaW4SLwoUaGVhcn'
    'RfcmF0ZV92YWx1ZV9tYXgYBCABKA1SEWhlYXJ0UmF0ZVZhbHVlTWF4Eh0KCnN0YXJ0X3RpbWUY'
    'BSABKA1SCXN0YXJ0VGltZRIZCghlbmRfdGltZRgGIAEoDVIHZW5kVGltZRIqChFoZWFydF9yYX'
    'RlX2xvd2VzdBgHIAEoDVIPaGVhcnRSYXRlTG93ZXN0EiwKEmhlYXJ0X3JhdGVfaGlnaGVzdBgI'
    'IAEoDVIQaGVhcnRSYXRlSGlnaGVzdA==');

@$core.Deprecated('Use spo2ContentDescriptor instead')
const Spo2Content$json = {
  '1': 'Spo2Content',
  '2': [
    {'1': 'start_time', '3': 1, '4': 1, '5': 13, '10': 'startTime'},
    {'1': 'end_time', '3': 2, '4': 1, '5': 13, '10': 'endTime'},
    {
      '1': 'spo2_value_lowest',
      '3': 3,
      '4': 1,
      '5': 13,
      '10': 'spo2ValueLowest'
    },
    {
      '1': 'spo2_value_highest',
      '3': 4,
      '4': 1,
      '5': 13,
      '10': 'spo2ValueHighest'
    },
  ],
};

/// Descriptor for `Spo2Content`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List spo2ContentDescriptor = $convert.base64Decode(
    'CgtTcG8yQ29udGVudBIdCgpzdGFydF90aW1lGAEgASgNUglzdGFydFRpbWUSGQoIZW5kX3RpbW'
    'UYAiABKA1SB2VuZFRpbWUSKgoRc3BvMl92YWx1ZV9sb3dlc3QYAyABKA1SD3NwbzJWYWx1ZUxv'
    'd2VzdBIsChJzcG8yX3ZhbHVlX2hpZ2hlc3QYBCABKA1SEHNwbzJWYWx1ZUhpZ2hlc3Q=');

@$core.Deprecated('Use relaxItemV2Descriptor instead')
const RelaxItemV2$json = {
  '1': 'RelaxItemV2',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 13, '10': 'type'},
    {'1': 'sub_type', '3': 2, '4': 1, '5': 13, '10': 'subType'},
    {'1': 'start_time', '3': 3, '4': 1, '5': 13, '10': 'startTime'},
    {'1': 'duration', '3': 4, '4': 1, '5': 13, '10': 'duration'},
    {'1': 'heart_rate_min', '3': 5, '4': 1, '5': 13, '10': 'heartRateMin'},
    {'1': 'heart_rate_max', '3': 6, '4': 1, '5': 13, '10': 'heartRateMax'},
    {'1': 'stress_avg', '3': 7, '4': 1, '5': 13, '10': 'stressAvg'},
    {'1': 'physical_mental', '3': 8, '4': 1, '5': 13, '10': 'physicalMental'},
    {
      '1': 'physical_mental_state',
      '3': 9,
      '4': 1,
      '5': 13,
      '10': 'physicalMentalState'
    },
  ],
};

/// Descriptor for `RelaxItemV2`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List relaxItemV2Descriptor = $convert.base64Decode(
    'CgtSZWxheEl0ZW1WMhISCgR0eXBlGAEgASgNUgR0eXBlEhkKCHN1Yl90eXBlGAIgASgNUgdzdW'
    'JUeXBlEh0KCnN0YXJ0X3RpbWUYAyABKA1SCXN0YXJ0VGltZRIaCghkdXJhdGlvbhgEIAEoDVII'
    'ZHVyYXRpb24SJAoOaGVhcnRfcmF0ZV9taW4YBSABKA1SDGhlYXJ0UmF0ZU1pbhIkCg5oZWFydF'
    '9yYXRlX21heBgGIAEoDVIMaGVhcnRSYXRlTWF4Eh0KCnN0cmVzc19hdmcYByABKA1SCXN0cmVz'
    'c0F2ZxInCg9waHlzaWNhbF9tZW50YWwYCCABKA1SDnBoeXNpY2FsTWVudGFsEjIKFXBoeXNpY2'
    'FsX21lbnRhbF9zdGF0ZRgJIAEoDVITcGh5c2ljYWxNZW50YWxTdGF0ZQ==');
