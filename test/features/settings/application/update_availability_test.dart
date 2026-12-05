import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/features/settings/application/update_availability.dart';
import 'package:oronbox/src/features/settings/services/update_reminder_service.dart';

const _key = (UpdateReminderKind.resources, 'device');
const _item = UpdateReminderItem(
  id: 'app',
  name: 'App',
  version: '2',
  revision: '2',
);

void main() {
  test('coalesces checks and caches a successful empty result', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final updates = container.read(updateAvailabilityProvider.notifier);
    final pending = Completer<UpdateCheckResult>();
    var calls = 0;
    Future<UpdateCheckResult> load() {
      calls++;
      return pending.future;
    }

    final first = updates.check(_key, load);
    final second = updates.check(_key, load);
    expect(calls, 1);
    pending.complete((items: const <UpdateReminderItem>[], complete: true));
    await Future.wait([first, second]);
    await updates.check(_key, load);
    expect(calls, 1);
  });

  test(
    'a forced refresh waits for an older check and loads fresh results',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final updates = container.read(updateAvailabilityProvider.notifier);
      final pending = Completer<UpdateCheckResult>();
      final first = updates.check(_key, () => pending.future);
      var refreshed = false;
      final refresh = updates.check(_key, () async {
        refreshed = true;
        return (items: const [_item], complete: true);
      }, force: true);
      expect(refreshed, false);
      pending.complete((items: const <UpdateReminderItem>[], complete: true));
      await first;
      expect((await refresh).items, [_item]);
      expect(refreshed, true);
      expect(container.read(updateAvailabilityProvider)[_key]!.items, [_item]);
    },
  );

  test(
    'retains known updates across partial and failed checks, then retries',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final updates = container.read(updateAvailabilityProvider.notifier);
      await updates.check(
        _key,
        () async => (items: const [_item], complete: true),
      );
      final partial = await updates.check(
        _key,
        () async => (items: const <UpdateReminderItem>[], complete: false),
        force: true,
      );
      expect(partial.items, [_item]);
      final failed = await updates.check(
        _key,
        () async => throw StateError('offline'),
      );
      expect(failed.complete, false);
      expect(failed.items, [_item]);
      await updates.check(
        _key,
        () async => (items: const <UpdateReminderItem>[], complete: true),
      );
      expect(container.read(updateAvailabilityProvider)[_key]!.items, isEmpty);
    },
  );

  test('invalidation discards stale in-flight results and preserves the new request', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final updates = container.read(updateAvailabilityProvider.notifier);
    final old = Completer<UpdateCheckResult>();
    final current = Completer<UpdateCheckResult>();
    final oldRequest = updates.check(_key, () => old.future);
    updates.invalidate(_key);
    final currentRequest = updates.check(_key, () => current.future);
    old.complete((items: const [_item], complete: true));
    await oldRequest;
    expect(container.read(updateAvailabilityProvider).containsKey(_key), false);
    current.complete((items: const <UpdateReminderItem>[], complete: true));
    await currentRequest;
    expect(container.read(updateAvailabilityProvider)[_key]!.items, isEmpty);
  });
}
