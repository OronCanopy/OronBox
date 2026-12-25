import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/models/bt_models.dart';
import 'package:oronbox/src/device/core/device_kind.dart';
import 'package:oronbox/src/device/core/entity.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/device/oplus/oplus_device_factory.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/device_management.pb.dart'
    as dm;
import 'package:oronbox/src/device/oplus/systems/oplus_info_system.dart';
import 'package:oronbox/src/device/oplus/systems/oplus_setup_system.dart';

class _Transport extends Fake implements OPlusSessionTransport {
  _Transport(
    this.messages,
    this.requests, {
    this.alternateBatteryCommand = false,
  });
  @override
  final Stream<OPlusMessage> messages;
  final List<OPlusMessage> requests;
  @override
  final bool alternateBatteryCommand;
  @override
  String get deviceId => 'node';
  @override
  String get bluetoothAddress => 'AA:BB:CC:DD:EE:FF';
  @override
  int get linkagePhone => 1;
  @override
  int get colorOsVersion => -1;
  @override
  Future<void> sendMessage(OPlusMessage message) async => requests.add(message);

  @override
  Future<void> dispose() async {}
}

void main() {
  late DeviceEventBus bus;
  late DeviceEntity entity;
  late OPlusInfoSystem info;
  late StreamController<OPlusMessage> messages;
  late List<DeviceEvent> events;
  late List<OPlusMessage> requests;
  void receive(int command, List<int> bytes, {int service = 1}) => messages.add(
    (service: service, command: command, payload: Uint8List.fromList(bytes)),
  );
  setUp(() {
    bus = DeviceEventBus();
    events = [];
    requests = [];
    bus.stream.listen(events.add);
    messages = StreamController.broadcast(sync: true);
    entity = const OPlusDeviceFactory().create(
      id: 'node',
      kind: DeviceKind.oplus.name,
      transport: _Transport(messages.stream, requests),
      eventBus: bus,
    );
    info = entity.system<OPlusInfoSystem>()!;
  });
  test('rejects a session owned by another node before subscribing', () {
    expect(
      () => const OPlusDeviceFactory().create(
        id: 'other',
        kind: 'oplus',
        transport: _Transport(messages.stream, requests),
        eventBus: bus,
      ),
      throwsArgumentError,
    );
  });
  test('uses the battery command selected for the session', () async {
    final other = const OPlusDeviceFactory().create(
      id: 'node',
      kind: 'oplus',
      transport: _Transport(
        const Stream.empty(),
        requests,
        alternateBatteryCommand: true,
      ),
      eventBus: bus,
    );
    try {
      await other.system<OPlusInfoSystem>()!.requestBattery();
      expect(requests.single.command, 147);
    } finally {
      await other.dispose();
    }
  });
  tearDown(() async {
    await entity.dispose();
    await messages.close();
    bus.dispose();
  });
  test('uses DM commands and a length-delimited address', () async {
    await info.requestInfo();
    await info.requestBattery();
    await info.requestAbout();
    expect(requests.map((r) => r.command), [7, 8, 20]);
    expect(requests.every((r) => r.service == 1), isTrue);
    expect(requests[1].payload, [10, 17, ...'AA:BB:CC:DD:EE:FF'.codeUnits]);
    expect(requests.last.payload, isEmpty);
  });
  test(
    'ignores bad nodes and malformed messages but retains an explicit zero',
    () async {
      receive(8, [8, 80], service: 5);
      receive(8, [8, 101]);
      receive(8, [8]);
      receive(8, [24, 1]);
      receive(8, [8, 50, 18, 2, 65, 66]);
      receive(147, [8, 0, 24, 1]);
      await pumpEventQueue();
      final status = events.whereType<BatteryUpdated>().single.battery;
      expect(status.capacity, 0);
      expect(status.chargeStatus, ChargeStatus.charging);
    },
  );
  test(
    'derives a name from the reply and keeps ROM text separate from usage',
    () async {
      receive(135, [82, 2, 88, 50]);
      receive(7, [82, 2, 88, 49, 90, 3, 70, 111, 111, 58, 2, 86, 49]);
      receive(20, [66, 4, 52, 32, 71, 66]);
      await pumpEventQueue();
      final device = events.whereType<DeviceInfoUpdated>().single.info;
      expect(device.model, 'X1');
      expect(device.firmwareVersion, 'V1');
      expect(info.displayName, 'Foo');
      expect(info.storageDescription, '4 GB');
      expect(device.storageInfo, isNull);
      expect(events.whereType<StorageInfoUpdated>(), isEmpty);
    },
  );
  test('starts setup once and waits for the watch account step', () async {
    final setup = entity.system<OPlusSetupSystem>()!;
    await setup.querySetup(zone: 'Asia/Shanghai', use24Hour: true);
    receive(11, [], service: 11);
    receive(11, [], service: 11);
    receive(12, [8, 10], service: 11);
    expect(setup.setupState, 10);
    expect(requests.map((m) => (m.service, m.command)), [(11, 11), (11, 7)]);
    expect(requests.last.payload, [8, 1, 16, 2]);
    receive(12, [8, 11], service: 11);
    receive(1, [8, 160, 141, 6], service: 11);
    await pumpEventQueue();
    expect(requests.last.command, 2);
    receive(2, [], service: 11);
    await pumpEventQueue();
    final gmt = dm.TimePreference.fromBuffer(requests.last.payload).profile.gmt;
    receive(
      5,
      dm.GmtResponse(time: gmt.time, oldTime: gmt.time + 1).writeToBuffer(),
    );
    await pumpEventQueue();
    final system = dm.TimePreference.fromBuffer(requests.last.payload)
        .profile
        .system;
    expect(system.zone, 'Asia/Shanghai');
    receive(5, system.writeToBuffer());
    await pumpEventQueue();
    expect(requests.last.command, 3);
    receive(3, [], service: 11);
    await pumpEventQueue();
    expect(requests.last.command, 9);
    receive(9, [], service: 11);
    await pumpEventQueue();
  });
  test(
    'keeps zero remaining space and accepts only charge completion',
    () async {
      receive(29, []);
      receive(29, [8, 0]);
      receive(8, [8, 80]);
      receive(49, [16, 128, 226, 207, 170, 6, 24, 1]);
      receive(49, [16, 128, 226, 207, 170, 6, 24, 2]);
      await pumpEventQueue();
      expect(events.whereType<StorageRemainingUpdated>().single.remainingMb, 0);
      final updates = events.whereType<BatteryUpdated>().toList();
      expect(updates, hasLength(2));
      expect(updates.last.battery.chargeInfo?.timestamp, 1700000000);
    },
  );
  test('does not use local observation time as the last charge time', () async {
    receive(8, [8, 80, 24, 1]);
    receive(8, [8, 80, 24, 0]);
    await pumpEventQueue();
    final updates = events.whereType<BatteryUpdated>().toList();
    expect(updates.last.battery.chargeStatus, ChargeStatus.notCharging);
    expect(updates.last.battery.chargeInfo, isNull);
  });
  test('disconnect invalidates requests and ignores late messages', () async {
    final setup = entity.system<OPlusSetupSystem>()!;
    final pending = expectLater(
      setup.syncTime(zone: 'Etc/UTC', use24Hour: true),
      throwsStateError,
    );
    bus.emit(const TransportDisconnected(deviceId: 'node'));
    await pending;
    await pumpEventQueue();
    receive(8, [8, 40]);
    await pumpEventQueue();
    expect(events.whereType<BatteryUpdated>(), isEmpty);
    expect(info.requestBattery, throwsStateError);
  });
}
