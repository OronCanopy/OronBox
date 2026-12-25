// This is a generated file - do not edit.
//
// Generated from oaf_pairing.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class UkeyMessage extends $pb.GeneratedMessage {
  factory UkeyMessage({
    $core.int? type,
    $core.List<$core.int>? data,
  }) {
    final result = create();
    if (type != null) result.type = type;
    if (data != null) result.data = data;
    return result;
  }

  UkeyMessage._();

  factory UkeyMessage.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory UkeyMessage.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UkeyMessage',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.oaf'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'type')
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UkeyMessage clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UkeyMessage copyWith(void Function(UkeyMessage) updates) =>
      super.copyWith((message) => updates(message as UkeyMessage))
          as UkeyMessage;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static UkeyMessage create() => UkeyMessage._();
  @$core.override
  UkeyMessage createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static UkeyMessage getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UkeyMessage>(create);
  static UkeyMessage? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get type => $_getIZ(0);
  @$pb.TagNumber(1)
  set type($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get data => $_getN(1);
  @$pb.TagNumber(2)
  set data($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasData() => $_has(1);
  @$pb.TagNumber(2)
  void clearData() => $_clearField(2);
}

class CipherCommitment extends $pb.GeneratedMessage {
  factory CipherCommitment({
    $core.int? cipher,
    $core.List<$core.int>? commitment,
  }) {
    final result = create();
    if (cipher != null) result.cipher = cipher;
    if (commitment != null) result.commitment = commitment;
    return result;
  }

  CipherCommitment._();

  factory CipherCommitment.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CipherCommitment.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CipherCommitment',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.oaf'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'cipher')
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'commitment', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CipherCommitment clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CipherCommitment copyWith(void Function(CipherCommitment) updates) =>
      super.copyWith((message) => updates(message as CipherCommitment))
          as CipherCommitment;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CipherCommitment create() => CipherCommitment._();
  @$core.override
  CipherCommitment createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static CipherCommitment getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CipherCommitment>(create);
  static CipherCommitment? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get cipher => $_getIZ(0);
  @$pb.TagNumber(1)
  set cipher($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCipher() => $_has(0);
  @$pb.TagNumber(1)
  void clearCipher() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get commitment => $_getN(1);
  @$pb.TagNumber(2)
  set commitment($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCommitment() => $_has(1);
  @$pb.TagNumber(2)
  void clearCommitment() => $_clearField(2);
}

class ClientInit extends $pb.GeneratedMessage {
  factory ClientInit({
    $core.int? version,
    $core.List<$core.int>? random,
    $core.Iterable<CipherCommitment>? commitments,
    $core.String? nextProtocol,
  }) {
    final result = create();
    if (version != null) result.version = version;
    if (random != null) result.random = random;
    if (commitments != null) result.commitments.addAll(commitments);
    if (nextProtocol != null) result.nextProtocol = nextProtocol;
    return result;
  }

  ClientInit._();

  factory ClientInit.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ClientInit.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClientInit',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.oaf'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'version')
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'random', $pb.PbFieldType.OY)
    ..pPM<CipherCommitment>(3, _omitFieldNames ? '' : 'commitments',
        subBuilder: CipherCommitment.create)
    ..aOS(4, _omitFieldNames ? '' : 'nextProtocol')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClientInit clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClientInit copyWith(void Function(ClientInit) updates) =>
      super.copyWith((message) => updates(message as ClientInit)) as ClientInit;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ClientInit create() => ClientInit._();
  @$core.override
  ClientInit createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ClientInit getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClientInit>(create);
  static ClientInit? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get version => $_getIZ(0);
  @$pb.TagNumber(1)
  set version($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearVersion() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get random => $_getN(1);
  @$pb.TagNumber(2)
  set random($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRandom() => $_has(1);
  @$pb.TagNumber(2)
  void clearRandom() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<CipherCommitment> get commitments => $_getList(2);

  @$pb.TagNumber(4)
  $core.String get nextProtocol => $_getSZ(3);
  @$pb.TagNumber(4)
  set nextProtocol($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasNextProtocol() => $_has(3);
  @$pb.TagNumber(4)
  void clearNextProtocol() => $_clearField(4);
}

class ServerInit extends $pb.GeneratedMessage {
  factory ServerInit({
    $core.int? version,
    $core.List<$core.int>? random,
    $core.int? cipher,
    $core.List<$core.int>? publicKey,
  }) {
    final result = create();
    if (version != null) result.version = version;
    if (random != null) result.random = random;
    if (cipher != null) result.cipher = cipher;
    if (publicKey != null) result.publicKey = publicKey;
    return result;
  }

  ServerInit._();

  factory ServerInit.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ServerInit.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ServerInit',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.oaf'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'version')
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'random', $pb.PbFieldType.OY)
    ..aI(3, _omitFieldNames ? '' : 'cipher')
    ..a<$core.List<$core.int>>(
        4, _omitFieldNames ? '' : 'publicKey', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerInit clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerInit copyWith(void Function(ServerInit) updates) =>
      super.copyWith((message) => updates(message as ServerInit)) as ServerInit;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ServerInit create() => ServerInit._();
  @$core.override
  ServerInit createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ServerInit getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ServerInit>(create);
  static ServerInit? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get version => $_getIZ(0);
  @$pb.TagNumber(1)
  set version($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearVersion() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get random => $_getN(1);
  @$pb.TagNumber(2)
  set random($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRandom() => $_has(1);
  @$pb.TagNumber(2)
  void clearRandom() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get cipher => $_getIZ(2);
  @$pb.TagNumber(3)
  set cipher($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCipher() => $_has(2);
  @$pb.TagNumber(3)
  void clearCipher() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.List<$core.int> get publicKey => $_getN(3);
  @$pb.TagNumber(4)
  set publicKey($core.List<$core.int> value) => $_setBytes(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPublicKey() => $_has(3);
  @$pb.TagNumber(4)
  void clearPublicKey() => $_clearField(4);
}

class ClientFinished extends $pb.GeneratedMessage {
  factory ClientFinished({
    $core.List<$core.int>? publicKey,
    $core.List<$core.int>? iv,
  }) {
    final result = create();
    if (publicKey != null) result.publicKey = publicKey;
    if (iv != null) result.iv = iv;
    return result;
  }

  ClientFinished._();

  factory ClientFinished.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ClientFinished.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClientFinished',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.oaf'),
      createEmptyInstance: create)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'publicKey', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'iv', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClientFinished clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClientFinished copyWith(void Function(ClientFinished) updates) =>
      super.copyWith((message) => updates(message as ClientFinished))
          as ClientFinished;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ClientFinished create() => ClientFinished._();
  @$core.override
  ClientFinished createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ClientFinished getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClientFinished>(create);
  static ClientFinished? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get publicKey => $_getN(0);
  @$pb.TagNumber(1)
  set publicKey($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPublicKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearPublicKey() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get iv => $_getN(1);
  @$pb.TagNumber(2)
  set iv($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIv() => $_has(1);
  @$pb.TagNumber(2)
  void clearIv() => $_clearField(2);
}

class EcPublicKey extends $pb.GeneratedMessage {
  factory EcPublicKey({
    $core.List<$core.int>? x,
    $core.List<$core.int>? y,
  }) {
    final result = create();
    if (x != null) result.x = x;
    if (y != null) result.y = y;
    return result;
  }

  EcPublicKey._();

  factory EcPublicKey.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory EcPublicKey.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EcPublicKey',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.oaf'),
      createEmptyInstance: create)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'x', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'y', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EcPublicKey clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EcPublicKey copyWith(void Function(EcPublicKey) updates) =>
      super.copyWith((message) => updates(message as EcPublicKey))
          as EcPublicKey;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static EcPublicKey create() => EcPublicKey._();
  @$core.override
  EcPublicKey createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static EcPublicKey getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EcPublicKey>(create);
  static EcPublicKey? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get x => $_getN(0);
  @$pb.TagNumber(1)
  set x($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasX() => $_has(0);
  @$pb.TagNumber(1)
  void clearX() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get y => $_getN(1);
  @$pb.TagNumber(2)
  set y($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasY() => $_has(1);
  @$pb.TagNumber(2)
  void clearY() => $_clearField(2);
}

class PublicKey extends $pb.GeneratedMessage {
  factory PublicKey({
    $core.int? type,
    EcPublicKey? ec,
  }) {
    final result = create();
    if (type != null) result.type = type;
    if (ec != null) result.ec = ec;
    return result;
  }

  PublicKey._();

  factory PublicKey.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PublicKey.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PublicKey',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.oaf'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'type')
    ..aOM<EcPublicKey>(2, _omitFieldNames ? '' : 'ec',
        subBuilder: EcPublicKey.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublicKey clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublicKey copyWith(void Function(PublicKey) updates) =>
      super.copyWith((message) => updates(message as PublicKey)) as PublicKey;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PublicKey create() => PublicKey._();
  @$core.override
  PublicKey createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static PublicKey getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PublicKey>(create);
  static PublicKey? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get type => $_getIZ(0);
  @$pb.TagNumber(1)
  set type($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  EcPublicKey get ec => $_getN(1);
  @$pb.TagNumber(2)
  set ec(EcPublicKey value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasEc() => $_has(1);
  @$pb.TagNumber(2)
  void clearEc() => $_clearField(2);
  @$pb.TagNumber(2)
  EcPublicKey ensureEc() => $_ensure(1);
}

class KscRecord extends $pb.GeneratedMessage {
  factory KscRecord({
    $core.List<$core.int>? remoteDeviceId,
    $core.List<$core.int>? localDeviceId,
    $core.List<$core.int>? alias,
    $core.List<$core.int>? ksc,
  }) {
    final result = create();
    if (remoteDeviceId != null) result.remoteDeviceId = remoteDeviceId;
    if (localDeviceId != null) result.localDeviceId = localDeviceId;
    if (alias != null) result.alias = alias;
    if (ksc != null) result.ksc = ksc;
    return result;
  }

  KscRecord._();

  factory KscRecord.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory KscRecord.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'KscRecord',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.oaf'),
      createEmptyInstance: create)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'remoteDeviceId', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'localDeviceId', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'alias', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        4, _omitFieldNames ? '' : 'ksc', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  KscRecord clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  KscRecord copyWith(void Function(KscRecord) updates) =>
      super.copyWith((message) => updates(message as KscRecord)) as KscRecord;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static KscRecord create() => KscRecord._();
  @$core.override
  KscRecord createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static KscRecord getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<KscRecord>(create);
  static KscRecord? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get remoteDeviceId => $_getN(0);
  @$pb.TagNumber(1)
  set remoteDeviceId($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRemoteDeviceId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRemoteDeviceId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get localDeviceId => $_getN(1);
  @$pb.TagNumber(2)
  set localDeviceId($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLocalDeviceId() => $_has(1);
  @$pb.TagNumber(2)
  void clearLocalDeviceId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.List<$core.int> get alias => $_getN(2);
  @$pb.TagNumber(3)
  set alias($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAlias() => $_has(2);
  @$pb.TagNumber(3)
  void clearAlias() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.List<$core.int> get ksc => $_getN(3);
  @$pb.TagNumber(4)
  set ksc($core.List<$core.int> value) => $_setBytes(3, value);
  @$pb.TagNumber(4)
  $core.bool hasKsc() => $_has(3);
  @$pb.TagNumber(4)
  void clearKsc() => $_clearField(4);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
