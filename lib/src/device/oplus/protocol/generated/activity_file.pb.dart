// This is a generated file - do not edit.
//
// Generated from activity_file.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

/// One business item with its resolved Unix timestamp, independent of paging.
class ActivityRecord extends $pb.GeneratedMessage {
  factory ActivityRecord({
    $core.int? type,
    $core.int? timestamp,
    $core.List<$core.int>? item,
    $core.int? offsetMinutes,
  }) {
    final result = create();
    if (type != null) result.type = type;
    if (timestamp != null) result.timestamp = timestamp;
    if (item != null) result.item = item;
    if (offsetMinutes != null) result.offsetMinutes = offsetMinutes;
    return result;
  }

  ActivityRecord._();

  factory ActivityRecord.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ActivityRecord.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ActivityRecord',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.activity'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'type', fieldType: $pb.PbFieldType.QU3)
    ..aI(2, _omitFieldNames ? '' : 'timestamp', fieldType: $pb.PbFieldType.QU3)
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'item', $pb.PbFieldType.QY)
    ..aI(4, _omitFieldNames ? '' : 'offsetMinutes',
        fieldType: $pb.PbFieldType.OS3);

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActivityRecord clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActivityRecord copyWith(void Function(ActivityRecord) updates) =>
      super.copyWith((message) => updates(message as ActivityRecord))
          as ActivityRecord;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ActivityRecord create() => ActivityRecord._();
  @$core.override
  ActivityRecord createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ActivityRecord getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ActivityRecord>(create);
  static ActivityRecord? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get type => $_getIZ(0);
  @$pb.TagNumber(1)
  set type($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get timestamp => $_getIZ(1);
  @$pb.TagNumber(2)
  set timestamp($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTimestamp() => $_has(1);
  @$pb.TagNumber(2)
  void clearTimestamp() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.List<$core.int> get item => $_getN(2);
  @$pb.TagNumber(3)
  set item($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasItem() => $_has(2);
  @$pb.TagNumber(3)
  void clearItem() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get offsetMinutes => $_getIZ(3);
  @$pb.TagNumber(4)
  set offsetMinutes($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasOffsetMinutes() => $_has(3);
  @$pb.TagNumber(4)
  void clearOffsetMinutes() => $_clearField(4);
}

class ActivitySegment extends $pb.GeneratedMessage {
  factory ActivitySegment({
    $core.Iterable<ActivityRecord>? records,
  }) {
    final result = create();
    if (records != null) result.records.addAll(records);
    return result;
  }

  ActivitySegment._();

  factory ActivitySegment.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ActivitySegment.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ActivitySegment',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.activity'),
      createEmptyInstance: create)
    ..pPM<ActivityRecord>(1, _omitFieldNames ? '' : 'records',
        subBuilder: ActivityRecord.create);

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActivitySegment clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActivitySegment copyWith(void Function(ActivitySegment) updates) =>
      super.copyWith((message) => updates(message as ActivitySegment))
          as ActivitySegment;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ActivitySegment create() => ActivitySegment._();
  @$core.override
  ActivitySegment createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ActivitySegment getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ActivitySegment>(create);
  static ActivitySegment? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ActivityRecord> get records => $_getList(0);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
