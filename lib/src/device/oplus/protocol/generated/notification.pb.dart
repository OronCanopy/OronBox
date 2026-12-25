// This is a generated file - do not edit.
//
// Generated from notification.proto.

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

class ParsedNotificationProto extends $pb.GeneratedMessage {
  factory ParsedNotificationProto({
    $core.int? id,
    $core.String? key,
    $core.String? groupKey,
    $core.bool? isGroupSummary,
    $core.String? tag,
    $core.String? title,
    $fixnum.Int64? whenTimeMillis,
    $fixnum.Int64? postTimeMillis,
    $core.String? packageName,
    $core.String? appName,
    $core.int? flags,
    $core.int? userId,
    $core.String? group,
    $core.bool? isWorkProfile,
    $core.int? color,
    $core.bool? isInterruptible,
    $core.bool? shouldOnlyAlertOnce,
    $core.int? groupAlertBehavior,
    $core.String? bridgeTag,
    $core.String? subText,
    $core.String? contentIntentId,
    $core.bool? isEmergency,
    NotificationStyleProto? style,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (key != null) result.key = key;
    if (groupKey != null) result.groupKey = groupKey;
    if (isGroupSummary != null) result.isGroupSummary = isGroupSummary;
    if (tag != null) result.tag = tag;
    if (title != null) result.title = title;
    if (whenTimeMillis != null) result.whenTimeMillis = whenTimeMillis;
    if (postTimeMillis != null) result.postTimeMillis = postTimeMillis;
    if (packageName != null) result.packageName = packageName;
    if (appName != null) result.appName = appName;
    if (flags != null) result.flags = flags;
    if (userId != null) result.userId = userId;
    if (group != null) result.group = group;
    if (isWorkProfile != null) result.isWorkProfile = isWorkProfile;
    if (color != null) result.color = color;
    if (isInterruptible != null) result.isInterruptible = isInterruptible;
    if (shouldOnlyAlertOnce != null)
      result.shouldOnlyAlertOnce = shouldOnlyAlertOnce;
    if (groupAlertBehavior != null)
      result.groupAlertBehavior = groupAlertBehavior;
    if (bridgeTag != null) result.bridgeTag = bridgeTag;
    if (subText != null) result.subText = subText;
    if (contentIntentId != null) result.contentIntentId = contentIntentId;
    if (isEmergency != null) result.isEmergency = isEmergency;
    if (style != null) result.style = style;
    return result;
  }

  ParsedNotificationProto._();

  factory ParsedNotificationProto.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ParsedNotificationProto.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ParsedNotificationProto',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.notification'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'key')
    ..aOS(3, _omitFieldNames ? '' : 'groupKey')
    ..aOB(4, _omitFieldNames ? '' : 'isGroupSummary')
    ..aOS(5, _omitFieldNames ? '' : 'tag')
    ..aOS(6, _omitFieldNames ? '' : 'title')
    ..aInt64(7, _omitFieldNames ? '' : 'whenTimeMillis')
    ..aInt64(8, _omitFieldNames ? '' : 'postTimeMillis')
    ..aOS(9, _omitFieldNames ? '' : 'packageName')
    ..aOS(10, _omitFieldNames ? '' : 'appName')
    ..aI(11, _omitFieldNames ? '' : 'flags')
    ..aI(12, _omitFieldNames ? '' : 'userId')
    ..aOS(13, _omitFieldNames ? '' : 'group')
    ..aOB(14, _omitFieldNames ? '' : 'isWorkProfile')
    ..aI(18, _omitFieldNames ? '' : 'color')
    ..aOB(19, _omitFieldNames ? '' : 'isInterruptible')
    ..aOB(20, _omitFieldNames ? '' : 'shouldOnlyAlertOnce')
    ..aI(21, _omitFieldNames ? '' : 'groupAlertBehavior')
    ..aOS(22, _omitFieldNames ? '' : 'bridgeTag')
    ..aOS(23, _omitFieldNames ? '' : 'subText')
    ..aOS(24, _omitFieldNames ? '' : 'contentIntentId')
    ..aOB(25, _omitFieldNames ? '' : 'isEmergency')
    ..aOM<NotificationStyleProto>(26, _omitFieldNames ? '' : 'style',
        subBuilder: NotificationStyleProto.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ParsedNotificationProto clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ParsedNotificationProto copyWith(
          void Function(ParsedNotificationProto) updates) =>
      super.copyWith((message) => updates(message as ParsedNotificationProto))
          as ParsedNotificationProto;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ParsedNotificationProto create() => ParsedNotificationProto._();
  @$core.override
  ParsedNotificationProto createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ParsedNotificationProto getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ParsedNotificationProto>(create);
  static ParsedNotificationProto? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get key => $_getSZ(1);
  @$pb.TagNumber(2)
  set key($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasKey() => $_has(1);
  @$pb.TagNumber(2)
  void clearKey() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get groupKey => $_getSZ(2);
  @$pb.TagNumber(3)
  set groupKey($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasGroupKey() => $_has(2);
  @$pb.TagNumber(3)
  void clearGroupKey() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get isGroupSummary => $_getBF(3);
  @$pb.TagNumber(4)
  set isGroupSummary($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIsGroupSummary() => $_has(3);
  @$pb.TagNumber(4)
  void clearIsGroupSummary() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get tag => $_getSZ(4);
  @$pb.TagNumber(5)
  set tag($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTag() => $_has(4);
  @$pb.TagNumber(5)
  void clearTag() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get title => $_getSZ(5);
  @$pb.TagNumber(6)
  set title($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTitle() => $_has(5);
  @$pb.TagNumber(6)
  void clearTitle() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get whenTimeMillis => $_getI64(6);
  @$pb.TagNumber(7)
  set whenTimeMillis($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasWhenTimeMillis() => $_has(6);
  @$pb.TagNumber(7)
  void clearWhenTimeMillis() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get postTimeMillis => $_getI64(7);
  @$pb.TagNumber(8)
  set postTimeMillis($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasPostTimeMillis() => $_has(7);
  @$pb.TagNumber(8)
  void clearPostTimeMillis() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get packageName => $_getSZ(8);
  @$pb.TagNumber(9)
  set packageName($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasPackageName() => $_has(8);
  @$pb.TagNumber(9)
  void clearPackageName() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get appName => $_getSZ(9);
  @$pb.TagNumber(10)
  set appName($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasAppName() => $_has(9);
  @$pb.TagNumber(10)
  void clearAppName() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get flags => $_getIZ(10);
  @$pb.TagNumber(11)
  set flags($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(11)
  $core.bool hasFlags() => $_has(10);
  @$pb.TagNumber(11)
  void clearFlags() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get userId => $_getIZ(11);
  @$pb.TagNumber(12)
  set userId($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasUserId() => $_has(11);
  @$pb.TagNumber(12)
  void clearUserId() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get group => $_getSZ(12);
  @$pb.TagNumber(13)
  set group($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasGroup() => $_has(12);
  @$pb.TagNumber(13)
  void clearGroup() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.bool get isWorkProfile => $_getBF(13);
  @$pb.TagNumber(14)
  set isWorkProfile($core.bool value) => $_setBool(13, value);
  @$pb.TagNumber(14)
  $core.bool hasIsWorkProfile() => $_has(13);
  @$pb.TagNumber(14)
  void clearIsWorkProfile() => $_clearField(14);

  @$pb.TagNumber(18)
  $core.int get color => $_getIZ(14);
  @$pb.TagNumber(18)
  set color($core.int value) => $_setSignedInt32(14, value);
  @$pb.TagNumber(18)
  $core.bool hasColor() => $_has(14);
  @$pb.TagNumber(18)
  void clearColor() => $_clearField(18);

  @$pb.TagNumber(19)
  $core.bool get isInterruptible => $_getBF(15);
  @$pb.TagNumber(19)
  set isInterruptible($core.bool value) => $_setBool(15, value);
  @$pb.TagNumber(19)
  $core.bool hasIsInterruptible() => $_has(15);
  @$pb.TagNumber(19)
  void clearIsInterruptible() => $_clearField(19);

  @$pb.TagNumber(20)
  $core.bool get shouldOnlyAlertOnce => $_getBF(16);
  @$pb.TagNumber(20)
  set shouldOnlyAlertOnce($core.bool value) => $_setBool(16, value);
  @$pb.TagNumber(20)
  $core.bool hasShouldOnlyAlertOnce() => $_has(16);
  @$pb.TagNumber(20)
  void clearShouldOnlyAlertOnce() => $_clearField(20);

  @$pb.TagNumber(21)
  $core.int get groupAlertBehavior => $_getIZ(17);
  @$pb.TagNumber(21)
  set groupAlertBehavior($core.int value) => $_setSignedInt32(17, value);
  @$pb.TagNumber(21)
  $core.bool hasGroupAlertBehavior() => $_has(17);
  @$pb.TagNumber(21)
  void clearGroupAlertBehavior() => $_clearField(21);

  @$pb.TagNumber(22)
  $core.String get bridgeTag => $_getSZ(18);
  @$pb.TagNumber(22)
  set bridgeTag($core.String value) => $_setString(18, value);
  @$pb.TagNumber(22)
  $core.bool hasBridgeTag() => $_has(18);
  @$pb.TagNumber(22)
  void clearBridgeTag() => $_clearField(22);

  @$pb.TagNumber(23)
  $core.String get subText => $_getSZ(19);
  @$pb.TagNumber(23)
  set subText($core.String value) => $_setString(19, value);
  @$pb.TagNumber(23)
  $core.bool hasSubText() => $_has(19);
  @$pb.TagNumber(23)
  void clearSubText() => $_clearField(23);

  @$pb.TagNumber(24)
  $core.String get contentIntentId => $_getSZ(20);
  @$pb.TagNumber(24)
  set contentIntentId($core.String value) => $_setString(20, value);
  @$pb.TagNumber(24)
  $core.bool hasContentIntentId() => $_has(20);
  @$pb.TagNumber(24)
  void clearContentIntentId() => $_clearField(24);

  @$pb.TagNumber(25)
  $core.bool get isEmergency => $_getBF(21);
  @$pb.TagNumber(25)
  set isEmergency($core.bool value) => $_setBool(21, value);
  @$pb.TagNumber(25)
  $core.bool hasIsEmergency() => $_has(21);
  @$pb.TagNumber(25)
  void clearIsEmergency() => $_clearField(25);

  @$pb.TagNumber(26)
  NotificationStyleProto get style => $_getN(22);
  @$pb.TagNumber(26)
  set style(NotificationStyleProto value) => $_setField(26, value);
  @$pb.TagNumber(26)
  $core.bool hasStyle() => $_has(22);
  @$pb.TagNumber(26)
  void clearStyle() => $_clearField(26);
  @$pb.TagNumber(26)
  NotificationStyleProto ensureStyle() => $_ensure(22);
}

class SimpleNotificationProto extends $pb.GeneratedMessage {
  factory SimpleNotificationProto({
    $core.int? id,
    $core.String? key,
    $core.String? tag,
    $core.String? pkgName,
    $fixnum.Int64? postTime,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (key != null) result.key = key;
    if (tag != null) result.tag = tag;
    if (pkgName != null) result.pkgName = pkgName;
    if (postTime != null) result.postTime = postTime;
    return result;
  }

  SimpleNotificationProto._();

  factory SimpleNotificationProto.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SimpleNotificationProto.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SimpleNotificationProto',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.notification'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'key')
    ..aOS(3, _omitFieldNames ? '' : 'tag')
    ..aOS(4, _omitFieldNames ? '' : 'pkgName')
    ..aInt64(5, _omitFieldNames ? '' : 'postTime')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SimpleNotificationProto clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SimpleNotificationProto copyWith(
          void Function(SimpleNotificationProto) updates) =>
      super.copyWith((message) => updates(message as SimpleNotificationProto))
          as SimpleNotificationProto;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SimpleNotificationProto create() => SimpleNotificationProto._();
  @$core.override
  SimpleNotificationProto createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SimpleNotificationProto getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SimpleNotificationProto>(create);
  static SimpleNotificationProto? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get key => $_getSZ(1);
  @$pb.TagNumber(2)
  set key($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasKey() => $_has(1);
  @$pb.TagNumber(2)
  void clearKey() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get tag => $_getSZ(2);
  @$pb.TagNumber(3)
  set tag($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTag() => $_has(2);
  @$pb.TagNumber(3)
  void clearTag() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get pkgName => $_getSZ(3);
  @$pb.TagNumber(4)
  set pkgName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPkgName() => $_has(3);
  @$pb.TagNumber(4)
  void clearPkgName() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get postTime => $_getI64(4);
  @$pb.TagNumber(5)
  set postTime($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPostTime() => $_has(4);
  @$pb.TagNumber(5)
  void clearPostTime() => $_clearField(5);
}

class DismissNotificationProto extends $pb.GeneratedMessage {
  factory DismissNotificationProto({
    $core.Iterable<SimpleNotificationProto>? ntfs,
    $core.bool? isRemoveAll,
  }) {
    final result = create();
    if (ntfs != null) result.ntfs.addAll(ntfs);
    if (isRemoveAll != null) result.isRemoveAll = isRemoveAll;
    return result;
  }

  DismissNotificationProto._();

  factory DismissNotificationProto.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DismissNotificationProto.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DismissNotificationProto',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.notification'),
      createEmptyInstance: create)
    ..pPM<SimpleNotificationProto>(1, _omitFieldNames ? '' : 'ntfs',
        subBuilder: SimpleNotificationProto.create)
    ..aOB(2, _omitFieldNames ? '' : 'isRemoveAll')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DismissNotificationProto clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DismissNotificationProto copyWith(
          void Function(DismissNotificationProto) updates) =>
      super.copyWith((message) => updates(message as DismissNotificationProto))
          as DismissNotificationProto;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DismissNotificationProto create() => DismissNotificationProto._();
  @$core.override
  DismissNotificationProto createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static DismissNotificationProto getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DismissNotificationProto>(create);
  static DismissNotificationProto? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SimpleNotificationProto> get ntfs => $_getList(0);

  @$pb.TagNumber(2)
  $core.bool get isRemoveAll => $_getBF(1);
  @$pb.TagNumber(2)
  set isRemoveAll($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIsRemoveAll() => $_has(1);
  @$pb.TagNumber(2)
  void clearIsRemoveAll() => $_clearField(2);
}

class NotificationStyleProto extends $pb.GeneratedMessage {
  factory NotificationStyleProto({
    $core.String? styleType,
    StandardStyleProto? standardStyle,
    VerifyCodeStyleProto? verifyCode,
  }) {
    final result = create();
    if (styleType != null) result.styleType = styleType;
    if (standardStyle != null) result.standardStyle = standardStyle;
    if (verifyCode != null) result.verifyCode = verifyCode;
    return result;
  }

  NotificationStyleProto._();

  factory NotificationStyleProto.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory NotificationStyleProto.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NotificationStyleProto',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.notification'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'styleType')
    ..aOM<StandardStyleProto>(2, _omitFieldNames ? '' : 'standardStyle',
        subBuilder: StandardStyleProto.create)
    ..aOM<VerifyCodeStyleProto>(8, _omitFieldNames ? '' : 'verifyCode',
        subBuilder: VerifyCodeStyleProto.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NotificationStyleProto clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NotificationStyleProto copyWith(
          void Function(NotificationStyleProto) updates) =>
      super.copyWith((message) => updates(message as NotificationStyleProto))
          as NotificationStyleProto;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static NotificationStyleProto create() => NotificationStyleProto._();
  @$core.override
  NotificationStyleProto createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static NotificationStyleProto getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NotificationStyleProto>(create);
  static NotificationStyleProto? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get styleType => $_getSZ(0);
  @$pb.TagNumber(1)
  set styleType($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStyleType() => $_has(0);
  @$pb.TagNumber(1)
  void clearStyleType() => $_clearField(1);

  @$pb.TagNumber(2)
  StandardStyleProto get standardStyle => $_getN(1);
  @$pb.TagNumber(2)
  set standardStyle(StandardStyleProto value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasStandardStyle() => $_has(1);
  @$pb.TagNumber(2)
  void clearStandardStyle() => $_clearField(2);
  @$pb.TagNumber(2)
  StandardStyleProto ensureStandardStyle() => $_ensure(1);

  @$pb.TagNumber(8)
  VerifyCodeStyleProto get verifyCode => $_getN(2);
  @$pb.TagNumber(8)
  set verifyCode(VerifyCodeStyleProto value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasVerifyCode() => $_has(2);
  @$pb.TagNumber(8)
  void clearVerifyCode() => $_clearField(8);
  @$pb.TagNumber(8)
  VerifyCodeStyleProto ensureVerifyCode() => $_ensure(2);
}

class StandardStyleProto extends $pb.GeneratedMessage {
  factory StandardStyleProto({
    $core.String? body,
  }) {
    final result = create();
    if (body != null) result.body = body;
    return result;
  }

  StandardStyleProto._();

  factory StandardStyleProto.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory StandardStyleProto.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StandardStyleProto',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.notification'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'body')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StandardStyleProto clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StandardStyleProto copyWith(void Function(StandardStyleProto) updates) =>
      super.copyWith((message) => updates(message as StandardStyleProto))
          as StandardStyleProto;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static StandardStyleProto create() => StandardStyleProto._();
  @$core.override
  StandardStyleProto createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static StandardStyleProto getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StandardStyleProto>(create);
  static StandardStyleProto? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get body => $_getSZ(0);
  @$pb.TagNumber(1)
  set body($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasBody() => $_has(0);
  @$pb.TagNumber(1)
  void clearBody() => $_clearField(1);
}

class VerifyCodeStyleProto extends $pb.GeneratedMessage {
  factory VerifyCodeStyleProto({
    $core.String? body,
    $core.String? verifyCode,
    $core.String? uuidKey,
    $core.List<$core.int>? verifyCodeEncode,
  }) {
    final result = create();
    if (body != null) result.body = body;
    if (verifyCode != null) result.verifyCode = verifyCode;
    if (uuidKey != null) result.uuidKey = uuidKey;
    if (verifyCodeEncode != null) result.verifyCodeEncode = verifyCodeEncode;
    return result;
  }

  VerifyCodeStyleProto._();

  factory VerifyCodeStyleProto.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory VerifyCodeStyleProto.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifyCodeStyleProto',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.notification'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'body')
    ..aOS(2, _omitFieldNames ? '' : 'verifyCode')
    ..aOS(3, _omitFieldNames ? '' : 'uuidKey')
    ..a<$core.List<$core.int>>(
        4, _omitFieldNames ? '' : 'verifyCodeEncode', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyCodeStyleProto clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyCodeStyleProto copyWith(void Function(VerifyCodeStyleProto) updates) =>
      super.copyWith((message) => updates(message as VerifyCodeStyleProto))
          as VerifyCodeStyleProto;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static VerifyCodeStyleProto create() => VerifyCodeStyleProto._();
  @$core.override
  VerifyCodeStyleProto createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static VerifyCodeStyleProto getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VerifyCodeStyleProto>(create);
  static VerifyCodeStyleProto? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get body => $_getSZ(0);
  @$pb.TagNumber(1)
  set body($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasBody() => $_has(0);
  @$pb.TagNumber(1)
  void clearBody() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get verifyCode => $_getSZ(1);
  @$pb.TagNumber(2)
  set verifyCode($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasVerifyCode() => $_has(1);
  @$pb.TagNumber(2)
  void clearVerifyCode() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get uuidKey => $_getSZ(2);
  @$pb.TagNumber(3)
  set uuidKey($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUuidKey() => $_has(2);
  @$pb.TagNumber(3)
  void clearUuidKey() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.List<$core.int> get verifyCodeEncode => $_getN(3);
  @$pb.TagNumber(4)
  set verifyCodeEncode($core.List<$core.int> value) => $_setBytes(3, value);
  @$pb.TagNumber(4)
  $core.bool hasVerifyCodeEncode() => $_has(3);
  @$pb.TagNumber(4)
  void clearVerifyCodeEncode() => $_clearField(4);
}

class Negotiate extends $pb.GeneratedMessage {
  factory Negotiate({
    $core.String? uuid,
    $core.List<$core.int>? pubKey,
    $core.int? mode,
  }) {
    final result = create();
    if (uuid != null) result.uuid = uuid;
    if (pubKey != null) result.pubKey = pubKey;
    if (mode != null) result.mode = mode;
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
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'oplus.notification'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'uuid')
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'pubKey', $pb.PbFieldType.OY)
    ..aI(3, _omitFieldNames ? '' : 'mode')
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
  $core.String get uuid => $_getSZ(0);
  @$pb.TagNumber(1)
  set uuid($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUuid() => $_has(0);
  @$pb.TagNumber(1)
  void clearUuid() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get pubKey => $_getN(1);
  @$pb.TagNumber(2)
  set pubKey($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPubKey() => $_has(1);
  @$pb.TagNumber(2)
  void clearPubKey() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get mode => $_getIZ(2);
  @$pb.TagNumber(3)
  set mode($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMode() => $_has(2);
  @$pb.TagNumber(3)
  void clearMode() => $_clearField(3);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
