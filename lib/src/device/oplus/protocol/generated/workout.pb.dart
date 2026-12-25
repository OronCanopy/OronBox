// This is a generated file - do not edit.
//
// Generated from workout.proto.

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

class FileNameData extends $pb.GeneratedMessage {
  factory FileNameData({
    $core.int? startTime,
    $core.int? endTime,
    $core.Iterable<$core.String>? fileName,
    $core.bool? moreData,
    $core.List<$core.int>? fileType,
  }) {
    final result = create();
    if (startTime != null) result.startTime = startTime;
    if (endTime != null) result.endTime = endTime;
    if (fileName != null) result.fileName.addAll(fileName);
    if (moreData != null) result.moreData = moreData;
    if (fileType != null) result.fileType = fileType;
    return result;
  }

  FileNameData._();

  factory FileNameData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory FileNameData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FileNameData',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.workout'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'startTime', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'endTime', fieldType: $pb.PbFieldType.OU3)
    ..pPS(3, _omitFieldNames ? '' : 'fileName')
    ..aOB(4, _omitFieldNames ? '' : 'moreData')
    ..a<$core.List<$core.int>>(
        5, _omitFieldNames ? '' : 'fileType', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FileNameData clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FileNameData copyWith(void Function(FileNameData) updates) =>
      super.copyWith((message) => updates(message as FileNameData))
          as FileNameData;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static FileNameData create() => FileNameData._();
  @$core.override
  FileNameData createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static FileNameData getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FileNameData>(create);
  static FileNameData? _defaultInstance;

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
  $pb.PbList<$core.String> get fileName => $_getList(2);

  @$pb.TagNumber(4)
  $core.bool get moreData => $_getBF(3);
  @$pb.TagNumber(4)
  set moreData($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMoreData() => $_has(3);
  @$pb.TagNumber(4)
  void clearMoreData() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.List<$core.int> get fileType => $_getN(4);
  @$pb.TagNumber(5)
  set fileType($core.List<$core.int> value) => $_setBytes(4, value);
  @$pb.TagNumber(5)
  $core.bool hasFileType() => $_has(4);
  @$pb.TagNumber(5)
  void clearFileType() => $_clearField(5);
}

class StringRequest extends $pb.GeneratedMessage {
  factory StringRequest({
    $core.String? value,
  }) {
    final result = create();
    if (value != null) result.value = value;
    return result;
  }

  StringRequest._();

  factory StringRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory StringRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StringRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.workout'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'value')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StringRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StringRequest copyWith(void Function(StringRequest) updates) =>
      super.copyWith((message) => updates(message as StringRequest))
          as StringRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static StringRequest create() => StringRequest._();
  @$core.override
  StringRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static StringRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StringRequest>(create);
  static StringRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get value => $_getSZ(0);
  @$pb.TagNumber(1)
  set value($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasValue() => $_has(0);
  @$pb.TagNumber(1)
  void clearValue() => $_clearField(1);
}

class FileRequest extends $pb.GeneratedMessage {
  factory FileRequest({
    $core.String? name,
    $core.String? uri,
    $core.int? serviceId,
  }) {
    final result = create();
    if (name != null) result.name = name;
    if (uri != null) result.uri = uri;
    if (serviceId != null) result.serviceId = serviceId;
    return result;
  }

  FileRequest._();

  factory FileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory FileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FileRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.workout'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'uri')
    ..aI(3, _omitFieldNames ? '' : 'serviceId', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FileRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FileRequest copyWith(void Function(FileRequest) updates) =>
      super.copyWith((message) => updates(message as FileRequest))
          as FileRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static FileRequest create() => FileRequest._();
  @$core.override
  FileRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static FileRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FileRequest>(create);
  static FileRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get uri => $_getSZ(1);
  @$pb.TagNumber(2)
  set uri($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUri() => $_has(1);
  @$pb.TagNumber(2)
  void clearUri() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get serviceId => $_getIZ(2);
  @$pb.TagNumber(3)
  set serviceId($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasServiceId() => $_has(2);
  @$pb.TagNumber(3)
  void clearServiceId() => $_clearField(3);
}

class PacketIndexData extends $pb.GeneratedMessage {
  factory PacketIndexData({
    $core.int? packTotal,
    $core.int? startTimestamp,
    $core.int? maxDayCnt,
    $core.String? sessionId,
  }) {
    final result = create();
    if (packTotal != null) result.packTotal = packTotal;
    if (startTimestamp != null) result.startTimestamp = startTimestamp;
    if (maxDayCnt != null) result.maxDayCnt = maxDayCnt;
    if (sessionId != null) result.sessionId = sessionId;
    return result;
  }

  PacketIndexData._();

  factory PacketIndexData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PacketIndexData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PacketIndexData',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.workout'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'packTotal', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'startTimestamp',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'maxDayCnt', fieldType: $pb.PbFieldType.OU3)
    ..aOS(4, _omitFieldNames ? '' : 'sessionId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PacketIndexData clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PacketIndexData copyWith(void Function(PacketIndexData) updates) =>
      super.copyWith((message) => updates(message as PacketIndexData))
          as PacketIndexData;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PacketIndexData create() => PacketIndexData._();
  @$core.override
  PacketIndexData createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static PacketIndexData getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PacketIndexData>(create);
  static PacketIndexData? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get packTotal => $_getIZ(0);
  @$pb.TagNumber(1)
  set packTotal($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPackTotal() => $_has(0);
  @$pb.TagNumber(1)
  void clearPackTotal() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get startTimestamp => $_getIZ(1);
  @$pb.TagNumber(2)
  set startTimestamp($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStartTimestamp() => $_has(1);
  @$pb.TagNumber(2)
  void clearStartTimestamp() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get maxDayCnt => $_getIZ(2);
  @$pb.TagNumber(3)
  set maxDayCnt($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMaxDayCnt() => $_has(2);
  @$pb.TagNumber(3)
  void clearMaxDayCnt() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get sessionId => $_getSZ(3);
  @$pb.TagNumber(4)
  set sessionId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSessionId() => $_has(3);
  @$pb.TagNumber(4)
  void clearSessionId() => $_clearField(4);
}

class PacketDataRequest extends $pb.GeneratedMessage {
  factory PacketDataRequest({
    $core.int? index,
    $core.int? startTimestamp,
    $core.String? sessionId,
  }) {
    final result = create();
    if (index != null) result.index = index;
    if (startTimestamp != null) result.startTimestamp = startTimestamp;
    if (sessionId != null) result.sessionId = sessionId;
    return result;
  }

  PacketDataRequest._();

  factory PacketDataRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PacketDataRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PacketDataRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.workout'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'index', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'startTimestamp',
        fieldType: $pb.PbFieldType.OU3)
    ..aOS(3, _omitFieldNames ? '' : 'sessionId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PacketDataRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PacketDataRequest copyWith(void Function(PacketDataRequest) updates) =>
      super.copyWith((message) => updates(message as PacketDataRequest))
          as PacketDataRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PacketDataRequest create() => PacketDataRequest._();
  @$core.override
  PacketDataRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static PacketDataRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PacketDataRequest>(create);
  static PacketDataRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get index => $_getIZ(0);
  @$pb.TagNumber(1)
  set index($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIndex() => $_has(0);
  @$pb.TagNumber(1)
  void clearIndex() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get startTimestamp => $_getIZ(1);
  @$pb.TagNumber(2)
  set startTimestamp($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStartTimestamp() => $_has(1);
  @$pb.TagNumber(2)
  void clearStartTimestamp() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get sessionId => $_getSZ(2);
  @$pb.TagNumber(3)
  set sessionId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSessionId() => $_has(2);
  @$pb.TagNumber(3)
  void clearSessionId() => $_clearField(3);
}

class RecoveryPage extends $pb.GeneratedMessage {
  factory RecoveryPage({
    $core.int? index,
    $core.int? startTime,
    $core.Iterable<RecoveryHeartRate>? data,
  }) {
    final result = create();
    if (index != null) result.index = index;
    if (startTime != null) result.startTime = startTime;
    if (data != null) result.data.addAll(data);
    return result;
  }

  RecoveryPage._();

  factory RecoveryPage.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecoveryPage.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecoveryPage',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.workout'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'index', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'startTime', fieldType: $pb.PbFieldType.OU3)
    ..pPM<RecoveryHeartRate>(3, _omitFieldNames ? '' : 'data',
        subBuilder: RecoveryHeartRate.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecoveryPage clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecoveryPage copyWith(void Function(RecoveryPage) updates) =>
      super.copyWith((message) => updates(message as RecoveryPage))
          as RecoveryPage;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecoveryPage create() => RecoveryPage._();
  @$core.override
  RecoveryPage createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecoveryPage getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecoveryPage>(create);
  static RecoveryPage? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get index => $_getIZ(0);
  @$pb.TagNumber(1)
  set index($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIndex() => $_has(0);
  @$pb.TagNumber(1)
  void clearIndex() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get startTime => $_getIZ(1);
  @$pb.TagNumber(2)
  set startTime($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStartTime() => $_has(1);
  @$pb.TagNumber(2)
  void clearStartTime() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<RecoveryHeartRate> get data => $_getList(2);
}

class Workout extends $pb.GeneratedMessage {
  factory Workout({
    SportRecordReport? report,
    $core.Iterable<RealtimeDataItem>? samples,
    $core.Iterable<GpsDataItem>? route,
    $core.List<$core.int>? extra,
  }) {
    final result = create();
    if (report != null) result.report = report;
    if (samples != null) result.samples.addAll(samples);
    if (route != null) result.route.addAll(route);
    if (extra != null) result.extra = extra;
    return result;
  }

  Workout._();

  factory Workout.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Workout.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Workout',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.workout'),
      createEmptyInstance: create)
    ..aOM<SportRecordReport>(1, _omitFieldNames ? '' : 'report',
        subBuilder: SportRecordReport.create)
    ..pPM<RealtimeDataItem>(2, _omitFieldNames ? '' : 'samples',
        subBuilder: RealtimeDataItem.create)
    ..pPM<GpsDataItem>(3, _omitFieldNames ? '' : 'route',
        subBuilder: GpsDataItem.create)
    ..a<$core.List<$core.int>>(
        4, _omitFieldNames ? '' : 'extra', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Workout clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Workout copyWith(void Function(Workout) updates) =>
      super.copyWith((message) => updates(message as Workout)) as Workout;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Workout create() => Workout._();
  @$core.override
  Workout createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Workout getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Workout>(create);
  static Workout? _defaultInstance;

  @$pb.TagNumber(1)
  SportRecordReport get report => $_getN(0);
  @$pb.TagNumber(1)
  set report(SportRecordReport value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasReport() => $_has(0);
  @$pb.TagNumber(1)
  void clearReport() => $_clearField(1);
  @$pb.TagNumber(1)
  SportRecordReport ensureReport() => $_ensure(0);

  @$pb.TagNumber(2)
  $pb.PbList<RealtimeDataItem> get samples => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<GpsDataItem> get route => $_getList(2);

  @$pb.TagNumber(4)
  $core.List<$core.int> get extra => $_getN(3);
  @$pb.TagNumber(4)
  set extra($core.List<$core.int> value) => $_setBytes(3, value);
  @$pb.TagNumber(4)
  $core.bool hasExtra() => $_has(3);
  @$pb.TagNumber(4)
  void clearExtra() => $_clearField(4);
}

class SportRecordReport extends $pb.GeneratedMessage {
  factory SportRecordReport({
    $core.String? sportId,
    $core.int? sportType,
    $core.String? sportName,
    $core.int? startTime,
    $core.int? endTime,
    $core.int? totalSteps,
    $core.int? totalDistance,
    $core.int? totalTime,
    $core.int? totalCalories,
    $core.int? totalHeight,
    $core.int? avgHeartRate,
    $core.int? avgSpeed,
    $core.int? maxSpeed,
    $core.int? avgFrequency,
    $core.int? achievePercent,
    $core.String? timeZone,
    $core.String? extra,
  }) {
    final result = create();
    if (sportId != null) result.sportId = sportId;
    if (sportType != null) result.sportType = sportType;
    if (sportName != null) result.sportName = sportName;
    if (startTime != null) result.startTime = startTime;
    if (endTime != null) result.endTime = endTime;
    if (totalSteps != null) result.totalSteps = totalSteps;
    if (totalDistance != null) result.totalDistance = totalDistance;
    if (totalTime != null) result.totalTime = totalTime;
    if (totalCalories != null) result.totalCalories = totalCalories;
    if (totalHeight != null) result.totalHeight = totalHeight;
    if (avgHeartRate != null) result.avgHeartRate = avgHeartRate;
    if (avgSpeed != null) result.avgSpeed = avgSpeed;
    if (maxSpeed != null) result.maxSpeed = maxSpeed;
    if (avgFrequency != null) result.avgFrequency = avgFrequency;
    if (achievePercent != null) result.achievePercent = achievePercent;
    if (timeZone != null) result.timeZone = timeZone;
    if (extra != null) result.extra = extra;
    return result;
  }

  SportRecordReport._();

  factory SportRecordReport.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SportRecordReport.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SportRecordReport',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.workout'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sportId')
    ..aI(2, _omitFieldNames ? '' : 'sportType', fieldType: $pb.PbFieldType.OU3)
    ..aOS(3, _omitFieldNames ? '' : 'sportName')
    ..aI(4, _omitFieldNames ? '' : 'startTime', fieldType: $pb.PbFieldType.OU3)
    ..aI(5, _omitFieldNames ? '' : 'endTime', fieldType: $pb.PbFieldType.OU3)
    ..aI(6, _omitFieldNames ? '' : 'totalSteps', fieldType: $pb.PbFieldType.OU3)
    ..aI(7, _omitFieldNames ? '' : 'totalDistance',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(8, _omitFieldNames ? '' : 'totalTime', fieldType: $pb.PbFieldType.OU3)
    ..aI(9, _omitFieldNames ? '' : 'totalCalories',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(10, _omitFieldNames ? '' : 'totalHeight',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(11, _omitFieldNames ? '' : 'avgHeartRate',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(12, _omitFieldNames ? '' : 'avgSpeed', fieldType: $pb.PbFieldType.OU3)
    ..aI(13, _omitFieldNames ? '' : 'maxSpeed', fieldType: $pb.PbFieldType.OU3)
    ..aI(14, _omitFieldNames ? '' : 'avgFrequency',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(15, _omitFieldNames ? '' : 'achievePercent',
        fieldType: $pb.PbFieldType.OU3)
    ..aOS(16, _omitFieldNames ? '' : 'timeZone')
    ..aOS(17, _omitFieldNames ? '' : 'extra')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SportRecordReport clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SportRecordReport copyWith(void Function(SportRecordReport) updates) =>
      super.copyWith((message) => updates(message as SportRecordReport))
          as SportRecordReport;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SportRecordReport create() => SportRecordReport._();
  @$core.override
  SportRecordReport createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SportRecordReport getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SportRecordReport>(create);
  static SportRecordReport? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sportId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sportId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSportId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSportId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get sportType => $_getIZ(1);
  @$pb.TagNumber(2)
  set sportType($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSportType() => $_has(1);
  @$pb.TagNumber(2)
  void clearSportType() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get sportName => $_getSZ(2);
  @$pb.TagNumber(3)
  set sportName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSportName() => $_has(2);
  @$pb.TagNumber(3)
  void clearSportName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get startTime => $_getIZ(3);
  @$pb.TagNumber(4)
  set startTime($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasStartTime() => $_has(3);
  @$pb.TagNumber(4)
  void clearStartTime() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get endTime => $_getIZ(4);
  @$pb.TagNumber(5)
  set endTime($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasEndTime() => $_has(4);
  @$pb.TagNumber(5)
  void clearEndTime() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get totalSteps => $_getIZ(5);
  @$pb.TagNumber(6)
  set totalSteps($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTotalSteps() => $_has(5);
  @$pb.TagNumber(6)
  void clearTotalSteps() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get totalDistance => $_getIZ(6);
  @$pb.TagNumber(7)
  set totalDistance($core.int value) => $_setUnsignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasTotalDistance() => $_has(6);
  @$pb.TagNumber(7)
  void clearTotalDistance() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get totalTime => $_getIZ(7);
  @$pb.TagNumber(8)
  set totalTime($core.int value) => $_setUnsignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasTotalTime() => $_has(7);
  @$pb.TagNumber(8)
  void clearTotalTime() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get totalCalories => $_getIZ(8);
  @$pb.TagNumber(9)
  set totalCalories($core.int value) => $_setUnsignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasTotalCalories() => $_has(8);
  @$pb.TagNumber(9)
  void clearTotalCalories() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get totalHeight => $_getIZ(9);
  @$pb.TagNumber(10)
  set totalHeight($core.int value) => $_setUnsignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasTotalHeight() => $_has(9);
  @$pb.TagNumber(10)
  void clearTotalHeight() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get avgHeartRate => $_getIZ(10);
  @$pb.TagNumber(11)
  set avgHeartRate($core.int value) => $_setUnsignedInt32(10, value);
  @$pb.TagNumber(11)
  $core.bool hasAvgHeartRate() => $_has(10);
  @$pb.TagNumber(11)
  void clearAvgHeartRate() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get avgSpeed => $_getIZ(11);
  @$pb.TagNumber(12)
  set avgSpeed($core.int value) => $_setUnsignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasAvgSpeed() => $_has(11);
  @$pb.TagNumber(12)
  void clearAvgSpeed() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.int get maxSpeed => $_getIZ(12);
  @$pb.TagNumber(13)
  set maxSpeed($core.int value) => $_setUnsignedInt32(12, value);
  @$pb.TagNumber(13)
  $core.bool hasMaxSpeed() => $_has(12);
  @$pb.TagNumber(13)
  void clearMaxSpeed() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.int get avgFrequency => $_getIZ(13);
  @$pb.TagNumber(14)
  set avgFrequency($core.int value) => $_setUnsignedInt32(13, value);
  @$pb.TagNumber(14)
  $core.bool hasAvgFrequency() => $_has(13);
  @$pb.TagNumber(14)
  void clearAvgFrequency() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.int get achievePercent => $_getIZ(14);
  @$pb.TagNumber(15)
  set achievePercent($core.int value) => $_setUnsignedInt32(14, value);
  @$pb.TagNumber(15)
  $core.bool hasAchievePercent() => $_has(14);
  @$pb.TagNumber(15)
  void clearAchievePercent() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.String get timeZone => $_getSZ(15);
  @$pb.TagNumber(16)
  set timeZone($core.String value) => $_setString(15, value);
  @$pb.TagNumber(16)
  $core.bool hasTimeZone() => $_has(15);
  @$pb.TagNumber(16)
  void clearTimeZone() => $_clearField(16);

  @$pb.TagNumber(17)
  $core.String get extra => $_getSZ(16);
  @$pb.TagNumber(17)
  set extra($core.String value) => $_setString(16, value);
  @$pb.TagNumber(17)
  $core.bool hasExtra() => $_has(16);
  @$pb.TagNumber(17)
  void clearExtra() => $_clearField(17);
}

class RealtimeDataItem extends $pb.GeneratedMessage {
  factory RealtimeDataItem({
    $core.int? timeStamp,
    $core.int? pace,
    $core.int? heartRate,
    $core.int? frequency,
    $core.int? elevation,
    $core.int? state,
    $core.int? distance,
    $core.int? stamina,
    $core.int? stride,
  }) {
    final result = create();
    if (timeStamp != null) result.timeStamp = timeStamp;
    if (pace != null) result.pace = pace;
    if (heartRate != null) result.heartRate = heartRate;
    if (frequency != null) result.frequency = frequency;
    if (elevation != null) result.elevation = elevation;
    if (state != null) result.state = state;
    if (distance != null) result.distance = distance;
    if (stamina != null) result.stamina = stamina;
    if (stride != null) result.stride = stride;
    return result;
  }

  RealtimeDataItem._();

  factory RealtimeDataItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RealtimeDataItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RealtimeDataItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.workout'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'timeStamp', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'pace', fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'heartRate', fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'frequency', fieldType: $pb.PbFieldType.OU3)
    ..aI(5, _omitFieldNames ? '' : 'elevation')
    ..aI(6, _omitFieldNames ? '' : 'state', fieldType: $pb.PbFieldType.OU3)
    ..aI(7, _omitFieldNames ? '' : 'distance', fieldType: $pb.PbFieldType.OU3)
    ..aI(8, _omitFieldNames ? '' : 'stamina', fieldType: $pb.PbFieldType.OU3)
    ..aI(9, _omitFieldNames ? '' : 'stride', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RealtimeDataItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RealtimeDataItem copyWith(void Function(RealtimeDataItem) updates) =>
      super.copyWith((message) => updates(message as RealtimeDataItem))
          as RealtimeDataItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RealtimeDataItem create() => RealtimeDataItem._();
  @$core.override
  RealtimeDataItem createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RealtimeDataItem getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RealtimeDataItem>(create);
  static RealtimeDataItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get timeStamp => $_getIZ(0);
  @$pb.TagNumber(1)
  set timeStamp($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTimeStamp() => $_has(0);
  @$pb.TagNumber(1)
  void clearTimeStamp() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get pace => $_getIZ(1);
  @$pb.TagNumber(2)
  set pace($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPace() => $_has(1);
  @$pb.TagNumber(2)
  void clearPace() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get heartRate => $_getIZ(2);
  @$pb.TagNumber(3)
  set heartRate($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHeartRate() => $_has(2);
  @$pb.TagNumber(3)
  void clearHeartRate() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get frequency => $_getIZ(3);
  @$pb.TagNumber(4)
  set frequency($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasFrequency() => $_has(3);
  @$pb.TagNumber(4)
  void clearFrequency() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get elevation => $_getIZ(4);
  @$pb.TagNumber(5)
  set elevation($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasElevation() => $_has(4);
  @$pb.TagNumber(5)
  void clearElevation() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get state => $_getIZ(5);
  @$pb.TagNumber(6)
  set state($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasState() => $_has(5);
  @$pb.TagNumber(6)
  void clearState() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get distance => $_getIZ(6);
  @$pb.TagNumber(7)
  set distance($core.int value) => $_setUnsignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasDistance() => $_has(6);
  @$pb.TagNumber(7)
  void clearDistance() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get stamina => $_getIZ(7);
  @$pb.TagNumber(8)
  set stamina($core.int value) => $_setUnsignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasStamina() => $_has(7);
  @$pb.TagNumber(8)
  void clearStamina() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get stride => $_getIZ(8);
  @$pb.TagNumber(9)
  set stride($core.int value) => $_setUnsignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasStride() => $_has(8);
  @$pb.TagNumber(9)
  void clearStride() => $_clearField(9);
}

class GpsDataItem extends $pb.GeneratedMessage {
  factory GpsDataItem({
    $core.int? timeStamp,
    $core.double? latitude,
    $core.double? longitude,
    $core.int? speed,
    $core.int? state,
    $core.int? cog,
  }) {
    final result = create();
    if (timeStamp != null) result.timeStamp = timeStamp;
    if (latitude != null) result.latitude = latitude;
    if (longitude != null) result.longitude = longitude;
    if (speed != null) result.speed = speed;
    if (state != null) result.state = state;
    if (cog != null) result.cog = cog;
    return result;
  }

  GpsDataItem._();

  factory GpsDataItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GpsDataItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GpsDataItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.workout'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'timeStamp', fieldType: $pb.PbFieldType.OU3)
    ..aD(2, _omitFieldNames ? '' : 'latitude')
    ..aD(3, _omitFieldNames ? '' : 'longitude')
    ..aI(4, _omitFieldNames ? '' : 'speed', fieldType: $pb.PbFieldType.OU3)
    ..aI(5, _omitFieldNames ? '' : 'state', fieldType: $pb.PbFieldType.OU3)
    ..aI(6, _omitFieldNames ? '' : 'cog', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GpsDataItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GpsDataItem copyWith(void Function(GpsDataItem) updates) =>
      super.copyWith((message) => updates(message as GpsDataItem))
          as GpsDataItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GpsDataItem create() => GpsDataItem._();
  @$core.override
  GpsDataItem createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GpsDataItem getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GpsDataItem>(create);
  static GpsDataItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get timeStamp => $_getIZ(0);
  @$pb.TagNumber(1)
  set timeStamp($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTimeStamp() => $_has(0);
  @$pb.TagNumber(1)
  void clearTimeStamp() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get latitude => $_getN(1);
  @$pb.TagNumber(2)
  set latitude($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLatitude() => $_has(1);
  @$pb.TagNumber(2)
  void clearLatitude() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get longitude => $_getN(2);
  @$pb.TagNumber(3)
  set longitude($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLongitude() => $_has(2);
  @$pb.TagNumber(3)
  void clearLongitude() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get speed => $_getIZ(3);
  @$pb.TagNumber(4)
  set speed($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSpeed() => $_has(3);
  @$pb.TagNumber(4)
  void clearSpeed() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get state => $_getIZ(4);
  @$pb.TagNumber(5)
  set state($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasState() => $_has(4);
  @$pb.TagNumber(5)
  void clearState() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get cog => $_getIZ(5);
  @$pb.TagNumber(6)
  set cog($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCog() => $_has(5);
  @$pb.TagNumber(6)
  void clearCog() => $_clearField(6);
}

class RecoveryHeartRate extends $pb.GeneratedMessage {
  factory RecoveryHeartRate({
    $core.int? sportType,
    $core.int? sportsStartTime,
    $core.int? sportsEndTime,
    $core.int? startTime,
    $core.List<$core.int>? heartRate,
    $core.Iterable<$core.int>? offset,
  }) {
    final result = create();
    if (sportType != null) result.sportType = sportType;
    if (sportsStartTime != null) result.sportsStartTime = sportsStartTime;
    if (sportsEndTime != null) result.sportsEndTime = sportsEndTime;
    if (startTime != null) result.startTime = startTime;
    if (heartRate != null) result.heartRate = heartRate;
    if (offset != null) result.offset.addAll(offset);
    return result;
  }

  RecoveryHeartRate._();

  factory RecoveryHeartRate.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecoveryHeartRate.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecoveryHeartRate',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.workout'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'sportType')
    ..aI(2, _omitFieldNames ? '' : 'sportsStartTime',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'sportsEndTime',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'startTime', fieldType: $pb.PbFieldType.OU3)
    ..a<$core.List<$core.int>>(
        5, _omitFieldNames ? '' : 'heartRate', $pb.PbFieldType.OY)
    ..p<$core.int>(6, _omitFieldNames ? '' : 'offset', $pb.PbFieldType.PU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecoveryHeartRate clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecoveryHeartRate copyWith(void Function(RecoveryHeartRate) updates) =>
      super.copyWith((message) => updates(message as RecoveryHeartRate))
          as RecoveryHeartRate;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecoveryHeartRate create() => RecoveryHeartRate._();
  @$core.override
  RecoveryHeartRate createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecoveryHeartRate getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecoveryHeartRate>(create);
  static RecoveryHeartRate? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get sportType => $_getIZ(0);
  @$pb.TagNumber(1)
  set sportType($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSportType() => $_has(0);
  @$pb.TagNumber(1)
  void clearSportType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get sportsStartTime => $_getIZ(1);
  @$pb.TagNumber(2)
  set sportsStartTime($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSportsStartTime() => $_has(1);
  @$pb.TagNumber(2)
  void clearSportsStartTime() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get sportsEndTime => $_getIZ(2);
  @$pb.TagNumber(3)
  set sportsEndTime($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSportsEndTime() => $_has(2);
  @$pb.TagNumber(3)
  void clearSportsEndTime() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get startTime => $_getIZ(3);
  @$pb.TagNumber(4)
  set startTime($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasStartTime() => $_has(3);
  @$pb.TagNumber(4)
  void clearStartTime() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.List<$core.int> get heartRate => $_getN(4);
  @$pb.TagNumber(5)
  set heartRate($core.List<$core.int> value) => $_setBytes(4, value);
  @$pb.TagNumber(5)
  $core.bool hasHeartRate() => $_has(4);
  @$pb.TagNumber(5)
  void clearHeartRate() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<$core.int> get offset => $_getList(5);
}

class SportRecordResponse extends $pb.GeneratedMessage {
  factory SportRecordResponse({
    $core.String? sportId,
    $core.int? sportIdStatus,
  }) {
    final result = create();
    if (sportId != null) result.sportId = sportId;
    if (sportIdStatus != null) result.sportIdStatus = sportIdStatus;
    return result;
  }

  SportRecordResponse._();

  factory SportRecordResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SportRecordResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SportRecordResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.workout'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sportId')
    ..aI(2, _omitFieldNames ? '' : 'sportIdStatus',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SportRecordResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SportRecordResponse copyWith(void Function(SportRecordResponse) updates) =>
      super.copyWith((message) => updates(message as SportRecordResponse))
          as SportRecordResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SportRecordResponse create() => SportRecordResponse._();
  @$core.override
  SportRecordResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SportRecordResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SportRecordResponse>(create);
  static SportRecordResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sportId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sportId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSportId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSportId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get sportIdStatus => $_getIZ(1);
  @$pb.TagNumber(2)
  set sportIdStatus($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSportIdStatus() => $_has(1);
  @$pb.TagNumber(2)
  void clearSportIdStatus() => $_clearField(2);
}

class SportRecordForIWatch extends $pb.GeneratedMessage {
  factory SportRecordForIWatch({
    SportRecordReport? report,
    SportRecordDetailData? detailData,
    SportRecordGpsData? gpsData,
  }) {
    final result = create();
    if (report != null) result.report = report;
    if (detailData != null) result.detailData = detailData;
    if (gpsData != null) result.gpsData = gpsData;
    return result;
  }

  SportRecordForIWatch._();

  factory SportRecordForIWatch.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SportRecordForIWatch.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SportRecordForIWatch',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.workout'),
      createEmptyInstance: create)
    ..aOM<SportRecordReport>(1, _omitFieldNames ? '' : 'report',
        subBuilder: SportRecordReport.create)
    ..aOM<SportRecordDetailData>(2, _omitFieldNames ? '' : 'detailData',
        subBuilder: SportRecordDetailData.create)
    ..aOM<SportRecordGpsData>(3, _omitFieldNames ? '' : 'gpsData',
        subBuilder: SportRecordGpsData.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SportRecordForIWatch clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SportRecordForIWatch copyWith(void Function(SportRecordForIWatch) updates) =>
      super.copyWith((message) => updates(message as SportRecordForIWatch))
          as SportRecordForIWatch;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SportRecordForIWatch create() => SportRecordForIWatch._();
  @$core.override
  SportRecordForIWatch createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SportRecordForIWatch getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SportRecordForIWatch>(create);
  static SportRecordForIWatch? _defaultInstance;

  @$pb.TagNumber(1)
  SportRecordReport get report => $_getN(0);
  @$pb.TagNumber(1)
  set report(SportRecordReport value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasReport() => $_has(0);
  @$pb.TagNumber(1)
  void clearReport() => $_clearField(1);
  @$pb.TagNumber(1)
  SportRecordReport ensureReport() => $_ensure(0);

  @$pb.TagNumber(2)
  SportRecordDetailData get detailData => $_getN(1);
  @$pb.TagNumber(2)
  set detailData(SportRecordDetailData value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasDetailData() => $_has(1);
  @$pb.TagNumber(2)
  void clearDetailData() => $_clearField(2);
  @$pb.TagNumber(2)
  SportRecordDetailData ensureDetailData() => $_ensure(1);

  @$pb.TagNumber(3)
  SportRecordGpsData get gpsData => $_getN(2);
  @$pb.TagNumber(3)
  set gpsData(SportRecordGpsData value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasGpsData() => $_has(2);
  @$pb.TagNumber(3)
  void clearGpsData() => $_clearField(3);
  @$pb.TagNumber(3)
  SportRecordGpsData ensureGpsData() => $_ensure(2);
}

class SportRecordDetailData extends $pb.GeneratedMessage {
  factory SportRecordDetailData({
    $core.Iterable<$fixnum.Int64>? timestamp,
    $core.Iterable<$core.int>? state,
    $core.Iterable<$core.int>? pace,
    $core.Iterable<$core.int>? heartRate,
    $core.Iterable<$core.int>? frequency,
    $core.Iterable<$core.int>? elevation,
    $core.Iterable<$core.int>? distance,
    $core.Iterable<$core.int>? stride,
  }) {
    final result = create();
    if (timestamp != null) result.timestamp.addAll(timestamp);
    if (state != null) result.state.addAll(state);
    if (pace != null) result.pace.addAll(pace);
    if (heartRate != null) result.heartRate.addAll(heartRate);
    if (frequency != null) result.frequency.addAll(frequency);
    if (elevation != null) result.elevation.addAll(elevation);
    if (distance != null) result.distance.addAll(distance);
    if (stride != null) result.stride.addAll(stride);
    return result;
  }

  SportRecordDetailData._();

  factory SportRecordDetailData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SportRecordDetailData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SportRecordDetailData',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.workout'),
      createEmptyInstance: create)
    ..p<$fixnum.Int64>(
        1, _omitFieldNames ? '' : 'timestamp', $pb.PbFieldType.KU6)
    ..p<$core.int>(2, _omitFieldNames ? '' : 'state', $pb.PbFieldType.KU3)
    ..p<$core.int>(3, _omitFieldNames ? '' : 'pace', $pb.PbFieldType.KU3)
    ..p<$core.int>(4, _omitFieldNames ? '' : 'heartRate', $pb.PbFieldType.KU3)
    ..p<$core.int>(5, _omitFieldNames ? '' : 'frequency', $pb.PbFieldType.KU3)
    ..p<$core.int>(6, _omitFieldNames ? '' : 'elevation', $pb.PbFieldType.K3)
    ..p<$core.int>(7, _omitFieldNames ? '' : 'distance', $pb.PbFieldType.KU3)
    ..p<$core.int>(8, _omitFieldNames ? '' : 'stride', $pb.PbFieldType.KU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SportRecordDetailData clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SportRecordDetailData copyWith(
          void Function(SportRecordDetailData) updates) =>
      super.copyWith((message) => updates(message as SportRecordDetailData))
          as SportRecordDetailData;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SportRecordDetailData create() => SportRecordDetailData._();
  @$core.override
  SportRecordDetailData createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SportRecordDetailData getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SportRecordDetailData>(create);
  static SportRecordDetailData? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$fixnum.Int64> get timestamp => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$core.int> get state => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$core.int> get pace => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<$core.int> get heartRate => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<$core.int> get frequency => $_getList(4);

  @$pb.TagNumber(6)
  $pb.PbList<$core.int> get elevation => $_getList(5);

  @$pb.TagNumber(7)
  $pb.PbList<$core.int> get distance => $_getList(6);

  @$pb.TagNumber(8)
  $pb.PbList<$core.int> get stride => $_getList(7);
}

class SportRecordGpsData extends $pb.GeneratedMessage {
  factory SportRecordGpsData({
    $core.Iterable<$fixnum.Int64>? timestamp,
    $core.Iterable<$core.int>? latitude,
    $core.Iterable<$core.int>? longitude,
    $core.Iterable<$core.int>? state,
    $core.Iterable<$core.double>? speed,
  }) {
    final result = create();
    if (timestamp != null) result.timestamp.addAll(timestamp);
    if (latitude != null) result.latitude.addAll(latitude);
    if (longitude != null) result.longitude.addAll(longitude);
    if (state != null) result.state.addAll(state);
    if (speed != null) result.speed.addAll(speed);
    return result;
  }

  SportRecordGpsData._();

  factory SportRecordGpsData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SportRecordGpsData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SportRecordGpsData',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.workout'),
      createEmptyInstance: create)
    ..p<$fixnum.Int64>(
        1, _omitFieldNames ? '' : 'timestamp', $pb.PbFieldType.KU6)
    ..p<$core.int>(2, _omitFieldNames ? '' : 'latitude', $pb.PbFieldType.K3)
    ..p<$core.int>(3, _omitFieldNames ? '' : 'longitude', $pb.PbFieldType.K3)
    ..p<$core.int>(4, _omitFieldNames ? '' : 'state', $pb.PbFieldType.KU3)
    ..p<$core.double>(5, _omitFieldNames ? '' : 'speed', $pb.PbFieldType.KF)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SportRecordGpsData clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SportRecordGpsData copyWith(void Function(SportRecordGpsData) updates) =>
      super.copyWith((message) => updates(message as SportRecordGpsData))
          as SportRecordGpsData;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SportRecordGpsData create() => SportRecordGpsData._();
  @$core.override
  SportRecordGpsData createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SportRecordGpsData getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SportRecordGpsData>(create);
  static SportRecordGpsData? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$fixnum.Int64> get timestamp => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$core.int> get latitude => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$core.int> get longitude => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<$core.int> get state => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<$core.double> get speed => $_getList(4);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
