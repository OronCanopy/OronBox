// This is a generated file - do not edit.
//
// Generated from music.proto.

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

@$core.Deprecated('Use musicFileInfoDescriptor instead')
const MusicFileInfo$json = {
  '1': 'MusicFileInfo',
  '2': [
    {'1': 'music_name', '3': 1, '4': 1, '5': 9, '10': 'musicName'},
    {'1': 'music_title', '3': 2, '4': 1, '5': 9, '10': 'musicTitle'},
    {'1': 'music_artist', '3': 3, '4': 1, '5': 9, '10': 'musicArtist'},
    {'1': 'music_album', '3': 4, '4': 1, '5': 9, '10': 'musicAlbum'},
  ],
};

/// Descriptor for `MusicFileInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List musicFileInfoDescriptor = $convert.base64Decode(
    'Cg1NdXNpY0ZpbGVJbmZvEh0KCm11c2ljX25hbWUYASABKAlSCW11c2ljTmFtZRIfCgttdXNpY1'
    '90aXRsZRgCIAEoCVIKbXVzaWNUaXRsZRIhCgxtdXNpY19hcnRpc3QYAyABKAlSC211c2ljQXJ0'
    'aXN0Eh8KC211c2ljX2FsYnVtGAQgASgJUgptdXNpY0FsYnVt');

@$core.Deprecated('Use syncMusicFilesDescriptor instead')
const SyncMusicFiles$json = {
  '1': 'SyncMusicFiles',
  '2': [
    {'1': 'pack_total', '3': 1, '4': 1, '5': 5, '10': 'packTotal'},
    {'1': 'data_index', '3': 2, '4': 1, '5': 5, '10': 'dataIndex'},
    {
      '1': 'music_files',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.oplus.music.MusicFileInfo',
      '10': 'musicFiles'
    },
  ],
};

/// Descriptor for `SyncMusicFiles`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List syncMusicFilesDescriptor = $convert.base64Decode(
    'Cg5TeW5jTXVzaWNGaWxlcxIdCgpwYWNrX3RvdGFsGAEgASgFUglwYWNrVG90YWwSHQoKZGF0YV'
    '9pbmRleBgCIAEoBVIJZGF0YUluZGV4EjsKC211c2ljX2ZpbGVzGAMgAygLMhoub3BsdXMubXVz'
    'aWMuTXVzaWNGaWxlSW5mb1IKbXVzaWNGaWxlcw==');

@$core.Deprecated('Use rspMusicFilesDescriptor instead')
const RspMusicFiles$json = {
  '1': 'RspMusicFiles',
  '2': [
    {'1': 'pack_total', '3': 1, '4': 1, '5': 5, '10': 'packTotal'},
    {'1': 'data_index', '3': 2, '4': 1, '5': 5, '10': 'dataIndex'},
    {
      '1': 'music_files',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.oplus.music.MusicFileInfo',
      '10': 'musicFiles'
    },
  ],
};

/// Descriptor for `RspMusicFiles`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List rspMusicFilesDescriptor = $convert.base64Decode(
    'Cg1Sc3BNdXNpY0ZpbGVzEh0KCnBhY2tfdG90YWwYASABKAVSCXBhY2tUb3RhbBIdCgpkYXRhX2'
    'luZGV4GAIgASgFUglkYXRhSW5kZXgSOwoLbXVzaWNfZmlsZXMYAyADKAsyGi5vcGx1cy5tdXNp'
    'Yy5NdXNpY0ZpbGVJbmZvUgptdXNpY0ZpbGVz');

@$core.Deprecated('Use delMusicFilesDescriptor instead')
const DelMusicFiles$json = {
  '1': 'DelMusicFiles',
  '2': [
    {'1': 'pack_total', '3': 1, '4': 1, '5': 5, '10': 'packTotal'},
    {'1': 'data_index', '3': 2, '4': 1, '5': 5, '10': 'dataIndex'},
    {
      '1': 'music_files',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.oplus.music.MusicFileInfo',
      '10': 'musicFiles'
    },
  ],
};

/// Descriptor for `DelMusicFiles`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List delMusicFilesDescriptor = $convert.base64Decode(
    'Cg1EZWxNdXNpY0ZpbGVzEh0KCnBhY2tfdG90YWwYASABKAVSCXBhY2tUb3RhbBIdCgpkYXRhX2'
    'luZGV4GAIgASgFUglkYXRhSW5kZXgSOwoLbXVzaWNfZmlsZXMYAyADKAsyGi5vcGx1cy5tdXNp'
    'Yy5NdXNpY0ZpbGVJbmZvUgptdXNpY0ZpbGVz');

@$core.Deprecated('Use musicSyncHeapInfoDescriptor instead')
const MusicSyncHeapInfo$json = {
  '1': 'MusicSyncHeapInfo',
  '2': [
    {'1': 'file_total', '3': 1, '4': 1, '5': 5, '10': 'fileTotal'},
  ],
};

/// Descriptor for `MusicSyncHeapInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List musicSyncHeapInfoDescriptor = $convert.base64Decode(
    'ChFNdXNpY1N5bmNIZWFwSW5mbxIdCgpmaWxlX3RvdGFsGAEgASgFUglmaWxlVG90YWw=');

@$core.Deprecated('Use musicTransErrorCodeDescriptor instead')
const MusicTransErrorCode$json = {
  '1': 'MusicTransErrorCode',
  '2': [
    {'1': 'error_code', '3': 1, '4': 1, '5': 5, '10': 'errorCode'},
  ],
};

/// Descriptor for `MusicTransErrorCode`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List musicTransErrorCodeDescriptor = $convert.base64Decode(
    'ChNNdXNpY1RyYW5zRXJyb3JDb2RlEh0KCmVycm9yX2NvZGUYASABKAVSCWVycm9yQ29kZQ==');

@$core.Deprecated('Use deviceMusicControlConfigDescriptor instead')
const DeviceMusicControlConfig$json = {
  '1': 'DeviceMusicControlConfig',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 5, '10': 'type'},
    {'1': 'show_control_view', '3': 2, '4': 1, '5': 8, '10': 'showControlView'},
  ],
};

/// Descriptor for `DeviceMusicControlConfig`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deviceMusicControlConfigDescriptor =
    $convert.base64Decode(
        'ChhEZXZpY2VNdXNpY0NvbnRyb2xDb25maWcSEgoEdHlwZRgBIAEoBVIEdHlwZRIqChFzaG93X2'
        'NvbnRyb2xfdmlldxgCIAEoCFIPc2hvd0NvbnRyb2xWaWV3');
