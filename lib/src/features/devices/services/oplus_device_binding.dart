import 'dart:async';

import 'package:oronbox/src/device/oplus/oplus_device_factory.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/device_management.pb.dart'
    as dm;
import 'package:oronbox/src/features/accounts/services/oplus_health_cloud_client.dart';

/// Runs cloud binding only after the connected watch answers the challenge.
Future<String> bindOPlusDevice({
  required OPlusSessionTransport transport,
  required OPlusHealthCloudClient cloud,
  required Map<String, Object?> detail,
  required void Function() checkActive,
  bool secondary = false,
  Duration timeout = const Duration(seconds: 30),
}) async {
  final snapshot = Map<String, Object?>.unmodifiable(detail);
  final id = snapshot['deviceUniqueId'];
  if (id is! String ||
      id.trim().isEmpty ||
      snapshot['model'] is! String ||
      (snapshot['model'] as String).trim().isEmpty) {
    throw ArgumentError('Missing OPlus device identity');
  }
  checkActive();
  final key = await cloud.bindKey(id);
  checkActive();
  final result = Completer<String>();
  var disconnected = false;
  void fail() {
    disconnected = true;
    if (!result.isCompleted)
      result.completeError(StateError('OPlus binding disconnected'));
  }

  final messages = transport.messages.listen(
    (message) {
      if (message.service != 1 || message.command != 99 || result.isCompleted)
        return;
      try {
        final response = dm.BindKey.fromBuffer(message.payload);
        if (!response.hasSecretBindKey() ||
            response.secretBindKey.isEmpty ||
            (response.hasBindKey() && response.bindKey != key)) {
          return;
        }
        result.complete(response.secretBindKey);
      } catch (_) {
        if (!result.isCompleted)
          result.completeError(
            const FormatException('Invalid OPlus bind response'),
          );
      }
    },
    onDone: fail,
    onError: (Object _) => fail(),
  );
  final connection = transport.connectionState.listen(
    (connected) {
      if (!connected) fail();
    },
    onDone: fail,
    onError: (Object _) => fail(),
  );
  try {
    final replies = await Future.wait<String>([
      result.future,
      Future.sync(
        () => transport.sendMessage((
          service: 1,
          command: 99,
          payload: dm.BindKey(bindKey: key).writeToBuffer(),
        )),
      ).then((_) => ''),
    ], eagerError: true).timeout(timeout);
    if (disconnected) throw StateError('OPlus binding disconnected');
    final secret = replies.first;
    checkActive();
    final ssoid = await cloud.bindDevice({
      ...snapshot,
      'bindKey': key,
      'sign': secret,
    }, secondary: secondary);
    checkActive();
    return ssoid;
  } finally {
    await messages.cancel();
    await connection.cancel();
  }
}
