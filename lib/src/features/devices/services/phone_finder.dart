import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class PhoneFinder {
  const PhoneFinder._();

  static const _channel = MethodChannel('org.oroncanopy.oronbox/find_phone');

  static Future<void> setFinding(
    bool finding, {
    bool oneShot = false,
    Future<void> Function()? onComplete,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    _channel.setMethodCallHandler(
      finding && oneShot
          ? (call) async {
              if (call.method == 'completed') await onComplete?.call();
            }
          : null,
    );
    await _channel.invokeMethod<void>(finding ? 'start' : 'stop', {
      'oneShot': oneShot,
    });
  }
}
