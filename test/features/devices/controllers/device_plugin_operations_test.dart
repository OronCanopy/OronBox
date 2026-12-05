import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/device/core/device_state.dart';
import 'package:oronbox/src/device/core/entity.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/device/core/transport.dart';
import 'package:oronbox/src/device/xiaomi/protocol/generated/wear_thirdparty_app.pb.dart'
    as pb;
import 'package:oronbox/src/device/xiaomi/systems/resource_system.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';

void main() {
  test('plugin operations resolve every advertised live session and reject stale targets', () async {
    final bus = DeviceEventBus();
    final entities = [
      for (final address in [
        'aa-bb-cc-dd-ee-ff',
        '66F65DDF-EA1A-DE29-7CBC-509EB8DE2E2D',
      ])
        DeviceEntity(
          id: address,
          kind: 'xiaomi',
          transport: _Transport(),
          eventBus: bus,
        )..registerSystem(_Resources(address)),
    ];
    final container = ProviderContainer(
      overrides: [deviceManagerProvider.overrideWith(() => _Devices(entities))],
    );
    addTearDown(() async {
      container.dispose();
      for (final entity in entities) {
        await entity.dispose();
      }
      bus.dispose();
    });
    final manager = container.read(deviceManagerProvider.notifier);
    expect(
      manager.connectedAddresses,
      entities.map((entity) => entity.id).toSet(),
    );
    for (final address in manager.connectedAddresses) {
      expect((await manager.listPluginApps(address)).single.appName, address);
    }
    expect(
      (await manager.listPluginApps(' AA:BB:CC:DD:EE:FF ')).single.appName,
      entities.first.id,
    );
    expect(
      (await manager.listPluginApps(entities.last.id.toLowerCase()))
          .single
          .appName,
      entities.last.id,
    );
    final unavailable = throwsA(isA<DeviceNotConnectedException>());
    await expectLater(manager.listPluginApps('another-device'), unavailable);
    await entities.first.dispose();
    expect(manager.connectedAddresses, {entities.last.id});
    await expectLater(manager.listPluginApps('AA:BB:CC:DD:EE:FF'), unavailable);
  });
}

class _Devices extends LocalDeviceManager {
  _Devices(this.sessions);

  final List<DeviceEntity> sessions;

  @override
  DeviceManagerState build() => const DeviceManagerState();

  @override
  Iterable<DeviceEntity> get connectedEntities => sessions;
}

class _Resources extends XiaomiResourceSystem {
  _Resources(this.name);

  final String name;

  @override
  Future<List<pb.AppItem>> fetchInstalledQuickApps() async => [
    pb.AppItem(packageName: 'moe.orpu.neomusic', appName: name),
  ];
}

class _Transport implements Transport {
  @override
  String get deviceId => 'test';
  @override
  String get deviceName => 'Test';
  @override
  Stream<Uint8List> get incomingData => const Stream.empty();
  @override
  Stream<bool> get connectionState => const Stream.empty();
  @override
  Future<void> send(Uint8List data) async {}
  @override
  Future<void> dispose() async {}
}
