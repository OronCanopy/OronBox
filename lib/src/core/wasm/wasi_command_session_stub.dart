import 'package:oronbox/src/core/errors/platform_capability_error.dart';

class WasiCommandSession {
  Stream<Map<String, Object?>> get frames => const Stream.empty();
  static Future<WasiCommandSession> start({
    required String owner,
    required String module,
    required List<String> arguments,
    Map<String, String> environment = const {},
    Map<String, String> preopens = const {},
    List<String> writable = const [],
    bool decodeFrames = true,
    List<String> leases = const [],
  }) async => throw const PlatformCapabilityError('WASI command runtime');
  void send(Map<String, Object?> message) =>
      throw StateError('Command is closed');
  Future<void> close() async {}
}
