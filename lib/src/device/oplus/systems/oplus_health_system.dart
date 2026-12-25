import 'dart:math';
import 'dart:typed_data';

import 'package:oronbox/src/device/core/system.dart';

import '../oplus_session_transport.dart';
import '../protocol/generated/fitness.pb.dart';
import '../protocol/generated/activity_file.pb.dart';
import '../protocol/generated/workout.pb.dart';
import '../protocol/oplus_fitness.dart';
import '../protocol/oplus_workout.dart';
import 'oplus_request_system.dart';

class OPlusHealthSystem extends System {
  OPlusRequestSystem get _requests => entity.system<OPlusRequestSystem>()!;
  OPlusSession? _receiving;
  bool _disposed = false;
  bool get disposed => _disposed;

  int get now => DateTime.now().millisecondsSinceEpoch ~/ 1000;
  Future<Uint8List> exchange(int service, int command, Uint8List bytes) {
    if (disposed) throw StateError('OWS disconnected');
    return _requests.exchange(service, command, bytes);
  }

  Future<Map<int, int>> timestamps() async {
    final times = TimeList.fromBuffer(await exchange(5, 229, Uint8List(0)));
    return {
      for (final item in times.items)
        if (timestampTypes.contains(item.dataType))
          item.dataType: item.timestamp,
    };
  }

  Future<FitnessResult> fetch(int type, int start) async {
    if (type == 5) return _workouts(start);
    if (type == 18) return _recovery(start);
    final records = <ActivityRecord>[];
    var cursor = 0;
    if (type == 14) start = max(start, now - 30 * 86400);
    while (true) {
      final page = FitnessPage.fromBuffer(
        await exchange(
          5,
          fitnessCommands[type]!,
          TimeRangeRequest(
            startTimestamp: start,
            endTimestamp: now,
          ).writeToBuffer(),
        ),
      );
      final result = decodeFitnessPage(type, page);
      var rows = result.records;
      if (type == 2 &&
          records.isNotEmpty &&
          rows.isNotEmpty &&
          rows.first.timestamp == records.last.timestamp &&
          HeartRateItem.fromBuffer(rows.first.item).type ==
              HeartRateItem.fromBuffer(records.last.item).type) {
        records.removeLast();
      }
      records.addAll(rows);
      cursor = max(cursor, result.cursor);
      if (!page.more || type == 14) break;
      if (page.endTime <= start)
        throw const FormatException('OWS pagination stalled');
      start = page.endTime;
    }
    return (records: records, cursor: cursor);
  }

  Future<FitnessResult> _workouts(int start) async {
    final records = <ActivityRecord>[];
    var cursor = 0;
    while (true) {
      final list = FileNameData.fromBuffer(
        await exchange(
          4,
          1,
          TimeRangeRequest(
            startTimestamp: start,
            endTimestamp: now,
            supportTlv: 2,
          ).writeToBuffer(),
        ),
      );
      for (var i = 0; i < list.fileName.length; i++) {
        final name = list.fileName[i];
        final type = list.fileName.length == list.fileType.length
            ? list.fileType[i]
            : 0;
        final session = await _requests.active();
        await session.openService(37);
        if (disposed) throw StateError('OWS disconnected');
        _receiving = session;
        try {
          final data = await session.fileReceiver.receive(
            name: name,
            request: () async {
              await exchange(4, 2, StringRequest(value: name).writeToBuffer());
            },
          );
          final workout = decodeOPlusWorkout(type, data);
          final report = workout.report;
          final zone = RegExp(r'^(?:GMT|UTC)?([+-])(\d\d):?(\d\d)$')
              .firstMatch(report.timeZone);
          final offset = zone == null
              ? null
              : (zone[1] == '-' ? -1 : 1) *
                    (int.parse(zone[2]!) * 60 + int.parse(zone[3]!));
          records.add(
            ActivityRecord(
              type: 5,
              timestamp: report.startTime,
              offsetMinutes: offset,
              item: workout.writeToBuffer(),
            ),
          );
          cursor = max(cursor, report.endTime);
        } finally {
          _receiving = null;
        }
      }
      if (!list.moreData) break;
      if (cursor <= start)
        throw const FormatException('OWS workout pagination stalled');
      start = cursor;
    }
    return (records: records, cursor: cursor);
  }

  Future<FitnessResult> _recovery(int start) async {
    final index = PacketIndexData.fromBuffer(
      await exchange(
        4,
        41,
        TimeRangeRequest(
          startTimestamp: start,
          endTimestamp: now,
        ).writeToBuffer(),
      ),
    );
    final records = <ActivityRecord>[];
    var next = index.startTimestamp;
    var cursor = 0;
    for (var i = 1; i <= index.packTotal; i++) {
      final page = RecoveryPage.fromBuffer(
        await exchange(
          4,
          42,
          PacketDataRequest(
            index: i,
            startTimestamp: next,
            sessionId: index.hasSessionId() ? index.sessionId : null,
          ).writeToBuffer(),
        ),
      );
      if (page.index != i)
        throw const FormatException('OWS recovery index mismatch');
      cursor = next;
      for (final r in page.data) {
        if (r.offset.length != r.heartRate.length || r.sportsStartTime == 0)
          throw const FormatException('Invalid OWS recovery');
        records.add(
          ActivityRecord(
            type: 18,
            timestamp: r.sportsStartTime,
            item: r.writeToBuffer(),
          ),
        );
        next = r.sportsEndTime;
      }
    }
    return (records: records, cursor: records.isEmpty ? 0 : cursor);
  }

  @override
  void onData(Uint8List data) {}
  @override
  Future<void> dispose() async {
    _disposed = true;
    await _receiving?.fileReceiver.cancel();
  }
}
