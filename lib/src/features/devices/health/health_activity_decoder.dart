import 'dart:typed_data';

import 'package:oronbox/src/device/core/health_raw_file.dart';
import 'package:oronbox/src/device/xiaomi/systems/health_system.dart';
import 'package:oronbox/src/features/devices/health/health_models.dart';
import 'package:oronbox/src/features/devices/health/xiaomi_health_sync_service.dart';

abstract interface class HealthActivityDecoder {
  DateTime? timestamp(String id);
  bool isWorkoutSummary(String id);
  HealthData decode(Iterable<HealthRawFile> files);
}

class XiaomiHealthActivityDecoder implements HealthActivityDecoder {
  const XiaomiHealthActivityDecoder();

  // The first four bytes of a Xiaomi activity ID are signed Unix seconds.
  @override
  DateTime? timestamp(String id) {
    if (id.length < 8) return null;
    try {
      final data = Uint8List(4);
      for (var i = 0; i < 4; i++) {
        data[i] = int.parse(id.substring(i * 2, i * 2 + 2), radix: 16);
      }
      final seconds = ByteData.sublistView(data).getInt32(0, Endian.little);
      return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
    } catch (_) {
      return null;
    }
  }

  @override
  bool isWorkoutSummary(String id) {
    if (id.length != 14 || int.tryParse(id, radix: 16) == null) return false;
    final flags = int.tryParse(id.substring(12), radix: 16);
    return flags != null && isXiaomiWorkoutSummaryFlags(flags);
  }

  @override
  HealthData decode(Iterable<HealthRawFile> files) {
    final parsed = XiaomiHealthSystem().parseActivityFilesForDebug(
      files.map(
        (file) => file is XiaomiActivityRawFile
            ? file
            : XiaomiActivityRawFile(id: file.id, data: file.data),
      ),
    );
    return XiaomiHealthSyncService.mapActivityFiles(parsed);
  }
}
