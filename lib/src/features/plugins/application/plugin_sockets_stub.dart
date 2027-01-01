import 'package:oronbox/src/core/errors/platform_capability_error.dart';

class PluginSockets {
  PluginSockets({
    required Future<void> Function(String, Map<String, Object?>) emit,
    required Future<void> Function() authorizeLan,
  });
  Future<Object?> handle(String method, List<Object?> arguments) =>
      Future.error(const PlatformCapabilityError('socket'));
  Future<void> close() async {}
}
