import 'dart:convert';

import 'plugin_storage.dart';

extension PluginStorageMaintenance on PluginStorage {
  Future<int> areaBytes(String id, String root) async {
    var bytes = 0;
    for (final file in await listDirectory(id, PluginStoragePath.parse(root))) {
      bytes += file.isDirectory ? await areaBytes(id, file.path) : file.size;
    }
    return bytes;
  }

  Future<Map<String, int>> usage(
    String id,
    Map<String, Object?> config,
  ) async => {
    'data':
        await areaBytes(id, '/data') + utf8.encode(jsonEncode(config)).length,
    'cache': await areaBytes(id, '/cache') + await areaBytes(id, '/temp'),
  };

  Future<void> clearArea(String id, String root) async {
    for (final file in await listDirectory(id, PluginStoragePath.parse(root))) {
      await removeFile(id, PluginStoragePath.parse(file.path));
    }
  }
}
