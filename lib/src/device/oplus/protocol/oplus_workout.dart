import 'dart:convert';
import 'dart:typed_data';

import 'generated/workout.pb.dart';

Workout decodeOPlusWorkout(int type, Uint8List bytes) {
  final workout = switch (type) {
    0 => _jsonWorkout(jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>),
    1 => _tlvWorkout(bytes),
    _ => throw UnsupportedError('OWS workout format $type'),
  };
  final report = workout.report;
  if (report.startTime <= 0 ||
      report.endTime < report.startTime ||
      !report.hasSportType())
    throw const FormatException('Invalid OWS workout');
  return workout;
}

Workout _jsonWorkout(Map<String, dynamic> json) {
  final samples = json.remove('detailData') as List? ?? [];
  final route = json.remove('gpsData') as List? ?? [];
  return Workout(
    report: SportRecordReport()
      ..mergeFromProto3Json(json, ignoreUnknownFields: true),
    samples: [
      for (final sample in samples)
        RealtimeDataItem()
          ..mergeFromProto3Json(sample, ignoreUnknownFields: true),
    ],
    route: [
      for (final point in route)
        GpsDataItem()..mergeFromProto3Json(point, ignoreUnknownFields: true),
    ],
  );
}

Workout _tlvWorkout(Uint8List bytes) {
  var pos = 0;
  Uint8List take(int n) {
    final start = pos;
    pos += n;
    if (pos > bytes.length)
      throw const FormatException('Truncated OWS workout');
    return Uint8List.sublistView(bytes, start, pos);
  }

  int length() => ByteData.sublistView(take(2)).getUint16(0, Endian.little);
  int varint() {
    var value = 0;
    for (var shift = 0; shift <= 28; shift += 7) {
      final byte = take(1).first;
      value |= (byte & 127) << shift;
      if (byte < 128) return value;
    }
    throw const FormatException('Invalid OWS workout length');
  }

  final workout = Workout(
    report: SportRecordReport.fromBuffer(take(length())),
    extra: take(length()),
  );
  final flags = take(2).last;
  for (final bit in [1, 2]) {
    if (flags & bit == 0) continue;
    final mask = varint();
    int frame;
    do {
      frame = varint();
      final data = take(frame >> 1);
      final item = bit == 1
          ? RealtimeDataItem.fromBuffer(data)
          : GpsDataItem.fromBuffer(data);
      for (var tag = 1; tag <= (bit == 1 ? 9 : 6); tag++) {
        if (mask & (1 << (tag - 1)) == 0) item.clearField(tag);
      }
      if (item is RealtimeDataItem) {
        workout.samples.add(item);
      } else {
        workout.route.add(item as GpsDataItem);
      }
    } while (frame & 1 != 0);
  }
  return workout;
}
