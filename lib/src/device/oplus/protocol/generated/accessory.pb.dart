// This is a generated file - do not edit.
//
// Generated from accessory.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class Header extends $pb.GeneratedMessage {
  factory Header({
    $core.String? anchor,
    $core.int? command,
    $core.bool? ack,
    $core.int? version,
    $core.int? error,
  }) {
    final result = create();
    if (anchor != null) result.anchor = anchor;
    if (command != null) result.command = command;
    if (ack != null) result.ack = ack;
    if (version != null) result.version = version;
    if (error != null) result.error = error;
    return result;
  }

  Header._();

  factory Header.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Header.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Header',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'anchor')
    ..aI(2, _omitFieldNames ? '' : 'command')
    ..aOB(3, _omitFieldNames ? '' : 'ack')
    ..aI(4, _omitFieldNames ? '' : 'version')
    ..aI(6, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Header clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Header copyWith(void Function(Header) updates) =>
      super.copyWith((message) => updates(message as Header)) as Header;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Header create() => Header._();
  @$core.override
  Header createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Header getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Header>(create);
  static Header? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get anchor => $_getSZ(0);
  @$pb.TagNumber(1)
  set anchor($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAnchor() => $_has(0);
  @$pb.TagNumber(1)
  void clearAnchor() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get command => $_getIZ(1);
  @$pb.TagNumber(2)
  set command($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCommand() => $_has(1);
  @$pb.TagNumber(2)
  void clearCommand() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get ack => $_getBF(2);
  @$pb.TagNumber(3)
  set ack($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAck() => $_has(2);
  @$pb.TagNumber(3)
  void clearAck() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get version => $_getIZ(3);
  @$pb.TagNumber(4)
  set version($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasVersion() => $_has(3);
  @$pb.TagNumber(4)
  void clearVersion() => $_clearField(4);

  @$pb.TagNumber(6)
  $core.int get error => $_getIZ(4);
  @$pb.TagNumber(6)
  set error($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(6)
  $core.bool hasError() => $_has(4);
  @$pb.TagNumber(6)
  void clearError() => $_clearField(6);
}

class Face extends $pb.GeneratedMessage {
  factory Face({
    $core.String? id,
    $core.String? version,
    $core.String? name,
    $core.String? englishName,
    $core.bool? current,
    $core.bool? hidden,
    $core.String? packageName,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (version != null) result.version = version;
    if (name != null) result.name = name;
    if (englishName != null) result.englishName = englishName;
    if (current != null) result.current = current;
    if (hidden != null) result.hidden = hidden;
    if (packageName != null) result.packageName = packageName;
    return result;
  }

  Face._();

  factory Face.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Face.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Face',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'version')
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..aOS(4, _omitFieldNames ? '' : 'englishName')
    ..aOB(18, _omitFieldNames ? '' : 'current')
    ..aOB(22, _omitFieldNames ? '' : 'hidden')
    ..aOS(23, _omitFieldNames ? '' : 'packageName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Face clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Face copyWith(void Function(Face) updates) =>
      super.copyWith((message) => updates(message as Face)) as Face;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Face create() => Face._();
  @$core.override
  Face createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Face getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Face>(create);
  static Face? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get version => $_getSZ(1);
  @$pb.TagNumber(2)
  set version($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasVersion() => $_has(1);
  @$pb.TagNumber(2)
  void clearVersion() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get englishName => $_getSZ(3);
  @$pb.TagNumber(4)
  set englishName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasEnglishName() => $_has(3);
  @$pb.TagNumber(4)
  void clearEnglishName() => $_clearField(4);

  @$pb.TagNumber(18)
  $core.bool get current => $_getBF(4);
  @$pb.TagNumber(18)
  set current($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(18)
  $core.bool hasCurrent() => $_has(4);
  @$pb.TagNumber(18)
  void clearCurrent() => $_clearField(18);

  @$pb.TagNumber(22)
  $core.bool get hidden => $_getBF(5);
  @$pb.TagNumber(22)
  set hidden($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(22)
  $core.bool hasHidden() => $_has(5);
  @$pb.TagNumber(22)
  void clearHidden() => $_clearField(22);

  @$pb.TagNumber(23)
  $core.String get packageName => $_getSZ(6);
  @$pb.TagNumber(23)
  set packageName($core.String value) => $_setString(6, value);
  @$pb.TagNumber(23)
  $core.bool hasPackageName() => $_has(6);
  @$pb.TagNumber(23)
  void clearPackageName() => $_clearField(23);
}

class Faces extends $pb.GeneratedMessage {
  factory Faces({
    $core.String? current,
    $core.int? limit,
    $core.Iterable<Face>? items,
  }) {
    final result = create();
    if (current != null) result.current = current;
    if (limit != null) result.limit = limit;
    if (items != null) result.items.addAll(items);
    return result;
  }

  Faces._();

  factory Faces.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Faces.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Faces',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'current')
    ..aI(2, _omitFieldNames ? '' : 'limit')
    ..pPM<Face>(5, _omitFieldNames ? '' : 'items', subBuilder: Face.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Faces clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Faces copyWith(void Function(Faces) updates) =>
      super.copyWith((message) => updates(message as Faces)) as Faces;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Faces create() => Faces._();
  @$core.override
  Faces createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Faces getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Faces>(create);
  static Faces? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get current => $_getSZ(0);
  @$pb.TagNumber(1)
  set current($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCurrent() => $_has(0);
  @$pb.TagNumber(1)
  void clearCurrent() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get limit => $_getIZ(1);
  @$pb.TagNumber(2)
  set limit($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLimit() => $_has(1);
  @$pb.TagNumber(2)
  void clearLimit() => $_clearField(2);

  @$pb.TagNumber(5)
  $pb.PbList<Face> get items => $_getList(2);
}

class FaceAction extends $pb.GeneratedMessage {
  factory FaceAction({
    $core.int? type,
    $core.Iterable<Face>? items,
  }) {
    final result = create();
    if (type != null) result.type = type;
    if (items != null) result.items.addAll(items);
    return result;
  }

  FaceAction._();

  factory FaceAction.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory FaceAction.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FaceAction',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'type')
    ..pPM<Face>(2, _omitFieldNames ? '' : 'items', subBuilder: Face.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FaceAction clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FaceAction copyWith(void Function(FaceAction) updates) =>
      super.copyWith((message) => updates(message as FaceAction)) as FaceAction;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static FaceAction create() => FaceAction._();
  @$core.override
  FaceAction createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static FaceAction getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FaceAction>(create);
  static FaceAction? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get type => $_getIZ(0);
  @$pb.TagNumber(1)
  set type($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<Face> get items => $_getList(1);
}

class FaceCheck extends $pb.GeneratedMessage {
  factory FaceCheck({
    $core.int? size,
    $core.String? id,
  }) {
    final result = create();
    if (size != null) result.size = size;
    if (id != null) result.id = id;
    return result;
  }

  FaceCheck._();

  factory FaceCheck.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory FaceCheck.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FaceCheck',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'size')
    ..aOS(3, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FaceCheck clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FaceCheck copyWith(void Function(FaceCheck) updates) =>
      super.copyWith((message) => updates(message as FaceCheck)) as FaceCheck;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static FaceCheck create() => FaceCheck._();
  @$core.override
  FaceCheck createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static FaceCheck getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FaceCheck>(create);
  static FaceCheck? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get size => $_getIZ(0);
  @$pb.TagNumber(1)
  set size($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSize() => $_has(0);
  @$pb.TagNumber(1)
  void clearSize() => $_clearField(1);

  @$pb.TagNumber(3)
  $core.String get id => $_getSZ(1);
  @$pb.TagNumber(3)
  set id($core.String value) => $_setString(1, value);
  @$pb.TagNumber(3)
  $core.bool hasId() => $_has(1);
  @$pb.TagNumber(3)
  void clearId() => $_clearField(3);
}

class FaceResult extends $pb.GeneratedMessage {
  factory FaceResult({
    $core.String? id,
    $core.int? status,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (status != null) result.status = status;
    return result;
  }

  FaceResult._();

  factory FaceResult.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory FaceResult.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FaceResult',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aI(2, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FaceResult clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FaceResult copyWith(void Function(FaceResult) updates) =>
      super.copyWith((message) => updates(message as FaceResult)) as FaceResult;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static FaceResult create() => FaceResult._();
  @$core.override
  FaceResult createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static FaceResult getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FaceResult>(create);
  static FaceResult? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get status => $_getIZ(1);
  @$pb.TagNumber(2)
  set status($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStatus() => $_has(1);
  @$pb.TagNumber(2)
  void clearStatus() => $_clearField(2);
}

class SyncMode extends $pb.GeneratedMessage {
  factory SyncMode({
    $core.bool? force,
  }) {
    final result = create();
    if (force != null) result.force = force;
    return result;
  }

  SyncMode._();

  factory SyncMode.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SyncMode.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SyncMode',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aOB(1, _omitFieldNames ? '' : 'force')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncMode clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncMode copyWith(void Function(SyncMode) updates) =>
      super.copyWith((message) => updates(message as SyncMode)) as SyncMode;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SyncMode create() => SyncMode._();
  @$core.override
  SyncMode createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SyncMode getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SyncMode>(create);
  static SyncMode? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get force => $_getBF(0);
  @$pb.TagNumber(1)
  set force($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasForce() => $_has(0);
  @$pb.TagNumber(1)
  void clearForce() => $_clearField(1);
}

class FaceBody extends $pb.GeneratedMessage {
  factory FaceBody({
    FaceAction? action,
    Faces? list,
    FaceCheck? check_7,
    FaceResult? checked,
    FaceResult? installed,
    SyncMode? sync,
  }) {
    final result = create();
    if (action != null) result.action = action;
    if (list != null) result.list = list;
    if (check_7 != null) result.check_7 = check_7;
    if (checked != null) result.checked = checked;
    if (installed != null) result.installed = installed;
    if (sync != null) result.sync = sync;
    return result;
  }

  FaceBody._();

  factory FaceBody.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory FaceBody.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FaceBody',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aOM<FaceAction>(2, _omitFieldNames ? '' : 'action',
        subBuilder: FaceAction.create)
    ..aOM<Faces>(5, _omitFieldNames ? '' : 'list', subBuilder: Faces.create)
    ..aOM<FaceCheck>(7, _omitFieldNames ? '' : 'check',
        subBuilder: FaceCheck.create)
    ..aOM<FaceResult>(8, _omitFieldNames ? '' : 'checked',
        subBuilder: FaceResult.create)
    ..aOM<FaceResult>(9, _omitFieldNames ? '' : 'installed',
        subBuilder: FaceResult.create)
    ..aOM<SyncMode>(12, _omitFieldNames ? '' : 'sync',
        subBuilder: SyncMode.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FaceBody clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FaceBody copyWith(void Function(FaceBody) updates) =>
      super.copyWith((message) => updates(message as FaceBody)) as FaceBody;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static FaceBody create() => FaceBody._();
  @$core.override
  FaceBody createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static FaceBody getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FaceBody>(create);
  static FaceBody? _defaultInstance;

  @$pb.TagNumber(2)
  FaceAction get action => $_getN(0);
  @$pb.TagNumber(2)
  set action(FaceAction value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasAction() => $_has(0);
  @$pb.TagNumber(2)
  void clearAction() => $_clearField(2);
  @$pb.TagNumber(2)
  FaceAction ensureAction() => $_ensure(0);

  @$pb.TagNumber(5)
  Faces get list => $_getN(1);
  @$pb.TagNumber(5)
  set list(Faces value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasList() => $_has(1);
  @$pb.TagNumber(5)
  void clearList() => $_clearField(5);
  @$pb.TagNumber(5)
  Faces ensureList() => $_ensure(1);

  @$pb.TagNumber(7)
  FaceCheck get check_7 => $_getN(2);
  @$pb.TagNumber(7)
  set check_7(FaceCheck value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasCheck_7() => $_has(2);
  @$pb.TagNumber(7)
  void clearCheck_7() => $_clearField(7);
  @$pb.TagNumber(7)
  FaceCheck ensureCheck_7() => $_ensure(2);

  @$pb.TagNumber(8)
  FaceResult get checked => $_getN(3);
  @$pb.TagNumber(8)
  set checked(FaceResult value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasChecked() => $_has(3);
  @$pb.TagNumber(8)
  void clearChecked() => $_clearField(8);
  @$pb.TagNumber(8)
  FaceResult ensureChecked() => $_ensure(3);

  @$pb.TagNumber(9)
  FaceResult get installed => $_getN(4);
  @$pb.TagNumber(9)
  set installed(FaceResult value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasInstalled() => $_has(4);
  @$pb.TagNumber(9)
  void clearInstalled() => $_clearField(9);
  @$pb.TagNumber(9)
  FaceResult ensureInstalled() => $_ensure(4);

  @$pb.TagNumber(12)
  SyncMode get sync => $_getN(5);
  @$pb.TagNumber(12)
  set sync(SyncMode value) => $_setField(12, value);
  @$pb.TagNumber(12)
  $core.bool hasSync() => $_has(5);
  @$pb.TagNumber(12)
  void clearSync() => $_clearField(12);
  @$pb.TagNumber(12)
  SyncMode ensureSync() => $_ensure(5);
}

class FaceMessage extends $pb.GeneratedMessage {
  factory FaceMessage({
    Header? header,
    FaceBody? body,
  }) {
    final result = create();
    if (header != null) result.header = header;
    if (body != null) result.body = body;
    return result;
  }

  FaceMessage._();

  factory FaceMessage.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory FaceMessage.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FaceMessage',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aOM<Header>(1, _omitFieldNames ? '' : 'header', subBuilder: Header.create)
    ..aOM<FaceBody>(3, _omitFieldNames ? '' : 'body',
        subBuilder: FaceBody.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FaceMessage clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FaceMessage copyWith(void Function(FaceMessage) updates) =>
      super.copyWith((message) => updates(message as FaceMessage))
          as FaceMessage;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static FaceMessage create() => FaceMessage._();
  @$core.override
  FaceMessage createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static FaceMessage getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FaceMessage>(create);
  static FaceMessage? _defaultInstance;

  @$pb.TagNumber(1)
  Header get header => $_getN(0);
  @$pb.TagNumber(1)
  set header(Header value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasHeader() => $_has(0);
  @$pb.TagNumber(1)
  void clearHeader() => $_clearField(1);
  @$pb.TagNumber(1)
  Header ensureHeader() => $_ensure(0);

  @$pb.TagNumber(3)
  FaceBody get body => $_getN(1);
  @$pb.TagNumber(3)
  set body(FaceBody value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasBody() => $_has(1);
  @$pb.TagNumber(3)
  void clearBody() => $_clearField(3);
  @$pb.TagNumber(3)
  FaceBody ensureBody() => $_ensure(1);
}

class App extends $pb.GeneratedMessage {
  factory App({
    $core.String? packageName,
    $core.String? version,
    $core.int? type,
  }) {
    final result = create();
    if (packageName != null) result.packageName = packageName;
    if (version != null) result.version = version;
    if (type != null) result.type = type;
    return result;
  }

  App._();

  factory App.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory App.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'App',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'packageName')
    ..aOS(2, _omitFieldNames ? '' : 'version')
    ..aI(3, _omitFieldNames ? '' : 'type')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  App clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  App copyWith(void Function(App) updates) =>
      super.copyWith((message) => updates(message as App)) as App;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static App create() => App._();
  @$core.override
  App createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static App getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<App>(create);
  static App? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get packageName => $_getSZ(0);
  @$pb.TagNumber(1)
  set packageName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPackageName() => $_has(0);
  @$pb.TagNumber(1)
  void clearPackageName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get version => $_getSZ(1);
  @$pb.TagNumber(2)
  set version($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasVersion() => $_has(1);
  @$pb.TagNumber(2)
  void clearVersion() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get type => $_getIZ(2);
  @$pb.TagNumber(3)
  set type($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasType() => $_has(2);
  @$pb.TagNumber(3)
  void clearType() => $_clearField(3);
}

class Apps extends $pb.GeneratedMessage {
  factory Apps({
    $core.int? total,
    $core.int? count,
    $core.int? page,
    $core.Iterable<App>? items,
  }) {
    final result = create();
    if (total != null) result.total = total;
    if (count != null) result.count = count;
    if (page != null) result.page = page;
    if (items != null) result.items.addAll(items);
    return result;
  }

  Apps._();

  factory Apps.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Apps.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Apps',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'total')
    ..aI(2, _omitFieldNames ? '' : 'count')
    ..aI(3, _omitFieldNames ? '' : 'page')
    ..pPM<App>(4, _omitFieldNames ? '' : 'items', subBuilder: App.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Apps clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Apps copyWith(void Function(Apps) updates) =>
      super.copyWith((message) => updates(message as Apps)) as Apps;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Apps create() => Apps._();
  @$core.override
  Apps createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Apps getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Apps>(create);
  static Apps? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get total => $_getIZ(0);
  @$pb.TagNumber(1)
  set total($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTotal() => $_has(0);
  @$pb.TagNumber(1)
  void clearTotal() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get count => $_getIZ(1);
  @$pb.TagNumber(2)
  set count($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearCount() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get page => $_getIZ(2);
  @$pb.TagNumber(3)
  set page($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPage() => $_has(2);
  @$pb.TagNumber(3)
  void clearPage() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<App> get items => $_getList(3);
}

class AppChange extends $pb.GeneratedMessage {
  factory AppChange({
    $core.int? type,
    App? app,
  }) {
    final result = create();
    if (type != null) result.type = type;
    if (app != null) result.app = app;
    return result;
  }

  AppChange._();

  factory AppChange.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AppChange.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppChange',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'type')
    ..aOM<App>(2, _omitFieldNames ? '' : 'app', subBuilder: App.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppChange clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppChange copyWith(void Function(AppChange) updates) =>
      super.copyWith((message) => updates(message as AppChange)) as AppChange;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AppChange create() => AppChange._();
  @$core.override
  AppChange createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static AppChange getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AppChange>(create);
  static AppChange? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get type => $_getIZ(0);
  @$pb.TagNumber(1)
  set type($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  App get app => $_getN(1);
  @$pb.TagNumber(2)
  set app(App value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasApp() => $_has(1);
  @$pb.TagNumber(2)
  void clearApp() => $_clearField(2);
  @$pb.TagNumber(2)
  App ensureApp() => $_ensure(1);
}

class AppStatus extends $pb.GeneratedMessage {
  factory AppStatus({
    App? app,
    $core.int? state,
    $core.int? reason,
  }) {
    final result = create();
    if (app != null) result.app = app;
    if (state != null) result.state = state;
    if (reason != null) result.reason = reason;
    return result;
  }

  AppStatus._();

  factory AppStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AppStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppStatus',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aOM<App>(1, _omitFieldNames ? '' : 'app', subBuilder: App.create)
    ..aI(2, _omitFieldNames ? '' : 'state')
    ..aI(3, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppStatus copyWith(void Function(AppStatus) updates) =>
      super.copyWith((message) => updates(message as AppStatus)) as AppStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AppStatus create() => AppStatus._();
  @$core.override
  AppStatus createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static AppStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AppStatus>(create);
  static AppStatus? _defaultInstance;

  @$pb.TagNumber(1)
  App get app => $_getN(0);
  @$pb.TagNumber(1)
  set app(App value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasApp() => $_has(0);
  @$pb.TagNumber(1)
  void clearApp() => $_clearField(1);
  @$pb.TagNumber(1)
  App ensureApp() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.int get state => $_getIZ(1);
  @$pb.TagNumber(2)
  set state($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasState() => $_has(1);
  @$pb.TagNumber(2)
  void clearState() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get reason => $_getIZ(2);
  @$pb.TagNumber(3)
  set reason($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReason() => $_has(2);
  @$pb.TagNumber(3)
  void clearReason() => $_clearField(3);
}

class AppCheck extends $pb.GeneratedMessage {
  factory AppCheck({
    $core.int? size,
  }) {
    final result = create();
    if (size != null) result.size = size;
    return result;
  }

  AppCheck._();

  factory AppCheck.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AppCheck.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppCheck',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'size')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppCheck clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppCheck copyWith(void Function(AppCheck) updates) =>
      super.copyWith((message) => updates(message as AppCheck)) as AppCheck;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AppCheck create() => AppCheck._();
  @$core.override
  AppCheck createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static AppCheck getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AppCheck>(create);
  static AppCheck? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get size => $_getIZ(0);
  @$pb.TagNumber(1)
  set size($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSize() => $_has(0);
  @$pb.TagNumber(1)
  void clearSize() => $_clearField(1);
}

class AppCheckResult extends $pb.GeneratedMessage {
  factory AppCheckResult({
    $core.int? code,
  }) {
    final result = create();
    if (code != null) result.code = code;
    return result;
  }

  AppCheckResult._();

  factory AppCheckResult.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AppCheckResult.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppCheckResult',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppCheckResult clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppCheckResult copyWith(void Function(AppCheckResult) updates) =>
      super.copyWith((message) => updates(message as AppCheckResult))
          as AppCheckResult;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AppCheckResult create() => AppCheckResult._();
  @$core.override
  AppCheckResult createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static AppCheckResult getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AppCheckResult>(create);
  static AppCheckResult? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get code => $_getIZ(0);
  @$pb.TagNumber(1)
  set code($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);
}

class AppBody extends $pb.GeneratedMessage {
  factory AppBody({
    Apps? list,
    AppStatus? status,
    AppChange? change,
    AppCheck? check_16,
    AppCheckResult? checked,
  }) {
    final result = create();
    if (list != null) result.list = list;
    if (status != null) result.status = status;
    if (change != null) result.change = change;
    if (check_16 != null) result.check_16 = check_16;
    if (checked != null) result.checked = checked;
    return result;
  }

  AppBody._();

  factory AppBody.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AppBody.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppBody',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aOM<Apps>(3, _omitFieldNames ? '' : 'list', subBuilder: Apps.create)
    ..aOM<AppStatus>(5, _omitFieldNames ? '' : 'status',
        subBuilder: AppStatus.create)
    ..aOM<AppChange>(6, _omitFieldNames ? '' : 'change',
        subBuilder: AppChange.create)
    ..aOM<AppCheck>(16, _omitFieldNames ? '' : 'check',
        subBuilder: AppCheck.create)
    ..aOM<AppCheckResult>(17, _omitFieldNames ? '' : 'checked',
        subBuilder: AppCheckResult.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppBody clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppBody copyWith(void Function(AppBody) updates) =>
      super.copyWith((message) => updates(message as AppBody)) as AppBody;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AppBody create() => AppBody._();
  @$core.override
  AppBody createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static AppBody getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AppBody>(create);
  static AppBody? _defaultInstance;

  @$pb.TagNumber(3)
  Apps get list => $_getN(0);
  @$pb.TagNumber(3)
  set list(Apps value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasList() => $_has(0);
  @$pb.TagNumber(3)
  void clearList() => $_clearField(3);
  @$pb.TagNumber(3)
  Apps ensureList() => $_ensure(0);

  @$pb.TagNumber(5)
  AppStatus get status => $_getN(1);
  @$pb.TagNumber(5)
  set status(AppStatus value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasStatus() => $_has(1);
  @$pb.TagNumber(5)
  void clearStatus() => $_clearField(5);
  @$pb.TagNumber(5)
  AppStatus ensureStatus() => $_ensure(1);

  @$pb.TagNumber(6)
  AppChange get change => $_getN(2);
  @$pb.TagNumber(6)
  set change(AppChange value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasChange() => $_has(2);
  @$pb.TagNumber(6)
  void clearChange() => $_clearField(6);
  @$pb.TagNumber(6)
  AppChange ensureChange() => $_ensure(2);

  @$pb.TagNumber(16)
  AppCheck get check_16 => $_getN(3);
  @$pb.TagNumber(16)
  set check_16(AppCheck value) => $_setField(16, value);
  @$pb.TagNumber(16)
  $core.bool hasCheck_16() => $_has(3);
  @$pb.TagNumber(16)
  void clearCheck_16() => $_clearField(16);
  @$pb.TagNumber(16)
  AppCheck ensureCheck_16() => $_ensure(3);

  @$pb.TagNumber(17)
  AppCheckResult get checked => $_getN(4);
  @$pb.TagNumber(17)
  set checked(AppCheckResult value) => $_setField(17, value);
  @$pb.TagNumber(17)
  $core.bool hasChecked() => $_has(4);
  @$pb.TagNumber(17)
  void clearChecked() => $_clearField(17);
  @$pb.TagNumber(17)
  AppCheckResult ensureChecked() => $_ensure(4);
}

class AppHeader extends $pb.GeneratedMessage {
  factory AppHeader({
    $core.String? anchor,
    $core.int? command,
    $core.bool? ack,
    $core.int? version,
    $core.String? bodyMd5,
  }) {
    final result = create();
    if (anchor != null) result.anchor = anchor;
    if (command != null) result.command = command;
    if (ack != null) result.ack = ack;
    if (version != null) result.version = version;
    if (bodyMd5 != null) result.bodyMd5 = bodyMd5;
    return result;
  }

  AppHeader._();

  factory AppHeader.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AppHeader.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppHeader',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'anchor')
    ..aI(2, _omitFieldNames ? '' : 'command')
    ..aOB(3, _omitFieldNames ? '' : 'ack')
    ..aI(4, _omitFieldNames ? '' : 'version')
    ..aOS(6, _omitFieldNames ? '' : 'bodyMd5')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppHeader clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppHeader copyWith(void Function(AppHeader) updates) =>
      super.copyWith((message) => updates(message as AppHeader)) as AppHeader;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AppHeader create() => AppHeader._();
  @$core.override
  AppHeader createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static AppHeader getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AppHeader>(create);
  static AppHeader? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get anchor => $_getSZ(0);
  @$pb.TagNumber(1)
  set anchor($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAnchor() => $_has(0);
  @$pb.TagNumber(1)
  void clearAnchor() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get command => $_getIZ(1);
  @$pb.TagNumber(2)
  set command($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCommand() => $_has(1);
  @$pb.TagNumber(2)
  void clearCommand() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get ack => $_getBF(2);
  @$pb.TagNumber(3)
  set ack($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAck() => $_has(2);
  @$pb.TagNumber(3)
  void clearAck() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get version => $_getIZ(3);
  @$pb.TagNumber(4)
  set version($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasVersion() => $_has(3);
  @$pb.TagNumber(4)
  void clearVersion() => $_clearField(4);

  @$pb.TagNumber(6)
  $core.String get bodyMd5 => $_getSZ(4);
  @$pb.TagNumber(6)
  set bodyMd5($core.String value) => $_setString(4, value);
  @$pb.TagNumber(6)
  $core.bool hasBodyMd5() => $_has(4);
  @$pb.TagNumber(6)
  void clearBodyMd5() => $_clearField(6);
}

class AppMessage extends $pb.GeneratedMessage {
  factory AppMessage({
    AppHeader? header,
    AppBody? body,
  }) {
    final result = create();
    if (header != null) result.header = header;
    if (body != null) result.body = body;
    return result;
  }

  AppMessage._();

  factory AppMessage.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AppMessage.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppMessage',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aOM<AppHeader>(1, _omitFieldNames ? '' : 'header',
        subBuilder: AppHeader.create)
    ..aOM<AppBody>(2, _omitFieldNames ? '' : 'body', subBuilder: AppBody.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppMessage clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppMessage copyWith(void Function(AppMessage) updates) =>
      super.copyWith((message) => updates(message as AppMessage)) as AppMessage;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AppMessage create() => AppMessage._();
  @$core.override
  AppMessage createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static AppMessage getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AppMessage>(create);
  static AppMessage? _defaultInstance;

  @$pb.TagNumber(1)
  AppHeader get header => $_getN(0);
  @$pb.TagNumber(1)
  set header(AppHeader value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasHeader() => $_has(0);
  @$pb.TagNumber(1)
  void clearHeader() => $_clearField(1);
  @$pb.TagNumber(1)
  AppHeader ensureHeader() => $_ensure(0);

  @$pb.TagNumber(2)
  AppBody get body => $_getN(1);
  @$pb.TagNumber(2)
  set body(AppBody value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasBody() => $_has(1);
  @$pb.TagNumber(2)
  void clearBody() => $_clearField(2);
  @$pb.TagNumber(2)
  AppBody ensureBody() => $_ensure(1);
}

class NetworkState extends $pb.GeneratedMessage {
  factory NetworkState({
    $core.bool? enabled,
    $core.int? type,
    $core.String? name,
  }) {
    final result = create();
    if (enabled != null) result.enabled = enabled;
    if (type != null) result.type = type;
    if (name != null) result.name = name;
    return result;
  }

  NetworkState._();

  factory NetworkState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory NetworkState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NetworkState',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aOB(1, _omitFieldNames ? '' : 'enabled')
    ..aI(2, _omitFieldNames ? '' : 'type')
    ..aOS(5, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NetworkState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NetworkState copyWith(void Function(NetworkState) updates) =>
      super.copyWith((message) => updates(message as NetworkState))
          as NetworkState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static NetworkState create() => NetworkState._();
  @$core.override
  NetworkState createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static NetworkState getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NetworkState>(create);
  static NetworkState? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get enabled => $_getBF(0);
  @$pb.TagNumber(1)
  set enabled($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEnabled() => $_has(0);
  @$pb.TagNumber(1)
  void clearEnabled() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get type => $_getIZ(1);
  @$pb.TagNumber(2)
  set type($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasType() => $_has(1);
  @$pb.TagNumber(2)
  void clearType() => $_clearField(2);

  @$pb.TagNumber(5)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(5)
  set name($core.String value) => $_setString(2, value);
  @$pb.TagNumber(5)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(5)
  void clearName() => $_clearField(5);
}

class HttpChunk extends $pb.GeneratedMessage {
  factory HttpChunk({
    $fixnum.Int64? id,
    $core.int? total,
    $core.int? number,
    $core.List<$core.int>? data,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (total != null) result.total = total;
    if (number != null) result.number = number;
    if (data != null) result.data = data;
    return result;
  }

  HttpChunk._();

  factory HttpChunk.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory HttpChunk.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HttpChunk',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aI(2, _omitFieldNames ? '' : 'total')
    ..aI(3, _omitFieldNames ? '' : 'number')
    ..a<$core.List<$core.int>>(
        4, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HttpChunk clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HttpChunk copyWith(void Function(HttpChunk) updates) =>
      super.copyWith((message) => updates(message as HttpChunk)) as HttpChunk;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static HttpChunk create() => HttpChunk._();
  @$core.override
  HttpChunk createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static HttpChunk getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<HttpChunk>(create);
  static HttpChunk? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get total => $_getIZ(1);
  @$pb.TagNumber(2)
  set total($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotal() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotal() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get number => $_getIZ(2);
  @$pb.TagNumber(3)
  set number($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNumber() => $_has(2);
  @$pb.TagNumber(3)
  void clearNumber() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.List<$core.int> get data => $_getN(3);
  @$pb.TagNumber(4)
  set data($core.List<$core.int> value) => $_setBytes(3, value);
  @$pb.TagNumber(4)
  $core.bool hasData() => $_has(3);
  @$pb.TagNumber(4)
  void clearData() => $_clearField(4);
}

class HttpRequest extends $pb.GeneratedMessage {
  factory HttpRequest({
    $core.String? url,
    $core.int? method,
    $core.Iterable<$core.MapEntry<$core.String, $core.String>>? headers,
    $core.int? timeout,
    $core.List<$core.int>? body,
  }) {
    final result = create();
    if (url != null) result.url = url;
    if (method != null) result.method = method;
    if (headers != null) result.headers.addEntries(headers);
    if (timeout != null) result.timeout = timeout;
    if (body != null) result.body = body;
    return result;
  }

  HttpRequest._();

  factory HttpRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory HttpRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HttpRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'url')
    ..aI(2, _omitFieldNames ? '' : 'method')
    ..m<$core.String, $core.String>(3, _omitFieldNames ? '' : 'headers',
        entryClassName: 'HttpRequest.HeadersEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OS,
        packageName: const $pb.PackageName('oplus.accessory'))
    ..aI(4, _omitFieldNames ? '' : 'timeout')
    ..a<$core.List<$core.int>>(
        5, _omitFieldNames ? '' : 'body', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HttpRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HttpRequest copyWith(void Function(HttpRequest) updates) =>
      super.copyWith((message) => updates(message as HttpRequest))
          as HttpRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static HttpRequest create() => HttpRequest._();
  @$core.override
  HttpRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static HttpRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HttpRequest>(create);
  static HttpRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get url => $_getSZ(0);
  @$pb.TagNumber(1)
  set url($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUrl() => $_has(0);
  @$pb.TagNumber(1)
  void clearUrl() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get method => $_getIZ(1);
  @$pb.TagNumber(2)
  set method($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMethod() => $_has(1);
  @$pb.TagNumber(2)
  void clearMethod() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbMap<$core.String, $core.String> get headers => $_getMap(2);

  @$pb.TagNumber(4)
  $core.int get timeout => $_getIZ(3);
  @$pb.TagNumber(4)
  set timeout($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTimeout() => $_has(3);
  @$pb.TagNumber(4)
  void clearTimeout() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.List<$core.int> get body => $_getN(4);
  @$pb.TagNumber(5)
  set body($core.List<$core.int> value) => $_setBytes(4, value);
  @$pb.TagNumber(5)
  $core.bool hasBody() => $_has(4);
  @$pb.TagNumber(5)
  void clearBody() => $_clearField(5);
}

class HttpResponse extends $pb.GeneratedMessage {
  factory HttpResponse({
    $core.int? code,
    $core.Iterable<$core.MapEntry<$core.String, $core.String>>? headers,
    $core.List<$core.int>? body,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (headers != null) result.headers.addEntries(headers);
    if (body != null) result.body = body;
    return result;
  }

  HttpResponse._();

  factory HttpResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory HttpResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HttpResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..m<$core.String, $core.String>(2, _omitFieldNames ? '' : 'headers',
        entryClassName: 'HttpResponse.HeadersEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OS,
        packageName: const $pb.PackageName('oplus.accessory'))
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'body', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HttpResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HttpResponse copyWith(void Function(HttpResponse) updates) =>
      super.copyWith((message) => updates(message as HttpResponse))
          as HttpResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static HttpResponse create() => HttpResponse._();
  @$core.override
  HttpResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static HttpResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HttpResponse>(create);
  static HttpResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get code => $_getIZ(0);
  @$pb.TagNumber(1)
  set code($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbMap<$core.String, $core.String> get headers => $_getMap(1);

  @$pb.TagNumber(3)
  $core.List<$core.int> get body => $_getN(2);
  @$pb.TagNumber(3)
  set body($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBody() => $_has(2);
  @$pb.TagNumber(3)
  void clearBody() => $_clearField(3);
}

class SetupState extends $pb.GeneratedMessage {
  factory SetupState({
    $core.int? result,
  }) {
    final result$ = create();
    if (result != null) result$.result = result;
    return result$;
  }

  SetupState._();

  factory SetupState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SetupState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetupState',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'result')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetupState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetupState copyWith(void Function(SetupState) updates) =>
      super.copyWith((message) => updates(message as SetupState)) as SetupState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SetupState create() => SetupState._();
  @$core.override
  SetupState createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SetupState getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetupState>(create);
  static SetupState? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get result => $_getIZ(0);
  @$pb.TagNumber(1)
  set result($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasResult() => $_has(0);
  @$pb.TagNumber(1)
  void clearResult() => $_clearField(1);
}

class StartSetting extends $pb.GeneratedMessage {
  factory StartSetting({
    $core.int? start,
    $core.int? result,
  }) {
    final result$ = create();
    if (start != null) result$.start = start;
    if (result != null) result$.result = result;
    return result$;
  }

  StartSetting._();

  factory StartSetting.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory StartSetting.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartSetting',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'start')
    ..aI(2, _omitFieldNames ? '' : 'result')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartSetting clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartSetting copyWith(void Function(StartSetting) updates) =>
      super.copyWith((message) => updates(message as StartSetting))
          as StartSetting;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static StartSetting create() => StartSetting._();
  @$core.override
  StartSetting createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static StartSetting getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StartSetting>(create);
  static StartSetting? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get start => $_getIZ(0);
  @$pb.TagNumber(1)
  set start($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStart() => $_has(0);
  @$pb.TagNumber(1)
  void clearStart() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get result => $_getIZ(1);
  @$pb.TagNumber(2)
  set result($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasResult() => $_has(1);
  @$pb.TagNumber(2)
  void clearResult() => $_clearField(2);
}

class CapabilitySync extends $pb.GeneratedMessage {
  factory CapabilitySync({
    $core.int? endResult,
    $core.int? endAccept,
    $core.int? startResult,
    $core.int? startAccept,
    $core.int? moreData,
    $core.bool? hasMore,
  }) {
    final result = create();
    if (endResult != null) result.endResult = endResult;
    if (endAccept != null) result.endAccept = endAccept;
    if (startResult != null) result.startResult = startResult;
    if (startAccept != null) result.startAccept = startAccept;
    if (moreData != null) result.moreData = moreData;
    if (hasMore != null) result.hasMore = hasMore;
    return result;
  }

  CapabilitySync._();

  factory CapabilitySync.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CapabilitySync.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CapabilitySync',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.accessory'),
      createEmptyInstance: create)
    ..aI(2, _omitFieldNames ? '' : 'endResult')
    ..aI(3, _omitFieldNames ? '' : 'endAccept')
    ..aI(4, _omitFieldNames ? '' : 'startResult')
    ..aI(5, _omitFieldNames ? '' : 'startAccept')
    ..aI(6, _omitFieldNames ? '' : 'moreData')
    ..aOB(9, _omitFieldNames ? '' : 'hasMore')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CapabilitySync clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CapabilitySync copyWith(void Function(CapabilitySync) updates) =>
      super.copyWith((message) => updates(message as CapabilitySync))
          as CapabilitySync;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CapabilitySync create() => CapabilitySync._();
  @$core.override
  CapabilitySync createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static CapabilitySync getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CapabilitySync>(create);
  static CapabilitySync? _defaultInstance;

  @$pb.TagNumber(2)
  $core.int get endResult => $_getIZ(0);
  @$pb.TagNumber(2)
  set endResult($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(2)
  $core.bool hasEndResult() => $_has(0);
  @$pb.TagNumber(2)
  void clearEndResult() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get endAccept => $_getIZ(1);
  @$pb.TagNumber(3)
  set endAccept($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(3)
  $core.bool hasEndAccept() => $_has(1);
  @$pb.TagNumber(3)
  void clearEndAccept() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get startResult => $_getIZ(2);
  @$pb.TagNumber(4)
  set startResult($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(4)
  $core.bool hasStartResult() => $_has(2);
  @$pb.TagNumber(4)
  void clearStartResult() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get startAccept => $_getIZ(3);
  @$pb.TagNumber(5)
  set startAccept($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(5)
  $core.bool hasStartAccept() => $_has(3);
  @$pb.TagNumber(5)
  void clearStartAccept() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get moreData => $_getIZ(4);
  @$pb.TagNumber(6)
  set moreData($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(6)
  $core.bool hasMoreData() => $_has(4);
  @$pb.TagNumber(6)
  void clearMoreData() => $_clearField(6);

  @$pb.TagNumber(9)
  $core.bool get hasMore => $_getBF(5);
  @$pb.TagNumber(9)
  set hasMore($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(9)
  $core.bool hasHasMore() => $_has(5);
  @$pb.TagNumber(9)
  void clearHasMore() => $_clearField(9);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
