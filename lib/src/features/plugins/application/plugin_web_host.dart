part of 'plugin_manager.dart';

extension PluginWebHost on PluginManager {
  Future<Map<String, Object?>> webFrontend(String id) async {
    await initialize();
    final plugin = _requirePlugin(id);
    final entry = plugin.manifest.webEntry;
    if (plugin.manifest.apiLevel != 5 || entry == null) {
      throw StateError('Plugin has no Web frontend');
    }
    _checkActivation(id);
    await _ensureRuntime(id);
    final html = await (await _storage).readFile(
      id,
      PluginStoragePath.parse('/plugin/$entry'),
    );
    return {'html': utf8.decode(html), 'generation': _webGenerations[id]};
  }

  Future<String> webRequest(
    String id,
    int generation,
    String method,
    String payload,
  ) async {
    if (generation != _webGenerations[id]) {
      throw StateError('Plugin session changed');
    }
    if (!RegExp(r'^[A-Za-z0-9._:-]{1,96}$').hasMatch(method) ||
        utf8.encode(payload).length > 256 * 1024) {
      throw const FormatException('Invalid plugin Web request');
    }
    jsonDecode(payload);
    final runtime = _runtimes[id];
    if (runtime == null) throw StateError('Plugin is stopped');
    final result = await _withActivity(
      id,
      () => runtime.callExport('on-web-request', [method, payload]),
    );
    if (generation != _webGenerations[id] ||
        !identical(_runtimes[id], runtime)) {
      throw StateError('Plugin session changed');
    }
    return result;
  }
}
