// This is a generated file - do not edit.
//
// Generated from recorder.proto.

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

class RecordListResponse extends $pb.GeneratedMessage {
  factory RecordListResponse({
    $core.int? code,
    $fixnum.Int64? timeStamp,
    $core.int? totalSize,
    $core.Iterable<RecordInfo>? recordInfoList,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (timeStamp != null) result.timeStamp = timeStamp;
    if (totalSize != null) result.totalSize = totalSize;
    if (recordInfoList != null) result.recordInfoList.addAll(recordInfoList);
    return result;
  }

  RecordListResponse._();

  factory RecordListResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecordListResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordListResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.recorder'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aInt64(2, _omitFieldNames ? '' : 'timeStamp')
    ..aI(3, _omitFieldNames ? '' : 'totalSize')
    ..pPM<RecordInfo>(4, _omitFieldNames ? '' : 'recordInfoList',
        subBuilder: RecordInfo.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordListResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordListResponse copyWith(void Function(RecordListResponse) updates) =>
      super.copyWith((message) => updates(message as RecordListResponse))
          as RecordListResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecordListResponse create() => RecordListResponse._();
  @$core.override
  RecordListResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecordListResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordListResponse>(create);
  static RecordListResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get code => $_getIZ(0);
  @$pb.TagNumber(1)
  set code($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get timeStamp => $_getI64(1);
  @$pb.TagNumber(2)
  set timeStamp($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTimeStamp() => $_has(1);
  @$pb.TagNumber(2)
  void clearTimeStamp() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get totalSize => $_getIZ(2);
  @$pb.TagNumber(3)
  set totalSize($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTotalSize() => $_has(2);
  @$pb.TagNumber(3)
  void clearTotalSize() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<RecordInfo> get recordInfoList => $_getList(3);
}

class RecordCheckResponse extends $pb.GeneratedMessage {
  factory RecordCheckResponse({
    $core.int? status,
  }) {
    final result = create();
    if (status != null) result.status = status;
    return result;
  }

  RecordCheckResponse._();

  factory RecordCheckResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecordCheckResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordCheckResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.recorder'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordCheckResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordCheckResponse copyWith(void Function(RecordCheckResponse) updates) =>
      super.copyWith((message) => updates(message as RecordCheckResponse))
          as RecordCheckResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecordCheckResponse create() => RecordCheckResponse._();
  @$core.override
  RecordCheckResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecordCheckResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordCheckResponse>(create);
  static RecordCheckResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get status => $_getIZ(0);
  @$pb.TagNumber(1)
  set status($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
}

class RecordWatchSyncRequest extends $pb.GeneratedMessage {
  factory RecordWatchSyncRequest({
    RecordInfo? info,
  }) {
    final result = create();
    if (info != null) result.info = info;
    return result;
  }

  RecordWatchSyncRequest._();

  factory RecordWatchSyncRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecordWatchSyncRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordWatchSyncRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.recorder'),
      createEmptyInstance: create)
    ..aOM<RecordInfo>(1, _omitFieldNames ? '' : 'info',
        subBuilder: RecordInfo.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordWatchSyncRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordWatchSyncRequest copyWith(
          void Function(RecordWatchSyncRequest) updates) =>
      super.copyWith((message) => updates(message as RecordWatchSyncRequest))
          as RecordWatchSyncRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecordWatchSyncRequest create() => RecordWatchSyncRequest._();
  @$core.override
  RecordWatchSyncRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecordWatchSyncRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordWatchSyncRequest>(create);
  static RecordWatchSyncRequest? _defaultInstance;

  @$pb.TagNumber(1)
  RecordInfo get info => $_getN(0);
  @$pb.TagNumber(1)
  set info(RecordInfo value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasInfo() => $_has(0);
  @$pb.TagNumber(1)
  void clearInfo() => $_clearField(1);
  @$pb.TagNumber(1)
  RecordInfo ensureInfo() => $_ensure(0);
}

class RecordSyncResponse extends $pb.GeneratedMessage {
  factory RecordSyncResponse({
    $core.int? code,
    $fixnum.Int64? fileId,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (fileId != null) result.fileId = fileId;
    return result;
  }

  RecordSyncResponse._();

  factory RecordSyncResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecordSyncResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordSyncResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.recorder'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aInt64(2, _omitFieldNames ? '' : 'fileId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordSyncResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordSyncResponse copyWith(void Function(RecordSyncResponse) updates) =>
      super.copyWith((message) => updates(message as RecordSyncResponse))
          as RecordSyncResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecordSyncResponse create() => RecordSyncResponse._();
  @$core.override
  RecordSyncResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecordSyncResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordSyncResponse>(create);
  static RecordSyncResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get code => $_getIZ(0);
  @$pb.TagNumber(1)
  set code($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get fileId => $_getI64(1);
  @$pb.TagNumber(2)
  set fileId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFileId() => $_has(1);
  @$pb.TagNumber(2)
  void clearFileId() => $_clearField(2);
}

class RecordTransferRequest extends $pb.GeneratedMessage {
  factory RecordTransferRequest({
    $core.String? fileName,
    $fixnum.Int64? fileId,
  }) {
    final result = create();
    if (fileName != null) result.fileName = fileName;
    if (fileId != null) result.fileId = fileId;
    return result;
  }

  RecordTransferRequest._();

  factory RecordTransferRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecordTransferRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordTransferRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.recorder'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'fileName')
    ..aInt64(2, _omitFieldNames ? '' : 'fileId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordTransferRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordTransferRequest copyWith(
          void Function(RecordTransferRequest) updates) =>
      super.copyWith((message) => updates(message as RecordTransferRequest))
          as RecordTransferRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecordTransferRequest create() => RecordTransferRequest._();
  @$core.override
  RecordTransferRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecordTransferRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordTransferRequest>(create);
  static RecordTransferRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get fileName => $_getSZ(0);
  @$pb.TagNumber(1)
  set fileName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFileName() => $_has(0);
  @$pb.TagNumber(1)
  void clearFileName() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get fileId => $_getI64(1);
  @$pb.TagNumber(2)
  set fileId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFileId() => $_has(1);
  @$pb.TagNumber(2)
  void clearFileId() => $_clearField(2);
}

class RecordCheckRequest extends $pb.GeneratedMessage {
  factory RecordCheckRequest({
    $core.String? fileName,
    $fixnum.Int64? fileId,
  }) {
    final result = create();
    if (fileName != null) result.fileName = fileName;
    if (fileId != null) result.fileId = fileId;
    return result;
  }

  RecordCheckRequest._();

  factory RecordCheckRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecordCheckRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordCheckRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.recorder'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'fileName')
    ..aInt64(2, _omitFieldNames ? '' : 'fileId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordCheckRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordCheckRequest copyWith(void Function(RecordCheckRequest) updates) =>
      super.copyWith((message) => updates(message as RecordCheckRequest))
          as RecordCheckRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecordCheckRequest create() => RecordCheckRequest._();
  @$core.override
  RecordCheckRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecordCheckRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordCheckRequest>(create);
  static RecordCheckRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get fileName => $_getSZ(0);
  @$pb.TagNumber(1)
  set fileName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFileName() => $_has(0);
  @$pb.TagNumber(1)
  void clearFileName() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get fileId => $_getI64(1);
  @$pb.TagNumber(2)
  set fileId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFileId() => $_has(1);
  @$pb.TagNumber(2)
  void clearFileId() => $_clearField(2);
}

class RecordListRequest extends $pb.GeneratedMessage {
  factory RecordListRequest({
    $core.int? pageNo,
    $core.int? pageSize,
    $fixnum.Int64? timeStamp,
  }) {
    final result = create();
    if (pageNo != null) result.pageNo = pageNo;
    if (pageSize != null) result.pageSize = pageSize;
    if (timeStamp != null) result.timeStamp = timeStamp;
    return result;
  }

  RecordListRequest._();

  factory RecordListRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecordListRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordListRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.recorder'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'pageNo')
    ..aI(2, _omitFieldNames ? '' : 'pageSize')
    ..aInt64(3, _omitFieldNames ? '' : 'timeStamp')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordListRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordListRequest copyWith(void Function(RecordListRequest) updates) =>
      super.copyWith((message) => updates(message as RecordListRequest))
          as RecordListRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecordListRequest create() => RecordListRequest._();
  @$core.override
  RecordListRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecordListRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordListRequest>(create);
  static RecordListRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get pageNo => $_getIZ(0);
  @$pb.TagNumber(1)
  set pageNo($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPageNo() => $_has(0);
  @$pb.TagNumber(1)
  void clearPageNo() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get pageSize => $_getIZ(1);
  @$pb.TagNumber(2)
  set pageSize($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPageSize() => $_has(1);
  @$pb.TagNumber(2)
  void clearPageSize() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get timeStamp => $_getI64(2);
  @$pb.TagNumber(3)
  set timeStamp($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTimeStamp() => $_has(2);
  @$pb.TagNumber(3)
  void clearTimeStamp() => $_clearField(3);
}

class RecordResponse extends $pb.GeneratedMessage {
  factory RecordResponse({
    $core.int? code,
    $core.int? process,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (process != null) result.process = process;
    return result;
  }

  RecordResponse._();

  factory RecordResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecordResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.recorder'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aI(2, _omitFieldNames ? '' : 'process')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordResponse copyWith(void Function(RecordResponse) updates) =>
      super.copyWith((message) => updates(message as RecordResponse))
          as RecordResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecordResponse create() => RecordResponse._();
  @$core.override
  RecordResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecordResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordResponse>(create);
  static RecordResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get code => $_getIZ(0);
  @$pb.TagNumber(1)
  set code($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get process => $_getIZ(1);
  @$pb.TagNumber(2)
  set process($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasProcess() => $_has(1);
  @$pb.TagNumber(2)
  void clearProcess() => $_clearField(2);
}

class RecordSwitchAutoSyncResponse extends $pb.GeneratedMessage {
  factory RecordSwitchAutoSyncResponse({
    $core.int? switch_1,
  }) {
    final result = create();
    if (switch_1 != null) result.switch_1 = switch_1;
    return result;
  }

  RecordSwitchAutoSyncResponse._();

  factory RecordSwitchAutoSyncResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecordSwitchAutoSyncResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordSwitchAutoSyncResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.recorder'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'switch')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordSwitchAutoSyncResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordSwitchAutoSyncResponse copyWith(
          void Function(RecordSwitchAutoSyncResponse) updates) =>
      super.copyWith(
              (message) => updates(message as RecordSwitchAutoSyncResponse))
          as RecordSwitchAutoSyncResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecordSwitchAutoSyncResponse create() =>
      RecordSwitchAutoSyncResponse._();
  @$core.override
  RecordSwitchAutoSyncResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecordSwitchAutoSyncResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordSwitchAutoSyncResponse>(create);
  static RecordSwitchAutoSyncResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get switch_1 => $_getIZ(0);
  @$pb.TagNumber(1)
  set switch_1($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSwitch_1() => $_has(0);
  @$pb.TagNumber(1)
  void clearSwitch_1() => $_clearField(1);
}

class RecordSwitchAutoSyncRequest extends $pb.GeneratedMessage {
  factory RecordSwitchAutoSyncRequest() => create();

  RecordSwitchAutoSyncRequest._();

  factory RecordSwitchAutoSyncRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecordSwitchAutoSyncRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordSwitchAutoSyncRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.recorder'),
      createEmptyInstance: create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordSwitchAutoSyncRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordSwitchAutoSyncRequest copyWith(
          void Function(RecordSwitchAutoSyncRequest) updates) =>
      super.copyWith(
              (message) => updates(message as RecordSwitchAutoSyncRequest))
          as RecordSwitchAutoSyncRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecordSwitchAutoSyncRequest create() =>
      RecordSwitchAutoSyncRequest._();
  @$core.override
  RecordSwitchAutoSyncRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecordSwitchAutoSyncRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordSwitchAutoSyncRequest>(create);
  static RecordSwitchAutoSyncRequest? _defaultInstance;
}

class RecordInfo extends $pb.GeneratedMessage {
  factory RecordInfo({
    $core.String? fileName,
    $core.String? fileMd5,
    $fixnum.Int64? timeStamp,
    $core.int? totalTime,
    $core.int? fileSize,
    $fixnum.Int64? fileId,
  }) {
    final result = create();
    if (fileName != null) result.fileName = fileName;
    if (fileMd5 != null) result.fileMd5 = fileMd5;
    if (timeStamp != null) result.timeStamp = timeStamp;
    if (totalTime != null) result.totalTime = totalTime;
    if (fileSize != null) result.fileSize = fileSize;
    if (fileId != null) result.fileId = fileId;
    return result;
  }

  RecordInfo._();

  factory RecordInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecordInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.recorder'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'fileName')
    ..aOS(2, _omitFieldNames ? '' : 'fileMd5')
    ..aInt64(3, _omitFieldNames ? '' : 'timeStamp')
    ..aI(4, _omitFieldNames ? '' : 'totalTime')
    ..aI(5, _omitFieldNames ? '' : 'fileSize')
    ..aInt64(6, _omitFieldNames ? '' : 'fileId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordInfo copyWith(void Function(RecordInfo) updates) =>
      super.copyWith((message) => updates(message as RecordInfo)) as RecordInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecordInfo create() => RecordInfo._();
  @$core.override
  RecordInfo createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecordInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordInfo>(create);
  static RecordInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get fileName => $_getSZ(0);
  @$pb.TagNumber(1)
  set fileName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFileName() => $_has(0);
  @$pb.TagNumber(1)
  void clearFileName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get fileMd5 => $_getSZ(1);
  @$pb.TagNumber(2)
  set fileMd5($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFileMd5() => $_has(1);
  @$pb.TagNumber(2)
  void clearFileMd5() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get timeStamp => $_getI64(2);
  @$pb.TagNumber(3)
  set timeStamp($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTimeStamp() => $_has(2);
  @$pb.TagNumber(3)
  void clearTimeStamp() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get totalTime => $_getIZ(3);
  @$pb.TagNumber(4)
  set totalTime($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTotalTime() => $_has(3);
  @$pb.TagNumber(4)
  void clearTotalTime() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get fileSize => $_getIZ(4);
  @$pb.TagNumber(5)
  set fileSize($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasFileSize() => $_has(4);
  @$pb.TagNumber(5)
  void clearFileSize() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get fileId => $_getI64(5);
  @$pb.TagNumber(6)
  set fileId($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasFileId() => $_has(5);
  @$pb.TagNumber(6)
  void clearFileId() => $_clearField(6);
}

class RecordWatchSyncALLRequest extends $pb.GeneratedMessage {
  factory RecordWatchSyncALLRequest({
    $fixnum.Int64? timeStamp,
  }) {
    final result = create();
    if (timeStamp != null) result.timeStamp = timeStamp;
    return result;
  }

  RecordWatchSyncALLRequest._();

  factory RecordWatchSyncALLRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecordWatchSyncALLRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordWatchSyncALLRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.recorder'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'timeStamp')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordWatchSyncALLRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordWatchSyncALLRequest copyWith(
          void Function(RecordWatchSyncALLRequest) updates) =>
      super.copyWith((message) => updates(message as RecordWatchSyncALLRequest))
          as RecordWatchSyncALLRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecordWatchSyncALLRequest create() => RecordWatchSyncALLRequest._();
  @$core.override
  RecordWatchSyncALLRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecordWatchSyncALLRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordWatchSyncALLRequest>(create);
  static RecordWatchSyncALLRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get timeStamp => $_getI64(0);
  @$pb.TagNumber(1)
  set timeStamp($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTimeStamp() => $_has(0);
  @$pb.TagNumber(1)
  void clearTimeStamp() => $_clearField(1);
}

class RecordDeleteRequest extends $pb.GeneratedMessage {
  factory RecordDeleteRequest({
    $core.String? fileName,
    $fixnum.Int64? fileId,
  }) {
    final result = create();
    if (fileName != null) result.fileName = fileName;
    if (fileId != null) result.fileId = fileId;
    return result;
  }

  RecordDeleteRequest._();

  factory RecordDeleteRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecordDeleteRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordDeleteRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.recorder'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'fileName')
    ..aInt64(2, _omitFieldNames ? '' : 'fileId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordDeleteRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordDeleteRequest copyWith(void Function(RecordDeleteRequest) updates) =>
      super.copyWith((message) => updates(message as RecordDeleteRequest))
          as RecordDeleteRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecordDeleteRequest create() => RecordDeleteRequest._();
  @$core.override
  RecordDeleteRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecordDeleteRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordDeleteRequest>(create);
  static RecordDeleteRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get fileName => $_getSZ(0);
  @$pb.TagNumber(1)
  set fileName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFileName() => $_has(0);
  @$pb.TagNumber(1)
  void clearFileName() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get fileId => $_getI64(1);
  @$pb.TagNumber(2)
  set fileId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFileId() => $_has(1);
  @$pb.TagNumber(2)
  void clearFileId() => $_clearField(2);
}

class RecordExtraInfo extends $pb.GeneratedMessage {
  factory RecordExtraInfo({
    $core.int? isSupportPhoneRecordSync,
  }) {
    final result = create();
    if (isSupportPhoneRecordSync != null)
      result.isSupportPhoneRecordSync = isSupportPhoneRecordSync;
    return result;
  }

  RecordExtraInfo._();

  factory RecordExtraInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecordExtraInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordExtraInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.recorder'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'isSupportPhoneRecordSync')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordExtraInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordExtraInfo copyWith(void Function(RecordExtraInfo) updates) =>
      super.copyWith((message) => updates(message as RecordExtraInfo))
          as RecordExtraInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecordExtraInfo create() => RecordExtraInfo._();
  @$core.override
  RecordExtraInfo createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecordExtraInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordExtraInfo>(create);
  static RecordExtraInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get isSupportPhoneRecordSync => $_getIZ(0);
  @$pb.TagNumber(1)
  set isSupportPhoneRecordSync($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIsSupportPhoneRecordSync() => $_has(0);
  @$pb.TagNumber(1)
  void clearIsSupportPhoneRecordSync() => $_clearField(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
