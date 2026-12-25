import 'dart:async';
import 'dart:typed_data';

import 'package:oronbox/src/core/logging/logging_service.dart';
import 'package:oronbox/src/device/core/entity.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/device/core/system.dart';
import 'package:protobuf/protobuf.dart' show InvalidProtocolBufferException;

import '../oplus_device_factory.dart';
import '../protocol/generated/accessory.pb.dart' as pb;
import '../protocol/generated/device_management.pb.dart' as dm;
import 'oplus_info_system.dart';

class OPlusSetupSystem extends System {
  static final _log = getLogger('OPlusSetup');
  StreamSubscription<OPlusMessage>? _messages;
  StreamSubscription<TransportDisconnected>? _disconnect;
  final _waiting = <(int, int), Completer<Uint8List>>{};
  bool _starting = false, _waitingForAccount = false, _syncing = false;
  int? setupState;
  String? _zone;
  int? _lastTime, _offset;
  bool _use24Hour = false;

  @override
  void attach(DeviceEntity entity) {
    super.attach(entity);
    _messages = (entity.transport as OPlusSessionTransport).messages.listen(
      _receive,
      onDone: dispose,
    );
    _disconnect = entity.on<TransportDisconnected>().listen((_) => dispose());
  }

  Future<void> _send(int service, int command, [Uint8List? bytes]) {
    if (_messages == null) throw StateError('OPlus setup closed');
    return (entity.transport as OPlusSessionTransport).sendMessage((
      service: service,
      command: command,
      payload: bytes ?? Uint8List(0),
    ));
  }

  Future<void> querySetup({
    required String zone,
    required bool use24Hour,
  }) async {
    _zone = zone;
    _use24Hour = use24Hour;
    _starting = true;
    try {
      await _send(11, 11);
    } catch (_) {
      _starting = false;
      rethrow;
    }
  }

  void _receive(OPlusMessage message) {
    if (_messages == null) return;
    final pending = _waiting[(message.service, message.command)];
    if (pending != null && !pending.isCompleted) {
      pending.complete(message.payload);
      return;
    }
    try {
      if (message.service == 1 &&
          message.command == 135 &&
          message.payload.isEmpty &&
          _zone?.isNotEmpty == true) {
        _run(
          _send(
            1,
            135,
            dm.ZoneOffsets(city: [_localZone(_zone!)]).writeToBuffer(),
          ),
        );
        return;
      }
      if (message.service != 11 ||
          (message.command != 11 && message.command != 12)) {
        return;
      }
      setupState = pb.SetupState.fromBuffer(message.payload).result;
      final start = _starting && message.command == 11 && setupState == 0;
      _starting = false;
      if (start) {
        _waitingForAccount = false;
        _run(
          _send(11, 7, pb.StartSetting(start: 1, result: 2).writeToBuffer()),
        );
      } else if (setupState == 10) {
        _waitingForAccount = true;
      } else if (_waitingForAccount &&
          setupState == 11 &&
          message.command == 12 &&
          _zone != null) {
        _waitingForAccount = false;
        _run(_capabilities());
      }
    } on InvalidProtocolBufferException {
      return;
    }
  }

  void _run(Future<void> task) {
    unawaited(
      task.catchError((Object e) {
        _log.fine('Setup request failed: ${e.runtimeType}');
      }),
    );
  }

  Future<Uint8List> _exchange(
    int service,
    int command, [
    Uint8List? payload,
  ]) async {
    if (_messages == null) throw StateError('OPlus setup closed');
    final key = (service, command);
    if (_waiting.containsKey(key)) throw StateError('OPlus setup busy');
    final reply = _waiting[key] = Completer<Uint8List>();
    try {
      await Future.wait<void>([
        reply.future.then<void>((_) {}),
        _send(service, command, payload),
      ], eagerError: true).timeout(const Duration(seconds: 10));
      if (_messages == null) throw StateError('OPlus setup closed');
      return await reply.future;
    } finally {
      _waiting.remove(key);
    }
  }

  Future<void> _capabilities() async {
    if (_syncing) return;
    _syncing = true;
    try {
      final hand = pb.SetupState.fromBuffer(await _exchange(11, 1));
      if (hand.result != 100000 || setupState != 11) return;
      final begin = pb.CapabilitySync(
        endResult: 13,
        endAccept: 12,
        startResult: 10,
        startAccept: 11,
        moreData: 9,
        hasMore: true,
      );
      await _exchange(11, 2, begin.writeToBuffer());
      await syncTime(zone: _zone!, use24Hour: _use24Hour);
      if (setupState != 11) return;
      final end = pb.CapabilitySync(
        endResult: 11,
        startResult: 12,
        startAccept: 10,
        moreData: 9,
        hasMore: true,
      ).writeToBuffer();
      await _exchange(11, 3, end);
      if (setupState == 11) await _exchange(11, 9, end);
    } finally {
      _syncing = false;
    }
  }

  Future<void>? _clock;
  Future<void> syncTime({required String zone, required bool use24Hour}) =>
      _clock ??= _syncClock(zone, use24Hour).whenComplete(() => _clock = null);

  Future<void> _syncClock(String zone, bool use24Hour) async {
    _zone = zone;
    final time = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    Uint8List preference(dm.TimeProfile p) =>
        dm.TimePreference(command: 4, profile: p).writeToBuffer();
    final gmt = dm.GmtRequest(time: time, oldTime: _lastTime);
    final reply = dm.GmtResponse.fromBuffer(
      await _exchange(1, 5, preference(dm.TimeProfile(gmt: gmt))),
    );
    if (!reply.hasTime() || reply.time != time || reply.type > 1) {
      throw const FormatException('Invalid OPlus time response');
    }
    // A large correction requires a health-data sync before the clock can change.
    if (reply.type == 1 &&
        (!reply.hasOldTime() || (reply.oldTime - time).abs() >= 10)) {
      throw StateError('OPlus time adjustment pending health sync');
    }
    final now = DateTime.now();
    final offset = now.timeZoneOffset.inMinutes;
    final system = dm.SystemTime(
      time: now.millisecondsSinceEpoch ~/ 1000,
      oldTime: time,
      offsetMinutes: offset,
      previousMinutes: _offset,
      type: 1,
      zone: zone,
    );
    final confirmed = dm.SystemTime.fromBuffer(
      await _exchange(1, 5, preference(dm.TimeProfile(system: system))),
    );
    if (confirmed.time != system.time ||
        confirmed.offsetMinutes != offset ||
        confirmed.type != system.type) {
      throw const FormatException('OPlus clock update rejected');
    }
    _lastTime = time;
    _offset = offset;
    await _send(
      1,
      4,
      dm.TimeDisplay(clock: use24Hour ? 2 : 1, date: 4).writeToBuffer(),
    );
  }

  static dm.ZoneOffset _localZone(String id) {
    final now = DateTime.now();
    final result = dm.ZoneOffset(
      zone: id,
      offsetSeconds: now.timeZoneOffset.inSeconds,
    );
    var previous = now;
    for (var day = 1; day <= 740; day += 7) {
      final next = now.add(Duration(days: day));
      if (next.timeZoneOffset != previous.timeZoneOffset) {
        var low = previous.millisecondsSinceEpoch ~/ 1000;
        var high = next.millisecondsSinceEpoch ~/ 1000;
        while (high - low > 1) {
          final mid = (low + high) ~/ 2;
          if (DateTime.fromMillisecondsSinceEpoch(mid * 1000).timeZoneOffset ==
              previous.timeZoneOffset) {
            low = mid;
          } else {
            high = mid;
          }
        }
        if (result.hasTransition()) {
          result.transitionEnd = high;
          break;
        }
        result.transition = high;
        result.transitionOffset =
            (next.timeZoneOffset - previous.timeZoneOffset).inSeconds;
      }
      previous = next;
    }
    return result;
  }

  @override
  void onData(Uint8List data) {}

  @override
  Future<void> dispose() async {
    final subscription = _messages;
    _messages = null;
    for (final reply in _waiting.values) {
      if (!reply.isCompleted) {
        reply.completeError(StateError('OPlus setup closed'));
      }
    }
    _waiting.clear();
    await subscription?.cancel();
    await _disconnect?.cancel();
  }
}
