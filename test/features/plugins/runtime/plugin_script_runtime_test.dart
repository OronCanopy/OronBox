import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:oronbox/src/core/javascript/python_runtime_assets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/features/plugins/domain/plugin_package.dart';
import 'package:oronbox/src/features/plugins/runtime/plugin_runtime_script.dart';
import 'package:oronbox/src/features/plugins/storage/plugin_storage_io.dart';
import 'package:oronbox/src/features/plugins/storage/plugin_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('official JS runtime preserves synchronous host calls, Web replies and persistent files', () async {
    final root = await Directory.systemTemp.createTemp('oronbox-script-');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => root.path,
    );
    final storage = await createIoPluginStorage(
      installedRoot: Directory('${root.path}/plugins'),
      cacheRoot: Directory('${root.path}/cache'),
      temporaryRoot: Directory('${root.path}/temp'),
    );
    const manifest = PluginManifest(
      id: 'org.example.script',
      name: 'Script',
      version: '1',
      author: '',
      description: '',
      apiLevel: 5,
      runtime: PluginRuntimeType.javascript,
      entry: 'main.mjs',
      permissions: [],
      storageDirs: true,
    );
    final bytes = Uint8List.fromList(
      utf8.encode('''
import * as std from 'qjs:std';
export function onLoad(host) {
  const file = std.open('/data/state.txt', 'w');
  file.puts(host.os.platform()); file.close();
  host.emit('loaded', {ready:true});
}
export function onWebRequest(method, payload, host) {
  if (method === 'exit') std.exit(0);
  if (method === 'fail') throw new Error('Requested failure');
  if (method === 'binary') {
    const bytes = host.transport.request('fixture', new Uint8Array([1,2]));
    return {bytes:Array.from(bytes), typed:bytes instanceof Uint8Array};
  }
  return {payload, platform:host.os.platform()};
}
export function onHttpRequest(id, request, host) {
  return {status:request.body instanceof Uint8Array ? 200 : 500, headers:[], body:request.body};
}
export function onCanopusMessage(addr, module, payload, host) {
  host.emit('canopus', {typed:payload.val instanceof Uint8Array, bytes:Array.from(payload.val)});
}
'''),
    );
    await storage.install(
      PluginPackage(manifest: manifest, files: {'main.mjs': bytes}),
      config: {},
    );
    final runtime = ScriptPluginRuntime(manifest: manifest, storage: storage);
    addTearDown(() async {
      await runtime.close();
      await storage.close();
      messenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        null,
      );
      await root.delete(recursive: true);
    });
    final emissions = <List<Object?>>[];
    final exited = Completer<void>();
    await runtime.start(
      pluginId: manifest.id,
      pluginName: 'Script',
      pluginVersion: '1',
      runtimeVersion: '1',
      entryBytes: bytes,
      hostCall: (method, args) {
        if (method == 'runtime.error') {
          exited.complete();
          return null;
        }
        if (method == 'os.platform') return 'fixture';
        if (method == 'transport.request') {
          expect(args[1], [1, 2]);
          return [0, 255];
        }
        if (method == 'web.emit') {
          emissions.add(args);
          return null;
        }
        throw StateError('Unexpected method $method');
      },
    );
    expect(emissions.single.first, 'loaded');
    expect(
      jsonDecode(
        await runtime.callExport('on-web-request', ['echo', '{"value":7}']),
      ),
      {
        'payload': {'value': 7},
        'platform': 'fixture',
      },
    );
    await expectLater(
      runtime.callExport('on-web-request', ['fail', 'null']),
      throwsStateError,
    );
    expect(
      jsonDecode(
        await runtime.callExport('on-web-request', ['binary', 'null']),
      ),
      {
        'bytes': [0, 255],
        'typed': true,
      },
    );
    expect(
      jsonDecode(await runtime.callExport('on-web-request', ['echo', 'false'])),
      {'payload': false, 'platform': 'fixture'},
    );
    expect(
      jsonDecode(
        await runtime.callExport('handle', [
          1,
          {
            'method': 'POST',
            'path': '/',
            'query': '',
            'headers': [],
            'body': [0, 255],
          },
        ]),
      ),
      {
        'status': 200,
        'headers': [],
        'body': [0, 255],
      },
    );
    await runtime.callExport('on-message', [
      'fixture',
      'module',
      {
        'case': 'binary',
        'value': [0, 255],
      },
    ]);
    expect(jsonDecode(emissions.last[1] as String), {
      'typed': true,
      'bytes': [0, 255],
    });
    await expectLater(
      runtime.callExport('on-web-request', ['exit', 'null']),
      throwsStateError,
    );
    await exited.future.timeout(const Duration(seconds: 5));
    expect(runtime.diagnostics['running'], isFalse);
    await runtime.close();
    expect(
      utf8.decode(
        await storage.readFile(
          manifest.id,
          PluginStoragePath.parse('/data/state.txt'),
        ),
      ),
      'fixture',
    );
    await storage.install(
      PluginPackage(manifest: manifest, files: {'main.mjs': bytes}),
      config: {},
    );
    expect(
      utf8.decode(
        await storage.readFile(
          manifest.id,
          PluginStoragePath.parse('/data/state.txt'),
        ),
      ),
      'fixture',
    );
  });
  final archivePath = Platform.environment['ORONBOX_CPYTHON_ARCHIVE'];
  test(
    'official Python archive installs, starts and shares the API 5 wire contract',
    () async {
      final root = await Directory.systemTemp.createTemp('oronbox-python-');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => root.path,
      );
      final storage = await createIoPluginStorage(
        installedRoot: Directory('${root.path}/plugins'),
        cacheRoot: Directory('${root.path}/cache'),
        temporaryRoot: Directory('${root.path}/temp'),
      );
      const manifest = PluginManifest(
        id: 'org.example.python',
        name: 'Python',
        version: '1',
        author: '',
        description: '',
        apiLevel: 5,
        runtime: PluginRuntimeType.python,
        entry: 'main.py',
        permissions: [],
        storageDirs: true,
      );
      final bytes = Uint8List.fromList(
        utf8.encode('''def on_load(host):
    with open('/data/state.txt', 'w') as file:
        file.write(host.os.platform())
def on_resource_install(request, host):
    return {'tag': 'redeem', 'val': request['resourceName']}
def on_web_request(method, payload, host):
    result = host.transport.request('fixture', bytes([1, 2]))
    return {'payload': payload, 'binary': list(result), 'typed': isinstance(result, bytes)}
'''),
      );
      final runtime = ScriptPluginRuntime(manifest: manifest, storage: storage);
      addTearDown(() async {
        await runtime.close();
        await storage.close();
        messenger.setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
        await root.delete(recursive: true);
      });
      final dio = Dio()
        ..httpClientAdapter = _ArchiveAdapter(
          await File(archivePath!).readAsBytes(),
        );
      await PythonRuntimeAssets.install(
        cancel: CancelToken(),
        onProgress: (_, _) {},
        transport: dio,
      );
      expect(await PythonRuntimeAssets.installed(), isTrue);
      await storage.install(
        PluginPackage(manifest: manifest, files: {'main.py': bytes}),
        config: {},
      );
      await runtime.start(
        pluginId: manifest.id,
        pluginName: 'Python',
        pluginVersion: '1',
        runtimeVersion: '1',
        entryBytes: bytes,
        hostCall: (method, args) {
          if (method == 'os.platform') return 'fixture';
          if (method == 'transport.request') {
            expect(args[1], [1, 2]);
            return [0, 255];
          }
          throw StateError('Unexpected method $method');
        },
      );
      expect(await runtime.callExport('has-export', ['on-install']), 'true');
      expect(
        jsonDecode(
          await runtime.callExport('on-install', [
            {'resourceName': 'test.xyz'},
          ]),
        ),
        {'case': 'redeem', 'value': 'test.xyz'},
      );
      expect(
        jsonDecode(
          await runtime.callExport('on-web-request', ['echo', 'false']),
        ),
        {
          'payload': false,
          'binary': [0, 255],
          'typed': true,
        },
      );
      expect(
        utf8.decode(
          await storage.readFile(
            manifest.id,
            PluginStoragePath.parse('/data/state.txt'),
          ),
        ),
        'fixture',
      );
    },
    skip: archivePath == null
        ? 'Set ORONBOX_CPYTHON_ARCHIVE to the pinned upstream archive'
        : false,
    timeout: const Timeout(Duration(minutes: 2)),
  );
}

class _ArchiveAdapter implements HttpClientAdapter {
  _ArchiveAdapter(this.bytes);
  final Uint8List bytes;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromBytes(bytes, 200);
  @override
  void close({bool force = false}) {}
}
