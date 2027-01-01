part of 'plugin_manager.dart';

extension PluginFileInstall on PluginManager {
  Future<PluginRuntime?> _handler(String id, String name) async {
    final runtime = _runtimes[id];
    if (runtime == null ||
        _runtimeState(id) != 'running' ||
        !_requirePlugin(id).manifest.handlesInstallFile(name)) {
      return null;
    }
    final exported = await runtime.callExport('has-export', ['on-install']);
    return exported == 'true' && identical(_runtimes[id], runtime)
        ? runtime
        : null;
  }

  Future<List<Map<String, String>>> fileHandlers(String name) async {
    await initialize();
    return [
      for (final id in _runtimes.keys.toList())
        if (await _handler(id, name) != null)
          {'id': id, 'name': _requirePlugin(id).manifest.name},
    ];
  }

  Future<Map<String, Object?>> installResource(
    Map<String, Object?> params,
  ) async {
    final file = params['file'];
    final id = params['plugin'] as String;
    if (file is! XFile) throw const FormatException('Expected a local file');
    final runtime = await _handler(id, file.name);
    if (runtime == null) return {'kind': 'unavailable'};
    final device = params['device'] as String;
    return _runPluginOperation(_requirePlugin(id), 'on-install', () async {
      if (!await ManagedTemporaryFiles.isRegularImport(file.path)) {
        throw const FormatException('Expected a regular file');
      }
      final storage = await _storage;
      final token = 'drop-${const Uuid().v4()}.${file.name.split('.').last}';
      final path = PluginStoragePath.parse('/cache/$token');
      final data = jsonEncode({
        'path': path.virtualPath,
        'fileName': file.name,
      });
      if (utf8.encode(data).length > 16384) {
        throw const FormatException('File metadata too large');
      }
      try {
        await storage.writeFileStream(id, path, file.openRead());
        if (!identical(_runtimes[id], runtime) ||
            _runtimeState(id) != 'running') {
          return {'kind': 'unavailable'};
        }
        final state = readDeviceState();
        if (state.currentDevice?.addr != device ||
            state.protocolState != ProtocolState.ready) {
          return {'kind': 'disconnected'};
        }
        final result = jsonDecode(
          await runtime
              .callExport('on-install', [
                {
                  'requestId': '$token-0',
                  'provider': 'LocalFile',
                  'resourceId': token,
                  'resourceName': file.name,
                  'resourceType': 'other',
                  'downloadKey': '',
                  'version': '',
                  'versionCode': null,
                  'deviceAddr': device,
                  'isUpdate': false,
                  'data': data,
                },
              ])
              .timeout(const Duration(seconds: 180)),
        );
        return switch (result) {
          {'case': final String kind} when kind == 'queued' || kind == 'pass' =>
            {'kind': kind},
          {'case': final String kind, 'value': final String message}
              when kind == 'failed' || kind == 'redeem' =>
            {'kind': kind, 'message': message},
          _ => throw const FormatException('Invalid plugin install outcome'),
        };
      } finally {
        await storage.removeFile(id, path);
      }
    });
  }
}
