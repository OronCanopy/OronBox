import 'package:oronbox/src/core/errors/platform_capability_error.dart';

class PluginWebSockets {
  PluginWebSockets({required Future<void> Function(String, String) emit});

  Future<Object?> handle(String method, List<Object?> args) async =>
      throw const PlatformCapabilityError('WebSocket');

  Future<void> close() async {}
}
