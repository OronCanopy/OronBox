import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:oronbox/src/core/javascript/python_runtime_assets.dart';
import 'package:oronbox/src/core/javascript/script_runtime_assets.dart';
import 'package:oronbox/src/core/wasm/wasi_command_session.dart';

import '../domain/plugin_package.dart';
import '../storage/plugin_storage.dart';
import 'plugin_runtime.dart';
import 'plugin_script_wire.dart';
import 'plugin_wasi_sandbox.dart';

final class ScriptPluginRuntime implements PluginRuntime {
  ScriptPluginRuntime({required this.manifest, required this.storage});
  final PluginManifest manifest;
  final PluginStorage storage;
  WasiCommandSession? _session;
  StreamSubscription<Map<String, Object?>>? _events;
  Completer<Object?>? _reply;
  Future<void> _turn = Future.value();
  Map<String, Object?> _exports = const {};
  Map<String, dynamic> _types = const {};
  int _generation = 0;
  bool _loaded = false;

  @override
  Map<String, Object?> get diagnostics => {
    'engine': 'wasm_abp',
    'format': manifest.runtime.name,
    'running': _session != null,
  };

  @override
  Future<void> start({
    required String pluginId,
    required String pluginName,
    required String pluginVersion,
    required String runtimeVersion,
    int apiLevel = 5,
    required Uint8List entryBytes,
    required PluginHostCall hostCall,
  }) async {
    await close();
    final generation = _generation;
    final python = manifest.runtime == PluginRuntimeType.python;
    final hostRoot = await ScriptRuntimeAssets.quickJs();
    final root = python ? await PythonRuntimeAssets.require() : hostRoot;
    _types = jsonDecode(
      await rootBundle.loadString('assets/scripts/runtimes/host-types.json'),
    ) as Map<String, dynamic>;
    final mountStorage =
        manifest.storageDirs ?? manifest.installExtensions.isNotEmpty;
    final preopens = await createPluginWasiPreopens(
      pluginId: pluginId,
      storage: storage,
      mountStorage: mountStorage,
    );
    preopens['/astrobox-runtime'] = hostRoot;
    if (python) preopens['/python-runtime'] = root;
    final session = await WasiCommandSession.start(
      owner: 'plugin.$pluginId',
      module: '$root/${python ? 'python.wasm' : 'qjs.wasm'}',
      arguments: python
          ? [
              'python',
              '-B',
              '-S',
              '/astrobox-runtime/astrobox.py',
              '/plugin/${manifest.entry}',
            ]
          : [
              'qjs',
              '-m',
              '/astrobox-runtime/astrobox.mjs',
              '/plugin/${manifest.entry}',
            ],
      environment: python
          ? {'PYTHONHOME': '/python-runtime', 'PYTHONIOENCODING': 'utf-8'}
          : const {},
      preopens: preopens,
      leases: [hostRoot, if (python) root],
      writable: [
        if (mountStorage) ...['/data', '/cache'],
        '/temp',
      ],
    );
    if (generation != _generation) {
      await session.close();
      throw StateError('Plugin startup cancelled');
    }
    _session = session;
    _events = session.frames.listen(
      (frame) async {
        if (generation != _generation) return;
        final type = frame['type'];
        if (type == 'reply') {
          final reply = _reply;
          _reply = null;
          if (reply == null) return;
          if (frame['ok'] == true) {
            reply.complete(frame['payload']);
          } else {
            reply.completeError(StateError(frame['error'].toString()));
          }
          return;
        }
        try {
          Object? result;
          if (type == 'exports') {
            _exports = frame;
          } else if (type == 'emit') {
            result = await hostCall('web.emit', [
              frame['topic'],
              jsonEncode(frame['payload']),
            ]);
          } else if (type == 'call') {
            final method = switch (frame['method']) {
              'device.list' => 'device.get-device-list',
              'device.connected' => 'device.get-connected-device-list',
              final String method => method,
              _ => throw const FormatException('Invalid script method'),
            };
            final args = decodeScriptWit(frame['payload']);
            if (method == 'os.info') {
              result = {
                'platform': await hostCall('os.platform', []),
                'arch': await hostCall('os.arch', []),
              };
            } else {
              result = await hostCall(
                method,
                (args as List? ?? const []).cast<Object?>(),
              );
              final parts = method.split('.');
              final schema = _types[parts.first] as Map;
              result = encodeScriptWit(
                result,
                type: schema['methods'][parts.last]['result'],
                types: (schema['types'] as Map).cast<String, Object?>(),
              );
            }
          } else {
            throw const FormatException('Invalid script frame');
          }
          if (generation == _generation) {
            session.send({'ok': true, 'payload': result});
          }
        } catch (error) {
          if (generation == _generation) {
            session.send({'ok': false, 'error': error.toString()});
          }
        }
      },
      onError: (Object error, StackTrace stack) {
        if (generation == _generation) {
          unawaited(_failed(error, stack, hostCall));
        }
      },
      onDone: () {
        if (generation == _generation) {
          unawaited(
            _failed(
              StateError('Plugin runtime exited'),
              StackTrace.current,
              hostCall,
            ),
          );
        }
      },
    );
    try {
      await _exchange({'type': 'load'});
      _loaded = true;
    } catch (_) {
      await close();
      rethrow;
    }
  }

  Future<void> _failed(
    Object error,
    StackTrace stack,
    PluginHostCall hostCall,
  ) async {
    final loaded = _loaded;
    final reply = _reply;
    _reply = null;
    reply?.completeError(error, stack);
    await close();
    if (!loaded) return;
    try {
      await hostCall('runtime.error', [error]);
    } catch (_) {
      /* The owner may already have stopped this session. */
    }
  }

  Future<Object?> _exchange(Map<String, Object?> command) {
    final generation = _generation;
    final result = _turn.then((_) async {
      final session = _session;
      if (session == null || generation != _generation) {
        throw StateError('Plugin stopped');
      }
      final reply = Completer<Object?>();
      _reply = reply;
      session.send(command);
      return reply.future;
    });
    _turn = result.then<void>((_) {}, onError: (_, _) {});
    return result;
  }

  @override
  Future<void> dispatchEvent(String name, String payload) async {
    await _exchange({'type': 'event', 'kind': name, 'payload': payload});
  }

  @override
  Future<String> callExport(String name, List<Object?> args) async {
    if (name == 'has-export') {
      return jsonEncode(switch (args.firstOrNull) {
        'on-install' => _exports['resource'] == true,
        'handle' => _exports['http'] == true,
        'on-message' => _exports['canopus'] == true,
        _ => false,
      });
    }
    final command = switch (name) {
      'on-install' => {'type': 'resource', 'request': args.single},
      'on-web-request' => {
        'type': 'web',
        'method': args[0],
        'payload': jsonDecode(args[1] as String),
      },
      'handle' => {
        'type': 'http',
        'serverId': args[0],
        'request': _callbackValue(args[1], 'http-server', 'request'),
      },
      'on-message' => {
        'type': 'canopus',
        'addr': args[0],
        'module': args[1],
        'payload': _callbackValue(args[2], 'canopusconnect', 'payload'),
      },
      _ => throw UnsupportedError('Unknown script callback $name'),
    };
    final value = await _exchange(command);
    return jsonEncode(
      name == 'on-web-request' ? value : decodeScriptWit(value),
    );
  }

  Object? _callbackValue(Object? value, String interface, String type) =>
      encodeScriptWit(
        value,
        type: type,
        types: (_types[interface]['types'] as Map).cast<String, Object?>(),
      );
  @override
  Future<void> invokeCallback(String callbackId, [Object? value]) async =>
      throw UnsupportedError('API 5 uses Web requests');
  Future<void>? _closing;
  @override
  Future<void> close() =>
      _closing ??= _close().whenComplete(() => _closing = null);

  Future<void> _close() async {
    ++_generation;
    _loaded = false;
    final session = _session;
    _session = null;
    final reply = _reply;
    _reply = null;
    reply?.completeError(StateError('Plugin stopped'));
    await _events?.cancel();
    _events = null;
    await session?.close();
  }

  @override
  String? get latestRenderedUi => null;
  @override
  Future<String?> renderUi({String elementId = 'root'}) async => null;
}
