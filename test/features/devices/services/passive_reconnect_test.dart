import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/features/devices/services/passive_reconnect.dart';

void main() {
  test(
    'failed attempts continue with backoff and publish success after retry',
    () async {
      final delays = <Duration>[];
      final controller = PassiveReconnect(
        delay: (value) async {
          delays.add(value);
        },
      );
      final statuses = <(PassiveReconnectPhase, int)>[];
      var calls = 0;
      await controller.run(
        isSpp: true,
        connect: () async {
          if (++calls == 1) throw StateError('fixture');
          return true;
        },
        onStatus: (phase, attempt, _) => statuses.add((phase, attempt)),
        onError: (_, _, _) {},
      );
      expect(delays, [const Duration(seconds: 2), const Duration(seconds: 4)]);
      expect(statuses, [
        (PassiveReconnectPhase.attempt, 1),
        (PassiveReconnectPhase.attempt, 2),
        (PassiveReconnectPhase.success, 2),
      ]);
      expect(controller.isActive, isFalse);
    },
  );
  test(
    'a cancelled old attempt cannot clear or publish for a newer job',
    () async {
      final controller = PassiveReconnect(delay: (_) async {});
      final first = Completer<bool>();
      final second = Completer<bool>();
      final statuses = <PassiveReconnectPhase>[];
      Future<void> run(Completer<bool> pending) => controller.run(
        isSpp: true,
        connect: () => pending.future,
        onStatus: (phase, _, _) => statuses.add(phase),
        onError: (_, _, _) {},
      );
      final old = run(first);
      await Future<void>.delayed(Duration.zero);
      controller.cancel();
      final current = run(second);
      await Future<void>.delayed(Duration.zero);
      first.complete(true);
      await old;
      expect(controller.isActive, isTrue);
      expect(
        statuses.where((phase) => phase == PassiveReconnectPhase.success),
        isEmpty,
      );
      second.complete(true);
      await current;
      expect(
        statuses.where((phase) => phase == PassiveReconnectPhase.success),
        hasLength(1),
      );
    },
  );
  test(
    'cancellation wakes the delayed job without starting a connection',
    () async {
      final controller = PassiveReconnect();
      var calls = 0;
      final job = controller.run(
        isSpp: true,
        connect: () async {
          ++calls;
          return true;
        },
        onStatus: (_, _, _) {},
        onError: (_, _, _) {},
      );
      controller.cancel();
      await job;
      expect(calls, 0);
    },
  );
  test('the reconnect budget includes backoff waits', () async {
    var now = DateTime(2026);
    var attempts = 0;
    var failed = false;
    final controller = PassiveReconnect(
      now: () => now,
      delay: (delay) async {
        now = now.add(delay);
      },
    );
    await controller.run(
      isSpp: true,
      connect: () async {
        ++attempts;
        return false;
      },
      onStatus: (phase, _, _) {
        if (phase == PassiveReconnectPhase.failed) failed = true;
      },
      onError: (_, _, _) {},
    );
    expect(attempts, 12);
    expect(failed, isTrue);
    expect(controller.isActive, isFalse);
  });
}
