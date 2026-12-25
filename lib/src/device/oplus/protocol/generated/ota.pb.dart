// This is a generated file - do not edit.
//
// Generated from ota.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class RequestInfo extends $pb.GeneratedMessage {
  factory RequestInfo({
    $core.String? model,
    $core.String? hwId,
    $core.String? pkgVersion,
    $core.int? cmdTimeout,
    $core.bool? isAuto,
  }) {
    final result = create();
    if (model != null) result.model = model;
    if (hwId != null) result.hwId = hwId;
    if (pkgVersion != null) result.pkgVersion = pkgVersion;
    if (cmdTimeout != null) result.cmdTimeout = cmdTimeout;
    if (isAuto != null) result.isAuto = isAuto;
    return result;
  }

  RequestInfo._();

  factory RequestInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RequestInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.ota'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'model')
    ..aOS(2, _omitFieldNames ? '' : 'hwId')
    ..aOS(3, _omitFieldNames ? '' : 'pkgVersion')
    ..aI(4, _omitFieldNames ? '' : 'cmdTimeout', fieldType: $pb.PbFieldType.OU3)
    ..aOB(5, _omitFieldNames ? '' : 'isAuto')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestInfo copyWith(void Function(RequestInfo) updates) =>
      super.copyWith((message) => updates(message as RequestInfo))
          as RequestInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RequestInfo create() => RequestInfo._();
  @$core.override
  RequestInfo createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RequestInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RequestInfo>(create);
  static RequestInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get model => $_getSZ(0);
  @$pb.TagNumber(1)
  set model($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasModel() => $_has(0);
  @$pb.TagNumber(1)
  void clearModel() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get hwId => $_getSZ(1);
  @$pb.TagNumber(2)
  set hwId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHwId() => $_has(1);
  @$pb.TagNumber(2)
  void clearHwId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get pkgVersion => $_getSZ(2);
  @$pb.TagNumber(3)
  set pkgVersion($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPkgVersion() => $_has(2);
  @$pb.TagNumber(3)
  void clearPkgVersion() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get cmdTimeout => $_getIZ(3);
  @$pb.TagNumber(4)
  set cmdTimeout($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCmdTimeout() => $_has(3);
  @$pb.TagNumber(4)
  void clearCmdTimeout() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get isAuto => $_getBF(4);
  @$pb.TagNumber(5)
  set isAuto($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIsAuto() => $_has(4);
  @$pb.TagNumber(5)
  void clearIsAuto() => $_clearField(5);
}

class FileInfo extends $pb.GeneratedMessage {
  factory FileInfo({
    $core.int? status,
    $core.int? fd,
    $core.int? dataVerifyCnt,
    $core.int? dataUpdInterval,
    $core.int? updOffset,
    $core.String? curVersion,
    $core.String? updVersion,
    $core.int? verifyMethod,
    $core.int? dataVerifyTimeout,
    $core.int? dataVerifyRetryCount,
  }) {
    final result = create();
    if (status != null) result.status = status;
    if (fd != null) result.fd = fd;
    if (dataVerifyCnt != null) result.dataVerifyCnt = dataVerifyCnt;
    if (dataUpdInterval != null) result.dataUpdInterval = dataUpdInterval;
    if (updOffset != null) result.updOffset = updOffset;
    if (curVersion != null) result.curVersion = curVersion;
    if (updVersion != null) result.updVersion = updVersion;
    if (verifyMethod != null) result.verifyMethod = verifyMethod;
    if (dataVerifyTimeout != null) result.dataVerifyTimeout = dataVerifyTimeout;
    if (dataVerifyRetryCount != null)
      result.dataVerifyRetryCount = dataVerifyRetryCount;
    return result;
  }

  FileInfo._();

  factory FileInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory FileInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FileInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.ota'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'status', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'fd', fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'dataVerifyCnt',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'dataUpdInterval',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(5, _omitFieldNames ? '' : 'updOffset', fieldType: $pb.PbFieldType.OU3)
    ..aOS(6, _omitFieldNames ? '' : 'curVersion')
    ..aOS(7, _omitFieldNames ? '' : 'updVersion')
    ..aI(8, _omitFieldNames ? '' : 'verifyMethod',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(9, _omitFieldNames ? '' : 'dataVerifyTimeout',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(10, _omitFieldNames ? '' : 'dataVerifyRetryCount',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FileInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FileInfo copyWith(void Function(FileInfo) updates) =>
      super.copyWith((message) => updates(message as FileInfo)) as FileInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static FileInfo create() => FileInfo._();
  @$core.override
  FileInfo createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static FileInfo getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FileInfo>(create);
  static FileInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get status => $_getIZ(0);
  @$pb.TagNumber(1)
  set status($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get fd => $_getIZ(1);
  @$pb.TagNumber(2)
  set fd($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFd() => $_has(1);
  @$pb.TagNumber(2)
  void clearFd() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get dataVerifyCnt => $_getIZ(2);
  @$pb.TagNumber(3)
  set dataVerifyCnt($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDataVerifyCnt() => $_has(2);
  @$pb.TagNumber(3)
  void clearDataVerifyCnt() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get dataUpdInterval => $_getIZ(3);
  @$pb.TagNumber(4)
  set dataUpdInterval($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDataUpdInterval() => $_has(3);
  @$pb.TagNumber(4)
  void clearDataUpdInterval() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get updOffset => $_getIZ(4);
  @$pb.TagNumber(5)
  set updOffset($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasUpdOffset() => $_has(4);
  @$pb.TagNumber(5)
  void clearUpdOffset() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get curVersion => $_getSZ(5);
  @$pb.TagNumber(6)
  set curVersion($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCurVersion() => $_has(5);
  @$pb.TagNumber(6)
  void clearCurVersion() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get updVersion => $_getSZ(6);
  @$pb.TagNumber(7)
  set updVersion($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasUpdVersion() => $_has(6);
  @$pb.TagNumber(7)
  void clearUpdVersion() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get verifyMethod => $_getIZ(7);
  @$pb.TagNumber(8)
  set verifyMethod($core.int value) => $_setUnsignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasVerifyMethod() => $_has(7);
  @$pb.TagNumber(8)
  void clearVerifyMethod() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get dataVerifyTimeout => $_getIZ(8);
  @$pb.TagNumber(9)
  set dataVerifyTimeout($core.int value) => $_setUnsignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasDataVerifyTimeout() => $_has(8);
  @$pb.TagNumber(9)
  void clearDataVerifyTimeout() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get dataVerifyRetryCount => $_getIZ(9);
  @$pb.TagNumber(10)
  set dataVerifyRetryCount($core.int value) => $_setUnsignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasDataVerifyRetryCount() => $_has(9);
  @$pb.TagNumber(10)
  void clearDataVerifyRetryCount() => $_clearField(10);
}

class ResponseInfo extends $pb.GeneratedMessage {
  factory ResponseInfo({
    $core.bool? permitted,
    $core.int? protoVersion,
    $core.int? frameBufferSize,
    $core.String? pkgVersion,
    $core.Iterable<FileInfo>? fileInfos,
    $core.int? deviceCmdTimeout,
    $core.int? statusType,
  }) {
    final result = create();
    if (permitted != null) result.permitted = permitted;
    if (protoVersion != null) result.protoVersion = protoVersion;
    if (frameBufferSize != null) result.frameBufferSize = frameBufferSize;
    if (pkgVersion != null) result.pkgVersion = pkgVersion;
    if (fileInfos != null) result.fileInfos.addAll(fileInfos);
    if (deviceCmdTimeout != null) result.deviceCmdTimeout = deviceCmdTimeout;
    if (statusType != null) result.statusType = statusType;
    return result;
  }

  ResponseInfo._();

  factory ResponseInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ResponseInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResponseInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.ota'),
      createEmptyInstance: create)
    ..aOB(1, _omitFieldNames ? '' : 'permitted')
    ..aI(2, _omitFieldNames ? '' : 'protoVersion',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'frameBufferSize',
        fieldType: $pb.PbFieldType.OU3)
    ..aOS(4, _omitFieldNames ? '' : 'pkgVersion')
    ..pPM<FileInfo>(5, _omitFieldNames ? '' : 'fileInfos',
        subBuilder: FileInfo.create)
    ..aI(6, _omitFieldNames ? '' : 'deviceCmdTimeout',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(7, _omitFieldNames ? '' : 'statusType', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResponseInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResponseInfo copyWith(void Function(ResponseInfo) updates) =>
      super.copyWith((message) => updates(message as ResponseInfo))
          as ResponseInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ResponseInfo create() => ResponseInfo._();
  @$core.override
  ResponseInfo createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ResponseInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResponseInfo>(create);
  static ResponseInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get permitted => $_getBF(0);
  @$pb.TagNumber(1)
  set permitted($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPermitted() => $_has(0);
  @$pb.TagNumber(1)
  void clearPermitted() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get protoVersion => $_getIZ(1);
  @$pb.TagNumber(2)
  set protoVersion($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasProtoVersion() => $_has(1);
  @$pb.TagNumber(2)
  void clearProtoVersion() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get frameBufferSize => $_getIZ(2);
  @$pb.TagNumber(3)
  set frameBufferSize($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFrameBufferSize() => $_has(2);
  @$pb.TagNumber(3)
  void clearFrameBufferSize() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get pkgVersion => $_getSZ(3);
  @$pb.TagNumber(4)
  set pkgVersion($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPkgVersion() => $_has(3);
  @$pb.TagNumber(4)
  void clearPkgVersion() => $_clearField(4);

  @$pb.TagNumber(5)
  $pb.PbList<FileInfo> get fileInfos => $_getList(4);

  @$pb.TagNumber(6)
  $core.int get deviceCmdTimeout => $_getIZ(5);
  @$pb.TagNumber(6)
  set deviceCmdTimeout($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDeviceCmdTimeout() => $_has(5);
  @$pb.TagNumber(6)
  void clearDeviceCmdTimeout() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get statusType => $_getIZ(6);
  @$pb.TagNumber(7)
  set statusType($core.int value) => $_setUnsignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasStatusType() => $_has(6);
  @$pb.TagNumber(7)
  void clearStatusType() => $_clearField(7);
}

class Negotiate extends $pb.GeneratedMessage {
  factory Negotiate({
    $core.int? fd,
    $core.String? updVersion,
    $core.int? updOffset,
    $core.int? updTotalSize,
  }) {
    final result = create();
    if (fd != null) result.fd = fd;
    if (updVersion != null) result.updVersion = updVersion;
    if (updOffset != null) result.updOffset = updOffset;
    if (updTotalSize != null) result.updTotalSize = updTotalSize;
    return result;
  }

  Negotiate._();

  factory Negotiate.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Negotiate.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Negotiate',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.ota'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'fd', fieldType: $pb.PbFieldType.OU3)
    ..aOS(2, _omitFieldNames ? '' : 'updVersion')
    ..aI(3, _omitFieldNames ? '' : 'updOffset', fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'updTotalSize',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Negotiate clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Negotiate copyWith(void Function(Negotiate) updates) =>
      super.copyWith((message) => updates(message as Negotiate)) as Negotiate;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Negotiate create() => Negotiate._();
  @$core.override
  Negotiate createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Negotiate getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Negotiate>(create);
  static Negotiate? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get fd => $_getIZ(0);
  @$pb.TagNumber(1)
  set fd($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFd() => $_has(0);
  @$pb.TagNumber(1)
  void clearFd() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get updVersion => $_getSZ(1);
  @$pb.TagNumber(2)
  set updVersion($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUpdVersion() => $_has(1);
  @$pb.TagNumber(2)
  void clearUpdVersion() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get updOffset => $_getIZ(2);
  @$pb.TagNumber(3)
  set updOffset($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUpdOffset() => $_has(2);
  @$pb.TagNumber(3)
  void clearUpdOffset() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get updTotalSize => $_getIZ(3);
  @$pb.TagNumber(4)
  set updTotalSize($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUpdTotalSize() => $_has(3);
  @$pb.TagNumber(4)
  void clearUpdTotalSize() => $_clearField(4);
}

class Negotiated extends $pb.GeneratedMessage {
  factory Negotiated({
    $core.int? fd,
    $core.int? status,
    $core.int? fileVerifyTimeout,
    $core.int? fileVerifyRetryCount,
    $core.int? statusType,
  }) {
    final result = create();
    if (fd != null) result.fd = fd;
    if (status != null) result.status = status;
    if (fileVerifyTimeout != null) result.fileVerifyTimeout = fileVerifyTimeout;
    if (fileVerifyRetryCount != null)
      result.fileVerifyRetryCount = fileVerifyRetryCount;
    if (statusType != null) result.statusType = statusType;
    return result;
  }

  Negotiated._();

  factory Negotiated.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Negotiated.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Negotiated',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.ota'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'fd', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'status', fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'fileVerifyTimeout',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'fileVerifyRetryCount',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(5, _omitFieldNames ? '' : 'statusType', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Negotiated clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Negotiated copyWith(void Function(Negotiated) updates) =>
      super.copyWith((message) => updates(message as Negotiated)) as Negotiated;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Negotiated create() => Negotiated._();
  @$core.override
  Negotiated createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Negotiated getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Negotiated>(create);
  static Negotiated? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get fd => $_getIZ(0);
  @$pb.TagNumber(1)
  set fd($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFd() => $_has(0);
  @$pb.TagNumber(1)
  void clearFd() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get status => $_getIZ(1);
  @$pb.TagNumber(2)
  set status($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStatus() => $_has(1);
  @$pb.TagNumber(2)
  void clearStatus() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get fileVerifyTimeout => $_getIZ(2);
  @$pb.TagNumber(3)
  set fileVerifyTimeout($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFileVerifyTimeout() => $_has(2);
  @$pb.TagNumber(3)
  void clearFileVerifyTimeout() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get fileVerifyRetryCount => $_getIZ(3);
  @$pb.TagNumber(4)
  set fileVerifyRetryCount($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasFileVerifyRetryCount() => $_has(3);
  @$pb.TagNumber(4)
  void clearFileVerifyRetryCount() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get statusType => $_getIZ(4);
  @$pb.TagNumber(5)
  set statusType($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasStatusType() => $_has(4);
  @$pb.TagNumber(5)
  void clearStatusType() => $_clearField(5);
}

class FileData extends $pb.GeneratedMessage {
  factory FileData({
    $core.int? fd,
    $core.int? fileOffset,
    $core.List<$core.int>? fileData,
  }) {
    final result = create();
    if (fd != null) result.fd = fd;
    if (fileOffset != null) result.fileOffset = fileOffset;
    if (fileData != null) result.fileData = fileData;
    return result;
  }

  FileData._();

  factory FileData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory FileData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FileData',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.ota'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'fd', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'fileOffset', fieldType: $pb.PbFieldType.OU3)
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'fileData', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FileData clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FileData copyWith(void Function(FileData) updates) =>
      super.copyWith((message) => updates(message as FileData)) as FileData;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static FileData create() => FileData._();
  @$core.override
  FileData createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static FileData getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FileData>(create);
  static FileData? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get fd => $_getIZ(0);
  @$pb.TagNumber(1)
  set fd($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFd() => $_has(0);
  @$pb.TagNumber(1)
  void clearFd() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get fileOffset => $_getIZ(1);
  @$pb.TagNumber(2)
  set fileOffset($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFileOffset() => $_has(1);
  @$pb.TagNumber(2)
  void clearFileOffset() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.List<$core.int> get fileData => $_getN(2);
  @$pb.TagNumber(3)
  set fileData($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFileData() => $_has(2);
  @$pb.TagNumber(3)
  void clearFileData() => $_clearField(3);
}

class VerifyData extends $pb.GeneratedMessage {
  factory VerifyData({
    $core.int? fd,
    $core.int? verifyOffset,
    $core.int? verifySize,
    $core.int? verifyCrc,
    $core.int? verifySeed,
  }) {
    final result = create();
    if (fd != null) result.fd = fd;
    if (verifyOffset != null) result.verifyOffset = verifyOffset;
    if (verifySize != null) result.verifySize = verifySize;
    if (verifyCrc != null) result.verifyCrc = verifyCrc;
    if (verifySeed != null) result.verifySeed = verifySeed;
    return result;
  }

  VerifyData._();

  factory VerifyData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory VerifyData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifyData',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.ota'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'fd', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'verifyOffset',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'verifySize', fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'verifyCrc', fieldType: $pb.PbFieldType.OU3)
    ..aI(5, _omitFieldNames ? '' : 'verifySeed', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyData clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyData copyWith(void Function(VerifyData) updates) =>
      super.copyWith((message) => updates(message as VerifyData)) as VerifyData;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static VerifyData create() => VerifyData._();
  @$core.override
  VerifyData createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static VerifyData getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VerifyData>(create);
  static VerifyData? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get fd => $_getIZ(0);
  @$pb.TagNumber(1)
  set fd($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFd() => $_has(0);
  @$pb.TagNumber(1)
  void clearFd() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get verifyOffset => $_getIZ(1);
  @$pb.TagNumber(2)
  set verifyOffset($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasVerifyOffset() => $_has(1);
  @$pb.TagNumber(2)
  void clearVerifyOffset() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get verifySize => $_getIZ(2);
  @$pb.TagNumber(3)
  set verifySize($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasVerifySize() => $_has(2);
  @$pb.TagNumber(3)
  void clearVerifySize() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get verifyCrc => $_getIZ(3);
  @$pb.TagNumber(4)
  set verifyCrc($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasVerifyCrc() => $_has(3);
  @$pb.TagNumber(4)
  void clearVerifyCrc() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get verifySeed => $_getIZ(4);
  @$pb.TagNumber(5)
  set verifySeed($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasVerifySeed() => $_has(4);
  @$pb.TagNumber(5)
  void clearVerifySeed() => $_clearField(5);
}

class DataResult extends $pb.GeneratedMessage {
  factory DataResult({
    $core.int? fd,
    $core.bool? status,
    $core.int? percent,
    $core.int? nextFileOffset,
    $core.int? verifySeed,
    $core.int? statusType,
  }) {
    final result = create();
    if (fd != null) result.fd = fd;
    if (status != null) result.status = status;
    if (percent != null) result.percent = percent;
    if (nextFileOffset != null) result.nextFileOffset = nextFileOffset;
    if (verifySeed != null) result.verifySeed = verifySeed;
    if (statusType != null) result.statusType = statusType;
    return result;
  }

  DataResult._();

  factory DataResult.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DataResult.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DataResult',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.ota'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'fd', fieldType: $pb.PbFieldType.OU3)
    ..aOB(2, _omitFieldNames ? '' : 'status')
    ..aI(3, _omitFieldNames ? '' : 'percent', fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'nextFileOffset',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(5, _omitFieldNames ? '' : 'verifySeed', fieldType: $pb.PbFieldType.OU3)
    ..aI(6, _omitFieldNames ? '' : 'statusType', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DataResult clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DataResult copyWith(void Function(DataResult) updates) =>
      super.copyWith((message) => updates(message as DataResult)) as DataResult;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DataResult create() => DataResult._();
  @$core.override
  DataResult createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static DataResult getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DataResult>(create);
  static DataResult? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get fd => $_getIZ(0);
  @$pb.TagNumber(1)
  set fd($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFd() => $_has(0);
  @$pb.TagNumber(1)
  void clearFd() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get status => $_getBF(1);
  @$pb.TagNumber(2)
  set status($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStatus() => $_has(1);
  @$pb.TagNumber(2)
  void clearStatus() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get percent => $_getIZ(2);
  @$pb.TagNumber(3)
  set percent($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPercent() => $_has(2);
  @$pb.TagNumber(3)
  void clearPercent() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get nextFileOffset => $_getIZ(3);
  @$pb.TagNumber(4)
  set nextFileOffset($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasNextFileOffset() => $_has(3);
  @$pb.TagNumber(4)
  void clearNextFileOffset() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get verifySeed => $_getIZ(4);
  @$pb.TagNumber(5)
  set verifySeed($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasVerifySeed() => $_has(4);
  @$pb.TagNumber(5)
  void clearVerifySeed() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get statusType => $_getIZ(5);
  @$pb.TagNumber(6)
  set statusType($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasStatusType() => $_has(5);
  @$pb.TagNumber(6)
  void clearStatusType() => $_clearField(6);
}

enum VerifyFile_Data { fileCrc, fileMd5, notSet }

class VerifyFile extends $pb.GeneratedMessage {
  factory VerifyFile({
    $core.int? fd,
    $core.int? fileCrc,
    $core.List<$core.int>? fileMd5,
    $core.int? verifySeed,
  }) {
    final result = create();
    if (fd != null) result.fd = fd;
    if (fileCrc != null) result.fileCrc = fileCrc;
    if (fileMd5 != null) result.fileMd5 = fileMd5;
    if (verifySeed != null) result.verifySeed = verifySeed;
    return result;
  }

  VerifyFile._();

  factory VerifyFile.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory VerifyFile.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, VerifyFile_Data> _VerifyFile_DataByTag = {
    2: VerifyFile_Data.fileCrc,
    3: VerifyFile_Data.fileMd5,
    0: VerifyFile_Data.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifyFile',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.ota'),
      createEmptyInstance: create)
    ..oo(0, [2, 3])
    ..aI(1, _omitFieldNames ? '' : 'fd', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'fileCrc', fieldType: $pb.PbFieldType.OU3)
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'fileMd5', $pb.PbFieldType.OY)
    ..aI(4, _omitFieldNames ? '' : 'verifySeed', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyFile clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyFile copyWith(void Function(VerifyFile) updates) =>
      super.copyWith((message) => updates(message as VerifyFile)) as VerifyFile;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static VerifyFile create() => VerifyFile._();
  @$core.override
  VerifyFile createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static VerifyFile getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VerifyFile>(create);
  static VerifyFile? _defaultInstance;

  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  VerifyFile_Data whichData() => _VerifyFile_DataByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  void clearData() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.int get fd => $_getIZ(0);
  @$pb.TagNumber(1)
  set fd($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFd() => $_has(0);
  @$pb.TagNumber(1)
  void clearFd() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get fileCrc => $_getIZ(1);
  @$pb.TagNumber(2)
  set fileCrc($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFileCrc() => $_has(1);
  @$pb.TagNumber(2)
  void clearFileCrc() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.List<$core.int> get fileMd5 => $_getN(2);
  @$pb.TagNumber(3)
  set fileMd5($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFileMd5() => $_has(2);
  @$pb.TagNumber(3)
  void clearFileMd5() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get verifySeed => $_getIZ(3);
  @$pb.TagNumber(4)
  set verifySeed($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasVerifySeed() => $_has(3);
  @$pb.TagNumber(4)
  void clearVerifySeed() => $_clearField(4);
}

class FileResult extends $pb.GeneratedMessage {
  factory FileResult({
    $core.int? fd,
    $core.bool? status,
    $core.int? verifySeed,
    $core.int? statusType,
  }) {
    final result = create();
    if (fd != null) result.fd = fd;
    if (status != null) result.status = status;
    if (verifySeed != null) result.verifySeed = verifySeed;
    if (statusType != null) result.statusType = statusType;
    return result;
  }

  FileResult._();

  factory FileResult.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory FileResult.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FileResult',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.ota'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'fd', fieldType: $pb.PbFieldType.OU3)
    ..aOB(2, _omitFieldNames ? '' : 'status')
    ..aI(3, _omitFieldNames ? '' : 'verifySeed', fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'statusType', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FileResult clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FileResult copyWith(void Function(FileResult) updates) =>
      super.copyWith((message) => updates(message as FileResult)) as FileResult;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static FileResult create() => FileResult._();
  @$core.override
  FileResult createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static FileResult getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FileResult>(create);
  static FileResult? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get fd => $_getIZ(0);
  @$pb.TagNumber(1)
  set fd($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFd() => $_has(0);
  @$pb.TagNumber(1)
  void clearFd() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get status => $_getBF(1);
  @$pb.TagNumber(2)
  set status($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStatus() => $_has(1);
  @$pb.TagNumber(2)
  void clearStatus() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get verifySeed => $_getIZ(2);
  @$pb.TagNumber(3)
  set verifySeed($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasVerifySeed() => $_has(2);
  @$pb.TagNumber(3)
  void clearVerifySeed() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get statusType => $_getIZ(3);
  @$pb.TagNumber(4)
  set statusType($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasStatusType() => $_has(3);
  @$pb.TagNumber(4)
  void clearStatusType() => $_clearField(4);
}

class Finish extends $pb.GeneratedMessage {
  factory Finish({
    $core.String? pkgVersion,
  }) {
    final result = create();
    if (pkgVersion != null) result.pkgVersion = pkgVersion;
    return result;
  }

  Finish._();

  factory Finish.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Finish.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Finish',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.ota'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'pkgVersion')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Finish clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Finish copyWith(void Function(Finish) updates) =>
      super.copyWith((message) => updates(message as Finish)) as Finish;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Finish create() => Finish._();
  @$core.override
  Finish createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Finish getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Finish>(create);
  static Finish? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get pkgVersion => $_getSZ(0);
  @$pb.TagNumber(1)
  set pkgVersion($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPkgVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearPkgVersion() => $_clearField(1);
}

class Finished extends $pb.GeneratedMessage {
  factory Finished({
    $core.int? statusType,
  }) {
    final result = create();
    if (statusType != null) result.statusType = statusType;
    return result;
  }

  Finished._();

  factory Finished.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Finished.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Finished',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.ota'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'statusType', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Finished clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Finished copyWith(void Function(Finished) updates) =>
      super.copyWith((message) => updates(message as Finished)) as Finished;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Finished create() => Finished._();
  @$core.override
  Finished createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Finished getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Finished>(create);
  static Finished? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get statusType => $_getIZ(0);
  @$pb.TagNumber(1)
  set statusType($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatusType() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatusType() => $_clearField(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
