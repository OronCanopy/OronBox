import 'package:oronbox/src/device/core/health_raw_file.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/activity_file.pb.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/fitness.pb.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/workout.pb.dart';
import 'package:oronbox/src/device/oplus/protocol/oplus_activity_file.dart';

import 'health_activity_decoder.dart';
import 'health_activity_index.dart';
import 'health_models.dart';

DateTime _time(int seconds) =>
    DateTime.fromMillisecondsSinceEpoch(seconds * 1000);

class OPlusActivityDecoder implements HealthActivityDecoder {
  const OPlusActivityDecoder();
  @override
  DateTime? timestamp(String id) => HealthActivityFile(id, '', 0).timestamp;
  @override
  bool isWorkoutSummary(String id) => true;

  @override
  HealthData decode(Iterable<HealthRawFile> files) {
    final samples = <HealthSample>[];
    final activity = <HealthActivitySample>[];
    final days = <DateTime, SportStatDataV2>{};
    final resting = <DateTime, int>{};
    final sleep = <int, int>{};
    final stats = <int, SleepStatisticsItemDataV2>{};
    final workouts = <int, Workout>{};
    final recovery = <int, RecoveryHeartRate>{};
    final events = <HealthAbnormalHealthRecord>[];
    final oxygen = <int, List<int>>{};
    void add(int time, HealthMetric metric, num value) {
      final sample = HealthSample(
        timestamp: _time(time),
        metric: metric,
        value: value.toDouble(),
      );
      if (sample.isUsable) samples.add(sample);
    }

    for (final file in files) {
      final midnight = timestamp(file.id)!;
      final offset =
          int.parse(file.id.substring(8, 10), radix: 16).toSigned(8) * 15;
      final local = midnight.add(Duration(minutes: offset));
      final date = DateTime(local.year, local.month, local.day);
      void read(ActivityRecord record) {
        final t = record.timestamp;
        final bytes = record.item;
        switch (record.type) {
          case 1:
            final v = ActivityItem.fromBuffer(bytes);
            activity.add(
              HealthActivitySample(
                timestamp: _time(t),
                steps: v.hasMinuteStep() ? v.minuteStep : null,
                distanceMeters: v.hasMinuteDistance() ? v.minuteDistance : null,
                caloriesDelta: v.hasMinuteCalorie() ? v.minuteCalorie : null,
              ),
            );
          case 2:
            add(
              t,
              HealthMetric.heartRate,
              HeartRateItem.fromBuffer(bytes).heartRate,
            );
          case 3:
            sleep[t] = SleepDataItemV2.fromBuffer(bytes).state;
          case 4:
          case 23:
            final value = bytes[1] >> 3;
            if (value == 0) break;
            if (bytes.first == 0) {
              (oxygen[t ~/ 60] ??= []).add(value + 69);
            } else {
              add(t, HealthMetric.bloodOxygen, value + 69);
            }
          case 34:
            days[date] = SportStatDataV2.fromBuffer(bytes);
          case 14:
            final value = HeartRateStat.fromBuffer(bytes).restHeartRate;
            if (value > 0) {
              resting[date] = value;
              add(t, HealthMetric.restingHeartRate, value);
            }
          case 32:
            final v = PhysicalMentalHealthDataItem.fromBuffer(bytes);
            add(t, HealthMetric.hrv, v.hrv);
            add(t, HealthMetric.stress, v.stressValue);
          case 20:
            add(
              t,
              HealthMetric.respiration,
              BreatheRateDetailData.fromBuffer(bytes).breatheData >> 2,
            );
          case 21:
            final v = SleepStatisticsItemDataV2.fromBuffer(bytes);
            stats[v.sleepBedTime] = v;
          case 28:
            final v = WristTemperatureRecord.fromBuffer(bytes);
            add(
              t,
              HealthMetric.wristTemperature,
              ((v.value >> 3) & 8191) / 100,
            );
          case 36:
            final v = SunlightStat.fromBuffer(bytes);
            if (v.totalSunlightDuration > 0 || v.isValidSunshine == 1)
              add(t, HealthMetric.sunlight, v.totalSunlightDuration);
          case 13:
            final v = HeartRateContent.fromBuffer(bytes);
            if (v.heartRateAlarmType != 1 && v.heartRateAlarmType != 2) break;
            final low = v.heartRateAlarmType == 1;
            events.add(
              HealthAbnormalHealthRecord(
                timestamp: _time(t),
                startedAt: _time(t),
                endedAt: v.hasEndTime() ? _time(v.endTime) : null,
                kind: low
                    ? HealthAbnormalHealthKind.lowHeartRate
                    : HealthAbnormalHealthKind.highHeartRate,
                value: low
                    ? (v.hasHeartRateLowest() ? v.heartRateLowest : null)
                    : (v.hasHeartRateHighest() ? v.heartRateHighest : null),
              ),
            );
          case 19:
            final v = Spo2Content.fromBuffer(bytes);
            events.add(
              HealthAbnormalHealthRecord(
                timestamp: _time(t),
                startedAt: _time(t),
                endedAt: v.hasEndTime() ? _time(v.endTime) : null,
                kind: HealthAbnormalHealthKind.lowBloodOxygen,
                value: v.hasSpo2ValueLowest() ? v.spo2ValueLowest : null,
              ),
            );
          case 5:
            workouts[t] = Workout.fromBuffer(bytes);
          case 18:
            recovery[t] = RecoveryHeartRate.fromBuffer(bytes);
        }
      }

      OPlusActivityFile.scan(
        file.id,
        file.data,
        allowShortTail: true,
        onSegment: (segment) => segment.records.forEach(read),
      );
    }
    for (final entry in oxygen.entries) {
      final values = entry.value..sort();
      add(
        entry.key * 60,
        HealthMetric.bloodOxygen,
        values[((values.length - 1) * 0.95).floor()],
      );
    }
    final metrics = samples.map((s) => s.metric).toSet();
    return HealthData(
      daily: [
        for (final date in {...days.keys, ...resting.keys})
          _daily(date, days[date], resting[date]),
      ],
      activitySamples: activity,
      samples: samples,
      abnormalHealthRecords: events,
      sleep: _sleep(sleep, stats),
      workouts: [
        for (final entry in workouts.entries)
          _workout(entry.value, recovery[entry.key]),
      ],
      capabilities: HealthCapabilities(
        heartRate: metrics.contains(HealthMetric.heartRate),
        bloodOxygen: metrics.contains(HealthMetric.bloodOxygen),
        stress: metrics.contains(HealthMetric.stress),
        sleep: sleep.isNotEmpty,
        workouts: workouts.isNotEmpty,
      ),
    );
  }

  HealthDailySummary _daily(
    DateTime date,
    SportStatDataV2? v,
    int? resting,
  ) => HealthDailySummary(
    date: date,
    steps: v != null && v.hasTotalStep() ? v.totalStep : null,
    activeCalories: v != null && v.hasTotalCalorie() ? v.totalCalorie : null,
    distanceMeters: v != null && v.hasTotalDistance() ? v.totalDistance : null,
    restingHeartRate: resting,
    floorsClimbed: v != null && v.hasTotalFloor() ? v.totalFloor : null,
  );

  List<HealthSleepSummary> _sleep(
    Map<int, int> minutes,
    Map<int, SleepStatisticsItemDataV2> stats,
  ) {
    final result = <HealthSleepSummary>[];
    var stages = <HealthSleepStageSegment>[];
    void finish() {
      if (stages.isEmpty) return;
      final start = stages.first.startedAt;
      final end = stages.last.endedAt;
      final stat = stats[start.millisecondsSinceEpoch ~/ 1000];
      int duration(HealthSleepStageKind kind) => stages
          .where((s) => s.kind == kind)
          .fold(0, (n, s) => n + s.endedAt.difference(s.startedAt).inSeconds);
      final awake = duration(HealthSleepStageKind.awake);
      result.add(
        HealthSleepSummary(
          startedAt: start,
          endedAt: end,
          durationSeconds: end.difference(start).inSeconds - awake,
          quality: stat != null && stat.hasSleepScore()
              ? stat.sleepScore
              : null,
          averageBloodOxygen: stat != null && stat.avgSleepSpo2 > 0
              ? stat.avgSleepSpo2
              : null,
          awakeDurationSeconds: awake,
          lightSleepDurationSeconds: duration(HealthSleepStageKind.light),
          deepSleepDurationSeconds: duration(HealthSleepStageKind.deep),
          remSleepDurationSeconds: duration(HealthSleepStageKind.rem),
          stages: stages,
        ),
      );
      stages = [];
    }

    for (final t in minutes.keys.toList()..sort()) {
      final kind = switch (minutes[t]! & 7) {
        1 => HealthSleepStageKind.light,
        2 => HealthSleepStageKind.deep,
        3 => HealthSleepStageKind.rem,
        4 => HealthSleepStageKind.awake,
        _ => null,
      };
      if (kind == null) {
        finish();
        continue;
      }
      final time = _time(t);
      if (stages.isNotEmpty && stages.last.endedAt != time) finish();
      final start = stages.lastOrNull?.kind == kind
          ? stages.removeLast().startedAt
          : time;
      stages.add(
        HealthSleepStageSegment(
          startedAt: start,
          endedAt: _time(t + 60),
          kind: kind,
        ),
      );
    }
    finish();
    return result;
  }

  HealthWorkoutSummary _workout(Workout workout, RecoveryHeartRate? recovery) {
    final v = workout.report;
    final type = switch (v.sportType) {
      1 || 41 => 2,
      2 || 40 || 13 || 15 || 17 || 44 => 1,
      3 => 6,
      5 || 36 => 4,
      7 => 9,
      809 => 10,
      10 || 14 || 16 || 18 || 43 => 3,
      32 => 11,
      33 => 13,
      34 => 7,
      909 => 5,
      _ => 10000 + v.sportType,
    };
    return HealthWorkoutSummary(
      startedAt: _time(v.startTime),
      endedAt: _time(v.endTime),
      activityType: type,
      distanceMeters: v.hasTotalDistance() ? v.totalDistance : null,
      calories: v.hasTotalCalories() ? v.totalCalories : null,
      averageHeartRate: v.avgHeartRate > 0 ? v.avgHeartRate : null,
      totalDurationSeconds: v.hasTotalTime() ? v.totalTime : null,
      totalSteps: v.hasTotalSteps() ? v.totalSteps : null,
      samples: [
        for (final s in workout.samples)
          if (s.hasTimeStamp())
            HealthWorkoutSample(
              timestamp: _time(s.timeStamp),
              heartRate: s.heartRate > 0 ? s.heartRate : null,
              cadence: s.hasFrequency() ? s.frequency : null,
              distanceMeters: s.hasDistance() ? s.distance : null,
            ),
      ],
      route: [
        for (final p in workout.route)
          if (p.hasTimeStamp() && p.hasLatitude() && p.hasLongitude())
            HealthWorkoutRoutePoint(
              timestamp: _time(p.timeStamp),
              latitude: p.latitude,
              longitude: p.longitude,
            ),
      ],
      recovery: recovery == null
          ? null
          : HealthWorkoutHeartRateRecovery(
              startedAt: _time(recovery.startTime),
              heartRates: recovery.heartRate,
            ),
    );
  }
}
