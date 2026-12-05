import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oronbox/src/core/logging/logging_service.dart';

import '../services/update_reminder_service.dart';

typedef UpdateCheckKey = (UpdateReminderKind, String);
typedef UpdateCheckResult = ({List<UpdateReminderItem> items, bool complete});

class UpdateAvailability {
  const UpdateAvailability({
    required this.items,
    required this.checkedAt,
    required this.complete,
  });

  final List<UpdateReminderItem> items;
  final DateTime checkedAt;
  final bool complete;
}

final updateAvailabilityProvider =
    NotifierProvider<
      UpdateAvailabilityNotifier,
      Map<UpdateCheckKey, UpdateAvailability>
    >(UpdateAvailabilityNotifier.new);

class UpdateAvailabilityNotifier
    extends Notifier<Map<UpdateCheckKey, UpdateAvailability>> {
  final _pending = <UpdateCheckKey, Future<UpdateCheckResult>>{};
  final _generations = <UpdateCheckKey, int>{};

  @override
  Map<UpdateCheckKey, UpdateAvailability> build() => const {};

  Future<UpdateCheckResult> check(
    UpdateCheckKey key,
    Future<UpdateCheckResult> Function() load, {
    bool force = false,
  }) {
    if (!ref.mounted) {
      return Future.value((
        items: const <UpdateReminderItem>[],
        complete: false,
      ));
    }
    final pending = _pending[key];
    if (pending != null) {
      if (!force) return pending;
      return pending.then(
        (_) => check(key, load, force: true),
        onError: (Object error, StackTrace stack) =>
            check(key, load, force: true),
      );
    }
    final cached = state[key];
    if (!force &&
        cached != null &&
        cached.complete &&
        DateTime.now().difference(cached.checkedAt) <
            const Duration(hours: 6)) {
      return Future.value((items: cached.items, complete: true));
    }
    final generation = _generations[key] ?? 0;
    final request = _load(key, generation, load);
    _pending[key] = request;
    return request;
  }

  Future<UpdateCheckResult> _load(
    UpdateCheckKey key,
    int generation,
    Future<UpdateCheckResult> Function() load,
  ) async {
    try {
      final result = await load();
      if (!ref.mounted || (_generations[key] ?? 0) != generation) {
        return (items: const <UpdateReminderItem>[], complete: false);
      }
      // Plugin results already reconcile cached catalogs with installed versions.
      final items = <String, UpdateReminderItem>{
        if (!result.complete && key.$1 != UpdateReminderKind.plugins)
          for (final item in state[key]?.items ?? const <UpdateReminderItem>[])
            if (item.available?.call() ?? true) item.id: item,
        for (final item in result.items) item.id: item,
      }.values.toList(growable: false);
      state = {
        ...state,
        key: UpdateAvailability(
          items: items,
          checkedAt: DateTime.now(),
          complete: result.complete,
        ),
      };
      return (items: items, complete: result.complete);
    } catch (error, stack) {
      if (!ref.mounted || (_generations[key] ?? 0) != generation) {
        return (items: const <UpdateReminderItem>[], complete: false);
      }
      final cached = state[key];
      if (cached == null) rethrow;
      getLogger('UpdateAvailability')
          .warning('Unable to refresh updates', error, stack);
      state = {
        ...state,
        key: UpdateAvailability(
          items: cached.items,
          checkedAt: cached.checkedAt,
          complete: false,
        ),
      };
      return (items: cached.items, complete: false);
    } finally {
      if (ref.mounted && (_generations[key] ?? 0) == generation) {
        _pending.remove(key);
      }
    }
  }

  void invalidate(UpdateCheckKey key) {
    _generations[key] = (_generations[key] ?? 0) + 1;
    _pending.remove(key);
    state = Map.of(state)..remove(key);
  }
}
