class PluginSockets {
  PluginSockets({
    required Future<void> Function(String, Map<String, Object?>) emit,
    required Future<void> Function() authorizeLan,
  });
  Future<Object?> handle(String method, List<Object?> arguments) =>
      Future.error(UnsupportedError('platform_capability_unavailable: socket'));
  Future<void> close() async {}
}
