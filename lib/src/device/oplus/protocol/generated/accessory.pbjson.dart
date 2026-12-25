// This is a generated file - do not edit.
//
// Generated from accessory.proto.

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

@$core.Deprecated('Use headerDescriptor instead')
const Header$json = {
  '1': 'Header',
  '2': [
    {'1': 'anchor', '3': 1, '4': 1, '5': 9, '10': 'anchor'},
    {'1': 'command', '3': 2, '4': 1, '5': 5, '10': 'command'},
    {'1': 'ack', '3': 3, '4': 1, '5': 8, '10': 'ack'},
    {'1': 'version', '3': 4, '4': 1, '5': 5, '10': 'version'},
    {'1': 'error', '3': 6, '4': 1, '5': 5, '10': 'error'},
  ],
};

/// Descriptor for `Header`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List headerDescriptor = $convert.base64Decode(
    'CgZIZWFkZXISFgoGYW5jaG9yGAEgASgJUgZhbmNob3ISGAoHY29tbWFuZBgCIAEoBVIHY29tbW'
    'FuZBIQCgNhY2sYAyABKAhSA2FjaxIYCgd2ZXJzaW9uGAQgASgFUgd2ZXJzaW9uEhQKBWVycm9y'
    'GAYgASgFUgVlcnJvcg==');

@$core.Deprecated('Use faceDescriptor instead')
const Face$json = {
  '1': 'Face',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'version', '3': 2, '4': 1, '5': 9, '10': 'version'},
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
    {'1': 'english_name', '3': 4, '4': 1, '5': 9, '10': 'englishName'},
    {'1': 'current', '3': 18, '4': 1, '5': 8, '10': 'current'},
    {'1': 'hidden', '3': 22, '4': 1, '5': 8, '10': 'hidden'},
    {'1': 'package_name', '3': 23, '4': 1, '5': 9, '10': 'packageName'},
  ],
};

/// Descriptor for `Face`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List faceDescriptor = $convert.base64Decode(
    'CgRGYWNlEg4KAmlkGAEgASgJUgJpZBIYCgd2ZXJzaW9uGAIgASgJUgd2ZXJzaW9uEhIKBG5hbW'
    'UYAyABKAlSBG5hbWUSIQoMZW5nbGlzaF9uYW1lGAQgASgJUgtlbmdsaXNoTmFtZRIYCgdjdXJy'
    'ZW50GBIgASgIUgdjdXJyZW50EhYKBmhpZGRlbhgWIAEoCFIGaGlkZGVuEiEKDHBhY2thZ2Vfbm'
    'FtZRgXIAEoCVILcGFja2FnZU5hbWU=');

@$core.Deprecated('Use facesDescriptor instead')
const Faces$json = {
  '1': 'Faces',
  '2': [
    {'1': 'current', '3': 1, '4': 1, '5': 9, '10': 'current'},
    {'1': 'limit', '3': 2, '4': 1, '5': 5, '10': 'limit'},
    {
      '1': 'items',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.oplus.accessory.Face',
      '10': 'items'
    },
  ],
};

/// Descriptor for `Faces`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List facesDescriptor = $convert.base64Decode(
    'CgVGYWNlcxIYCgdjdXJyZW50GAEgASgJUgdjdXJyZW50EhQKBWxpbWl0GAIgASgFUgVsaW1pdB'
    'IrCgVpdGVtcxgFIAMoCzIVLm9wbHVzLmFjY2Vzc29yeS5GYWNlUgVpdGVtcw==');

@$core.Deprecated('Use faceActionDescriptor instead')
const FaceAction$json = {
  '1': 'FaceAction',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 5, '10': 'type'},
    {
      '1': 'items',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.oplus.accessory.Face',
      '10': 'items'
    },
  ],
};

/// Descriptor for `FaceAction`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List faceActionDescriptor = $convert.base64Decode(
    'CgpGYWNlQWN0aW9uEhIKBHR5cGUYASABKAVSBHR5cGUSKwoFaXRlbXMYAiADKAsyFS5vcGx1cy'
    '5hY2Nlc3NvcnkuRmFjZVIFaXRlbXM=');

@$core.Deprecated('Use faceCheckDescriptor instead')
const FaceCheck$json = {
  '1': 'FaceCheck',
  '2': [
    {'1': 'size', '3': 1, '4': 1, '5': 5, '10': 'size'},
    {'1': 'id', '3': 3, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `FaceCheck`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List faceCheckDescriptor = $convert.base64Decode(
    'CglGYWNlQ2hlY2sSEgoEc2l6ZRgBIAEoBVIEc2l6ZRIOCgJpZBgDIAEoCVICaWQ=');

@$core.Deprecated('Use faceResultDescriptor instead')
const FaceResult$json = {
  '1': 'FaceResult',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'status', '3': 2, '4': 1, '5': 5, '10': 'status'},
  ],
};

/// Descriptor for `FaceResult`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List faceResultDescriptor = $convert.base64Decode(
    'CgpGYWNlUmVzdWx0Eg4KAmlkGAEgASgJUgJpZBIWCgZzdGF0dXMYAiABKAVSBnN0YXR1cw==');

@$core.Deprecated('Use syncModeDescriptor instead')
const SyncMode$json = {
  '1': 'SyncMode',
  '2': [
    {'1': 'force', '3': 1, '4': 1, '5': 8, '10': 'force'},
  ],
};

/// Descriptor for `SyncMode`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List syncModeDescriptor =
    $convert.base64Decode('CghTeW5jTW9kZRIUCgVmb3JjZRgBIAEoCFIFZm9yY2U=');

@$core.Deprecated('Use faceBodyDescriptor instead')
const FaceBody$json = {
  '1': 'FaceBody',
  '2': [
    {
      '1': 'action',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.oplus.accessory.FaceAction',
      '10': 'action'
    },
    {
      '1': 'list',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.oplus.accessory.Faces',
      '10': 'list'
    },
    {
      '1': 'check',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.oplus.accessory.FaceCheck',
      '10': 'check'
    },
    {
      '1': 'checked',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.oplus.accessory.FaceResult',
      '10': 'checked'
    },
    {
      '1': 'installed',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.oplus.accessory.FaceResult',
      '10': 'installed'
    },
    {
      '1': 'sync',
      '3': 12,
      '4': 1,
      '5': 11,
      '6': '.oplus.accessory.SyncMode',
      '10': 'sync'
    },
  ],
};

/// Descriptor for `FaceBody`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List faceBodyDescriptor = $convert.base64Decode(
    'CghGYWNlQm9keRIzCgZhY3Rpb24YAiABKAsyGy5vcGx1cy5hY2Nlc3NvcnkuRmFjZUFjdGlvbl'
    'IGYWN0aW9uEioKBGxpc3QYBSABKAsyFi5vcGx1cy5hY2Nlc3NvcnkuRmFjZXNSBGxpc3QSMAoF'
    'Y2hlY2sYByABKAsyGi5vcGx1cy5hY2Nlc3NvcnkuRmFjZUNoZWNrUgVjaGVjaxI1CgdjaGVja2'
    'VkGAggASgLMhsub3BsdXMuYWNjZXNzb3J5LkZhY2VSZXN1bHRSB2NoZWNrZWQSOQoJaW5zdGFs'
    'bGVkGAkgASgLMhsub3BsdXMuYWNjZXNzb3J5LkZhY2VSZXN1bHRSCWluc3RhbGxlZBItCgRzeW'
    '5jGAwgASgLMhkub3BsdXMuYWNjZXNzb3J5LlN5bmNNb2RlUgRzeW5j');

@$core.Deprecated('Use faceMessageDescriptor instead')
const FaceMessage$json = {
  '1': 'FaceMessage',
  '2': [
    {
      '1': 'header',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.oplus.accessory.Header',
      '10': 'header'
    },
    {
      '1': 'body',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.oplus.accessory.FaceBody',
      '10': 'body'
    },
  ],
};

/// Descriptor for `FaceMessage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List faceMessageDescriptor = $convert.base64Decode(
    'CgtGYWNlTWVzc2FnZRIvCgZoZWFkZXIYASABKAsyFy5vcGx1cy5hY2Nlc3NvcnkuSGVhZGVyUg'
    'ZoZWFkZXISLQoEYm9keRgDIAEoCzIZLm9wbHVzLmFjY2Vzc29yeS5GYWNlQm9keVIEYm9keQ==');

@$core.Deprecated('Use appDescriptor instead')
const App$json = {
  '1': 'App',
  '2': [
    {'1': 'package_name', '3': 1, '4': 1, '5': 9, '10': 'packageName'},
    {'1': 'version', '3': 2, '4': 1, '5': 9, '10': 'version'},
    {'1': 'type', '3': 3, '4': 1, '5': 5, '10': 'type'},
  ],
};

/// Descriptor for `App`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appDescriptor = $convert.base64Decode(
    'CgNBcHASIQoMcGFja2FnZV9uYW1lGAEgASgJUgtwYWNrYWdlTmFtZRIYCgd2ZXJzaW9uGAIgAS'
    'gJUgd2ZXJzaW9uEhIKBHR5cGUYAyABKAVSBHR5cGU=');

@$core.Deprecated('Use appsDescriptor instead')
const Apps$json = {
  '1': 'Apps',
  '2': [
    {'1': 'total', '3': 1, '4': 1, '5': 5, '10': 'total'},
    {'1': 'count', '3': 2, '4': 1, '5': 5, '10': 'count'},
    {'1': 'page', '3': 3, '4': 1, '5': 5, '10': 'page'},
    {
      '1': 'items',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.oplus.accessory.App',
      '10': 'items'
    },
  ],
};

/// Descriptor for `Apps`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appsDescriptor = $convert.base64Decode(
    'CgRBcHBzEhQKBXRvdGFsGAEgASgFUgV0b3RhbBIUCgVjb3VudBgCIAEoBVIFY291bnQSEgoEcG'
    'FnZRgDIAEoBVIEcGFnZRIqCgVpdGVtcxgEIAMoCzIULm9wbHVzLmFjY2Vzc29yeS5BcHBSBWl0'
    'ZW1z');

@$core.Deprecated('Use appChangeDescriptor instead')
const AppChange$json = {
  '1': 'AppChange',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 5, '10': 'type'},
    {
      '1': 'app',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.oplus.accessory.App',
      '10': 'app'
    },
  ],
};

/// Descriptor for `AppChange`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appChangeDescriptor = $convert.base64Decode(
    'CglBcHBDaGFuZ2USEgoEdHlwZRgBIAEoBVIEdHlwZRImCgNhcHAYAiABKAsyFC5vcGx1cy5hY2'
    'Nlc3NvcnkuQXBwUgNhcHA=');

@$core.Deprecated('Use appStatusDescriptor instead')
const AppStatus$json = {
  '1': 'AppStatus',
  '2': [
    {
      '1': 'app',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.oplus.accessory.App',
      '10': 'app'
    },
    {'1': 'state', '3': 2, '4': 1, '5': 5, '10': 'state'},
    {'1': 'reason', '3': 3, '4': 1, '5': 5, '10': 'reason'},
  ],
};

/// Descriptor for `AppStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appStatusDescriptor = $convert.base64Decode(
    'CglBcHBTdGF0dXMSJgoDYXBwGAEgASgLMhQub3BsdXMuYWNjZXNzb3J5LkFwcFIDYXBwEhQKBX'
    'N0YXRlGAIgASgFUgVzdGF0ZRIWCgZyZWFzb24YAyABKAVSBnJlYXNvbg==');

@$core.Deprecated('Use appCheckDescriptor instead')
const AppCheck$json = {
  '1': 'AppCheck',
  '2': [
    {'1': 'size', '3': 1, '4': 1, '5': 5, '10': 'size'},
  ],
};

/// Descriptor for `AppCheck`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appCheckDescriptor =
    $convert.base64Decode('CghBcHBDaGVjaxISCgRzaXplGAEgASgFUgRzaXpl');

@$core.Deprecated('Use appCheckResultDescriptor instead')
const AppCheckResult$json = {
  '1': 'AppCheckResult',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
  ],
};

/// Descriptor for `AppCheckResult`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appCheckResultDescriptor =
    $convert.base64Decode('Cg5BcHBDaGVja1Jlc3VsdBISCgRjb2RlGAEgASgFUgRjb2Rl');

@$core.Deprecated('Use appBodyDescriptor instead')
const AppBody$json = {
  '1': 'AppBody',
  '2': [
    {
      '1': 'list',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.oplus.accessory.Apps',
      '10': 'list'
    },
    {
      '1': 'status',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.oplus.accessory.AppStatus',
      '10': 'status'
    },
    {
      '1': 'change',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.oplus.accessory.AppChange',
      '10': 'change'
    },
    {
      '1': 'check',
      '3': 16,
      '4': 1,
      '5': 11,
      '6': '.oplus.accessory.AppCheck',
      '10': 'check'
    },
    {
      '1': 'checked',
      '3': 17,
      '4': 1,
      '5': 11,
      '6': '.oplus.accessory.AppCheckResult',
      '10': 'checked'
    },
  ],
};

/// Descriptor for `AppBody`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appBodyDescriptor = $convert.base64Decode(
    'CgdBcHBCb2R5EikKBGxpc3QYAyABKAsyFS5vcGx1cy5hY2Nlc3NvcnkuQXBwc1IEbGlzdBIyCg'
    'ZzdGF0dXMYBSABKAsyGi5vcGx1cy5hY2Nlc3NvcnkuQXBwU3RhdHVzUgZzdGF0dXMSMgoGY2hh'
    'bmdlGAYgASgLMhoub3BsdXMuYWNjZXNzb3J5LkFwcENoYW5nZVIGY2hhbmdlEi8KBWNoZWNrGB'
    'AgASgLMhkub3BsdXMuYWNjZXNzb3J5LkFwcENoZWNrUgVjaGVjaxI5CgdjaGVja2VkGBEgASgL'
    'Mh8ub3BsdXMuYWNjZXNzb3J5LkFwcENoZWNrUmVzdWx0UgdjaGVja2Vk');

@$core.Deprecated('Use appHeaderDescriptor instead')
const AppHeader$json = {
  '1': 'AppHeader',
  '2': [
    {'1': 'anchor', '3': 1, '4': 1, '5': 9, '10': 'anchor'},
    {'1': 'command', '3': 2, '4': 1, '5': 5, '10': 'command'},
    {'1': 'ack', '3': 3, '4': 1, '5': 8, '10': 'ack'},
    {'1': 'version', '3': 4, '4': 1, '5': 5, '10': 'version'},
    {'1': 'body_md5', '3': 6, '4': 1, '5': 9, '10': 'bodyMd5'},
  ],
};

/// Descriptor for `AppHeader`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appHeaderDescriptor = $convert.base64Decode(
    'CglBcHBIZWFkZXISFgoGYW5jaG9yGAEgASgJUgZhbmNob3ISGAoHY29tbWFuZBgCIAEoBVIHY2'
    '9tbWFuZBIQCgNhY2sYAyABKAhSA2FjaxIYCgd2ZXJzaW9uGAQgASgFUgd2ZXJzaW9uEhkKCGJv'
    'ZHlfbWQ1GAYgASgJUgdib2R5TWQ1');

@$core.Deprecated('Use appMessageDescriptor instead')
const AppMessage$json = {
  '1': 'AppMessage',
  '2': [
    {
      '1': 'header',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.oplus.accessory.AppHeader',
      '10': 'header'
    },
    {
      '1': 'body',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.oplus.accessory.AppBody',
      '10': 'body'
    },
  ],
};

/// Descriptor for `AppMessage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appMessageDescriptor = $convert.base64Decode(
    'CgpBcHBNZXNzYWdlEjIKBmhlYWRlchgBIAEoCzIaLm9wbHVzLmFjY2Vzc29yeS5BcHBIZWFkZX'
    'JSBmhlYWRlchIsCgRib2R5GAIgASgLMhgub3BsdXMuYWNjZXNzb3J5LkFwcEJvZHlSBGJvZHk=');

@$core.Deprecated('Use networkStateDescriptor instead')
const NetworkState$json = {
  '1': 'NetworkState',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '10': 'enabled'},
    {'1': 'type', '3': 2, '4': 1, '5': 5, '10': 'type'},
    {'1': 'name', '3': 5, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `NetworkState`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List networkStateDescriptor = $convert.base64Decode(
    'CgxOZXR3b3JrU3RhdGUSGAoHZW5hYmxlZBgBIAEoCFIHZW5hYmxlZBISCgR0eXBlGAIgASgFUg'
    'R0eXBlEhIKBG5hbWUYBSABKAlSBG5hbWU=');

@$core.Deprecated('Use httpChunkDescriptor instead')
const HttpChunk$json = {
  '1': 'HttpChunk',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
    {'1': 'total', '3': 2, '4': 1, '5': 5, '10': 'total'},
    {'1': 'number', '3': 3, '4': 1, '5': 5, '10': 'number'},
    {'1': 'data', '3': 4, '4': 1, '5': 12, '10': 'data'},
  ],
};

/// Descriptor for `HttpChunk`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List httpChunkDescriptor = $convert.base64Decode(
    'CglIdHRwQ2h1bmsSDgoCaWQYASABKANSAmlkEhQKBXRvdGFsGAIgASgFUgV0b3RhbBIWCgZudW'
    '1iZXIYAyABKAVSBm51bWJlchISCgRkYXRhGAQgASgMUgRkYXRh');

@$core.Deprecated('Use httpRequestDescriptor instead')
const HttpRequest$json = {
  '1': 'HttpRequest',
  '2': [
    {'1': 'url', '3': 1, '4': 1, '5': 9, '10': 'url'},
    {'1': 'method', '3': 2, '4': 1, '5': 5, '10': 'method'},
    {
      '1': 'headers',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.oplus.accessory.HttpRequest.HeadersEntry',
      '10': 'headers'
    },
    {'1': 'timeout', '3': 4, '4': 1, '5': 5, '10': 'timeout'},
    {'1': 'body', '3': 5, '4': 1, '5': 12, '10': 'body'},
  ],
  '3': [HttpRequest_HeadersEntry$json],
};

@$core.Deprecated('Use httpRequestDescriptor instead')
const HttpRequest_HeadersEntry$json = {
  '1': 'HeadersEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `HttpRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List httpRequestDescriptor = $convert.base64Decode(
    'CgtIdHRwUmVxdWVzdBIQCgN1cmwYASABKAlSA3VybBIWCgZtZXRob2QYAiABKAVSBm1ldGhvZB'
    'JDCgdoZWFkZXJzGAMgAygLMikub3BsdXMuYWNjZXNzb3J5Lkh0dHBSZXF1ZXN0LkhlYWRlcnNF'
    'bnRyeVIHaGVhZGVycxIYCgd0aW1lb3V0GAQgASgFUgd0aW1lb3V0EhIKBGJvZHkYBSABKAxSBG'
    'JvZHkaOgoMSGVhZGVyc0VudHJ5EhAKA2tleRgBIAEoCVIDa2V5EhQKBXZhbHVlGAIgASgJUgV2'
    'YWx1ZToCOAE=');

@$core.Deprecated('Use httpResponseDescriptor instead')
const HttpResponse$json = {
  '1': 'HttpResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {
      '1': 'headers',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.oplus.accessory.HttpResponse.HeadersEntry',
      '10': 'headers'
    },
    {'1': 'body', '3': 3, '4': 1, '5': 12, '10': 'body'},
  ],
  '3': [HttpResponse_HeadersEntry$json],
};

@$core.Deprecated('Use httpResponseDescriptor instead')
const HttpResponse_HeadersEntry$json = {
  '1': 'HeadersEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `HttpResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List httpResponseDescriptor = $convert.base64Decode(
    'CgxIdHRwUmVzcG9uc2USEgoEY29kZRgBIAEoBVIEY29kZRJECgdoZWFkZXJzGAIgAygLMioub3'
    'BsdXMuYWNjZXNzb3J5Lkh0dHBSZXNwb25zZS5IZWFkZXJzRW50cnlSB2hlYWRlcnMSEgoEYm9k'
    'eRgDIAEoDFIEYm9keRo6CgxIZWFkZXJzRW50cnkSEAoDa2V5GAEgASgJUgNrZXkSFAoFdmFsdW'
    'UYAiABKAlSBXZhbHVlOgI4AQ==');

@$core.Deprecated('Use setupStateDescriptor instead')
const SetupState$json = {
  '1': 'SetupState',
  '2': [
    {'1': 'result', '3': 1, '4': 1, '5': 5, '10': 'result'},
  ],
};

/// Descriptor for `SetupState`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setupStateDescriptor =
    $convert.base64Decode('CgpTZXR1cFN0YXRlEhYKBnJlc3VsdBgBIAEoBVIGcmVzdWx0');

@$core.Deprecated('Use startSettingDescriptor instead')
const StartSetting$json = {
  '1': 'StartSetting',
  '2': [
    {'1': 'start', '3': 1, '4': 1, '5': 5, '10': 'start'},
    {'1': 'result', '3': 2, '4': 1, '5': 5, '10': 'result'},
  ],
};

/// Descriptor for `StartSetting`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startSettingDescriptor = $convert.base64Decode(
    'CgxTdGFydFNldHRpbmcSFAoFc3RhcnQYASABKAVSBXN0YXJ0EhYKBnJlc3VsdBgCIAEoBVIGcm'
    'VzdWx0');

@$core.Deprecated('Use capabilitySyncDescriptor instead')
const CapabilitySync$json = {
  '1': 'CapabilitySync',
  '2': [
    {'1': 'end_result', '3': 2, '4': 1, '5': 5, '10': 'endResult'},
    {'1': 'end_accept', '3': 3, '4': 1, '5': 5, '10': 'endAccept'},
    {'1': 'start_result', '3': 4, '4': 1, '5': 5, '10': 'startResult'},
    {'1': 'start_accept', '3': 5, '4': 1, '5': 5, '10': 'startAccept'},
    {'1': 'more_data', '3': 6, '4': 1, '5': 5, '10': 'moreData'},
    {'1': 'has_more', '3': 9, '4': 1, '5': 8, '10': 'hasMore'},
  ],
};

/// Descriptor for `CapabilitySync`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List capabilitySyncDescriptor = $convert.base64Decode(
    'Cg5DYXBhYmlsaXR5U3luYxIdCgplbmRfcmVzdWx0GAIgASgFUgllbmRSZXN1bHQSHQoKZW5kX2'
    'FjY2VwdBgDIAEoBVIJZW5kQWNjZXB0EiEKDHN0YXJ0X3Jlc3VsdBgEIAEoBVILc3RhcnRSZXN1'
    'bHQSIQoMc3RhcnRfYWNjZXB0GAUgASgFUgtzdGFydEFjY2VwdBIbCgltb3JlX2RhdGEYBiABKA'
    'VSCG1vcmVEYXRhEhkKCGhhc19tb3JlGAkgASgIUgdoYXNNb3Jl');
