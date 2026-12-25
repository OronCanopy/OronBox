// This is a generated file - do not edit.
//
// Generated from ota.proto.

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

@$core.Deprecated('Use requestInfoDescriptor instead')
const RequestInfo$json = {
  '1': 'RequestInfo',
  '2': [
    {'1': 'model', '3': 1, '4': 1, '5': 9, '10': 'model'},
    {'1': 'hw_id', '3': 2, '4': 1, '5': 9, '10': 'hwId'},
    {'1': 'pkg_version', '3': 3, '4': 1, '5': 9, '10': 'pkgVersion'},
    {'1': 'cmd_timeout', '3': 4, '4': 1, '5': 13, '10': 'cmdTimeout'},
    {'1': 'is_auto', '3': 5, '4': 1, '5': 8, '10': 'isAuto'},
  ],
};

/// Descriptor for `RequestInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestInfoDescriptor = $convert.base64Decode(
    'CgtSZXF1ZXN0SW5mbxIUCgVtb2RlbBgBIAEoCVIFbW9kZWwSEwoFaHdfaWQYAiABKAlSBGh3SW'
    'QSHwoLcGtnX3ZlcnNpb24YAyABKAlSCnBrZ1ZlcnNpb24SHwoLY21kX3RpbWVvdXQYBCABKA1S'
    'CmNtZFRpbWVvdXQSFwoHaXNfYXV0bxgFIAEoCFIGaXNBdXRv');

@$core.Deprecated('Use fileInfoDescriptor instead')
const FileInfo$json = {
  '1': 'FileInfo',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 13, '10': 'status'},
    {'1': 'fd', '3': 2, '4': 1, '5': 13, '10': 'fd'},
    {'1': 'data_verify_cnt', '3': 3, '4': 1, '5': 13, '10': 'dataVerifyCnt'},
    {
      '1': 'data_upd_interval',
      '3': 4,
      '4': 1,
      '5': 13,
      '10': 'dataUpdInterval'
    },
    {'1': 'upd_offset', '3': 5, '4': 1, '5': 13, '10': 'updOffset'},
    {'1': 'cur_version', '3': 6, '4': 1, '5': 9, '10': 'curVersion'},
    {'1': 'upd_version', '3': 7, '4': 1, '5': 9, '10': 'updVersion'},
    {'1': 'verify_method', '3': 8, '4': 1, '5': 13, '10': 'verifyMethod'},
    {
      '1': 'data_verify_timeout',
      '3': 9,
      '4': 1,
      '5': 13,
      '10': 'dataVerifyTimeout'
    },
    {
      '1': 'data_verify_retry_count',
      '3': 10,
      '4': 1,
      '5': 13,
      '10': 'dataVerifyRetryCount'
    },
  ],
};

/// Descriptor for `FileInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fileInfoDescriptor = $convert.base64Decode(
    'CghGaWxlSW5mbxIWCgZzdGF0dXMYASABKA1SBnN0YXR1cxIOCgJmZBgCIAEoDVICZmQSJgoPZG'
    'F0YV92ZXJpZnlfY250GAMgASgNUg1kYXRhVmVyaWZ5Q250EioKEWRhdGFfdXBkX2ludGVydmFs'
    'GAQgASgNUg9kYXRhVXBkSW50ZXJ2YWwSHQoKdXBkX29mZnNldBgFIAEoDVIJdXBkT2Zmc2V0Eh'
    '8KC2N1cl92ZXJzaW9uGAYgASgJUgpjdXJWZXJzaW9uEh8KC3VwZF92ZXJzaW9uGAcgASgJUgp1'
    'cGRWZXJzaW9uEiMKDXZlcmlmeV9tZXRob2QYCCABKA1SDHZlcmlmeU1ldGhvZBIuChNkYXRhX3'
    'ZlcmlmeV90aW1lb3V0GAkgASgNUhFkYXRhVmVyaWZ5VGltZW91dBI1ChdkYXRhX3ZlcmlmeV9y'
    'ZXRyeV9jb3VudBgKIAEoDVIUZGF0YVZlcmlmeVJldHJ5Q291bnQ=');

@$core.Deprecated('Use responseInfoDescriptor instead')
const ResponseInfo$json = {
  '1': 'ResponseInfo',
  '2': [
    {'1': 'permitted', '3': 1, '4': 1, '5': 8, '10': 'permitted'},
    {'1': 'proto_version', '3': 2, '4': 1, '5': 13, '10': 'protoVersion'},
    {
      '1': 'frame_buffer_size',
      '3': 3,
      '4': 1,
      '5': 13,
      '10': 'frameBufferSize'
    },
    {'1': 'pkg_version', '3': 4, '4': 1, '5': 9, '10': 'pkgVersion'},
    {
      '1': 'file_infos',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.oplus.ota.FileInfo',
      '10': 'fileInfos'
    },
    {
      '1': 'device_cmd_timeout',
      '3': 6,
      '4': 1,
      '5': 13,
      '10': 'deviceCmdTimeout'
    },
    {'1': 'status_type', '3': 7, '4': 1, '5': 13, '10': 'statusType'},
  ],
};

/// Descriptor for `ResponseInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List responseInfoDescriptor = $convert.base64Decode(
    'CgxSZXNwb25zZUluZm8SHAoJcGVybWl0dGVkGAEgASgIUglwZXJtaXR0ZWQSIwoNcHJvdG9fdm'
    'Vyc2lvbhgCIAEoDVIMcHJvdG9WZXJzaW9uEioKEWZyYW1lX2J1ZmZlcl9zaXplGAMgASgNUg9m'
    'cmFtZUJ1ZmZlclNpemUSHwoLcGtnX3ZlcnNpb24YBCABKAlSCnBrZ1ZlcnNpb24SMgoKZmlsZV'
    '9pbmZvcxgFIAMoCzITLm9wbHVzLm90YS5GaWxlSW5mb1IJZmlsZUluZm9zEiwKEmRldmljZV9j'
    'bWRfdGltZW91dBgGIAEoDVIQZGV2aWNlQ21kVGltZW91dBIfCgtzdGF0dXNfdHlwZRgHIAEoDV'
    'IKc3RhdHVzVHlwZQ==');

@$core.Deprecated('Use negotiateDescriptor instead')
const Negotiate$json = {
  '1': 'Negotiate',
  '2': [
    {'1': 'fd', '3': 1, '4': 1, '5': 13, '10': 'fd'},
    {'1': 'upd_version', '3': 2, '4': 1, '5': 9, '10': 'updVersion'},
    {'1': 'upd_offset', '3': 3, '4': 1, '5': 13, '10': 'updOffset'},
    {'1': 'upd_total_size', '3': 4, '4': 1, '5': 13, '10': 'updTotalSize'},
  ],
};

/// Descriptor for `Negotiate`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List negotiateDescriptor = $convert.base64Decode(
    'CglOZWdvdGlhdGUSDgoCZmQYASABKA1SAmZkEh8KC3VwZF92ZXJzaW9uGAIgASgJUgp1cGRWZX'
    'JzaW9uEh0KCnVwZF9vZmZzZXQYAyABKA1SCXVwZE9mZnNldBIkCg51cGRfdG90YWxfc2l6ZRgE'
    'IAEoDVIMdXBkVG90YWxTaXpl');

@$core.Deprecated('Use negotiatedDescriptor instead')
const Negotiated$json = {
  '1': 'Negotiated',
  '2': [
    {'1': 'fd', '3': 1, '4': 1, '5': 13, '10': 'fd'},
    {'1': 'status', '3': 2, '4': 1, '5': 13, '10': 'status'},
    {
      '1': 'file_verify_timeout',
      '3': 3,
      '4': 1,
      '5': 13,
      '10': 'fileVerifyTimeout'
    },
    {
      '1': 'file_verify_retry_count',
      '3': 4,
      '4': 1,
      '5': 13,
      '10': 'fileVerifyRetryCount'
    },
    {'1': 'status_type', '3': 5, '4': 1, '5': 13, '10': 'statusType'},
  ],
};

/// Descriptor for `Negotiated`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List negotiatedDescriptor = $convert.base64Decode(
    'CgpOZWdvdGlhdGVkEg4KAmZkGAEgASgNUgJmZBIWCgZzdGF0dXMYAiABKA1SBnN0YXR1cxIuCh'
    'NmaWxlX3ZlcmlmeV90aW1lb3V0GAMgASgNUhFmaWxlVmVyaWZ5VGltZW91dBI1ChdmaWxlX3Zl'
    'cmlmeV9yZXRyeV9jb3VudBgEIAEoDVIUZmlsZVZlcmlmeVJldHJ5Q291bnQSHwoLc3RhdHVzX3'
    'R5cGUYBSABKA1SCnN0YXR1c1R5cGU=');

@$core.Deprecated('Use fileDataDescriptor instead')
const FileData$json = {
  '1': 'FileData',
  '2': [
    {'1': 'fd', '3': 1, '4': 1, '5': 13, '10': 'fd'},
    {'1': 'file_offset', '3': 2, '4': 1, '5': 13, '10': 'fileOffset'},
    {'1': 'file_data', '3': 3, '4': 1, '5': 12, '10': 'fileData'},
  ],
};

/// Descriptor for `FileData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fileDataDescriptor = $convert.base64Decode(
    'CghGaWxlRGF0YRIOCgJmZBgBIAEoDVICZmQSHwoLZmlsZV9vZmZzZXQYAiABKA1SCmZpbGVPZm'
    'ZzZXQSGwoJZmlsZV9kYXRhGAMgASgMUghmaWxlRGF0YQ==');

@$core.Deprecated('Use verifyDataDescriptor instead')
const VerifyData$json = {
  '1': 'VerifyData',
  '2': [
    {'1': 'fd', '3': 1, '4': 1, '5': 13, '10': 'fd'},
    {'1': 'verify_offset', '3': 2, '4': 1, '5': 13, '10': 'verifyOffset'},
    {'1': 'verify_size', '3': 3, '4': 1, '5': 13, '10': 'verifySize'},
    {'1': 'verify_crc', '3': 4, '4': 1, '5': 13, '10': 'verifyCrc'},
    {'1': 'verify_seed', '3': 5, '4': 1, '5': 13, '10': 'verifySeed'},
  ],
};

/// Descriptor for `VerifyData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verifyDataDescriptor = $convert.base64Decode(
    'CgpWZXJpZnlEYXRhEg4KAmZkGAEgASgNUgJmZBIjCg12ZXJpZnlfb2Zmc2V0GAIgASgNUgx2ZX'
    'JpZnlPZmZzZXQSHwoLdmVyaWZ5X3NpemUYAyABKA1SCnZlcmlmeVNpemUSHQoKdmVyaWZ5X2Ny'
    'YxgEIAEoDVIJdmVyaWZ5Q3JjEh8KC3ZlcmlmeV9zZWVkGAUgASgNUgp2ZXJpZnlTZWVk');

@$core.Deprecated('Use dataResultDescriptor instead')
const DataResult$json = {
  '1': 'DataResult',
  '2': [
    {'1': 'fd', '3': 1, '4': 1, '5': 13, '10': 'fd'},
    {'1': 'status', '3': 2, '4': 1, '5': 8, '10': 'status'},
    {'1': 'percent', '3': 3, '4': 1, '5': 13, '10': 'percent'},
    {'1': 'next_file_offset', '3': 4, '4': 1, '5': 13, '10': 'nextFileOffset'},
    {'1': 'verify_seed', '3': 5, '4': 1, '5': 13, '10': 'verifySeed'},
    {'1': 'status_type', '3': 6, '4': 1, '5': 13, '10': 'statusType'},
  ],
};

/// Descriptor for `DataResult`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List dataResultDescriptor = $convert.base64Decode(
    'CgpEYXRhUmVzdWx0Eg4KAmZkGAEgASgNUgJmZBIWCgZzdGF0dXMYAiABKAhSBnN0YXR1cxIYCg'
    'dwZXJjZW50GAMgASgNUgdwZXJjZW50EigKEG5leHRfZmlsZV9vZmZzZXQYBCABKA1SDm5leHRG'
    'aWxlT2Zmc2V0Eh8KC3ZlcmlmeV9zZWVkGAUgASgNUgp2ZXJpZnlTZWVkEh8KC3N0YXR1c190eX'
    'BlGAYgASgNUgpzdGF0dXNUeXBl');

@$core.Deprecated('Use verifyFileDescriptor instead')
const VerifyFile$json = {
  '1': 'VerifyFile',
  '2': [
    {'1': 'fd', '3': 1, '4': 1, '5': 13, '10': 'fd'},
    {'1': 'file_crc', '3': 2, '4': 1, '5': 13, '9': 0, '10': 'fileCrc'},
    {'1': 'file_md5', '3': 3, '4': 1, '5': 12, '9': 0, '10': 'fileMd5'},
    {'1': 'verify_seed', '3': 4, '4': 1, '5': 13, '10': 'verifySeed'},
  ],
  '8': [
    {'1': 'data'},
  ],
};

/// Descriptor for `VerifyFile`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verifyFileDescriptor = $convert.base64Decode(
    'CgpWZXJpZnlGaWxlEg4KAmZkGAEgASgNUgJmZBIbCghmaWxlX2NyYxgCIAEoDUgAUgdmaWxlQ3'
    'JjEhsKCGZpbGVfbWQ1GAMgASgMSABSB2ZpbGVNZDUSHwoLdmVyaWZ5X3NlZWQYBCABKA1SCnZl'
    'cmlmeVNlZWRCBgoEZGF0YQ==');

@$core.Deprecated('Use fileResultDescriptor instead')
const FileResult$json = {
  '1': 'FileResult',
  '2': [
    {'1': 'fd', '3': 1, '4': 1, '5': 13, '10': 'fd'},
    {'1': 'status', '3': 2, '4': 1, '5': 8, '10': 'status'},
    {'1': 'verify_seed', '3': 3, '4': 1, '5': 13, '10': 'verifySeed'},
    {'1': 'status_type', '3': 4, '4': 1, '5': 13, '10': 'statusType'},
  ],
};

/// Descriptor for `FileResult`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fileResultDescriptor = $convert.base64Decode(
    'CgpGaWxlUmVzdWx0Eg4KAmZkGAEgASgNUgJmZBIWCgZzdGF0dXMYAiABKAhSBnN0YXR1cxIfCg'
    't2ZXJpZnlfc2VlZBgDIAEoDVIKdmVyaWZ5U2VlZBIfCgtzdGF0dXNfdHlwZRgEIAEoDVIKc3Rh'
    'dHVzVHlwZQ==');

@$core.Deprecated('Use finishDescriptor instead')
const Finish$json = {
  '1': 'Finish',
  '2': [
    {'1': 'pkg_version', '3': 1, '4': 1, '5': 9, '10': 'pkgVersion'},
  ],
};

/// Descriptor for `Finish`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List finishDescriptor = $convert
    .base64Decode('CgZGaW5pc2gSHwoLcGtnX3ZlcnNpb24YASABKAlSCnBrZ1ZlcnNpb24=');

@$core.Deprecated('Use finishedDescriptor instead')
const Finished$json = {
  '1': 'Finished',
  '2': [
    {'1': 'status_type', '3': 1, '4': 1, '5': 13, '10': 'statusType'},
  ],
};

/// Descriptor for `Finished`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List finishedDescriptor = $convert.base64Decode(
    'CghGaW5pc2hlZBIfCgtzdGF0dXNfdHlwZRgBIAEoDVIKc3RhdHVzVHlwZQ==');
