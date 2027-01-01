import 'package:cross_file/cross_file.dart';
import 'package:oronbox/src/core/models/bt_models.dart';
import 'package:oronbox/src/device/core/device_state.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:oronbox/src/features/plugins/application/plugin_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/wasm_abp_fixtures.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  test('plugin queue accepts named watchface IDs with separators', () {
    expect(isValidPluginQueueWatchfaceId('123456789'), isTrue);
    expect(isValidPluginQueueWatchfaceId('face_name-2'), isTrue);
    expect(isValidPluginQueueWatchfaceId('face-name_'), isTrue);
    expect(isValidPluginQueueWatchfaceId('----------------'), isFalse);
    expect(isValidPluginQueueWatchfaceId('watchface-id-long'), isFalse);
    expect(isValidPluginQueueWatchfaceId('表盘'), isFalse);
  });

  test('closing during preparation cancels startup without waiting and isolates its late failure from an immediate reopen', () async {
    SharedPreferences.setMockInitialValues({});
    await SharedPrefsService.instance.init();
    final root = await Directory.systemTemp.createTemp(
      'oronbox-manager-lifecycle-',
    );
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    Completer<void>? gate;
    final reachedCache = Completer<void>();
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'getApplicationCacheDirectory' && gate != null) {
        if (!reachedCache.isCompleted) reachedCache.complete();
        await gate.future;
      }
      return root.path;
    });
    final manager = PluginManager(
      deviceManager: _Devices(),
      readDeviceState: () => const DeviceManagerState(),
      emitEvent: (_) {},
    );
    try {
      final fixture = readWasmAbpFixture('ui_notification.wasm');
      final manifest = utf8.encode(
        jsonEncode({
          'id': 'org.example.lifecycle',
          'name': 'Lifecycle',
          'version': '1',
          'entry': 'plugin.wasm',
          'api_level': 4,
          'wasi_version': 3,
        }),
      );
      final archive = Archive()
        ..addFile(ArchiveFile('manifest.json', manifest.length, manifest))
        ..addFile(ArchiveFile('plugin.wasm', fixture.length, fixture));
      await manager.install(Uint8List.fromList(ZipEncoder().encode(archive)));
      gate = Completer<void>();
      final opening = manager.open('org.example.lifecycle');
      final cancelled = expectLater(
        opening,
        throwsA(isA<PluginExecutionException>()),
      );
      await reachedCache.future.timeout(const Duration(seconds: 3));
      expect(
        manager.diagnosticSnapshot('org.example.lifecycle')['state'],
        'starting',
      );
      await manager
          .closePlugin('org.example.lifecycle')
          .timeout(const Duration(seconds: 1));
      final reopening = manager.open('org.example.lifecycle');
      gate.complete();
      await cancelled;
      await reopening;
      final summary = await manager.get('org.example.lifecycle');
      expect(summary['failure'], isNull);
      expect(summary['running'], isTrue);
      await manager.closePlugin('org.example.lifecycle');
      expect((await manager.get('org.example.lifecycle'))['ui'], isEmpty);
    } finally {
      if (gate != null && !gate.isCompleted) gate.complete();
      await manager.close();
      binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
      await root.delete(recursive: true);
    }
  });
  group('host lifecycle settings', () {
    const id = 'org.example.background';
    const paths = MethodChannel('plugins.flutter.io/path_provider');
    const background = MethodChannel('org.oroncanopy.oronbox/background_tasks');
    late Directory root;
    late PluginManager manager;
    late _Devices devices;
    late Set<int> handles;
    var nextHandle = 0;
    var unavailable = false;
    Completer<void>? backgroundGate;
    Future<void> Function(CommandEvent)? respond;

    var deviceState = const DeviceManagerState();
    PluginManager createManager({
      Duration idleTimeout = const Duration(minutes: 10),
    }) => PluginManager(
      backgroundIdleTimeout: idleTimeout,
      deviceManager: devices,
      readDeviceState: () => deviceState,
      emitEvent: (event) {
        if (respond != null) unawaited(respond!(event));
      },
    );

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await SharedPrefsService.instance.init();
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      root = await Directory.systemTemp.createTemp('oronbox-background-');
      devices = _Devices();
      handles = {};
      nextHandle = 0;
      unavailable = false;
      backgroundGate = null;
      respond = null;
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        paths,
        (_) async => root.path,
      );
      binding.defaultBinaryMessenger.setMockMethodCallHandler(background, (
        call,
      ) async {
        if (call.method == 'beginPlugin') {
          if (unavailable) {
            throw PlatformException(code: 'BACKGROUND_UNAVAILABLE');
          }
          final handle = ++nextHandle;
          handles.add(handle);
          await backgroundGate?.future;
          return handle;
        }
        if (call.method == 'end') handles.remove((call.arguments as Map)['id']);
        return null;
      });
      deviceState = const DeviceManagerState();
      manager = createManager();
      await manager.install(_wasmPackage(id));
    });

    tearDown(() async {
      await manager.close();
      await devices.interconnect.close();
      binding.defaultBinaryMessenger.setMockMethodCallHandler(paths, null);
      binding.defaultBinaryMessenger.setMockMethodCallHandler(background, null);
      debugDefaultTargetPlatformOverride = null;
      await root.delete(recursive: true);
    });

    test(
      'local file handoff exposes a scoped copy only to a running handler',
      () async {
        const device = DeviceRecord(
          name: 'Band',
          addr: 'AA:BB:CC:DD:EE:FF',
          connectType: 'ble',
        );
        deviceState = const DeviceManagerState(
          currentDevice: device,
          protocolState: ProtocolState.ready,
        );
        final archive = Archive()
          ..addFile(
            ArchiveFile.string(
              'manifest.json',
              jsonEncode({
                'id': id,
                'name': 'Drop',
                'version': '2',
                'api_level': 5,
                'wasi_version': 3,
                'runtime': 'javascript',
                'entry': 'main.mjs',
                'install_extensions': ['xyz'],
              }),
            ),
          )
          ..addFile(
            ArchiveFile.string('main.mjs', '''
import * as std from 'qjs:std';
export function onResourceInstall(request, host) {
  if (request.resourceName === 'timeout.XYZ') {
    return host.dialog.showDialog('ALERT', 'SYSTEM', {title:'Wait',content:'Wait',buttons:[]});
  }
  const {path,fileName}=JSON.parse(request.data);
  if(request.provider!=='LocalFile'||fileName!=='sample.XYZ'||!path.startsWith('/cache/drop-')||std.loadFile(path)!=='sample')return {tag:'failed',val:'invalid file'};
  return {tag:'queued'};
}
'''),
          );
        await manager.install(Uint8List.fromList(ZipEncoder().encode(archive)));
        final source = await File('${root.path}/sample.XYZ')
            .writeAsString('sample');
        final file = XFile(source.path);
        expect(await manager.fileHandlers(file.name), isEmpty);
        await manager.open(id);
        expect((await manager.fileHandlers(file.name)).single['id'], id);
        expect(await manager.fileHandlers('other.dat'), isEmpty);
        expect(
          await manager.installResource({
            'file': file,
            'plugin': id,
            'device': device.addr,
          }),
          {'kind': 'queued'},
        );
        var blocked = false;
        respond = (event) async {
          if (event.event == 'plugin.hostRequest' &&
              event.data['type'] == 'dialog') {
            blocked = true;
          }
        };
        final timeoutSource = await source.copy('${root.path}/timeout.XYZ');
        await runZoned(
          () => expectLater(
            manager.installResource({
              'file': XFile(timeoutSource.path),
              'plugin': id,
              'device': device.addr,
            }),
            throwsA(
              isA<PluginExecutionException>().having(
                (error) => error.code,
                'code',
                'request_timeout',
              ),
            ),
          ),
          zoneSpecification: ZoneSpecification(
            createTimer: (self, parent, zone, duration, callback) =>
                parent.createTimer(
                  zone,
                  duration == const Duration(seconds: 180)
                      ? const Duration(seconds: 1)
                      : duration,
                  callback,
                ),
          ),
        );
        expect(blocked, isTrue);
        final failed = await manager.get(id);
        expect(failed['state'], 'failed');
        expect(failed['running'], isFalse);
        await manager.open(id);
        expect((await manager.get(id))['state'], 'running');
        expect(await source.readAsString(), 'sample');
        expect(
          root
              .listSync(recursive: true)
              .where((e) => e.path.contains('/drop-')),
          isEmpty,
        );
      },
    );

    test('defaults use active background without automatic startup', () async {
      await manager.startAutomaticPlugins();
      final state = await manager.get(id);
      expect(state, containsPair('enabled', true));
      expect(state, containsPair('background', 'active'));
      expect(state, containsPair('autoStart', false));
      expect(state, containsPair('running', false));
      expect(handles, isEmpty);
    });

    test('leaving a page keeps the active session through app background transitions', () async {
      await manager.attachView(id, 'view');
      await manager.detachView(id, 'view');
      expect((await manager.get(id))['running'], true);
      expect(handles, isEmpty);
      await manager.setForeground(false);
      expect(handles, hasLength(1));
      expect((await manager.get(id))['running'], true);
      await manager.setForeground(true);
      expect(handles, isEmpty);
      expect(manager.failures(), isEmpty);
    });

    test(
      'automatic startup persists and activates once with the active policy',
      () async {
        await manager.setSettings(id, {'autoStart': true});
        await manager.close();
        manager = createManager();
        await Future.wait([
          manager.startAutomaticPlugins(),
          manager.startAutomaticPlugins(),
        ]);
        expect((await manager.get(id))['running'], true);
        expect((await manager.get(id))['background'], 'active');
        await manager.setForeground(false);
        expect((await manager.get(id))['running'], true);
        await manager.setForeground(true);
      },
    );

    test('background permission alone never starts a plugin and preserves an opened session', () async {
      await manager.setSettings(id, {'background': 'continuous'});
      await manager.startAutomaticPlugins();
      expect((await manager.get(id))['running'], false);
      await manager.attachView(id, 'view');
      await manager.detachView(id, 'view');
      expect(handles, isEmpty);
      await manager.setForeground(false);
      expect(handles, hasLength(1));
      expect((await manager.get(id))['running'], true);
      await manager.setSettings(id, {'background': 'forbidden'});
      expect(handles, isEmpty);
      expect((await manager.get(id))['running'], false);
      await manager.setForeground(true);
      expect((await manager.get(id))['running'], false);
    });

    test('disabled plugins cannot be started and settings mutations retain call order', () async {
      await Future.wait([
        manager.setSettings(id, {'autoStart': true}),
        manager.setSettings(id, {'background': 'continuous'}),
        manager.setSettings(id, {'enabled': false}),
      ]);
      await manager.startAutomaticPlugins();
      await expectLater(
        manager.attachView(id, 'blocked'),
        throwsA(
          isA<PluginRuntimeException>().having(
            (e) => e.code,
            'code',
            'plugin_disabled',
          ),
        ),
      );
      expect((await manager.get(id))['running'], false);
      expect((await manager.get(id))['background'], 'continuous');
      expect(manager.failures(), isEmpty);
      await manager.setSettings(id, {'enabled': true});
      await manager.attachView(id, 'opened');
      expect((await manager.get(id))['running'], true);
    });

    test('rapid pause and resume restores one live session without recording a failure', () async {
      await manager.open(id);
      for (var i = 0; i < 5; i++) {
        await Future.wait([
          manager.setForeground(false),
          manager.setForeground(true),
        ]);
        expect((await manager.get(id))['running'], true);
      }
      expect(manager.failures(), isEmpty);
      expect(handles, isEmpty);
    });

    test('closing while the native background handle is pending cannot activate a cancelled plugin', () async {
      backgroundGate = Completer<void>();
      await manager.setSettings(id, {'background': 'continuous'});
      await manager.setForeground(false);
      final starting = manager.open(id);
      final rejected = expectLater(
        starting,
        throwsA(isA<PluginExecutionException>()),
      );
      await _until(() => handles.isNotEmpty);
      await manager.closePlugin(id);
      backgroundGate!.complete();
      await rejected;
      expect(handles, isEmpty);
      expect(
        (manager.diagnosticSnapshot(id)['storage'] as Map)['starts'],
        isNull,
      );
      expect((await manager.get(id))['running'], false);
      expect(manager.failures(), isEmpty);
    });

    test('background service failure suspends the session and can recover in the foreground', () async {
      unavailable = true;
      await manager.setSettings(id, {'background': 'continuous'});
      await manager.open(id);
      expect(handles, isEmpty);
      await manager.setForeground(false);
      expect((await manager.get(id))['running'], false);
      unavailable = false;
      await manager.setForeground(true);
      expect((await manager.get(id))['running'], true);
      expect(handles, isEmpty);
    });

    test('native expiration releases the background runtime and resume reacquires a handle', () async {
      await manager.setSettings(id, {'background': 'continuous'});
      await manager.open(id);
      await manager.setForeground(false);
      final expired = handles.single;
      final notified = Completer<void>();
      binding.defaultBinaryMessenger.handlePlatformMessage(
        'org.oroncanopy.oronbox/background_tasks',
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('expired', {
            'ids': [expired],
          }),
        ),
        (_) => notified.complete(),
      );
      await notified.future;
      handles.remove(expired);
      await _until(() => manager.diagnosticSnapshot(id)['running'] == false);
      await manager.setForeground(true);
      expect((await manager.get(id))['running'], true);
      expect(handles, isEmpty);
      await manager.setForeground(false);
      expect(handles, hasLength(1));
      expect(handles.single, isNot(expired));
      expect(manager.failures(), isEmpty);
    });

    test('active policy reclaims an idle plugin and does not revive it on app resume', () async {
      await manager.close();
      manager = createManager(idleTimeout: const Duration(milliseconds: 400));
      await manager.attachView(id, 'view');
      await manager.detachView(id, 'view');
      await _until(() => manager.diagnosticSnapshot(id)['running'] == false);
      final storage = Map.of(manager.diagnosticSnapshot(id)['storage'] as Map);
      await manager.setForeground(false);
      await manager.setForeground(true);
      expect((await manager.get(id))['running'], false);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(manager.diagnosticSnapshot(id)['storage'], storage);
      await manager.attachView(id, 'reopened');
      expect(manager.failures(), isEmpty);
    });

    test(
      'active policy starts its idle window after the last view leaves',
      () async {
        await manager.close();
        manager = createManager(idleTimeout: const Duration(milliseconds: 350));
        await manager.attachView(id, 'first');
        await manager.attachView(id, 'second');
        await manager.detachView(id, 'first');
        await Future<void>.delayed(const Duration(milliseconds: 500));
        expect((await manager.get(id))['running'], true);
        await manager.detachView(id, 'second');
        expect((await manager.get(id))['running'], true);
        await _until(() => manager.diagnosticSnapshot(id)['running'] == false);
      },
    );

    test('hidden navigation views no longer prevent idle reclamation and visibility restores the session', () async {
      await manager.close();
      manager = createManager(idleTimeout: const Duration(milliseconds: 350));
      await manager.attachView(id, 'first');
      await manager.attachView(id, 'second');
      await manager.setViewVisibility(id, 'first', false);
      await Future<void>.delayed(const Duration(milliseconds: 450));
      expect((await manager.get(id))['running'], true);
      await manager.setViewVisibility(id, 'second', false);
      await _until(() => manager.diagnosticSnapshot(id)['running'] == false);
      await manager.setForeground(false);
      await manager.setForeground(true);
      expect((await manager.get(id))['running'], false);
      await manager.setViewVisibility(id, 'first', true);
      expect((await manager.get(id))['running'], true);
      await Future<void>.delayed(const Duration(milliseconds: 450));
      expect((await manager.get(id))['running'], true);
    });

    test(
      'forbidden policy stops on the last view leaving and releases timers',
      () async {
        await manager.setSettings(id, {'background': 'forbidden'});
        await manager.attachView(id, 'first');
        await manager.attachView(id, 'second');
        await manager.detachView(id, 'first');
        expect((await manager.get(id))['running'], true);
        await manager.detachView(id, 'second');
        expect((await manager.get(id))['running'], false);
        await manager.setForeground(true);
        expect((await manager.get(id))['running'], false);
        expect(manager.failures(), isEmpty);
      },
    );

    test('automatic startup with forbidden background finishes initialization once and stops', () async {
      await manager.setSettings(id, {
        'background': 'forbidden',
        'autoStart': true,
      });
      await manager.startAutomaticPlugins();
      expect((await manager.get(id))['running'], false);
      await manager.setForeground(true);
      expect((await manager.get(id))['running'], false);
      await manager.attachView(id, 'manual');
    });

    test('views tell a pending resume apart from a real stop', () async {
      Future<Object?> state() async => (await manager.get(id))['state'];
      expect(await state(), 'stopped');
      await manager.setSettings(id, {'background': 'forbidden'});
      await manager.attachView(id, 'view');
      expect(await state(), 'running');
      await manager.setViewVisibility(id, 'view', false);
      expect(await state(), 'suspended');
      await manager.setViewVisibility(id, 'view', true);
      expect(await state(), 'running');
      await manager.setForeground(false);
      expect(await state(), 'suspended');
      await manager.setForeground(true);
      expect(await state(), 'running');
      await manager.closePlugin(id);
      await manager.setForeground(false);
      await manager.setForeground(true);
      await manager.setViewVisibility(id, 'view', true);
      expect(await state(), 'stopped');
      await manager.attachView(id, 'view');
      await manager.setSafeMode(true);
      await manager.setSafeMode(false);
      expect(await state(), 'stopped');
    });

    test(
      'a failed start recovers when the visible plugin is replaced',
      () async {
        await manager.install(_wasmPackage(id, truncate: true));
        await expectLater(
          manager.attachView(id, 'view'),
          throwsA(isA<PluginExecutionException>()),
        );
        final failed = await manager.get(id);
        expect(failed['state'], 'failed');
        expect((failed['failure'] as Map)['code'], 'plugin_error');
        await manager.install(_wasmPackage(id));
        expect((await manager.get(id))['state'], 'running');
      },
    );

    test('a callback failure leaves the current instance usable', () async {
      await manager.attachView(id, 'view');
      final generation = (await manager.get(id))['webGeneration'];
      await expectLater(
        manager.invoke(id, 'callback', Object()),
        throwsA(isA<PluginExecutionException>()),
      );
      final detail = await manager.get(id);
      expect(detail['state'], 'running');
      expect(detail['webGeneration'], generation);
    });

    test('updates restore visible views but respect manual stops', () async {
      await manager.attachView(id, 'view');
      final before = (await manager.get(id))['webGeneration'];
      await manager.install(_wasmPackage(id));
      final detail = await manager.get(id);
      expect(detail['state'], 'running');
      expect(detail['webGeneration'], isNot(before));
      await expectLater(
        manager.webRequest(id, before as int, 'old', '{}'),
        throwsA(
          isA<PluginRuntimeException>().having(
            (e) => e.code,
            'code',
            'cancelled',
          ),
        ),
      );
      await manager.closePlugin(id);
      await manager.install(_wasmPackage(id));
      expect((await manager.get(id))['state'], 'stopped');
    });

    test(
      'updates restore a running background plugin without a visible view',
      () async {
        await manager.setSettings(id, {'background': 'continuous'});
        await manager.attachView(id, 'view');
        await manager.detachView(id, 'view');
        final before = (await manager.get(id))['webGeneration'];
        await manager.install(_wasmPackage(id));
        final updated = await manager.get(id);
        expect(updated['state'], 'running');
        expect(updated['webGeneration'], isNot(before));
        await manager.closePlugin(id);
        await manager.install(_wasmPackage(id));
        expect((await manager.get(id))['state'], 'stopped');
        await manager.setSettings(id, {'enabled': false});
        await manager.install(_wasmPackage(id));
        expect((await manager.get(id))['state'], 'stopped');
      },
    );

    test('continuous policy outlives the idle window and switching to active grants a fresh window', () async {
      await manager.close();
      manager = createManager(idleTimeout: const Duration(milliseconds: 300));
      await manager.setSettings(id, {'background': 'continuous'});
      await manager.attachView(id, 'view');
      await manager.detachView(id, 'view');
      await Future<void>.delayed(const Duration(milliseconds: 450));
      expect((await manager.get(id))['running'], true);
      await manager.setSettings(id, {'background': 'active'});
      expect((await manager.get(id))['running'], true);
      await _until(() => manager.diagnosticSnapshot(id)['running'] == false);
      expect(handles, isEmpty);
    });
  });
}

class _Devices extends Fake implements DeviceManager {
  final interconnect = StreamController<InterconnectMessage>.broadcast();
  @override
  Stream<InterconnectMessage> get interconnectMessages => interconnect.stream;
  @override
  Stream<DeviceEvent> get deviceEvents => const Stream.empty();
}

Uint8List _wasmPackage(String id, {bool truncate = false}) {
  final manifest = utf8.encode(
    jsonEncode({
      'id': id,
      'name': 'Lifecycle',
      'version': '1',
      'api_level': 4,
      'wasi_version': 3,
      'entry': 'plugin.wasm',
      'permissions': ['ui'],
    }),
  );
  final fixture = readWasmAbpFixture('ui_notification.wasm');
  final bytes = truncate ? fixture.sublist(0, fixture.length - 1) : fixture;
  final archive = Archive()
    ..addFile(ArchiveFile('manifest.json', manifest.length, manifest))
    ..addFile(ArchiveFile('plugin.wasm', bytes.length, bytes));
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

Future<void> _until(
  bool Function() condition, {
  String reason = 'Condition did not become true',
}) async {
  final elapsed = Stopwatch()..start();
  while (!condition()) {
    if (elapsed.elapsed > const Duration(seconds: 4)) {
      fail(reason);
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}
