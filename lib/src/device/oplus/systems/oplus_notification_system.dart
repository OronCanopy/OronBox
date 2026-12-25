import 'dart:async';
import 'dart:typed_data';
import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../protocol/oplus_notification_cipher.dart';
import 'oplus_request_system.dart';

import 'package:fixnum/fixnum.dart';
import 'package:oronbox/src/device/core/phone_notification.dart';
import 'package:oronbox/src/device/core/system.dart';

import '../oplus_session_transport.dart';
import '../protocol/generated/notification.pb.dart' as pb;

class OPlusNotificationSystem extends System {
  OPlusNotificationSystem(this.active);
  final Future<OPlusSession> Function() active;

  bool _closed = false;
  OPlusSession? _keySession;
  Uint8List? _verificationSecret;
  String? _verificationUuid;

  Future<void>? _negotiating;

  Future<void> _negotiate(OPlusSession session) =>
      _negotiating ??= _exchangeKey(session)
          .whenComplete(() => _negotiating = null);

  Future<void> _exchangeKey(OPlusSession session) async {
    if (identical(session, _keySession) && _verificationSecret != null) return;
    _verificationSecret?.fillRange(0, _verificationSecret!.length, 0);
    _verificationSecret = null;
    _verificationUuid = null;
    _keySession = session;
    final cipher = OPlusNotificationCipher();
    final uuid = const Uuid().v4().replaceAll('-', '');
    final reply = pb.Negotiate.fromBuffer(
      await entity.system<OPlusRequestSystem>()!.exchange(
        2,
        210,
        pb.Negotiate(
          uuid: uuid,
          pubKey: cipher.publicKey,
          mode: -1,
        ).writeToBuffer(),
      ),
    );
    if (reply.mode != 1 || reply.uuid != uuid) {
      throw const FormatException('Notification negotiation rejected');
    }
    if (_closed || !identical(session, _keySession)) {
      throw StateError('Notification session closed');
    }
    _verificationSecret = cipher.agree(Uint8List.fromList(reply.pubKey));
    _verificationUuid = uuid;
  }

  Future<void> prepareVerification() async => _negotiate(await active());

  Future<bool> send(PhoneNotification item, {required bool removed}) async {
    if (_closed) throw StateError('Notification session closed');
    final session = await active();
    if (!session.supportsService(2)) return false;
    final id = item.id.toSigned(32);
    final time = Int64(item.timestamp.millisecondsSinceEpoch);
    pb.VerifyCodeStyleProto? verification;
    final code = item.verificationCode;
    if (!removed && code != null && code.isNotEmpty) {
      try {
        await _negotiate(session);
      } catch (_) {
        if (_closed || !identical(session, await active())) rethrow;
      }
      verification = pb.VerifyCodeStyleProto(
        body: item.body,
        verifyCode: _verificationSecret == null ? code : '',
        uuidKey: _verificationUuid,
        verifyCodeEncode: _verificationSecret == null
            ? null
            : OPlusNotificationCipher.encodeCode(
                _verificationSecret!,
                utf8.encode(code),
              ),
      );
    }
    final bytes = removed
        ? pb.DismissNotificationProto(
            ntfs: [
              pb.SimpleNotificationProto(
                id: id,
                key: item.key,
                pkgName: item.package,
                tag: '',
                postTime: time,
              ),
            ],
          ).writeToBuffer()
        : pb.ParsedNotificationProto(
            id: id,
            key: item.key,
            tag: '',
            packageName: item.package,
            appName: item.appName,
            title: item.title,
            whenTimeMillis: time,
            postTimeMillis: time,
            style: pb.NotificationStyleProto(
              styleType: verification == null ? '2' : '8',
              verifyCode: verification,
              standardStyle: verification == null
                  ? pb.StandardStyleProto(body: item.body)
                  : null,
            ),
          ).writeToBuffer();
    await session.sendMessage((
      service: 2,
      command: removed ? 201 : 200,
      payload: bytes,
    ));
    return true;
  }

  @override
  void onData(Uint8List data) {}
  @override
  Future<void> dispose() async {
    _closed = true;
    _verificationSecret?.fillRange(0, _verificationSecret!.length, 0);
    _verificationSecret = null;
    _verificationUuid = null;
    _keySession = null;
  }
}
