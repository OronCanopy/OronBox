// This is a generated file - do not edit.
//
// Generated from notification.proto.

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

@$core.Deprecated('Use parsedNotificationProtoDescriptor instead')
const ParsedNotificationProto$json = {
  '1': 'ParsedNotificationProto',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 5, '10': 'id'},
    {'1': 'key', '3': 2, '4': 1, '5': 9, '10': 'key'},
    {'1': 'group_key', '3': 3, '4': 1, '5': 9, '10': 'groupKey'},
    {'1': 'is_group_summary', '3': 4, '4': 1, '5': 8, '10': 'isGroupSummary'},
    {'1': 'tag', '3': 5, '4': 1, '5': 9, '10': 'tag'},
    {'1': 'title', '3': 6, '4': 1, '5': 9, '10': 'title'},
    {'1': 'when_time_millis', '3': 7, '4': 1, '5': 3, '10': 'whenTimeMillis'},
    {'1': 'post_time_millis', '3': 8, '4': 1, '5': 3, '10': 'postTimeMillis'},
    {'1': 'package_name', '3': 9, '4': 1, '5': 9, '10': 'packageName'},
    {'1': 'app_name', '3': 10, '4': 1, '5': 9, '10': 'appName'},
    {'1': 'flags', '3': 11, '4': 1, '5': 5, '10': 'flags'},
    {'1': 'user_id', '3': 12, '4': 1, '5': 5, '10': 'userId'},
    {'1': 'group', '3': 13, '4': 1, '5': 9, '10': 'group'},
    {'1': 'is_work_profile', '3': 14, '4': 1, '5': 8, '10': 'isWorkProfile'},
    {'1': 'color', '3': 18, '4': 1, '5': 5, '10': 'color'},
    {'1': 'is_interruptible', '3': 19, '4': 1, '5': 8, '10': 'isInterruptible'},
    {
      '1': 'should_only_alert_once',
      '3': 20,
      '4': 1,
      '5': 8,
      '10': 'shouldOnlyAlertOnce'
    },
    {
      '1': 'group_alert_behavior',
      '3': 21,
      '4': 1,
      '5': 5,
      '10': 'groupAlertBehavior'
    },
    {'1': 'bridge_tag', '3': 22, '4': 1, '5': 9, '10': 'bridgeTag'},
    {'1': 'sub_text', '3': 23, '4': 1, '5': 9, '10': 'subText'},
    {
      '1': 'content_intent_id',
      '3': 24,
      '4': 1,
      '5': 9,
      '10': 'contentIntentId'
    },
    {'1': 'is_emergency', '3': 25, '4': 1, '5': 8, '10': 'isEmergency'},
    {
      '1': 'style',
      '3': 26,
      '4': 1,
      '5': 11,
      '6': '.oplus.notification.NotificationStyleProto',
      '10': 'style'
    },
  ],
};

/// Descriptor for `ParsedNotificationProto`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List parsedNotificationProtoDescriptor = $convert.base64Decode(
    'ChdQYXJzZWROb3RpZmljYXRpb25Qcm90bxIOCgJpZBgBIAEoBVICaWQSEAoDa2V5GAIgASgJUg'
    'NrZXkSGwoJZ3JvdXBfa2V5GAMgASgJUghncm91cEtleRIoChBpc19ncm91cF9zdW1tYXJ5GAQg'
    'ASgIUg5pc0dyb3VwU3VtbWFyeRIQCgN0YWcYBSABKAlSA3RhZxIUCgV0aXRsZRgGIAEoCVIFdG'
    'l0bGUSKAoQd2hlbl90aW1lX21pbGxpcxgHIAEoA1IOd2hlblRpbWVNaWxsaXMSKAoQcG9zdF90'
    'aW1lX21pbGxpcxgIIAEoA1IOcG9zdFRpbWVNaWxsaXMSIQoMcGFja2FnZV9uYW1lGAkgASgJUg'
    'twYWNrYWdlTmFtZRIZCghhcHBfbmFtZRgKIAEoCVIHYXBwTmFtZRIUCgVmbGFncxgLIAEoBVIF'
    'ZmxhZ3MSFwoHdXNlcl9pZBgMIAEoBVIGdXNlcklkEhQKBWdyb3VwGA0gASgJUgVncm91cBImCg'
    '9pc193b3JrX3Byb2ZpbGUYDiABKAhSDWlzV29ya1Byb2ZpbGUSFAoFY29sb3IYEiABKAVSBWNv'
    'bG9yEikKEGlzX2ludGVycnVwdGlibGUYEyABKAhSD2lzSW50ZXJydXB0aWJsZRIzChZzaG91bG'
    'Rfb25seV9hbGVydF9vbmNlGBQgASgIUhNzaG91bGRPbmx5QWxlcnRPbmNlEjAKFGdyb3VwX2Fs'
    'ZXJ0X2JlaGF2aW9yGBUgASgFUhJncm91cEFsZXJ0QmVoYXZpb3ISHQoKYnJpZGdlX3RhZxgWIA'
    'EoCVIJYnJpZGdlVGFnEhkKCHN1Yl90ZXh0GBcgASgJUgdzdWJUZXh0EioKEWNvbnRlbnRfaW50'
    'ZW50X2lkGBggASgJUg9jb250ZW50SW50ZW50SWQSIQoMaXNfZW1lcmdlbmN5GBkgASgIUgtpc0'
    'VtZXJnZW5jeRJACgVzdHlsZRgaIAEoCzIqLm9wbHVzLm5vdGlmaWNhdGlvbi5Ob3RpZmljYXRp'
    'b25TdHlsZVByb3RvUgVzdHlsZQ==');

@$core.Deprecated('Use simpleNotificationProtoDescriptor instead')
const SimpleNotificationProto$json = {
  '1': 'SimpleNotificationProto',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 5, '10': 'id'},
    {'1': 'key', '3': 2, '4': 1, '5': 9, '10': 'key'},
    {'1': 'tag', '3': 3, '4': 1, '5': 9, '10': 'tag'},
    {'1': 'pkg_name', '3': 4, '4': 1, '5': 9, '10': 'pkgName'},
    {'1': 'post_time', '3': 5, '4': 1, '5': 3, '10': 'postTime'},
  ],
};

/// Descriptor for `SimpleNotificationProto`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List simpleNotificationProtoDescriptor = $convert.base64Decode(
    'ChdTaW1wbGVOb3RpZmljYXRpb25Qcm90bxIOCgJpZBgBIAEoBVICaWQSEAoDa2V5GAIgASgJUg'
    'NrZXkSEAoDdGFnGAMgASgJUgN0YWcSGQoIcGtnX25hbWUYBCABKAlSB3BrZ05hbWUSGwoJcG9z'
    'dF90aW1lGAUgASgDUghwb3N0VGltZQ==');

@$core.Deprecated('Use dismissNotificationProtoDescriptor instead')
const DismissNotificationProto$json = {
  '1': 'DismissNotificationProto',
  '2': [
    {
      '1': 'ntfs',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.oplus.notification.SimpleNotificationProto',
      '10': 'ntfs'
    },
    {'1': 'is_remove_all', '3': 2, '4': 1, '5': 8, '10': 'isRemoveAll'},
  ],
};

/// Descriptor for `DismissNotificationProto`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List dismissNotificationProtoDescriptor = $convert.base64Decode(
    'ChhEaXNtaXNzTm90aWZpY2F0aW9uUHJvdG8SPwoEbnRmcxgBIAMoCzIrLm9wbHVzLm5vdGlmaW'
    'NhdGlvbi5TaW1wbGVOb3RpZmljYXRpb25Qcm90b1IEbnRmcxIiCg1pc19yZW1vdmVfYWxsGAIg'
    'ASgIUgtpc1JlbW92ZUFsbA==');

@$core.Deprecated('Use notificationStyleProtoDescriptor instead')
const NotificationStyleProto$json = {
  '1': 'NotificationStyleProto',
  '2': [
    {'1': 'style_type', '3': 1, '4': 1, '5': 9, '10': 'styleType'},
    {
      '1': 'verify_code',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.oplus.notification.VerifyCodeStyleProto',
      '10': 'verifyCode'
    },
    {
      '1': 'standard_style',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.oplus.notification.StandardStyleProto',
      '10': 'standardStyle'
    },
  ],
};

/// Descriptor for `NotificationStyleProto`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List notificationStyleProtoDescriptor = $convert.base64Decode(
    'ChZOb3RpZmljYXRpb25TdHlsZVByb3RvEh0KCnN0eWxlX3R5cGUYASABKAlSCXN0eWxlVHlwZR'
    'JJCgt2ZXJpZnlfY29kZRgIIAEoCzIoLm9wbHVzLm5vdGlmaWNhdGlvbi5WZXJpZnlDb2RlU3R5'
    'bGVQcm90b1IKdmVyaWZ5Q29kZRJNCg5zdGFuZGFyZF9zdHlsZRgCIAEoCzImLm9wbHVzLm5vdG'
    'lmaWNhdGlvbi5TdGFuZGFyZFN0eWxlUHJvdG9SDXN0YW5kYXJkU3R5bGU=');

@$core.Deprecated('Use standardStyleProtoDescriptor instead')
const StandardStyleProto$json = {
  '1': 'StandardStyleProto',
  '2': [
    {'1': 'body', '3': 1, '4': 1, '5': 9, '10': 'body'},
  ],
};

/// Descriptor for `StandardStyleProto`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List standardStyleProtoDescriptor = $convert
    .base64Decode('ChJTdGFuZGFyZFN0eWxlUHJvdG8SEgoEYm9keRgBIAEoCVIEYm9keQ==');

@$core.Deprecated('Use verifyCodeStyleProtoDescriptor instead')
const VerifyCodeStyleProto$json = {
  '1': 'VerifyCodeStyleProto',
  '2': [
    {'1': 'body', '3': 1, '4': 1, '5': 9, '10': 'body'},
    {'1': 'verify_code', '3': 2, '4': 1, '5': 9, '10': 'verifyCode'},
    {'1': 'uuid_key', '3': 3, '4': 1, '5': 9, '10': 'uuidKey'},
    {
      '1': 'verify_code_encode',
      '3': 4,
      '4': 1,
      '5': 12,
      '10': 'verifyCodeEncode'
    },
  ],
};

/// Descriptor for `VerifyCodeStyleProto`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verifyCodeStyleProtoDescriptor = $convert.base64Decode(
    'ChRWZXJpZnlDb2RlU3R5bGVQcm90bxISCgRib2R5GAEgASgJUgRib2R5Eh8KC3ZlcmlmeV9jb2'
    'RlGAIgASgJUgp2ZXJpZnlDb2RlEhkKCHV1aWRfa2V5GAMgASgJUgd1dWlkS2V5EiwKEnZlcmlm'
    'eV9jb2RlX2VuY29kZRgEIAEoDFIQdmVyaWZ5Q29kZUVuY29kZQ==');

@$core.Deprecated('Use negotiateDescriptor instead')
const Negotiate$json = {
  '1': 'Negotiate',
  '2': [
    {'1': 'uuid', '3': 1, '4': 1, '5': 9, '10': 'uuid'},
    {'1': 'pub_key', '3': 2, '4': 1, '5': 12, '10': 'pubKey'},
    {'1': 'mode', '3': 3, '4': 1, '5': 5, '10': 'mode'},
  ],
};

/// Descriptor for `Negotiate`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List negotiateDescriptor = $convert.base64Decode(
    'CglOZWdvdGlhdGUSEgoEdXVpZBgBIAEoCVIEdXVpZBIXCgdwdWJfa2V5GAIgASgMUgZwdWJLZX'
    'kSEgoEbW9kZRgDIAEoBVIEbW9kZQ==');
