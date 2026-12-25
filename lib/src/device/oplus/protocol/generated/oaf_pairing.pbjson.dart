// This is a generated file - do not edit.
//
// Generated from oaf_pairing.proto.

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

@$core.Deprecated('Use ukeyMessageDescriptor instead')
const UkeyMessage$json = {
  '1': 'UkeyMessage',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 5, '10': 'type'},
    {'1': 'data', '3': 2, '4': 1, '5': 12, '10': 'data'},
  ],
};

/// Descriptor for `UkeyMessage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ukeyMessageDescriptor = $convert.base64Decode(
    'CgtVa2V5TWVzc2FnZRISCgR0eXBlGAEgASgFUgR0eXBlEhIKBGRhdGEYAiABKAxSBGRhdGE=');

@$core.Deprecated('Use cipherCommitmentDescriptor instead')
const CipherCommitment$json = {
  '1': 'CipherCommitment',
  '2': [
    {'1': 'cipher', '3': 1, '4': 1, '5': 5, '10': 'cipher'},
    {'1': 'commitment', '3': 2, '4': 1, '5': 12, '10': 'commitment'},
  ],
};

/// Descriptor for `CipherCommitment`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cipherCommitmentDescriptor = $convert.base64Decode(
    'ChBDaXBoZXJDb21taXRtZW50EhYKBmNpcGhlchgBIAEoBVIGY2lwaGVyEh4KCmNvbW1pdG1lbn'
    'QYAiABKAxSCmNvbW1pdG1lbnQ=');

@$core.Deprecated('Use clientInitDescriptor instead')
const ClientInit$json = {
  '1': 'ClientInit',
  '2': [
    {'1': 'version', '3': 1, '4': 1, '5': 5, '10': 'version'},
    {'1': 'random', '3': 2, '4': 1, '5': 12, '10': 'random'},
    {
      '1': 'commitments',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.oplus.oaf.CipherCommitment',
      '10': 'commitments'
    },
    {'1': 'next_protocol', '3': 4, '4': 1, '5': 9, '10': 'nextProtocol'},
  ],
};

/// Descriptor for `ClientInit`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List clientInitDescriptor = $convert.base64Decode(
    'CgpDbGllbnRJbml0EhgKB3ZlcnNpb24YASABKAVSB3ZlcnNpb24SFgoGcmFuZG9tGAIgASgMUg'
    'ZyYW5kb20SPQoLY29tbWl0bWVudHMYAyADKAsyGy5vcGx1cy5vYWYuQ2lwaGVyQ29tbWl0bWVu'
    'dFILY29tbWl0bWVudHMSIwoNbmV4dF9wcm90b2NvbBgEIAEoCVIMbmV4dFByb3RvY29s');

@$core.Deprecated('Use serverInitDescriptor instead')
const ServerInit$json = {
  '1': 'ServerInit',
  '2': [
    {'1': 'version', '3': 1, '4': 1, '5': 5, '10': 'version'},
    {'1': 'random', '3': 2, '4': 1, '5': 12, '10': 'random'},
    {'1': 'cipher', '3': 3, '4': 1, '5': 5, '10': 'cipher'},
    {'1': 'public_key', '3': 4, '4': 1, '5': 12, '10': 'publicKey'},
  ],
};

/// Descriptor for `ServerInit`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List serverInitDescriptor = $convert.base64Decode(
    'CgpTZXJ2ZXJJbml0EhgKB3ZlcnNpb24YASABKAVSB3ZlcnNpb24SFgoGcmFuZG9tGAIgASgMUg'
    'ZyYW5kb20SFgoGY2lwaGVyGAMgASgFUgZjaXBoZXISHQoKcHVibGljX2tleRgEIAEoDFIJcHVi'
    'bGljS2V5');

@$core.Deprecated('Use clientFinishedDescriptor instead')
const ClientFinished$json = {
  '1': 'ClientFinished',
  '2': [
    {'1': 'public_key', '3': 1, '4': 1, '5': 12, '10': 'publicKey'},
    {'1': 'iv', '3': 2, '4': 1, '5': 12, '10': 'iv'},
  ],
};

/// Descriptor for `ClientFinished`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List clientFinishedDescriptor = $convert.base64Decode(
    'Cg5DbGllbnRGaW5pc2hlZBIdCgpwdWJsaWNfa2V5GAEgASgMUglwdWJsaWNLZXkSDgoCaXYYAi'
    'ABKAxSAml2');

@$core.Deprecated('Use ecPublicKeyDescriptor instead')
const EcPublicKey$json = {
  '1': 'EcPublicKey',
  '2': [
    {'1': 'x', '3': 1, '4': 1, '5': 12, '10': 'x'},
    {'1': 'y', '3': 2, '4': 1, '5': 12, '10': 'y'},
  ],
};

/// Descriptor for `EcPublicKey`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ecPublicKeyDescriptor = $convert
    .base64Decode('CgtFY1B1YmxpY0tleRIMCgF4GAEgASgMUgF4EgwKAXkYAiABKAxSAXk=');

@$core.Deprecated('Use publicKeyDescriptor instead')
const PublicKey$json = {
  '1': 'PublicKey',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 5, '10': 'type'},
    {
      '1': 'ec',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.oplus.oaf.EcPublicKey',
      '10': 'ec'
    },
  ],
};

/// Descriptor for `PublicKey`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List publicKeyDescriptor = $convert.base64Decode(
    'CglQdWJsaWNLZXkSEgoEdHlwZRgBIAEoBVIEdHlwZRImCgJlYxgCIAEoCzIWLm9wbHVzLm9hZi'
    '5FY1B1YmxpY0tleVICZWM=');

@$core.Deprecated('Use kscRecordDescriptor instead')
const KscRecord$json = {
  '1': 'KscRecord',
  '2': [
    {'1': 'remote_device_id', '3': 1, '4': 1, '5': 12, '10': 'remoteDeviceId'},
    {'1': 'local_device_id', '3': 2, '4': 1, '5': 12, '10': 'localDeviceId'},
    {'1': 'alias', '3': 3, '4': 1, '5': 12, '10': 'alias'},
    {'1': 'ksc', '3': 4, '4': 1, '5': 12, '10': 'ksc'},
  ],
};

/// Descriptor for `KscRecord`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List kscRecordDescriptor = $convert.base64Decode(
    'CglLc2NSZWNvcmQSKAoQcmVtb3RlX2RldmljZV9pZBgBIAEoDFIOcmVtb3RlRGV2aWNlSWQSJg'
    'oPbG9jYWxfZGV2aWNlX2lkGAIgASgMUg1sb2NhbERldmljZUlkEhQKBWFsaWFzGAMgASgMUgVh'
    'bGlhcxIQCgNrc2MYBCABKAxSA2tzYw==');
