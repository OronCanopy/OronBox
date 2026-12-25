import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/services/rfcomm_driver_native.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const methods = MethodChannel('org.oroncanopy.oronbox/classic_spp');
  const events = 'org.oroncanopy.oronbox/classic_spp/events';
  const codec = StandardMethodCodec();
  late int generation, closes, listens;
  setUp(() {
    generation = closes = listens = 0;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(methods, (
      call,
    ) async {
      if (call.method == 'connect') {
        return {'generation': ++generation, 'channel': 5};
      }
      if (call.method == 'disconnect') ++closes;
      return null;
    });
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel(events),
      (call) async {
        if (call.method == 'listen') ++listens;
        return null;
      },
    );
  });
  tearDown(() {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(methods, null);
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel(events),
      null,
    );
  });
  Future<void> emit(Object value) async {
    await binding.defaultBinaryMessenger.handlePlatformMessage(
      events,
      codec.encodeSuccessEnvelope(value),
      (_) {},
    );
    await Future<void>.delayed(Duration.zero);
  }

  test(
    'late old events and old connection disposal cannot affect replacement',
    () async {
      final driver = NativeRfcommDriver();
      final old = await driver.connect('fixture', 'watch');
      final current = await driver.connect('fixture', 'watch');
      final states = <bool>[];
      final packets = <List<int>>[];
      final subscription = current.connectionState.listen(states.add);
      final data = current.incomingData.listen(packets.add);
      await emit({
        'event': 'disconnected',
        'generation': 1,
        'reason': 'read_failed',
      });
      await emit({
        'event': 'data',
        'generation': 1,
        'data': Uint8List.fromList([1]),
      });
      await old.dispose();
      expect(closes, 0);
      expect(states, isEmpty);
      expect(packets, isEmpty);
      await emit({
        'event': 'data',
        'generation': 2,
        'data': Uint8List.fromList([2]),
      });
      expect(packets, [
        [2],
      ]);
      await emit({
        'event': 'disconnected',
        'generation': 2,
        'reason': 'read_failed',
      });
      await emit({
        'event': 'disconnected',
        'generation': 2,
        'reason': 'read_failed',
      });
      expect(states, [false]);
      expect(listens, 1);
      await subscription.cancel();
      await data.cancel();
      await current.dispose();
    },
  );
  test(
    'event-channel errors do not create another live subscription on reconnect',
    () async {
      final driver = NativeRfcommDriver();
      final old = await driver.connect('fixture', 'watch');
      await binding.defaultBinaryMessenger.handlePlatformMessage(
        events,
        codec.encodeErrorEnvelope(code: 'READ_FAILED', message: 'fixture'),
        (_) {},
      );
      await Future<void>.delayed(Duration.zero);
      final current = await driver.connect('fixture', 'watch');
      expect(listens, 1);
      await old.dispose();
      await current.dispose();
    },
  );
  test(
    'late disconnect completion cannot mark the replacement offline',
    () async {
      final gate = Completer<void>();
      binding.defaultBinaryMessenger.setMockMethodCallHandler(methods, (
        call,
      ) async {
        if (call.method == 'connect') {
          return {'generation': ++generation, 'channel': 5};
        }
        if (call.method == 'disconnect') await gate.future;
        return null;
      });
      final driver = NativeRfcommDriver();
      await driver.connect('fixture', 'watch');
      final disconnect = driver.disconnect();
      final current = await driver.connect('fixture', 'watch');
      final states = <bool>[];
      final subscription = current.connectionState.listen(states.add);
      gate.complete();
      await disconnect;
      await Future<void>.delayed(Duration.zero);
      expect(states, isEmpty);
      await subscription.cancel();
      await current.dispose();
    },
  );
  test('disconnect before the method response fails setup instead of reporting connected', () async {
    final gate = Completer<Map<String, Object?>>();
    binding.defaultBinaryMessenger.setMockMethodCallHandler(methods, (
      call,
    ) async {
      if (call.method == 'connect') return gate.future;
      return null;
    });
    final driver = NativeRfcommDriver();
    final connecting = driver.connect('fixture', 'watch');
    final failed = expectLater(connecting, throwsStateError);
    await Future<void>.delayed(Duration.zero);
    await emit({
      'event': 'disconnected',
      'generation': 7,
      'reason': 'read_failed',
    });
    gate.complete({'generation': 7, 'channel': 5});
    await failed;
    await driver.disconnect();
  });
  test('independent RFCOMM bearers isolate packets and disposal', () async {
    const secondaryMethods = MethodChannel(
      'org.oroncanopy.oronbox/classic_spp/secondary',
    );
    const secondaryEvents =
        'org.oroncanopy.oronbox/classic_spp/events/secondary';
    var secondaryCloses = 0;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(secondaryMethods, (
      call,
    ) async {
      if (call.method == 'connect') return {'generation': 1};
      if (call.method == 'disconnect') secondaryCloses++;
      return null;
    });
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel(secondaryEvents),
      (_) async => null,
    );
    addTearDown(() {
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        secondaryMethods,
        null,
      );
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel(secondaryEvents),
        null,
      );
    });
    final primary = await NativeRfcommDriver().connect('fixture', 'watch');
    final secondary = await NativeRfcommDriver(secondary: true)
        .connect('fixture', 'watch');
    final primaryPackets = <List<int>>[], secondaryPackets = <List<int>>[];
    final primaryStates = <bool>[];
    final subscriptions = [
      primary.incomingData.listen(primaryPackets.add),
      secondary.incomingData.listen(secondaryPackets.add),
      primary.connectionState.listen(primaryStates.add),
    ];
    await emit({
      'event': 'data',
      'generation': 1,
      'data': Uint8List.fromList([1]),
    });
    await binding.defaultBinaryMessenger.handlePlatformMessage(
      secondaryEvents,
      codec.encodeSuccessEnvelope({
        'event': 'data',
        'generation': 1,
        'data': Uint8List.fromList([2]),
      }),
      (_) {},
    );
    await Future<void>.delayed(Duration.zero);
    expect(primaryPackets, [
      [1],
    ]);
    expect(secondaryPackets, [
      [2],
    ]);
    await secondary.dispose();
    expect(secondaryCloses, 1);
    expect(closes, 0);
    expect(primaryStates, isEmpty);
    await primary.send(Uint8List.fromList([3]));
    for (final subscription in subscriptions) {
      await subscription.cancel();
    }
    await primary.dispose();
  });
}
