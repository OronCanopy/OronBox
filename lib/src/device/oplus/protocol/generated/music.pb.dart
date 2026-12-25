// This is a generated file - do not edit.
//
// Generated from music.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class MusicFileInfo extends $pb.GeneratedMessage {
  factory MusicFileInfo({
    $core.String? musicName,
    $core.String? musicTitle,
    $core.String? musicArtist,
    $core.String? musicAlbum,
  }) {
    final result = create();
    if (musicName != null) result.musicName = musicName;
    if (musicTitle != null) result.musicTitle = musicTitle;
    if (musicArtist != null) result.musicArtist = musicArtist;
    if (musicAlbum != null) result.musicAlbum = musicAlbum;
    return result;
  }

  MusicFileInfo._();

  factory MusicFileInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory MusicFileInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MusicFileInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.music'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'musicName')
    ..aOS(2, _omitFieldNames ? '' : 'musicTitle')
    ..aOS(3, _omitFieldNames ? '' : 'musicArtist')
    ..aOS(4, _omitFieldNames ? '' : 'musicAlbum')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MusicFileInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MusicFileInfo copyWith(void Function(MusicFileInfo) updates) =>
      super.copyWith((message) => updates(message as MusicFileInfo))
          as MusicFileInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static MusicFileInfo create() => MusicFileInfo._();
  @$core.override
  MusicFileInfo createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static MusicFileInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MusicFileInfo>(create);
  static MusicFileInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get musicName => $_getSZ(0);
  @$pb.TagNumber(1)
  set musicName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMusicName() => $_has(0);
  @$pb.TagNumber(1)
  void clearMusicName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get musicTitle => $_getSZ(1);
  @$pb.TagNumber(2)
  set musicTitle($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMusicTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearMusicTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get musicArtist => $_getSZ(2);
  @$pb.TagNumber(3)
  set musicArtist($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMusicArtist() => $_has(2);
  @$pb.TagNumber(3)
  void clearMusicArtist() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get musicAlbum => $_getSZ(3);
  @$pb.TagNumber(4)
  set musicAlbum($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMusicAlbum() => $_has(3);
  @$pb.TagNumber(4)
  void clearMusicAlbum() => $_clearField(4);
}

class SyncMusicFiles extends $pb.GeneratedMessage {
  factory SyncMusicFiles({
    $core.int? packTotal,
    $core.int? dataIndex,
    $core.Iterable<MusicFileInfo>? musicFiles,
  }) {
    final result = create();
    if (packTotal != null) result.packTotal = packTotal;
    if (dataIndex != null) result.dataIndex = dataIndex;
    if (musicFiles != null) result.musicFiles.addAll(musicFiles);
    return result;
  }

  SyncMusicFiles._();

  factory SyncMusicFiles.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SyncMusicFiles.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SyncMusicFiles',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.music'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'packTotal')
    ..aI(2, _omitFieldNames ? '' : 'dataIndex')
    ..pPM<MusicFileInfo>(3, _omitFieldNames ? '' : 'musicFiles',
        subBuilder: MusicFileInfo.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncMusicFiles clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncMusicFiles copyWith(void Function(SyncMusicFiles) updates) =>
      super.copyWith((message) => updates(message as SyncMusicFiles))
          as SyncMusicFiles;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SyncMusicFiles create() => SyncMusicFiles._();
  @$core.override
  SyncMusicFiles createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SyncMusicFiles getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SyncMusicFiles>(create);
  static SyncMusicFiles? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get packTotal => $_getIZ(0);
  @$pb.TagNumber(1)
  set packTotal($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPackTotal() => $_has(0);
  @$pb.TagNumber(1)
  void clearPackTotal() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get dataIndex => $_getIZ(1);
  @$pb.TagNumber(2)
  set dataIndex($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDataIndex() => $_has(1);
  @$pb.TagNumber(2)
  void clearDataIndex() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<MusicFileInfo> get musicFiles => $_getList(2);
}

class RspMusicFiles extends $pb.GeneratedMessage {
  factory RspMusicFiles({
    $core.int? packTotal,
    $core.int? dataIndex,
    $core.Iterable<MusicFileInfo>? musicFiles,
  }) {
    final result = create();
    if (packTotal != null) result.packTotal = packTotal;
    if (dataIndex != null) result.dataIndex = dataIndex;
    if (musicFiles != null) result.musicFiles.addAll(musicFiles);
    return result;
  }

  RspMusicFiles._();

  factory RspMusicFiles.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RspMusicFiles.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RspMusicFiles',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.music'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'packTotal')
    ..aI(2, _omitFieldNames ? '' : 'dataIndex')
    ..pPM<MusicFileInfo>(3, _omitFieldNames ? '' : 'musicFiles',
        subBuilder: MusicFileInfo.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RspMusicFiles clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RspMusicFiles copyWith(void Function(RspMusicFiles) updates) =>
      super.copyWith((message) => updates(message as RspMusicFiles))
          as RspMusicFiles;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RspMusicFiles create() => RspMusicFiles._();
  @$core.override
  RspMusicFiles createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RspMusicFiles getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RspMusicFiles>(create);
  static RspMusicFiles? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get packTotal => $_getIZ(0);
  @$pb.TagNumber(1)
  set packTotal($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPackTotal() => $_has(0);
  @$pb.TagNumber(1)
  void clearPackTotal() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get dataIndex => $_getIZ(1);
  @$pb.TagNumber(2)
  set dataIndex($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDataIndex() => $_has(1);
  @$pb.TagNumber(2)
  void clearDataIndex() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<MusicFileInfo> get musicFiles => $_getList(2);
}

class DelMusicFiles extends $pb.GeneratedMessage {
  factory DelMusicFiles({
    $core.int? packTotal,
    $core.int? dataIndex,
    $core.Iterable<MusicFileInfo>? musicFiles,
  }) {
    final result = create();
    if (packTotal != null) result.packTotal = packTotal;
    if (dataIndex != null) result.dataIndex = dataIndex;
    if (musicFiles != null) result.musicFiles.addAll(musicFiles);
    return result;
  }

  DelMusicFiles._();

  factory DelMusicFiles.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DelMusicFiles.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DelMusicFiles',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.music'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'packTotal')
    ..aI(2, _omitFieldNames ? '' : 'dataIndex')
    ..pPM<MusicFileInfo>(3, _omitFieldNames ? '' : 'musicFiles',
        subBuilder: MusicFileInfo.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DelMusicFiles clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DelMusicFiles copyWith(void Function(DelMusicFiles) updates) =>
      super.copyWith((message) => updates(message as DelMusicFiles))
          as DelMusicFiles;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DelMusicFiles create() => DelMusicFiles._();
  @$core.override
  DelMusicFiles createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static DelMusicFiles getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DelMusicFiles>(create);
  static DelMusicFiles? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get packTotal => $_getIZ(0);
  @$pb.TagNumber(1)
  set packTotal($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPackTotal() => $_has(0);
  @$pb.TagNumber(1)
  void clearPackTotal() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get dataIndex => $_getIZ(1);
  @$pb.TagNumber(2)
  set dataIndex($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDataIndex() => $_has(1);
  @$pb.TagNumber(2)
  void clearDataIndex() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<MusicFileInfo> get musicFiles => $_getList(2);
}

class MusicSyncHeapInfo extends $pb.GeneratedMessage {
  factory MusicSyncHeapInfo({
    $core.int? fileTotal,
  }) {
    final result = create();
    if (fileTotal != null) result.fileTotal = fileTotal;
    return result;
  }

  MusicSyncHeapInfo._();

  factory MusicSyncHeapInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory MusicSyncHeapInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MusicSyncHeapInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.music'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'fileTotal')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MusicSyncHeapInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MusicSyncHeapInfo copyWith(void Function(MusicSyncHeapInfo) updates) =>
      super.copyWith((message) => updates(message as MusicSyncHeapInfo))
          as MusicSyncHeapInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static MusicSyncHeapInfo create() => MusicSyncHeapInfo._();
  @$core.override
  MusicSyncHeapInfo createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static MusicSyncHeapInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MusicSyncHeapInfo>(create);
  static MusicSyncHeapInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get fileTotal => $_getIZ(0);
  @$pb.TagNumber(1)
  set fileTotal($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFileTotal() => $_has(0);
  @$pb.TagNumber(1)
  void clearFileTotal() => $_clearField(1);
}

class MusicTransErrorCode extends $pb.GeneratedMessage {
  factory MusicTransErrorCode({
    $core.int? errorCode,
  }) {
    final result = create();
    if (errorCode != null) result.errorCode = errorCode;
    return result;
  }

  MusicTransErrorCode._();

  factory MusicTransErrorCode.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory MusicTransErrorCode.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MusicTransErrorCode',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.music'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'errorCode')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MusicTransErrorCode clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MusicTransErrorCode copyWith(void Function(MusicTransErrorCode) updates) =>
      super.copyWith((message) => updates(message as MusicTransErrorCode))
          as MusicTransErrorCode;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static MusicTransErrorCode create() => MusicTransErrorCode._();
  @$core.override
  MusicTransErrorCode createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static MusicTransErrorCode getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MusicTransErrorCode>(create);
  static MusicTransErrorCode? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get errorCode => $_getIZ(0);
  @$pb.TagNumber(1)
  set errorCode($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasErrorCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearErrorCode() => $_clearField(1);
}

class DeviceMusicControlConfig extends $pb.GeneratedMessage {
  factory DeviceMusicControlConfig({
    $core.int? type,
    $core.bool? showControlView,
  }) {
    final result = create();
    if (type != null) result.type = type;
    if (showControlView != null) result.showControlView = showControlView;
    return result;
  }

  DeviceMusicControlConfig._();

  factory DeviceMusicControlConfig.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DeviceMusicControlConfig.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeviceMusicControlConfig',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.music'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'type')
    ..aOB(2, _omitFieldNames ? '' : 'showControlView')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeviceMusicControlConfig clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeviceMusicControlConfig copyWith(
          void Function(DeviceMusicControlConfig) updates) =>
      super.copyWith((message) => updates(message as DeviceMusicControlConfig))
          as DeviceMusicControlConfig;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DeviceMusicControlConfig create() => DeviceMusicControlConfig._();
  @$core.override
  DeviceMusicControlConfig createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static DeviceMusicControlConfig getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeviceMusicControlConfig>(create);
  static DeviceMusicControlConfig? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get type => $_getIZ(0);
  @$pb.TagNumber(1)
  set type($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get showControlView => $_getBF(1);
  @$pb.TagNumber(2)
  set showControlView($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasShowControlView() => $_has(1);
  @$pb.TagNumber(2)
  void clearShowControlView() => $_clearField(2);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
