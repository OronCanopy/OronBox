import 'generated/activity_file.pb.dart';
import 'generated/fitness.pb.dart';

const fitnessCommands = <int, int>{
  1: 10,
  2: 12,
  3: 14,
  4: 85,
  23: 87,
  34: 218,
  14: 53,
  32: 198,
  33: 199,
  20: 97,
  21: 99,
  22: 101,
  31: 164,
  28: 121,
  29: 123,
  35: 236,
  36: 237,
  13: 47,
  19: 83,
  10: 249,
};

const timestampTypes = {
  1,
  2,
  3,
  4,
  5,
  6,
  8,
  9,
  10,
  12,
  13,
  15,
  16,
  17,
  18,
  19,
  20,
  22,
  23,
  24,
  25,
  26,
  28,
  31,
  32,
};

typedef FitnessResult = ({List<ActivityRecord> records, int cursor});

FitnessResult decodeFitnessPage(int type, FitnessPage page) {
  final start = page.startTime;
  final minute = start ~/ 60 * 60;
  final records = <ActivityRecord>[];
  var cursor = page.endTime;
  for (final item in page.data) {
    final int timestamp;
    switch (type) {
      case 1:
        final offset = ActivityItem.fromBuffer(item).timeOffset * 60;
        timestamp = minute + offset;
        cursor = start + offset;
      case 2:
        timestamp = start + HeartRateItem.fromBuffer(item).timeOffset;
        cursor = timestamp;
      case 3:
        timestamp = minute + SleepDataItemV2.fromBuffer(item).timeOffset * 60;
      case 4:
      case 23:
        final v = Spo2ItemDataV2.fromBuffer(item);
        if (v.typeSecondOffset.length != v.spo2Rd.length)
          throw const FormatException('Mismatched OWS SpO2 arrays');
        final base = start + v.minuteOffset * 60;
        for (var i = 0; i < v.spo2Rd.length; i++) {
          final code = v.typeSecondOffset[i];
          records.add(
            ActivityRecord(
              type: type,
              timestamp: base + (code >> 2),
              item: [code & 3, v.spo2Rd[i]],
            ),
          );
        }
        continue;
      case 34:
        timestamp = SportStatDataV2.fromBuffer(item).timestamp;
      case 14:
        timestamp = HeartRateStat.fromBuffer(item).timestamp;
        cursor = timestamp;
      case 32:
        timestamp =
            start +
            PhysicalMentalHealthDataItem.fromBuffer(item).minuteOffset * 60;
      case 33:
        timestamp = PhysicalMentalHealthIndexDataItme.fromBuffer(item)
            .dayStartTime;
      case 20:
        timestamp =
            start + BreatheRateDetailData.fromBuffer(item).minuteOffset * 60;
        cursor = timestamp;
      case 21:
        timestamp = SleepStatisticsItemDataV2.fromBuffer(item).dateTime;
      case 22:
        timestamp =
            minute + SensorOsaItemDataV2.fromBuffer(item).timeOffset * 60;
      case 31:
        timestamp = SleepRRIntervalItem.fromBuffer(item).timeStamp;
        cursor = timestamp;
      case 28:
        timestamp =
            start + WristTemperatureRecord.fromBuffer(item).minuteOffset * 60;
        cursor = timestamp + 60;
      case 29:
        timestamp = WristTemperatureIndex.fromBuffer(item).timeStamp;
        cursor = timestamp;
      case 35:
        timestamp = SunlightItem.fromBuffer(item).timestamp;
      case 36:
        timestamp = SunlightStat.fromBuffer(item).timestamp;
      case 13:
        final event = HeartRateContent.fromBuffer(item);
        timestamp = event.startTime;
        cursor = event.endTime;
      case 19:
        final event = Spo2Content.fromBuffer(item);
        timestamp = event.startTime;
        cursor = event.endTime;
      case 10:
        final event = RelaxItemV2.fromBuffer(item);
        timestamp = event.startTime;
        cursor = timestamp + event.duration;
      default:
        throw UnsupportedError('OWS fitness type $type');
    }
    if (timestamp <= 0) throw const FormatException('Missing OWS record time');
    records.add(ActivityRecord(type: type, timestamp: timestamp, item: item));
  }
  return (records: records, cursor: records.isEmpty ? 0 : cursor);
}
