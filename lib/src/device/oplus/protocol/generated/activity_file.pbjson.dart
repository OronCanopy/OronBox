// This is a generated file - do not edit.
//
// Generated from activity_file.proto.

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

@$core.Deprecated('Use activityRecordDescriptor instead')
const ActivityRecord$json = {
  '1': 'ActivityRecord',
  '2': [
    {'1': 'type', '3': 1, '4': 2, '5': 13, '10': 'type'},
    {'1': 'timestamp', '3': 2, '4': 2, '5': 13, '10': 'timestamp'},
    {'1': 'item', '3': 3, '4': 2, '5': 12, '10': 'item'},
    {'1': 'offset_minutes', '3': 4, '4': 1, '5': 17, '10': 'offsetMinutes'},
  ],
};

/// Descriptor for `ActivityRecord`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List activityRecordDescriptor = $convert.base64Decode(
    'Cg5BY3Rpdml0eVJlY29yZBISCgR0eXBlGAEgAigNUgR0eXBlEhwKCXRpbWVzdGFtcBgCIAIoDV'
    'IJdGltZXN0YW1wEhIKBGl0ZW0YAyACKAxSBGl0ZW0SJQoOb2Zmc2V0X21pbnV0ZXMYBCABKBFS'
    'DW9mZnNldE1pbnV0ZXM=');

@$core.Deprecated('Use activitySegmentDescriptor instead')
const ActivitySegment$json = {
  '1': 'ActivitySegment',
  '2': [
    {
      '1': 'records',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.oplus.activity.ActivityRecord',
      '10': 'records'
    },
  ],
};

/// Descriptor for `ActivitySegment`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List activitySegmentDescriptor = $convert.base64Decode(
    'Cg9BY3Rpdml0eVNlZ21lbnQSOAoHcmVjb3JkcxgBIAMoCzIeLm9wbHVzLmFjdGl2aXR5LkFjdG'
    'l2aXR5UmVjb3JkUgdyZWNvcmRz');
