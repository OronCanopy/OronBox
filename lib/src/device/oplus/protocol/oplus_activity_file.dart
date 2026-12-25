import 'package:archive/archive.dart' show getCrc32;
import 'package:flutter/foundation.dart';

import 'generated/activity_file.pb.dart';

class OPlusActivityFile {
  static String idFor(ActivityRecord item) {
    final instant = DateTime.fromMillisecondsSinceEpoch(
      item.timestamp * 1000,
      isUtc: true,
    );
    final fixed = item.hasOffsetMinutes();
    final date = fixed
        ? instant.add(Duration(minutes: item.offsetMinutes))
        : instant.toLocal();
    final midnight = fixed
        ? DateTime.utc(
            date.year,
            date.month,
            date.day,
          ).subtract(Duration(minutes: item.offsetMinutes))
        : DateTime(date.year, date.month, date.day);
    final offset = fixed
        ? item.offsetMinutes
        : midnight.timeZoneOffset.inMinutes;
    final header = ByteData(7)
      ..setUint32(0, midnight.millisecondsSinceEpoch ~/ 1000, Endian.little)
      ..setInt8(4, offset ~/ 15)
      ..setUint8(5, 1);
    return header.buffer
        .asUint8List()
        .map((v) => v.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  static Uint8List _header(String id) {
    if (!RegExp(r'^[0-9a-f]{10}0100$').hasMatch(id))
      throw const FormatException('Invalid OWS activity ID');
    return Uint8List.fromList([
      for (var i = 0; i < 14; i += 2)
        int.parse(id.substring(i, i + 2), radix: 16),
    ]);
  }

  static Uint8List encode(
    String id,
    ActivitySegment segment, {
    required bool first,
  }) {
    final payload = segment.writeToBuffer();
    final offset = first ? 7 : 0;
    final result = Uint8List(offset + 8 + payload.length);
    if (first) result.setAll(0, _header(id));
    final bytes = ByteData.sublistView(result)
      ..setUint32(offset, payload.length, Endian.little);
    result.setAll(offset + 4, payload);
    bytes.setUint32(
      result.length - 4,
      getCrc32(Uint8List.sublistView(result, 0, result.length - 4)),
      Endian.little,
    );
    return result;
  }

  // A short final write can be trimmed. Never skip a frame with a bad CRC.
  static int scan(
    String id,
    Uint8List data, {
    void Function(ActivitySegment)? onSegment,
    bool allowShortTail = false,
  }) {
    if (data.length < 7 ||
        !listEquals(_header(id), Uint8List.sublistView(data, 0, 7)))
      throw const FormatException('OWS header mismatch');
    final bytes = ByteData.sublistView(data);
    var pos = 7;
    while (pos + 8 <= data.length) {
      final end = pos + 4 + bytes.getUint32(pos, Endian.little);
      if (end + 4 > data.length) break;
      if (getCrc32(Uint8List.sublistView(data, pos == 7 ? 0 : pos, end)) !=
          bytes.getUint32(end, Endian.little))
        throw const FormatException('OWS activity checksum mismatch');
      if (onSegment != null)
        onSegment(
          ActivitySegment.fromBuffer(Uint8List.sublistView(data, pos + 4, end)),
        );
      pos = end + 4;
    }
    if (!allowShortTail && (pos != data.length || pos == 7))
      throw const FormatException('Incomplete OWS activity file');
    return pos;
  }
}
