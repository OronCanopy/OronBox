import 'dart:async';
import 'dart:math' as math;

import 'package:oronbox/src/device/core/event_bus.dart';

/// Owns one reconnect job. Its cancellation token is independent of the
/// transport generations advanced by each connection attempt.
class PassiveReconnect {
  PassiveReconnect({this._delay, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final Future<void> Function(Duration)? _delay;
  final DateTime Function() _now;
  int _generation = 0;
  bool _active = false;
  Timer? _timer;
  Completer<void>? _waiting;
  bool get isActive => _active;

  void cancel() {
    ++_generation;
    _active = false;
    _timer?.cancel();
    _timer = null;
    final waiting = _waiting;
    if (waiting != null && !waiting.isCompleted) waiting.complete();
    _waiting = null;
  }

  Future<void> _wait(Duration duration) async {
    if (_delay case final delay?) {
      await delay(duration);
      return;
    }
    final waiting = Completer<void>();
    _waiting = waiting;
    _timer = Timer(duration, () {
      if (!waiting.isCompleted) waiting.complete();
    });
    await waiting.future;
    if (identical(_waiting, waiting)) {
      _waiting = null;
      _timer = null;
    }
  }

  Future<void> run({
    required bool isSpp,
    required Future<bool> Function() connect,
    required void Function(
      PassiveReconnectPhase phase,
      int attempt,
      Duration delay,
    )
    onStatus,
    required void Function(Object error, StackTrace stack, int attempt) onError,
  }) async {
    if (_active) return;
    final generation = ++_generation;
    final start = _now();
    _active = true;
    var attempt = 1;
    try {
      while (generation == _generation &&
          _now().difference(start) < const Duration(minutes: 10) &&
          (!isSpp || attempt <= 13)) {
        final delay = isSpp
            ? attempt <= 3
                  ? Duration(seconds: 2 * (1 << (attempt - 1)))
                  : attempt <= 12
                  ? const Duration(seconds: 60)
                  : const Duration(seconds: 300)
            : Duration(
                seconds: math.min(2 * (1 << math.min(attempt - 1, 7)), 256),
              );
        final remaining =
            const Duration(minutes: 10) - _now().difference(start);
        await _wait(delay < remaining ? delay : remaining);
        if (generation != _generation) return;
        if (_now().difference(start) >= const Duration(minutes: 10)) break;
        onStatus(PassiveReconnectPhase.attempt, attempt, delay);
        try {
          final connected = await connect();
          if (generation != _generation) return;
          if (connected) {
            onStatus(PassiveReconnectPhase.success, attempt, delay);
            return;
          }
        } catch (error, stack) {
          if (generation != _generation) return;
          onError(error, stack, attempt);
        }
        ++attempt;
      }
      if (generation == _generation) {
        onStatus(PassiveReconnectPhase.failed, attempt - 1, Duration.zero);
      }
    } finally {
      if (generation == _generation) _active = false;
    }
  }
}
