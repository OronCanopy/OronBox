part of 'plugin_manager.dart';

extension PluginWebHost on PluginManager {
  PluginRuntime _webRuntime(String id, int? generation) {
    if (generation == null ||
        generation != _webGenerations[id] ||
        _runtimeState(id) != 'running') {
      throw const PluginRuntimeException(
        'Plugin session changed',
        code: 'cancelled',
      );
    }
    return _runtimes[id]!;
  }

  Future<Map<String, Object?>> webFrontend(String id) async {
    await initialize();
    final plugin = _requirePlugin(id);
    final entry = plugin.manifest.webEntry;
    if (plugin.manifest.apiLevel != 5 || entry == null) {
      throw StateError('Plugin has no Web frontend');
    }
    _checkActivation(id);
    final generation = _webGenerations[id];
    _webRuntime(id, generation);
    final html = await (await _storage).readFile(
      id,
      PluginStoragePath.parse('/plugin/$entry'),
    );
    _webRuntime(id, generation);
    return {'html': utf8.decode(html), 'generation': generation};
  }

  Future<String> webRequest(
    String id,
    int generation,
    String method,
    String payload,
  ) async {
    final runtime = _webRuntime(id, generation);
    if (!RegExp(r'^[A-Za-z0-9._:-]{1,96}$').hasMatch(method) ||
        utf8.encode(payload).length > 256 * 1024) {
      throw const FormatException('Invalid plugin Web request');
    }
    jsonDecode(payload);
    final result = await _withActivity(
      id,
      () => runtime.callExport('on-web-request', [method, payload]),
    );
    _webRuntime(id, generation);
    return result;
  }
}
