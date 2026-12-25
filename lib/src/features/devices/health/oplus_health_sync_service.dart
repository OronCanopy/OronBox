import 'package:oronbox/src/core/logging/logging_service.dart';
import 'package:oronbox/src/device/core/device_kind.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/activity_file.pb.dart';
import 'package:oronbox/src/device/oplus/protocol/oplus_fitness.dart';
import 'package:oronbox/src/device/oplus/systems/oplus_health_system.dart';

import 'health_models.dart';
import 'health_store.dart';

class OPlusHealthSyncService {
  OPlusHealthSyncService({
    required this.system,
    required this.deviceId,
    this.deviceCode,
  });
  final OPlusHealthSystem system;
  final String deviceId;
  final String? deviceCode;
  static final _log = getLogger('OPlusHealthSync');

  Future<HealthSyncResult> sync() async {
    final store = HealthStore();
    final progress = await store.activityCursor(deviceId);
    final batch = <ActivityRecord>[];
    final changed = <int>{};
    final failed = <int>[];
    final times = await system.timestamps();
    final types = [...fitnessCommands.keys, 5, 18];
    for (final type in types) {
      if (system.disposed) break;
      final start = progress['$type'] ?? 1760457600;
      final latest = times[type] ?? 0;
      if (latest > 0 && latest <= start) continue;
      try {
        final result = await system.fetch(type, start);
        if (result.records.isEmpty) continue;
        batch.addAll(result.records);
        changed.add(type);
        if (result.cursor > start) progress['$type'] = result.cursor;
      } catch (error) {
        failed.add(type);
        _log.warning('OWS type=$type failed: ${error.runtimeType}');
      }
    }
    if (failed.length == types.length || system.disposed && batch.isEmpty)
      throw StateError('OWS synchronization failed');
    final partial = failed.isNotEmpty || system.disposed;
    await store.saveActivityFiles(
      deviceId: deviceId,
      deviceCode: deviceCode,
      kind: DeviceKind.oplus,
      records: batch,
      cursor: progress,
      synced: system.disposed ? null : DateTime.now(),
    );
    _log.info('OWS sync records=${batch.length} types=$changed failed=$failed');
    final data = await store.overview(deviceId);
    return HealthSyncResult(
      data: data,
      updatedDaily: changed.any({1, 14, 33, 34, 36}.contains),
      updatedSamples: changed.any({1, 2, 4, 23, 28, 32, 20, 35}.contains),
      updatedSleep: changed.any({3, 21, 22, 31}.contains),
      updatedWorkouts: changed.contains(5) || changed.contains(18),
      warning: partial ? 'partial' : null,
    );
  }
}
