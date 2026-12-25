// This is a generated file - do not edit.
//
// Generated from fitness.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class TimeRangeRequest extends $pb.GeneratedMessage {
  factory TimeRangeRequest({
    $core.int? startTimestamp,
    $core.int? endTimestamp,
    $core.int? supportTlv,
  }) {
    final result = create();
    if (startTimestamp != null) result.startTimestamp = startTimestamp;
    if (endTimestamp != null) result.endTimestamp = endTimestamp;
    if (supportTlv != null) result.supportTlv = supportTlv;
    return result;
  }

  TimeRangeRequest._();

  factory TimeRangeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory TimeRangeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TimeRangeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'startTimestamp',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'endTimestamp',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'supportTlv', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TimeRangeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TimeRangeRequest copyWith(void Function(TimeRangeRequest) updates) =>
      super.copyWith((message) => updates(message as TimeRangeRequest))
          as TimeRangeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static TimeRangeRequest create() => TimeRangeRequest._();
  @$core.override
  TimeRangeRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static TimeRangeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TimeRangeRequest>(create);
  static TimeRangeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get startTimestamp => $_getIZ(0);
  @$pb.TagNumber(1)
  set startTimestamp($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStartTimestamp() => $_has(0);
  @$pb.TagNumber(1)
  void clearStartTimestamp() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get endTimestamp => $_getIZ(1);
  @$pb.TagNumber(2)
  set endTimestamp($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEndTimestamp() => $_has(1);
  @$pb.TagNumber(2)
  void clearEndTimestamp() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get supportTlv => $_getIZ(2);
  @$pb.TagNumber(3)
  set supportTlv($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSupportTlv() => $_has(2);
  @$pb.TagNumber(3)
  void clearSupportTlv() => $_clearField(3);
}

class TimeItem extends $pb.GeneratedMessage {
  factory TimeItem({
    $core.int? dataType,
    $core.int? timestamp,
  }) {
    final result = create();
    if (dataType != null) result.dataType = dataType;
    if (timestamp != null) result.timestamp = timestamp;
    return result;
  }

  TimeItem._();

  factory TimeItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory TimeItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TimeItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'dataType', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'timestamp', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TimeItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TimeItem copyWith(void Function(TimeItem) updates) =>
      super.copyWith((message) => updates(message as TimeItem)) as TimeItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static TimeItem create() => TimeItem._();
  @$core.override
  TimeItem createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static TimeItem getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TimeItem>(create);
  static TimeItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get dataType => $_getIZ(0);
  @$pb.TagNumber(1)
  set dataType($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDataType() => $_has(0);
  @$pb.TagNumber(1)
  void clearDataType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get timestamp => $_getIZ(1);
  @$pb.TagNumber(2)
  set timestamp($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTimestamp() => $_has(1);
  @$pb.TagNumber(2)
  void clearTimestamp() => $_clearField(2);
}

class TimeList extends $pb.GeneratedMessage {
  factory TimeList({
    $core.Iterable<TimeItem>? items,
  }) {
    final result = create();
    if (items != null) result.items.addAll(items);
    return result;
  }

  TimeList._();

  factory TimeList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory TimeList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TimeList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..pPM<TimeItem>(1, _omitFieldNames ? '' : 'items',
        subBuilder: TimeItem.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TimeList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TimeList copyWith(void Function(TimeList) updates) =>
      super.copyWith((message) => updates(message as TimeList)) as TimeList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static TimeList create() => TimeList._();
  @$core.override
  TimeList createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static TimeList getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TimeList>(create);
  static TimeList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<TimeItem> get items => $_getList(0);
}

class FitnessPage extends $pb.GeneratedMessage {
  factory FitnessPage({
    $core.bool? more,
    $core.int? startTime,
    $core.int? endTime,
    $core.Iterable<$core.List<$core.int>>? data,
  }) {
    final result = create();
    if (more != null) result.more = more;
    if (startTime != null) result.startTime = startTime;
    if (endTime != null) result.endTime = endTime;
    if (data != null) result.data.addAll(data);
    return result;
  }

  FitnessPage._();

  factory FitnessPage.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory FitnessPage.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FitnessPage',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aOB(1, _omitFieldNames ? '' : 'more')
    ..aI(2, _omitFieldNames ? '' : 'startTime', fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'endTime', fieldType: $pb.PbFieldType.OU3)
    ..p<$core.List<$core.int>>(
        4, _omitFieldNames ? '' : 'data', $pb.PbFieldType.PY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FitnessPage clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FitnessPage copyWith(void Function(FitnessPage) updates) =>
      super.copyWith((message) => updates(message as FitnessPage))
          as FitnessPage;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static FitnessPage create() => FitnessPage._();
  @$core.override
  FitnessPage createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static FitnessPage getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FitnessPage>(create);
  static FitnessPage? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get more => $_getBF(0);
  @$pb.TagNumber(1)
  set more($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMore() => $_has(0);
  @$pb.TagNumber(1)
  void clearMore() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get startTime => $_getIZ(1);
  @$pb.TagNumber(2)
  set startTime($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStartTime() => $_has(1);
  @$pb.TagNumber(2)
  void clearStartTime() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get endTime => $_getIZ(2);
  @$pb.TagNumber(3)
  set endTime($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasEndTime() => $_has(2);
  @$pb.TagNumber(3)
  void clearEndTime() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<$core.List<$core.int>> get data => $_getList(3);
}

class ActivityItem extends $pb.GeneratedMessage {
  factory ActivityItem({
    $core.int? timeOffset,
    $core.int? minuteCalorie,
    $core.int? minuteDistance,
    $core.int? minuteHeight,
    $core.int? minuteSportType,
    $core.int? minuteExercise,
    $core.int? minuteStep,
    $core.int? sedentaryState,
    $core.int? exerciseAmount,
  }) {
    final result = create();
    if (timeOffset != null) result.timeOffset = timeOffset;
    if (minuteCalorie != null) result.minuteCalorie = minuteCalorie;
    if (minuteDistance != null) result.minuteDistance = minuteDistance;
    if (minuteHeight != null) result.minuteHeight = minuteHeight;
    if (minuteSportType != null) result.minuteSportType = minuteSportType;
    if (minuteExercise != null) result.minuteExercise = minuteExercise;
    if (minuteStep != null) result.minuteStep = minuteStep;
    if (sedentaryState != null) result.sedentaryState = sedentaryState;
    if (exerciseAmount != null) result.exerciseAmount = exerciseAmount;
    return result;
  }

  ActivityItem._();

  factory ActivityItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ActivityItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ActivityItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'timeOffset', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'minuteCalorie',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'minuteDistance',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'minuteHeight',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(5, _omitFieldNames ? '' : 'minuteSportType',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(6, _omitFieldNames ? '' : 'minuteExercise',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(7, _omitFieldNames ? '' : 'minuteStep', fieldType: $pb.PbFieldType.OU3)
    ..aI(8, _omitFieldNames ? '' : 'sedentaryState',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(9, _omitFieldNames ? '' : 'exerciseAmount',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActivityItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActivityItem copyWith(void Function(ActivityItem) updates) =>
      super.copyWith((message) => updates(message as ActivityItem))
          as ActivityItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ActivityItem create() => ActivityItem._();
  @$core.override
  ActivityItem createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ActivityItem getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ActivityItem>(create);
  static ActivityItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get timeOffset => $_getIZ(0);
  @$pb.TagNumber(1)
  set timeOffset($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTimeOffset() => $_has(0);
  @$pb.TagNumber(1)
  void clearTimeOffset() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get minuteCalorie => $_getIZ(1);
  @$pb.TagNumber(2)
  set minuteCalorie($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMinuteCalorie() => $_has(1);
  @$pb.TagNumber(2)
  void clearMinuteCalorie() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get minuteDistance => $_getIZ(2);
  @$pb.TagNumber(3)
  set minuteDistance($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMinuteDistance() => $_has(2);
  @$pb.TagNumber(3)
  void clearMinuteDistance() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get minuteHeight => $_getIZ(3);
  @$pb.TagNumber(4)
  set minuteHeight($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMinuteHeight() => $_has(3);
  @$pb.TagNumber(4)
  void clearMinuteHeight() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get minuteSportType => $_getIZ(4);
  @$pb.TagNumber(5)
  set minuteSportType($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasMinuteSportType() => $_has(4);
  @$pb.TagNumber(5)
  void clearMinuteSportType() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get minuteExercise => $_getIZ(5);
  @$pb.TagNumber(6)
  set minuteExercise($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasMinuteExercise() => $_has(5);
  @$pb.TagNumber(6)
  void clearMinuteExercise() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get minuteStep => $_getIZ(6);
  @$pb.TagNumber(7)
  set minuteStep($core.int value) => $_setUnsignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasMinuteStep() => $_has(6);
  @$pb.TagNumber(7)
  void clearMinuteStep() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get sedentaryState => $_getIZ(7);
  @$pb.TagNumber(8)
  set sedentaryState($core.int value) => $_setUnsignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasSedentaryState() => $_has(7);
  @$pb.TagNumber(8)
  void clearSedentaryState() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get exerciseAmount => $_getIZ(8);
  @$pb.TagNumber(9)
  set exerciseAmount($core.int value) => $_setUnsignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasExerciseAmount() => $_has(8);
  @$pb.TagNumber(9)
  void clearExerciseAmount() => $_clearField(9);
}

class HeartRateItem extends $pb.GeneratedMessage {
  factory HeartRateItem({
    $core.int? timeOffset,
    $core.int? heartRate,
    $core.int? reliability,
    $core.int? type,
  }) {
    final result = create();
    if (timeOffset != null) result.timeOffset = timeOffset;
    if (heartRate != null) result.heartRate = heartRate;
    if (reliability != null) result.reliability = reliability;
    if (type != null) result.type = type;
    return result;
  }

  HeartRateItem._();

  factory HeartRateItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory HeartRateItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HeartRateItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'timeOffset', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'heartRate', fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'reliability',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'type', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HeartRateItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HeartRateItem copyWith(void Function(HeartRateItem) updates) =>
      super.copyWith((message) => updates(message as HeartRateItem))
          as HeartRateItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static HeartRateItem create() => HeartRateItem._();
  @$core.override
  HeartRateItem createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static HeartRateItem getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HeartRateItem>(create);
  static HeartRateItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get timeOffset => $_getIZ(0);
  @$pb.TagNumber(1)
  set timeOffset($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTimeOffset() => $_has(0);
  @$pb.TagNumber(1)
  void clearTimeOffset() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get heartRate => $_getIZ(1);
  @$pb.TagNumber(2)
  set heartRate($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHeartRate() => $_has(1);
  @$pb.TagNumber(2)
  void clearHeartRate() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get reliability => $_getIZ(2);
  @$pb.TagNumber(3)
  set reliability($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReliability() => $_has(2);
  @$pb.TagNumber(3)
  void clearReliability() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get type => $_getIZ(3);
  @$pb.TagNumber(4)
  set type($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasType() => $_has(3);
  @$pb.TagNumber(4)
  void clearType() => $_clearField(4);
}

class SleepDataItemV2 extends $pb.GeneratedMessage {
  factory SleepDataItemV2({
    $core.int? timeOffset,
    $core.int? state,
  }) {
    final result = create();
    if (timeOffset != null) result.timeOffset = timeOffset;
    if (state != null) result.state = state;
    return result;
  }

  SleepDataItemV2._();

  factory SleepDataItemV2.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SleepDataItemV2.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SleepDataItemV2',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'timeOffset', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'state', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SleepDataItemV2 clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SleepDataItemV2 copyWith(void Function(SleepDataItemV2) updates) =>
      super.copyWith((message) => updates(message as SleepDataItemV2))
          as SleepDataItemV2;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SleepDataItemV2 create() => SleepDataItemV2._();
  @$core.override
  SleepDataItemV2 createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SleepDataItemV2 getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SleepDataItemV2>(create);
  static SleepDataItemV2? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get timeOffset => $_getIZ(0);
  @$pb.TagNumber(1)
  set timeOffset($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTimeOffset() => $_has(0);
  @$pb.TagNumber(1)
  void clearTimeOffset() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get state => $_getIZ(1);
  @$pb.TagNumber(2)
  set state($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasState() => $_has(1);
  @$pb.TagNumber(2)
  void clearState() => $_clearField(2);
}

class Spo2ItemDataV2 extends $pb.GeneratedMessage {
  factory Spo2ItemDataV2({
    $core.int? minuteOffset,
    $core.List<$core.int>? typeSecondOffset,
    $core.List<$core.int>? spo2Rd,
  }) {
    final result = create();
    if (minuteOffset != null) result.minuteOffset = minuteOffset;
    if (typeSecondOffset != null) result.typeSecondOffset = typeSecondOffset;
    if (spo2Rd != null) result.spo2Rd = spo2Rd;
    return result;
  }

  Spo2ItemDataV2._();

  factory Spo2ItemDataV2.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Spo2ItemDataV2.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Spo2ItemDataV2',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'minuteOffset',
        fieldType: $pb.PbFieldType.OU3)
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'typeSecondOffset', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'spo2Rd', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Spo2ItemDataV2 clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Spo2ItemDataV2 copyWith(void Function(Spo2ItemDataV2) updates) =>
      super.copyWith((message) => updates(message as Spo2ItemDataV2))
          as Spo2ItemDataV2;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Spo2ItemDataV2 create() => Spo2ItemDataV2._();
  @$core.override
  Spo2ItemDataV2 createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Spo2ItemDataV2 getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Spo2ItemDataV2>(create);
  static Spo2ItemDataV2? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get minuteOffset => $_getIZ(0);
  @$pb.TagNumber(1)
  set minuteOffset($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMinuteOffset() => $_has(0);
  @$pb.TagNumber(1)
  void clearMinuteOffset() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get typeSecondOffset => $_getN(1);
  @$pb.TagNumber(2)
  set typeSecondOffset($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTypeSecondOffset() => $_has(1);
  @$pb.TagNumber(2)
  void clearTypeSecondOffset() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.List<$core.int> get spo2Rd => $_getN(2);
  @$pb.TagNumber(3)
  set spo2Rd($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSpo2Rd() => $_has(2);
  @$pb.TagNumber(3)
  void clearSpo2Rd() => $_clearField(3);
}

class SportStatDataV2 extends $pb.GeneratedMessage {
  factory SportStatDataV2({
    $core.int? timestamp,
    $core.int? totalCalorie,
    $core.int? totalStep,
    $core.int? totalDistance,
    $core.int? totalFloor,
    $core.int? totalExercise,
    $core.int? activityCount,
    $core.int? staticCalorie,
    $core.int? sedentaryCount,
    $core.int? sedentaryTime,
    $core.int? totalAmountOfExercise,
    $core.int? totalFragmentedWorkoutCount,
  }) {
    final result = create();
    if (timestamp != null) result.timestamp = timestamp;
    if (totalCalorie != null) result.totalCalorie = totalCalorie;
    if (totalStep != null) result.totalStep = totalStep;
    if (totalDistance != null) result.totalDistance = totalDistance;
    if (totalFloor != null) result.totalFloor = totalFloor;
    if (totalExercise != null) result.totalExercise = totalExercise;
    if (activityCount != null) result.activityCount = activityCount;
    if (staticCalorie != null) result.staticCalorie = staticCalorie;
    if (sedentaryCount != null) result.sedentaryCount = sedentaryCount;
    if (sedentaryTime != null) result.sedentaryTime = sedentaryTime;
    if (totalAmountOfExercise != null)
      result.totalAmountOfExercise = totalAmountOfExercise;
    if (totalFragmentedWorkoutCount != null)
      result.totalFragmentedWorkoutCount = totalFragmentedWorkoutCount;
    return result;
  }

  SportStatDataV2._();

  factory SportStatDataV2.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SportStatDataV2.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SportStatDataV2',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'timestamp', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'totalCalorie',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'totalStep', fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'totalDistance',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(5, _omitFieldNames ? '' : 'totalFloor', fieldType: $pb.PbFieldType.OU3)
    ..aI(6, _omitFieldNames ? '' : 'totalExercise',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(7, _omitFieldNames ? '' : 'activityCount',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(8, _omitFieldNames ? '' : 'staticCalorie',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(9, _omitFieldNames ? '' : 'sedentaryCount',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(10, _omitFieldNames ? '' : 'sedentaryTime',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(11, _omitFieldNames ? '' : 'totalAmountOfExercise',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(17, _omitFieldNames ? '' : 'totalFragmentedWorkoutCount',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SportStatDataV2 clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SportStatDataV2 copyWith(void Function(SportStatDataV2) updates) =>
      super.copyWith((message) => updates(message as SportStatDataV2))
          as SportStatDataV2;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SportStatDataV2 create() => SportStatDataV2._();
  @$core.override
  SportStatDataV2 createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SportStatDataV2 getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SportStatDataV2>(create);
  static SportStatDataV2? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get timestamp => $_getIZ(0);
  @$pb.TagNumber(1)
  set timestamp($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTimestamp() => $_has(0);
  @$pb.TagNumber(1)
  void clearTimestamp() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get totalCalorie => $_getIZ(1);
  @$pb.TagNumber(2)
  set totalCalorie($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotalCalorie() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotalCalorie() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get totalStep => $_getIZ(2);
  @$pb.TagNumber(3)
  set totalStep($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTotalStep() => $_has(2);
  @$pb.TagNumber(3)
  void clearTotalStep() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get totalDistance => $_getIZ(3);
  @$pb.TagNumber(4)
  set totalDistance($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTotalDistance() => $_has(3);
  @$pb.TagNumber(4)
  void clearTotalDistance() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get totalFloor => $_getIZ(4);
  @$pb.TagNumber(5)
  set totalFloor($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTotalFloor() => $_has(4);
  @$pb.TagNumber(5)
  void clearTotalFloor() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get totalExercise => $_getIZ(5);
  @$pb.TagNumber(6)
  set totalExercise($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTotalExercise() => $_has(5);
  @$pb.TagNumber(6)
  void clearTotalExercise() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get activityCount => $_getIZ(6);
  @$pb.TagNumber(7)
  set activityCount($core.int value) => $_setUnsignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasActivityCount() => $_has(6);
  @$pb.TagNumber(7)
  void clearActivityCount() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get staticCalorie => $_getIZ(7);
  @$pb.TagNumber(8)
  set staticCalorie($core.int value) => $_setUnsignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasStaticCalorie() => $_has(7);
  @$pb.TagNumber(8)
  void clearStaticCalorie() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get sedentaryCount => $_getIZ(8);
  @$pb.TagNumber(9)
  set sedentaryCount($core.int value) => $_setUnsignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasSedentaryCount() => $_has(8);
  @$pb.TagNumber(9)
  void clearSedentaryCount() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get sedentaryTime => $_getIZ(9);
  @$pb.TagNumber(10)
  set sedentaryTime($core.int value) => $_setUnsignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasSedentaryTime() => $_has(9);
  @$pb.TagNumber(10)
  void clearSedentaryTime() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get totalAmountOfExercise => $_getIZ(10);
  @$pb.TagNumber(11)
  set totalAmountOfExercise($core.int value) => $_setUnsignedInt32(10, value);
  @$pb.TagNumber(11)
  $core.bool hasTotalAmountOfExercise() => $_has(10);
  @$pb.TagNumber(11)
  void clearTotalAmountOfExercise() => $_clearField(11);

  @$pb.TagNumber(17)
  $core.int get totalFragmentedWorkoutCount => $_getIZ(11);
  @$pb.TagNumber(17)
  set totalFragmentedWorkoutCount($core.int value) =>
      $_setUnsignedInt32(11, value);
  @$pb.TagNumber(17)
  $core.bool hasTotalFragmentedWorkoutCount() => $_has(11);
  @$pb.TagNumber(17)
  void clearTotalFragmentedWorkoutCount() => $_clearField(17);
}

class HeartRateStat extends $pb.GeneratedMessage {
  factory HeartRateStat({
    $core.int? timestamp,
    $core.int? avgWalkHeartRate,
    $core.int? restHeartRate,
    $core.int? sleepHeartRate,
  }) {
    final result = create();
    if (timestamp != null) result.timestamp = timestamp;
    if (avgWalkHeartRate != null) result.avgWalkHeartRate = avgWalkHeartRate;
    if (restHeartRate != null) result.restHeartRate = restHeartRate;
    if (sleepHeartRate != null) result.sleepHeartRate = sleepHeartRate;
    return result;
  }

  HeartRateStat._();

  factory HeartRateStat.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory HeartRateStat.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HeartRateStat',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'timestamp', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'avgWalkHeartRate',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'restHeartRate',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'sleepHeartRate',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HeartRateStat clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HeartRateStat copyWith(void Function(HeartRateStat) updates) =>
      super.copyWith((message) => updates(message as HeartRateStat))
          as HeartRateStat;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static HeartRateStat create() => HeartRateStat._();
  @$core.override
  HeartRateStat createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static HeartRateStat getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HeartRateStat>(create);
  static HeartRateStat? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get timestamp => $_getIZ(0);
  @$pb.TagNumber(1)
  set timestamp($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTimestamp() => $_has(0);
  @$pb.TagNumber(1)
  void clearTimestamp() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get avgWalkHeartRate => $_getIZ(1);
  @$pb.TagNumber(2)
  set avgWalkHeartRate($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAvgWalkHeartRate() => $_has(1);
  @$pb.TagNumber(2)
  void clearAvgWalkHeartRate() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get restHeartRate => $_getIZ(2);
  @$pb.TagNumber(3)
  set restHeartRate($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRestHeartRate() => $_has(2);
  @$pb.TagNumber(3)
  void clearRestHeartRate() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get sleepHeartRate => $_getIZ(3);
  @$pb.TagNumber(4)
  set sleepHeartRate($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSleepHeartRate() => $_has(3);
  @$pb.TagNumber(4)
  void clearSleepHeartRate() => $_clearField(4);
}

class PhysicalMentalHealthDataItem extends $pb.GeneratedMessage {
  factory PhysicalMentalHealthDataItem({
    $core.int? minuteOffset,
    $core.int? type,
    $core.int? hrv,
    $core.int? stressValue,
    $core.int? stressState,
  }) {
    final result = create();
    if (minuteOffset != null) result.minuteOffset = minuteOffset;
    if (type != null) result.type = type;
    if (hrv != null) result.hrv = hrv;
    if (stressValue != null) result.stressValue = stressValue;
    if (stressState != null) result.stressState = stressState;
    return result;
  }

  PhysicalMentalHealthDataItem._();

  factory PhysicalMentalHealthDataItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PhysicalMentalHealthDataItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PhysicalMentalHealthDataItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'minuteOffset',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'type', fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'hrv', fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'stressValue',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(5, _omitFieldNames ? '' : 'stressState',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PhysicalMentalHealthDataItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PhysicalMentalHealthDataItem copyWith(
          void Function(PhysicalMentalHealthDataItem) updates) =>
      super.copyWith(
              (message) => updates(message as PhysicalMentalHealthDataItem))
          as PhysicalMentalHealthDataItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PhysicalMentalHealthDataItem create() =>
      PhysicalMentalHealthDataItem._();
  @$core.override
  PhysicalMentalHealthDataItem createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static PhysicalMentalHealthDataItem getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PhysicalMentalHealthDataItem>(create);
  static PhysicalMentalHealthDataItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get minuteOffset => $_getIZ(0);
  @$pb.TagNumber(1)
  set minuteOffset($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMinuteOffset() => $_has(0);
  @$pb.TagNumber(1)
  void clearMinuteOffset() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get type => $_getIZ(1);
  @$pb.TagNumber(2)
  set type($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasType() => $_has(1);
  @$pb.TagNumber(2)
  void clearType() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get hrv => $_getIZ(2);
  @$pb.TagNumber(3)
  set hrv($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHrv() => $_has(2);
  @$pb.TagNumber(3)
  void clearHrv() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get stressValue => $_getIZ(3);
  @$pb.TagNumber(4)
  set stressValue($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasStressValue() => $_has(3);
  @$pb.TagNumber(4)
  void clearStressValue() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get stressState => $_getIZ(4);
  @$pb.TagNumber(5)
  set stressState($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasStressState() => $_has(4);
  @$pb.TagNumber(5)
  void clearStressState() => $_clearField(5);
}

class PhysicalMentalHealthIndexDataItme extends $pb.GeneratedMessage {
  factory PhysicalMentalHealthIndexDataItme({
    $core.int? dayStartTime,
    $core.int? avgHrv,
    $core.int? avgStressValue,
    $core.int? avgStressState,
    $core.List<$core.int>? achievementData,
  }) {
    final result = create();
    if (dayStartTime != null) result.dayStartTime = dayStartTime;
    if (avgHrv != null) result.avgHrv = avgHrv;
    if (avgStressValue != null) result.avgStressValue = avgStressValue;
    if (avgStressState != null) result.avgStressState = avgStressState;
    if (achievementData != null) result.achievementData = achievementData;
    return result;
  }

  PhysicalMentalHealthIndexDataItme._();

  factory PhysicalMentalHealthIndexDataItme.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PhysicalMentalHealthIndexDataItme.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PhysicalMentalHealthIndexDataItme',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'dayStartTime',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'avgHrv', fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'avgStressValue',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'avgStressState',
        fieldType: $pb.PbFieldType.OU3)
    ..a<$core.List<$core.int>>(
        5, _omitFieldNames ? '' : 'achievementData', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PhysicalMentalHealthIndexDataItme clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PhysicalMentalHealthIndexDataItme copyWith(
          void Function(PhysicalMentalHealthIndexDataItme) updates) =>
      super.copyWith((message) =>
              updates(message as PhysicalMentalHealthIndexDataItme))
          as PhysicalMentalHealthIndexDataItme;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PhysicalMentalHealthIndexDataItme create() =>
      PhysicalMentalHealthIndexDataItme._();
  @$core.override
  PhysicalMentalHealthIndexDataItme createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static PhysicalMentalHealthIndexDataItme getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PhysicalMentalHealthIndexDataItme>(
          create);
  static PhysicalMentalHealthIndexDataItme? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get dayStartTime => $_getIZ(0);
  @$pb.TagNumber(1)
  set dayStartTime($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDayStartTime() => $_has(0);
  @$pb.TagNumber(1)
  void clearDayStartTime() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get avgHrv => $_getIZ(1);
  @$pb.TagNumber(2)
  set avgHrv($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAvgHrv() => $_has(1);
  @$pb.TagNumber(2)
  void clearAvgHrv() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get avgStressValue => $_getIZ(2);
  @$pb.TagNumber(3)
  set avgStressValue($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAvgStressValue() => $_has(2);
  @$pb.TagNumber(3)
  void clearAvgStressValue() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get avgStressState => $_getIZ(3);
  @$pb.TagNumber(4)
  set avgStressState($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAvgStressState() => $_has(3);
  @$pb.TagNumber(4)
  void clearAvgStressState() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.List<$core.int> get achievementData => $_getN(4);
  @$pb.TagNumber(5)
  set achievementData($core.List<$core.int> value) => $_setBytes(4, value);
  @$pb.TagNumber(5)
  $core.bool hasAchievementData() => $_has(4);
  @$pb.TagNumber(5)
  void clearAchievementData() => $_clearField(5);
}

class BreatheRateDetailData extends $pb.GeneratedMessage {
  factory BreatheRateDetailData({
    $core.int? minuteOffset,
    $core.int? breatheData,
  }) {
    final result = create();
    if (minuteOffset != null) result.minuteOffset = minuteOffset;
    if (breatheData != null) result.breatheData = breatheData;
    return result;
  }

  BreatheRateDetailData._();

  factory BreatheRateDetailData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory BreatheRateDetailData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BreatheRateDetailData',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'minuteOffset',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'breatheData',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BreatheRateDetailData clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BreatheRateDetailData copyWith(
          void Function(BreatheRateDetailData) updates) =>
      super.copyWith((message) => updates(message as BreatheRateDetailData))
          as BreatheRateDetailData;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static BreatheRateDetailData create() => BreatheRateDetailData._();
  @$core.override
  BreatheRateDetailData createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static BreatheRateDetailData getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BreatheRateDetailData>(create);
  static BreatheRateDetailData? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get minuteOffset => $_getIZ(0);
  @$pb.TagNumber(1)
  set minuteOffset($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMinuteOffset() => $_has(0);
  @$pb.TagNumber(1)
  void clearMinuteOffset() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get breatheData => $_getIZ(1);
  @$pb.TagNumber(2)
  set breatheData($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBreatheData() => $_has(1);
  @$pb.TagNumber(2)
  void clearBreatheData() => $_clearField(2);
}

class SleepStatisticsItemDataV2 extends $pb.GeneratedMessage {
  factory SleepStatisticsItemDataV2({
    $core.int? dateTime,
    $core.int? sleepScore,
    $core.int? snoreRisk,
    $core.int? avgSleepSpo2,
    $core.int? sleepBedTime,
    $core.int? sleepOutbedTime,
    $core.int? sleepDuration,
    $core.int? sleepBurden,
    $core.int? sleepRecoveryRate,
    $core.int? sleepRecoveryDiffValue,
    $core.List<$core.int>? hrvData,
    $core.List<$core.int>? heartData,
    $core.List<$core.int>? breatheData,
    $core.Iterable<$core.List<$core.int>>? sleepBed,
    $core.String? heartRateWarningLabel,
  }) {
    final result = create();
    if (dateTime != null) result.dateTime = dateTime;
    if (sleepScore != null) result.sleepScore = sleepScore;
    if (snoreRisk != null) result.snoreRisk = snoreRisk;
    if (avgSleepSpo2 != null) result.avgSleepSpo2 = avgSleepSpo2;
    if (sleepBedTime != null) result.sleepBedTime = sleepBedTime;
    if (sleepOutbedTime != null) result.sleepOutbedTime = sleepOutbedTime;
    if (sleepDuration != null) result.sleepDuration = sleepDuration;
    if (sleepBurden != null) result.sleepBurden = sleepBurden;
    if (sleepRecoveryRate != null) result.sleepRecoveryRate = sleepRecoveryRate;
    if (sleepRecoveryDiffValue != null)
      result.sleepRecoveryDiffValue = sleepRecoveryDiffValue;
    if (hrvData != null) result.hrvData = hrvData;
    if (heartData != null) result.heartData = heartData;
    if (breatheData != null) result.breatheData = breatheData;
    if (sleepBed != null) result.sleepBed.addAll(sleepBed);
    if (heartRateWarningLabel != null)
      result.heartRateWarningLabel = heartRateWarningLabel;
    return result;
  }

  SleepStatisticsItemDataV2._();

  factory SleepStatisticsItemDataV2.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SleepStatisticsItemDataV2.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SleepStatisticsItemDataV2',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'dateTime', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'sleepScore', fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'snoreRisk')
    ..aI(4, _omitFieldNames ? '' : 'avgSleepSpo2',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(5, _omitFieldNames ? '' : 'sleepBedTime',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(6, _omitFieldNames ? '' : 'sleepOutbedTime',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(7, _omitFieldNames ? '' : 'sleepDuration',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(8, _omitFieldNames ? '' : 'sleepBurden',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(9, _omitFieldNames ? '' : 'sleepRecoveryRate',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(10, _omitFieldNames ? '' : 'sleepRecoveryDiffValue')
    ..a<$core.List<$core.int>>(
        11, _omitFieldNames ? '' : 'hrvData', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        12, _omitFieldNames ? '' : 'heartData', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        13, _omitFieldNames ? '' : 'breatheData', $pb.PbFieldType.OY)
    ..p<$core.List<$core.int>>(
        14, _omitFieldNames ? '' : 'sleepBed', $pb.PbFieldType.PY)
    ..aOS(15, _omitFieldNames ? '' : 'heartRateWarningLabel')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SleepStatisticsItemDataV2 clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SleepStatisticsItemDataV2 copyWith(
          void Function(SleepStatisticsItemDataV2) updates) =>
      super.copyWith((message) => updates(message as SleepStatisticsItemDataV2))
          as SleepStatisticsItemDataV2;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SleepStatisticsItemDataV2 create() => SleepStatisticsItemDataV2._();
  @$core.override
  SleepStatisticsItemDataV2 createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SleepStatisticsItemDataV2 getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SleepStatisticsItemDataV2>(create);
  static SleepStatisticsItemDataV2? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get dateTime => $_getIZ(0);
  @$pb.TagNumber(1)
  set dateTime($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDateTime() => $_has(0);
  @$pb.TagNumber(1)
  void clearDateTime() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get sleepScore => $_getIZ(1);
  @$pb.TagNumber(2)
  set sleepScore($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSleepScore() => $_has(1);
  @$pb.TagNumber(2)
  void clearSleepScore() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get snoreRisk => $_getIZ(2);
  @$pb.TagNumber(3)
  set snoreRisk($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSnoreRisk() => $_has(2);
  @$pb.TagNumber(3)
  void clearSnoreRisk() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get avgSleepSpo2 => $_getIZ(3);
  @$pb.TagNumber(4)
  set avgSleepSpo2($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAvgSleepSpo2() => $_has(3);
  @$pb.TagNumber(4)
  void clearAvgSleepSpo2() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get sleepBedTime => $_getIZ(4);
  @$pb.TagNumber(5)
  set sleepBedTime($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSleepBedTime() => $_has(4);
  @$pb.TagNumber(5)
  void clearSleepBedTime() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get sleepOutbedTime => $_getIZ(5);
  @$pb.TagNumber(6)
  set sleepOutbedTime($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasSleepOutbedTime() => $_has(5);
  @$pb.TagNumber(6)
  void clearSleepOutbedTime() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get sleepDuration => $_getIZ(6);
  @$pb.TagNumber(7)
  set sleepDuration($core.int value) => $_setUnsignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasSleepDuration() => $_has(6);
  @$pb.TagNumber(7)
  void clearSleepDuration() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get sleepBurden => $_getIZ(7);
  @$pb.TagNumber(8)
  set sleepBurden($core.int value) => $_setUnsignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasSleepBurden() => $_has(7);
  @$pb.TagNumber(8)
  void clearSleepBurden() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get sleepRecoveryRate => $_getIZ(8);
  @$pb.TagNumber(9)
  set sleepRecoveryRate($core.int value) => $_setUnsignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasSleepRecoveryRate() => $_has(8);
  @$pb.TagNumber(9)
  void clearSleepRecoveryRate() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get sleepRecoveryDiffValue => $_getIZ(9);
  @$pb.TagNumber(10)
  set sleepRecoveryDiffValue($core.int value) => $_setSignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasSleepRecoveryDiffValue() => $_has(9);
  @$pb.TagNumber(10)
  void clearSleepRecoveryDiffValue() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.List<$core.int> get hrvData => $_getN(10);
  @$pb.TagNumber(11)
  set hrvData($core.List<$core.int> value) => $_setBytes(10, value);
  @$pb.TagNumber(11)
  $core.bool hasHrvData() => $_has(10);
  @$pb.TagNumber(11)
  void clearHrvData() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.List<$core.int> get heartData => $_getN(11);
  @$pb.TagNumber(12)
  set heartData($core.List<$core.int> value) => $_setBytes(11, value);
  @$pb.TagNumber(12)
  $core.bool hasHeartData() => $_has(11);
  @$pb.TagNumber(12)
  void clearHeartData() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.List<$core.int> get breatheData => $_getN(12);
  @$pb.TagNumber(13)
  set breatheData($core.List<$core.int> value) => $_setBytes(12, value);
  @$pb.TagNumber(13)
  $core.bool hasBreatheData() => $_has(12);
  @$pb.TagNumber(13)
  void clearBreatheData() => $_clearField(13);

  @$pb.TagNumber(14)
  $pb.PbList<$core.List<$core.int>> get sleepBed => $_getList(13);

  @$pb.TagNumber(15)
  $core.String get heartRateWarningLabel => $_getSZ(14);
  @$pb.TagNumber(15)
  set heartRateWarningLabel($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasHeartRateWarningLabel() => $_has(14);
  @$pb.TagNumber(15)
  void clearHeartRateWarningLabel() => $_clearField(15);
}

class SensorOsaItemDataV2 extends $pb.GeneratedMessage {
  factory SensorOsaItemDataV2({
    $core.int? timeOffset,
    $core.int? state,
  }) {
    final result = create();
    if (timeOffset != null) result.timeOffset = timeOffset;
    if (state != null) result.state = state;
    return result;
  }

  SensorOsaItemDataV2._();

  factory SensorOsaItemDataV2.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SensorOsaItemDataV2.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SensorOsaItemDataV2',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'timeOffset', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'state', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SensorOsaItemDataV2 clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SensorOsaItemDataV2 copyWith(void Function(SensorOsaItemDataV2) updates) =>
      super.copyWith((message) => updates(message as SensorOsaItemDataV2))
          as SensorOsaItemDataV2;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SensorOsaItemDataV2 create() => SensorOsaItemDataV2._();
  @$core.override
  SensorOsaItemDataV2 createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SensorOsaItemDataV2 getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SensorOsaItemDataV2>(create);
  static SensorOsaItemDataV2? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get timeOffset => $_getIZ(0);
  @$pb.TagNumber(1)
  set timeOffset($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTimeOffset() => $_has(0);
  @$pb.TagNumber(1)
  void clearTimeOffset() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get state => $_getIZ(1);
  @$pb.TagNumber(2)
  set state($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasState() => $_has(1);
  @$pb.TagNumber(2)
  void clearState() => $_clearField(2);
}

class SleepRRIntervalItem extends $pb.GeneratedMessage {
  factory SleepRRIntervalItem({
    $core.int? timeStamp,
    $core.List<$core.int>? data,
  }) {
    final result = create();
    if (timeStamp != null) result.timeStamp = timeStamp;
    if (data != null) result.data = data;
    return result;
  }

  SleepRRIntervalItem._();

  factory SleepRRIntervalItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SleepRRIntervalItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SleepRRIntervalItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'timeStamp', fieldType: $pb.PbFieldType.OU3)
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SleepRRIntervalItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SleepRRIntervalItem copyWith(void Function(SleepRRIntervalItem) updates) =>
      super.copyWith((message) => updates(message as SleepRRIntervalItem))
          as SleepRRIntervalItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SleepRRIntervalItem create() => SleepRRIntervalItem._();
  @$core.override
  SleepRRIntervalItem createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SleepRRIntervalItem getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SleepRRIntervalItem>(create);
  static SleepRRIntervalItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get timeStamp => $_getIZ(0);
  @$pb.TagNumber(1)
  set timeStamp($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTimeStamp() => $_has(0);
  @$pb.TagNumber(1)
  void clearTimeStamp() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get data => $_getN(1);
  @$pb.TagNumber(2)
  set data($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasData() => $_has(1);
  @$pb.TagNumber(2)
  void clearData() => $_clearField(2);
}

class WristTemperatureRecord extends $pb.GeneratedMessage {
  factory WristTemperatureRecord({
    $core.int? minuteOffset,
    $core.int? value,
    $core.int? baselineMinuteValue,
  }) {
    final result = create();
    if (minuteOffset != null) result.minuteOffset = minuteOffset;
    if (value != null) result.value = value;
    if (baselineMinuteValue != null)
      result.baselineMinuteValue = baselineMinuteValue;
    return result;
  }

  WristTemperatureRecord._();

  factory WristTemperatureRecord.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory WristTemperatureRecord.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WristTemperatureRecord',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'minuteOffset',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'value', fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'baselineMinuteValue',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WristTemperatureRecord clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WristTemperatureRecord copyWith(
          void Function(WristTemperatureRecord) updates) =>
      super.copyWith((message) => updates(message as WristTemperatureRecord))
          as WristTemperatureRecord;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static WristTemperatureRecord create() => WristTemperatureRecord._();
  @$core.override
  WristTemperatureRecord createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static WristTemperatureRecord getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WristTemperatureRecord>(create);
  static WristTemperatureRecord? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get minuteOffset => $_getIZ(0);
  @$pb.TagNumber(1)
  set minuteOffset($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMinuteOffset() => $_has(0);
  @$pb.TagNumber(1)
  void clearMinuteOffset() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get value => $_getIZ(1);
  @$pb.TagNumber(2)
  set value($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasValue() => $_has(1);
  @$pb.TagNumber(2)
  void clearValue() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get baselineMinuteValue => $_getIZ(2);
  @$pb.TagNumber(3)
  set baselineMinuteValue($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBaselineMinuteValue() => $_has(2);
  @$pb.TagNumber(3)
  void clearBaselineMinuteValue() => $_clearField(3);
}

class WristTemperatureIndex extends $pb.GeneratedMessage {
  factory WristTemperatureIndex({
    $core.int? timeStamp,
    $core.int? typicalValue,
    $core.int? confidence,
    $core.int? baselineDay,
    $core.int? symptoms,
    $core.int? behaviors,
  }) {
    final result = create();
    if (timeStamp != null) result.timeStamp = timeStamp;
    if (typicalValue != null) result.typicalValue = typicalValue;
    if (confidence != null) result.confidence = confidence;
    if (baselineDay != null) result.baselineDay = baselineDay;
    if (symptoms != null) result.symptoms = symptoms;
    if (behaviors != null) result.behaviors = behaviors;
    return result;
  }

  WristTemperatureIndex._();

  factory WristTemperatureIndex.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory WristTemperatureIndex.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WristTemperatureIndex',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'timeStamp', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'typicalValue',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'confidence', fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'baselineDay',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(5, _omitFieldNames ? '' : 'symptoms', fieldType: $pb.PbFieldType.OU3)
    ..aI(6, _omitFieldNames ? '' : 'behaviors', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WristTemperatureIndex clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WristTemperatureIndex copyWith(
          void Function(WristTemperatureIndex) updates) =>
      super.copyWith((message) => updates(message as WristTemperatureIndex))
          as WristTemperatureIndex;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static WristTemperatureIndex create() => WristTemperatureIndex._();
  @$core.override
  WristTemperatureIndex createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static WristTemperatureIndex getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WristTemperatureIndex>(create);
  static WristTemperatureIndex? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get timeStamp => $_getIZ(0);
  @$pb.TagNumber(1)
  set timeStamp($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTimeStamp() => $_has(0);
  @$pb.TagNumber(1)
  void clearTimeStamp() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get typicalValue => $_getIZ(1);
  @$pb.TagNumber(2)
  set typicalValue($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTypicalValue() => $_has(1);
  @$pb.TagNumber(2)
  void clearTypicalValue() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get confidence => $_getIZ(2);
  @$pb.TagNumber(3)
  set confidence($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasConfidence() => $_has(2);
  @$pb.TagNumber(3)
  void clearConfidence() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get baselineDay => $_getIZ(3);
  @$pb.TagNumber(4)
  set baselineDay($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasBaselineDay() => $_has(3);
  @$pb.TagNumber(4)
  void clearBaselineDay() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get symptoms => $_getIZ(4);
  @$pb.TagNumber(5)
  set symptoms($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSymptoms() => $_has(4);
  @$pb.TagNumber(5)
  void clearSymptoms() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get behaviors => $_getIZ(5);
  @$pb.TagNumber(6)
  set behaviors($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasBehaviors() => $_has(5);
  @$pb.TagNumber(6)
  void clearBehaviors() => $_clearField(6);
}

class SunlightItem extends $pb.GeneratedMessage {
  factory SunlightItem({
    $core.int? timestamp,
    $core.int? sunlightExposed,
    $core.int? maxLightIntensity,
  }) {
    final result = create();
    if (timestamp != null) result.timestamp = timestamp;
    if (sunlightExposed != null) result.sunlightExposed = sunlightExposed;
    if (maxLightIntensity != null) result.maxLightIntensity = maxLightIntensity;
    return result;
  }

  SunlightItem._();

  factory SunlightItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SunlightItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SunlightItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'timestamp', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'sunlightExposed',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'maxLightIntensity',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SunlightItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SunlightItem copyWith(void Function(SunlightItem) updates) =>
      super.copyWith((message) => updates(message as SunlightItem))
          as SunlightItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SunlightItem create() => SunlightItem._();
  @$core.override
  SunlightItem createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SunlightItem getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SunlightItem>(create);
  static SunlightItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get timestamp => $_getIZ(0);
  @$pb.TagNumber(1)
  set timestamp($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTimestamp() => $_has(0);
  @$pb.TagNumber(1)
  void clearTimestamp() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get sunlightExposed => $_getIZ(1);
  @$pb.TagNumber(2)
  set sunlightExposed($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSunlightExposed() => $_has(1);
  @$pb.TagNumber(2)
  void clearSunlightExposed() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get maxLightIntensity => $_getIZ(2);
  @$pb.TagNumber(3)
  set maxLightIntensity($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMaxLightIntensity() => $_has(2);
  @$pb.TagNumber(3)
  void clearMaxLightIntensity() => $_clearField(3);
}

class SunlightStat extends $pb.GeneratedMessage {
  factory SunlightStat({
    $core.int? timestamp,
    $core.int? totalSunlightDuration,
    $core.int? sunlightDurationGoal,
    $core.int? vitaminDPercentage,
    $core.int? isValidSunshine,
  }) {
    final result = create();
    if (timestamp != null) result.timestamp = timestamp;
    if (totalSunlightDuration != null)
      result.totalSunlightDuration = totalSunlightDuration;
    if (sunlightDurationGoal != null)
      result.sunlightDurationGoal = sunlightDurationGoal;
    if (vitaminDPercentage != null)
      result.vitaminDPercentage = vitaminDPercentage;
    if (isValidSunshine != null) result.isValidSunshine = isValidSunshine;
    return result;
  }

  SunlightStat._();

  factory SunlightStat.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SunlightStat.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SunlightStat',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'timestamp', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'totalSunlightDuration',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'sunlightDurationGoal',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'vitaminDPercentage',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(5, _omitFieldNames ? '' : 'isValidSunshine',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SunlightStat clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SunlightStat copyWith(void Function(SunlightStat) updates) =>
      super.copyWith((message) => updates(message as SunlightStat))
          as SunlightStat;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SunlightStat create() => SunlightStat._();
  @$core.override
  SunlightStat createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SunlightStat getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SunlightStat>(create);
  static SunlightStat? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get timestamp => $_getIZ(0);
  @$pb.TagNumber(1)
  set timestamp($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTimestamp() => $_has(0);
  @$pb.TagNumber(1)
  void clearTimestamp() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get totalSunlightDuration => $_getIZ(1);
  @$pb.TagNumber(2)
  set totalSunlightDuration($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotalSunlightDuration() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotalSunlightDuration() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get sunlightDurationGoal => $_getIZ(2);
  @$pb.TagNumber(3)
  set sunlightDurationGoal($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSunlightDurationGoal() => $_has(2);
  @$pb.TagNumber(3)
  void clearSunlightDurationGoal() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get vitaminDPercentage => $_getIZ(3);
  @$pb.TagNumber(4)
  set vitaminDPercentage($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasVitaminDPercentage() => $_has(3);
  @$pb.TagNumber(4)
  void clearVitaminDPercentage() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get isValidSunshine => $_getIZ(4);
  @$pb.TagNumber(5)
  set isValidSunshine($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIsValidSunshine() => $_has(4);
  @$pb.TagNumber(5)
  void clearIsValidSunshine() => $_clearField(5);
}

class HeartRateContent extends $pb.GeneratedMessage {
  factory HeartRateContent({
    $core.int? heartRateAlarmType,
    $core.int? heartRateType,
    $core.int? heartRateValueMin,
    $core.int? heartRateValueMax,
    $core.int? startTime,
    $core.int? endTime,
    $core.int? heartRateLowest,
    $core.int? heartRateHighest,
  }) {
    final result = create();
    if (heartRateAlarmType != null)
      result.heartRateAlarmType = heartRateAlarmType;
    if (heartRateType != null) result.heartRateType = heartRateType;
    if (heartRateValueMin != null) result.heartRateValueMin = heartRateValueMin;
    if (heartRateValueMax != null) result.heartRateValueMax = heartRateValueMax;
    if (startTime != null) result.startTime = startTime;
    if (endTime != null) result.endTime = endTime;
    if (heartRateLowest != null) result.heartRateLowest = heartRateLowest;
    if (heartRateHighest != null) result.heartRateHighest = heartRateHighest;
    return result;
  }

  HeartRateContent._();

  factory HeartRateContent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory HeartRateContent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HeartRateContent',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'heartRateAlarmType',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'heartRateType',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'heartRateValueMin',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'heartRateValueMax',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(5, _omitFieldNames ? '' : 'startTime', fieldType: $pb.PbFieldType.OU3)
    ..aI(6, _omitFieldNames ? '' : 'endTime', fieldType: $pb.PbFieldType.OU3)
    ..aI(7, _omitFieldNames ? '' : 'heartRateLowest',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(8, _omitFieldNames ? '' : 'heartRateHighest',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HeartRateContent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HeartRateContent copyWith(void Function(HeartRateContent) updates) =>
      super.copyWith((message) => updates(message as HeartRateContent))
          as HeartRateContent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static HeartRateContent create() => HeartRateContent._();
  @$core.override
  HeartRateContent createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static HeartRateContent getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HeartRateContent>(create);
  static HeartRateContent? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get heartRateAlarmType => $_getIZ(0);
  @$pb.TagNumber(1)
  set heartRateAlarmType($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasHeartRateAlarmType() => $_has(0);
  @$pb.TagNumber(1)
  void clearHeartRateAlarmType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get heartRateType => $_getIZ(1);
  @$pb.TagNumber(2)
  set heartRateType($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHeartRateType() => $_has(1);
  @$pb.TagNumber(2)
  void clearHeartRateType() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get heartRateValueMin => $_getIZ(2);
  @$pb.TagNumber(3)
  set heartRateValueMin($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHeartRateValueMin() => $_has(2);
  @$pb.TagNumber(3)
  void clearHeartRateValueMin() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get heartRateValueMax => $_getIZ(3);
  @$pb.TagNumber(4)
  set heartRateValueMax($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasHeartRateValueMax() => $_has(3);
  @$pb.TagNumber(4)
  void clearHeartRateValueMax() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get startTime => $_getIZ(4);
  @$pb.TagNumber(5)
  set startTime($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasStartTime() => $_has(4);
  @$pb.TagNumber(5)
  void clearStartTime() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get endTime => $_getIZ(5);
  @$pb.TagNumber(6)
  set endTime($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasEndTime() => $_has(5);
  @$pb.TagNumber(6)
  void clearEndTime() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get heartRateLowest => $_getIZ(6);
  @$pb.TagNumber(7)
  set heartRateLowest($core.int value) => $_setUnsignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasHeartRateLowest() => $_has(6);
  @$pb.TagNumber(7)
  void clearHeartRateLowest() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get heartRateHighest => $_getIZ(7);
  @$pb.TagNumber(8)
  set heartRateHighest($core.int value) => $_setUnsignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasHeartRateHighest() => $_has(7);
  @$pb.TagNumber(8)
  void clearHeartRateHighest() => $_clearField(8);
}

class Spo2Content extends $pb.GeneratedMessage {
  factory Spo2Content({
    $core.int? startTime,
    $core.int? endTime,
    $core.int? spo2ValueLowest,
    $core.int? spo2ValueHighest,
  }) {
    final result = create();
    if (startTime != null) result.startTime = startTime;
    if (endTime != null) result.endTime = endTime;
    if (spo2ValueLowest != null) result.spo2ValueLowest = spo2ValueLowest;
    if (spo2ValueHighest != null) result.spo2ValueHighest = spo2ValueHighest;
    return result;
  }

  Spo2Content._();

  factory Spo2Content.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Spo2Content.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Spo2Content',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'startTime', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'endTime', fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'spo2ValueLowest',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'spo2ValueHighest',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Spo2Content clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Spo2Content copyWith(void Function(Spo2Content) updates) =>
      super.copyWith((message) => updates(message as Spo2Content))
          as Spo2Content;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Spo2Content create() => Spo2Content._();
  @$core.override
  Spo2Content createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Spo2Content getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Spo2Content>(create);
  static Spo2Content? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get startTime => $_getIZ(0);
  @$pb.TagNumber(1)
  set startTime($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStartTime() => $_has(0);
  @$pb.TagNumber(1)
  void clearStartTime() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get endTime => $_getIZ(1);
  @$pb.TagNumber(2)
  set endTime($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEndTime() => $_has(1);
  @$pb.TagNumber(2)
  void clearEndTime() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get spo2ValueLowest => $_getIZ(2);
  @$pb.TagNumber(3)
  set spo2ValueLowest($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSpo2ValueLowest() => $_has(2);
  @$pb.TagNumber(3)
  void clearSpo2ValueLowest() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get spo2ValueHighest => $_getIZ(3);
  @$pb.TagNumber(4)
  set spo2ValueHighest($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSpo2ValueHighest() => $_has(3);
  @$pb.TagNumber(4)
  void clearSpo2ValueHighest() => $_clearField(4);
}

class RelaxItemV2 extends $pb.GeneratedMessage {
  factory RelaxItemV2({
    $core.int? type,
    $core.int? subType,
    $core.int? startTime,
    $core.int? duration,
    $core.int? heartRateMin,
    $core.int? heartRateMax,
    $core.int? stressAvg,
    $core.int? physicalMental,
    $core.int? physicalMentalState,
  }) {
    final result = create();
    if (type != null) result.type = type;
    if (subType != null) result.subType = subType;
    if (startTime != null) result.startTime = startTime;
    if (duration != null) result.duration = duration;
    if (heartRateMin != null) result.heartRateMin = heartRateMin;
    if (heartRateMax != null) result.heartRateMax = heartRateMax;
    if (stressAvg != null) result.stressAvg = stressAvg;
    if (physicalMental != null) result.physicalMental = physicalMental;
    if (physicalMentalState != null)
      result.physicalMentalState = physicalMentalState;
    return result;
  }

  RelaxItemV2._();

  factory RelaxItemV2.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RelaxItemV2.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RelaxItemV2',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.fitness'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'type', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'subType', fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'startTime', fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'duration', fieldType: $pb.PbFieldType.OU3)
    ..aI(5, _omitFieldNames ? '' : 'heartRateMin',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(6, _omitFieldNames ? '' : 'heartRateMax',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(7, _omitFieldNames ? '' : 'stressAvg', fieldType: $pb.PbFieldType.OU3)
    ..aI(8, _omitFieldNames ? '' : 'physicalMental',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(9, _omitFieldNames ? '' : 'physicalMentalState',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RelaxItemV2 clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RelaxItemV2 copyWith(void Function(RelaxItemV2) updates) =>
      super.copyWith((message) => updates(message as RelaxItemV2))
          as RelaxItemV2;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RelaxItemV2 create() => RelaxItemV2._();
  @$core.override
  RelaxItemV2 createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RelaxItemV2 getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RelaxItemV2>(create);
  static RelaxItemV2? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get type => $_getIZ(0);
  @$pb.TagNumber(1)
  set type($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get subType => $_getIZ(1);
  @$pb.TagNumber(2)
  set subType($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSubType() => $_has(1);
  @$pb.TagNumber(2)
  void clearSubType() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get startTime => $_getIZ(2);
  @$pb.TagNumber(3)
  set startTime($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStartTime() => $_has(2);
  @$pb.TagNumber(3)
  void clearStartTime() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get duration => $_getIZ(3);
  @$pb.TagNumber(4)
  set duration($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDuration() => $_has(3);
  @$pb.TagNumber(4)
  void clearDuration() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get heartRateMin => $_getIZ(4);
  @$pb.TagNumber(5)
  set heartRateMin($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasHeartRateMin() => $_has(4);
  @$pb.TagNumber(5)
  void clearHeartRateMin() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get heartRateMax => $_getIZ(5);
  @$pb.TagNumber(6)
  set heartRateMax($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasHeartRateMax() => $_has(5);
  @$pb.TagNumber(6)
  void clearHeartRateMax() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get stressAvg => $_getIZ(6);
  @$pb.TagNumber(7)
  set stressAvg($core.int value) => $_setUnsignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasStressAvg() => $_has(6);
  @$pb.TagNumber(7)
  void clearStressAvg() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get physicalMental => $_getIZ(7);
  @$pb.TagNumber(8)
  set physicalMental($core.int value) => $_setUnsignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasPhysicalMental() => $_has(7);
  @$pb.TagNumber(8)
  void clearPhysicalMental() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get physicalMentalState => $_getIZ(8);
  @$pb.TagNumber(9)
  set physicalMentalState($core.int value) => $_setUnsignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasPhysicalMentalState() => $_has(8);
  @$pb.TagNumber(9)
  void clearPhysicalMentalState() => $_clearField(9);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
