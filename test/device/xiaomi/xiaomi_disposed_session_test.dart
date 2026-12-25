import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/device/core/transport.dart';
import 'package:oronbox/src/device/xiaomi/xiaomi_device_factory.dart';
import 'package:oronbox/src/device/xiaomi/systems/xiaomi_device_component.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('late failures from a disposed Xiaomi session cannot disconnect its replacement', () async {
    final bus = DeviceEventBus();
    final entity = XiaomiDeviceFactory().create(
      id: 'watch',
      kind: 'xiaomi',
      transport: _Transport(),
      eventBus: bus,
    );
    final component = entity.get<XiaomiDeviceComponent>()!;
    final events = <DeviceEvent>[];
    final subscription = bus.stream.listen(events.add);
    await entity.dispose();
    await Future<void>.delayed(Duration.zero);
    events.clear();
    component.onTransportFailure!(
      StateError('late write failure'),
      StackTrace.current,
    );
    component.onSessionReset!(StateError('late reset'));
    await Future<void>.delayed(Duration.zero);
    expect(events, isEmpty);
    await subscription.cancel();
    bus.dispose();
  });
}

class _Transport implements Transport {
  @override
  String get deviceId => 'watch';
  @override
  String get deviceName => 'watch';
  @override
  Stream<Uint8List> get incomingData => const Stream.empty();
  @override
  Stream<bool> get connectionState => const Stream.empty();
  @override
  Future<void> send(Uint8List data) async {}
  @override
  Future<void> dispose() async {}
}
