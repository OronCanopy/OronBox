import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/fitness.pb.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/activity_file.pb.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/workout.pb.dart';
import 'package:oronbox/src/device/oplus/protocol/oplus_activity_file.dart';
import 'package:oronbox/src/device/oplus/protocol/oplus_fitness.dart';
import 'package:oronbox/src/device/oplus/protocol/oplus_workout.dart';
import 'package:oronbox/src/device/oplus/systems/oplus_health_system.dart';

class _Watch extends OPlusHealthSystem {
  final starts = <int>[];
  @override
  Future<Uint8List> exchange(int service, int command, Uint8List bytes) async {
    expect((service, command), (5, 12));
    final start = TimeRangeRequest.fromBuffer(bytes).startTimestamp;
    starts.add(start);
    return FitnessPage(
      more: starts.length == 1,
      startTime: start,
      endTime: start + 10,
      data: [
        HeartRateItem(timeOffset: 0, heartRate: 65).writeToBuffer(),
        HeartRateItem(timeOffset: 10, heartRate: 66).writeToBuffer(),
      ],
    ).writeToBuffer();
  }
}

void main() {
  test(
    'HR pages resume at previous end and share the boundary sample',
    () async {
      final watch = _Watch();
      final result = await watch.fetch(2, 1760457600);
      expect(watch.starts, [1760457600, 1760457610]);
      expect(result.records.map((r) => r.timestamp), [
        1760457600,
        1760457610,
        1760457620,
      ]);
      expect(result.cursor, 1760457620);
    },
  );
  test(
    'activity offsets use minute floor but progress retains start seconds',
    () {
      final result = decodeFitnessPage(
        1,
        FitnessPage(
          startTime: 1760457615,
          endTime: 1760460000,
          data: [ActivityItem(timeOffset: 1, minuteStep: 0).writeToBuffer()],
        ),
      );
      expect(result.records.single.timestamp, 1760457660);
      expect(result.cursor, 1760457675);
      expect(
        ActivityItem.fromBuffer(result.records.single.item).hasMinuteStep(),
        isTrue,
      );
    },
  );
  test('the same instant belongs to different civil days across offsets', () {
    final record = ActivityRecord(
      type: 2,
      timestamp: DateTime.utc(2026, 1, 1, 17).millisecondsSinceEpoch ~/ 1000,
      item: [],
      offsetMinutes: 480,
    );
    final east = OPlusActivityFile.idFor(record);
    record.offsetMinutes = -300;
    final west = OPlusActivityFile.idFor(record);
    expect(east.endsWith('200100'), isTrue);
    expect(west.endsWith('ec0100'), isTrue);
    expect(east.substring(0, 8), isNot(west.substring(0, 8)));
  });
  test('short last frame recoverable, complete damaged frame rejected', () {
    const id = '00000000200100';
    final segment = ActivitySegment(
      records: [
        ActivityRecord(type: 1, timestamp: 100, item: [8, 1]),
      ],
    );
    final first = OPlusActivityFile.encode(id, segment, first: true);
    final next = OPlusActivityFile.encode(id, segment, first: false);
    final file = Uint8List.fromList([...first, ...next, ...next.take(6)]);
    expect(
      OPlusActivityFile.scan(id, file, allowShortTail: true),
      first.length + next.length,
    );
    file[12] ^= 1;
    expect(
      () => OPlusActivityFile.scan(id, file, allowShortTail: true),
      throwsFormatException,
    );
  });
  test('JSON and bitmap TLV workouts retain report and sample time', () {
    final json = utf8.encode(
      '{"sportType":2,"startTime":100,"endTime":200,"detailData":[{"timeStamp":110,"heartRate":95}]}',
    );
    final report = SportRecordReport(
      sportType: 2,
      startTime: 100,
      endTime: 200,
    ).writeToBuffer();
    final sample = RealtimeDataItem(
      timeStamp: 110,
      heartRate: 95,
    ).writeToBuffer();
    final tlv = Uint8List.fromList([
      report.length,
      0,
      ...report,
      0,
      0,
      0,
      1,
      5,
      sample.length << 1,
      ...sample,
    ]);
    for (final workout in [
      decodeOPlusWorkout(0, json),
      decodeOPlusWorkout(1, tlv),
    ]) {
      expect(workout.report.startTime, 100);
      expect(workout.samples.single.heartRate, 95);
      expect(workout.samples.single.timeStamp, 110);
    }
  });
}
