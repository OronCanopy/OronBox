// This is a generated file - do not edit.
//
// Generated from recorder.proto.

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

@$core.Deprecated('Use recordListResponseDescriptor instead')
const RecordListResponse$json = {
  '1': 'RecordListResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'time_stamp', '3': 2, '4': 1, '5': 3, '10': 'timeStamp'},
    {'1': 'total_size', '3': 3, '4': 1, '5': 5, '10': 'totalSize'},
    {
      '1': 'record_info_list',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.oplus.recorder.RecordInfo',
      '10': 'recordInfoList'
    },
  ],
};

/// Descriptor for `RecordListResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordListResponseDescriptor = $convert.base64Decode(
    'ChJSZWNvcmRMaXN0UmVzcG9uc2USEgoEY29kZRgBIAEoBVIEY29kZRIdCgp0aW1lX3N0YW1wGA'
    'IgASgDUgl0aW1lU3RhbXASHQoKdG90YWxfc2l6ZRgDIAEoBVIJdG90YWxTaXplEkQKEHJlY29y'
    'ZF9pbmZvX2xpc3QYBCADKAsyGi5vcGx1cy5yZWNvcmRlci5SZWNvcmRJbmZvUg5yZWNvcmRJbm'
    'ZvTGlzdA==');

@$core.Deprecated('Use recordCheckResponseDescriptor instead')
const RecordCheckResponse$json = {
  '1': 'RecordCheckResponse',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 5, '10': 'status'},
  ],
};

/// Descriptor for `RecordCheckResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordCheckResponseDescriptor =
    $convert.base64Decode(
        'ChNSZWNvcmRDaGVja1Jlc3BvbnNlEhYKBnN0YXR1cxgBIAEoBVIGc3RhdHVz');

@$core.Deprecated('Use recordWatchSyncRequestDescriptor instead')
const RecordWatchSyncRequest$json = {
  '1': 'RecordWatchSyncRequest',
  '2': [
    {
      '1': 'info',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.oplus.recorder.RecordInfo',
      '10': 'info'
    },
  ],
};

/// Descriptor for `RecordWatchSyncRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordWatchSyncRequestDescriptor =
    $convert.base64Decode(
        'ChZSZWNvcmRXYXRjaFN5bmNSZXF1ZXN0Ei4KBGluZm8YASABKAsyGi5vcGx1cy5yZWNvcmRlci'
        '5SZWNvcmRJbmZvUgRpbmZv');

@$core.Deprecated('Use recordSyncResponseDescriptor instead')
const RecordSyncResponse$json = {
  '1': 'RecordSyncResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'file_id', '3': 2, '4': 1, '5': 3, '10': 'fileId'},
  ],
};

/// Descriptor for `RecordSyncResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordSyncResponseDescriptor = $convert.base64Decode(
    'ChJSZWNvcmRTeW5jUmVzcG9uc2USEgoEY29kZRgBIAEoBVIEY29kZRIXCgdmaWxlX2lkGAIgAS'
    'gDUgZmaWxlSWQ=');

@$core.Deprecated('Use recordTransferRequestDescriptor instead')
const RecordTransferRequest$json = {
  '1': 'RecordTransferRequest',
  '2': [
    {'1': 'file_name', '3': 1, '4': 1, '5': 9, '10': 'fileName'},
    {'1': 'file_id', '3': 2, '4': 1, '5': 3, '10': 'fileId'},
  ],
};

/// Descriptor for `RecordTransferRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordTransferRequestDescriptor = $convert.base64Decode(
    'ChVSZWNvcmRUcmFuc2ZlclJlcXVlc3QSGwoJZmlsZV9uYW1lGAEgASgJUghmaWxlTmFtZRIXCg'
    'dmaWxlX2lkGAIgASgDUgZmaWxlSWQ=');

@$core.Deprecated('Use recordCheckRequestDescriptor instead')
const RecordCheckRequest$json = {
  '1': 'RecordCheckRequest',
  '2': [
    {'1': 'file_name', '3': 1, '4': 1, '5': 9, '10': 'fileName'},
    {'1': 'file_id', '3': 2, '4': 1, '5': 3, '10': 'fileId'},
  ],
};

/// Descriptor for `RecordCheckRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordCheckRequestDescriptor = $convert.base64Decode(
    'ChJSZWNvcmRDaGVja1JlcXVlc3QSGwoJZmlsZV9uYW1lGAEgASgJUghmaWxlTmFtZRIXCgdmaW'
    'xlX2lkGAIgASgDUgZmaWxlSWQ=');

@$core.Deprecated('Use recordListRequestDescriptor instead')
const RecordListRequest$json = {
  '1': 'RecordListRequest',
  '2': [
    {'1': 'page_no', '3': 1, '4': 1, '5': 5, '10': 'pageNo'},
    {'1': 'page_size', '3': 2, '4': 1, '5': 5, '10': 'pageSize'},
    {'1': 'time_stamp', '3': 3, '4': 1, '5': 3, '10': 'timeStamp'},
  ],
};

/// Descriptor for `RecordListRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordListRequestDescriptor = $convert.base64Decode(
    'ChFSZWNvcmRMaXN0UmVxdWVzdBIXCgdwYWdlX25vGAEgASgFUgZwYWdlTm8SGwoJcGFnZV9zaX'
    'plGAIgASgFUghwYWdlU2l6ZRIdCgp0aW1lX3N0YW1wGAMgASgDUgl0aW1lU3RhbXA=');

@$core.Deprecated('Use recordResponseDescriptor instead')
const RecordResponse$json = {
  '1': 'RecordResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'process', '3': 2, '4': 1, '5': 5, '10': 'process'},
  ],
};

/// Descriptor for `RecordResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordResponseDescriptor = $convert.base64Decode(
    'Cg5SZWNvcmRSZXNwb25zZRISCgRjb2RlGAEgASgFUgRjb2RlEhgKB3Byb2Nlc3MYAiABKAVSB3'
    'Byb2Nlc3M=');

@$core.Deprecated('Use recordSwitchAutoSyncResponseDescriptor instead')
const RecordSwitchAutoSyncResponse$json = {
  '1': 'RecordSwitchAutoSyncResponse',
  '2': [
    {'1': 'switch', '3': 1, '4': 1, '5': 5, '10': 'switch'},
  ],
};

/// Descriptor for `RecordSwitchAutoSyncResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordSwitchAutoSyncResponseDescriptor =
    $convert.base64Decode(
        'ChxSZWNvcmRTd2l0Y2hBdXRvU3luY1Jlc3BvbnNlEhYKBnN3aXRjaBgBIAEoBVIGc3dpdGNo');

@$core.Deprecated('Use recordSwitchAutoSyncRequestDescriptor instead')
const RecordSwitchAutoSyncRequest$json = {
  '1': 'RecordSwitchAutoSyncRequest',
};

/// Descriptor for `RecordSwitchAutoSyncRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordSwitchAutoSyncRequestDescriptor =
    $convert.base64Decode('ChtSZWNvcmRTd2l0Y2hBdXRvU3luY1JlcXVlc3Q=');

@$core.Deprecated('Use recordInfoDescriptor instead')
const RecordInfo$json = {
  '1': 'RecordInfo',
  '2': [
    {'1': 'file_name', '3': 1, '4': 1, '5': 9, '10': 'fileName'},
    {'1': 'file_md5', '3': 2, '4': 1, '5': 9, '10': 'fileMd5'},
    {'1': 'time_stamp', '3': 3, '4': 1, '5': 3, '10': 'timeStamp'},
    {'1': 'total_time', '3': 4, '4': 1, '5': 5, '10': 'totalTime'},
    {'1': 'file_size', '3': 5, '4': 1, '5': 5, '10': 'fileSize'},
    {'1': 'file_id', '3': 6, '4': 1, '5': 3, '10': 'fileId'},
  ],
};

/// Descriptor for `RecordInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordInfoDescriptor = $convert.base64Decode(
    'CgpSZWNvcmRJbmZvEhsKCWZpbGVfbmFtZRgBIAEoCVIIZmlsZU5hbWUSGQoIZmlsZV9tZDUYAi'
    'ABKAlSB2ZpbGVNZDUSHQoKdGltZV9zdGFtcBgDIAEoA1IJdGltZVN0YW1wEh0KCnRvdGFsX3Rp'
    'bWUYBCABKAVSCXRvdGFsVGltZRIbCglmaWxlX3NpemUYBSABKAVSCGZpbGVTaXplEhcKB2ZpbG'
    'VfaWQYBiABKANSBmZpbGVJZA==');

@$core.Deprecated('Use recordWatchSyncALLRequestDescriptor instead')
const RecordWatchSyncALLRequest$json = {
  '1': 'RecordWatchSyncALLRequest',
  '2': [
    {'1': 'time_stamp', '3': 1, '4': 1, '5': 3, '10': 'timeStamp'},
  ],
};

/// Descriptor for `RecordWatchSyncALLRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordWatchSyncALLRequestDescriptor =
    $convert.base64Decode(
        'ChlSZWNvcmRXYXRjaFN5bmNBTExSZXF1ZXN0Eh0KCnRpbWVfc3RhbXAYASABKANSCXRpbWVTdG'
        'FtcA==');

@$core.Deprecated('Use recordDeleteRequestDescriptor instead')
const RecordDeleteRequest$json = {
  '1': 'RecordDeleteRequest',
  '2': [
    {'1': 'file_name', '3': 1, '4': 1, '5': 9, '10': 'fileName'},
    {'1': 'file_id', '3': 2, '4': 1, '5': 3, '10': 'fileId'},
  ],
};

/// Descriptor for `RecordDeleteRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordDeleteRequestDescriptor = $convert.base64Decode(
    'ChNSZWNvcmREZWxldGVSZXF1ZXN0EhsKCWZpbGVfbmFtZRgBIAEoCVIIZmlsZU5hbWUSFwoHZm'
    'lsZV9pZBgCIAEoA1IGZmlsZUlk');

@$core.Deprecated('Use recordExtraInfoDescriptor instead')
const RecordExtraInfo$json = {
  '1': 'RecordExtraInfo',
  '2': [
    {
      '1': 'is_support_phone_record_sync',
      '3': 1,
      '4': 1,
      '5': 5,
      '10': 'isSupportPhoneRecordSync'
    },
  ],
};

/// Descriptor for `RecordExtraInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordExtraInfoDescriptor = $convert.base64Decode(
    'Cg9SZWNvcmRFeHRyYUluZm8SPgocaXNfc3VwcG9ydF9waG9uZV9yZWNvcmRfc3luYxgBIAEoBV'
    'IYaXNTdXBwb3J0UGhvbmVSZWNvcmRTeW5j');
