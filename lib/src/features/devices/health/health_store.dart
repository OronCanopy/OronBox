import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/core/storage/app_data_directory.dart';

import 'package:oronbox/src/device/core/device_kind.dart';
import 'package:oronbox/src/device/core/health_raw_file.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_session_store.dart';
import 'package:oronbox/src/features/devices/health/health_activity_decoder.dart';
import 'package:oronbox/src/features/devices/health/health_models.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/activity_file.pb.dart';
import 'package:oronbox/src/device/oplus/protocol/oplus_activity_file.dart';

import 'oplus_activity_decoder.dart';
import 'health_activity_index.dart';
import 'health_activity_archive.dart';
export 'health_activity_index.dart'
    show DeviceActivityFiles, HealthActivityFile;

/// Incremental persistence for health summaries and activity files.
class HealthStore {
  static bool _maintenance = false;

  static String? _maintenanceOwner;
  static bool _externallyPaused = false;
  static bool get maintenanceRequested =>
      _maintenance || _maintenanceOwner != null;

  static Future<void> pauseForOwner(
    String owner,
    Future<void> Function() drain,
  ) async {
    if (_maintenanceOwner != null) {
      if (!_externallyPaused) {
        throw StateError('Health data maintenance is active');
      }
      _maintenanceOwner = owner;
      return;
    }
    _maintenanceOwner = owner;
    try {
      await drain();
      _externallyPaused = true;
    } catch (_) {
      _maintenanceOwner = null;
      rethrow;
    }
  }

  static void resumeForOwner(String owner) {
    if (_maintenanceOwner != owner) return;
    if (_externallyPaused) {
      clearCache();
      healthDataRevision.value++;
    }
    _externallyPaused = false;
    _maintenanceOwner = null;
  }

  static Future<T> maintenance<T>(Future<T> Function() action) async {
    if (_maintenance) throw StateError('Health data maintenance is active');
    _maintenance = true;
    try {
      return await action();
    } finally {
      _maintenance = false;
    }
  }

  static const _keyPrefix = 'health_data_v6_';
  static const _migrationKey =
      'migration.health_storage.v7_drop_legacy_files_once';
  static const _maxDailyRecords = 90;
  static const _maxActivitySampleRecords = 30 * 24 * 12;
  static const _maxSleepRecords = 90;
  static const _maxWorkoutRecords = 90;
  static const _maxAbnormalHealthRecords = 90;

  static final _memoryCache = <String, HealthData>{};
  static final _decodedThrough = <String, DateTime>{};
  static final _decoding = <String, Future<void>>{};
  static final _latestWorkouts = <String, Future<HealthWorkoutSummary?>>{};

  static HealthData? getCached(String deviceId) => _memoryCache[deviceId];

  static void clearCache() {
    _validated.clear();
    _memoryCache.clear();
    _decodedThrough.clear();
    _decoding.clear();
    _latestWorkouts.clear();
  }

  final _prefs = SharedPrefsService.instance;

  static Future<void> deleteLegacyDatabaseFiles() async {
    final dir =
        activityStorageForTesting ?? await openAppDataDirectory('health');
    final allFiles = await dir.files(includeTemporary: true);
    for (final f in allFiles) {
      if (f.path.contains('health.sqlite') ||
          f.path.contains('.db') ||
          f.path.contains('drift')) {
        await dir.remove(f.path);
      }
    }
  }

  Future<void> resetForStorageMigration() async {
    if (!_prefs.isInitialized || (_prefs.getBool(_migrationKey) ?? false)) {
      return;
    }
    await deleteLegacyDatabaseFiles();

    for (final key
        in _prefs.keys
            .where(
              (key) =>
                  key.startsWith(_keyPrefix) ||
                  key.startsWith('health_data_v1_') ||
                  key.startsWith('health_data_v2_') ||
                  key.startsWith('health_data_v3_') ||
                  key.startsWith('health_data_v4_') ||
                  key.startsWith('health_data_v5_') ||
                  key == 'xiaomi_health_debug_snapshots_v1',
            )
            .toList()) {
      await _prefs.remove(key);
    }
    await _prefs.remove('xiaomi.health.debug_mode');
    await _prefs.setBool(_migrationKey, true);
    clearCache();
  }

  Future<void> markStorageMigrationComplete() async {
    if (!_prefs.isInitialized) return;
    await _prefs.setBool(_migrationKey, true);
  }

  Future<HealthData> query(
    String deviceId, {
    required DateTime start,
    required DateTime end,
    List<String>? kinds,
    int? limit,
    int offset = 0,
    HealthData? seed,
  }) async {
    if (seed != null) {
      return _filterCached(
        seed,
        start: start,
        end: end,
        kinds: kinds,
        limit: limit,
        offset: offset,
      );
    }

    await _ensureDecoded(deviceId, start);
    return _filterCached(
      _memoryCache[deviceId] ?? const HealthData(),
      start: start,
      end: end,
      kinds: kinds,
      limit: limit,
      offset: offset,
    );
  }

  Future<void> _ensureDecoded(String deviceId, DateTime start) async {
    while (true) {
      final coverage = _decodedThrough[deviceId];
      if (_memoryCache.containsKey(deviceId) &&
          coverage != null &&
          !start.isBefore(coverage)) {
        return;
      }
      final pending = _decoding[deviceId];
      if (pending != null) {
        await pending;
        continue;
      }

      late final Future<void> decoding;
      decoding = () async {
        final (decoded, synced) = await _decodeRecentActivities(
          deviceId,
          since: start,
        );
        if (!identical(_decoding[deviceId], decoding)) return;
        // A synchronization may have updated the cache while files were read.
        final current = _memoryCache[deviceId];
        _cacheData(
          deviceId,
          current == null ? decoded : _mergeHealthData(current, decoded),
          synced: synced,
        );
        _decodedThrough[deviceId] = start;
      }();
      _decoding[deviceId] = decoding;
      try {
        await decoding;
      } finally {
        if (identical(_decoding[deviceId], decoding)) {
          _decoding.remove(deviceId);
        }
      }
    }
  }

  HealthData _filterCached(
    HealthData data, {
    required DateTime start,
    required DateTime end,
    List<String>? kinds,
    int? limit,
    required int offset,
  }) {
    final include = kinds?.toSet();
    bool selected(String kind) => include == null || include.contains(kind);
    bool point(DateTime value) => !value.isBefore(start) && value.isBefore(end);
    bool overlap(DateTime from, DateTime? until) =>
        from.isBefore(end) && !(until ?? from).isBefore(start);

    var workouts = selected('workouts')
        ? data.workouts
              .where((item) => overlap(item.startedAt, item.endedAt))
              .toList(growable: false)
        : const <HealthWorkoutSummary>[];
    if (limit != null) {
      workouts = workouts.skip(offset).take(limit).toList(growable: false);
    }
    return HealthData(
      daily: selected('daily')
          ? data.daily.where((item) => point(item.date)).toList(growable: false)
          : const [],
      samples: selected('samples')
          ? data.samples
                .where((item) => point(item.timestamp))
                .toList(growable: false)
          : const [],
      activitySamples: selected('activitySamples')
          ? data.activitySamples
                .where((item) => point(item.timestamp))
                .toList(growable: false)
          : const [],
      sleep: selected('sleep')
          ? data.sleep
                .where((item) => overlap(item.startedAt, item.endedAt))
                .toList(growable: false)
          : const [],
      workouts: workouts,
      abnormalHealthRecords: selected('abnormalHealthRecords')
          ? data.abnormalHealthRecords
                .where((item) => overlap(item.timestamp, item.endedAt))
                .toList(growable: false)
          : const [],
      capabilities: data.capabilities,
      lastSyncedAt: data.lastSyncedAt,
    );
  }

  Future<HealthData> overview(String deviceId) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day - 7);
    final end = DateTime(now.year, now.month, now.day + 1);
    final recent = await query(deviceId, start: start, end: end);
    if (recent.workouts.isNotEmpty) return recent;
    final pending = _latestWorkouts.putIfAbsent(
      deviceId,
      () => _decodeLatestWorkout(deviceId),
    );
    HealthWorkoutSummary? latest;
    try {
      latest = await pending;
    } catch (_) {
      if (identical(_latestWorkouts[deviceId], pending)) {
        _latestWorkouts.remove(deviceId);
      }
      rethrow;
    }
    if (!identical(_latestWorkouts[deviceId], pending)) {
      return overview(deviceId);
    }
    final cachedLatest = _memoryCache[deviceId]?.workouts.firstOrNull;
    if (cachedLatest != null &&
        (latest == null || cachedLatest.startedAt.isAfter(latest.startedAt))) {
      latest = cachedLatest;
    }
    final current = _filterCached(
      _memoryCache[deviceId] ?? recent,
      start: start,
      end: end,
      offset: 0,
    );
    if (latest == null || current.workouts.isNotEmpty) return current;
    return _mergeHealthData(
      current,
      HealthData(
        workouts: [latest],
        capabilities: const HealthCapabilities(workouts: true),
      ),
    );
  }

  Future<HealthWorkoutTotals> workoutTotals(
    String deviceId,
    DateTime start,
    DateTime end,
  ) async {
    await query(deviceId, start: start, end: end, kinds: const ['workouts']);
    final cached = _memoryCache[deviceId];
    if (cached != null) {
      final inRange = cached.workouts.where(
        (w) => w.startedAt.isBefore(end) && w.endedAt.isAfter(start),
      );
      var duration = 0;
      var distance = 0;
      var calories = 0;
      var hrSum = 0;
      var hrCount = 0;
      for (final w in inRange) {
        duration += w.totalDurationSeconds ?? 0;
        distance += w.distanceMeters ?? 0;
        calories += w.calories ?? 0;
        if (w.averageHeartRate != null && w.averageHeartRate! > 0) {
          hrSum += w.averageHeartRate!;
          hrCount++;
        }
      }
      return HealthWorkoutTotals(
        durationSeconds: duration,
        distanceMeters: distance == 0 ? null : distance,
        calories: calories == 0 ? null : calories,
        averageHeartRate: hrCount == 0 ? null : (hrSum / hrCount).round(),
      );
    }
    return const HealthWorkoutTotals();
  }

  static HealthData _mergeHealthData(HealthData left, HealthData right) =>
      HealthData(
        daily: [...left.daily, ...right.daily],
        samples: [...left.samples, ...right.samples],
        activitySamples: [...left.activitySamples, ...right.activitySamples],
        sleep: [...left.sleep, ...right.sleep],
        workouts: [...left.workouts, ...right.workouts],
        abnormalHealthRecords: [
          ...left.abnormalHealthRecords,
          ...right.abnormalHealthRecords,
        ],
        capabilities: HealthCapabilities(
          heartRate:
              left.capabilities.heartRate || right.capabilities.heartRate,
          bloodOxygen:
              left.capabilities.bloodOxygen || right.capabilities.bloodOxygen,
          stress: left.capabilities.stress || right.capabilities.stress,
          vitality: left.capabilities.vitality || right.capabilities.vitality,
          sleep: left.capabilities.sleep || right.capabilities.sleep,
          workouts: left.capabilities.workouts || right.capabilities.workouts,
        ),
        lastSyncedAt: left.lastSyncedAt ?? right.lastSyncedAt,
      );

  Future<HealthWorkoutSummary?> workout(String deviceId, String routeId) async {
    var cached = _memoryCache[deviceId];
    if (cached == null) {
      await read(deviceId);
      cached = _memoryCache[deviceId];
    }
    if (cached != null) {
      final split = routeId.lastIndexOf('-');
      if (split >= 0) {
        final timestamp = int.tryParse(routeId.substring(0, split));
        final type = int.tryParse(routeId.substring(split + 1));
        if (timestamp != null && type != null) {
          for (final w in cached.workouts) {
            if (w.startedAt.millisecondsSinceEpoch == timestamp &&
                w.activityType == type) {
              return w;
            }
          }
        }
      }
    }
    return null;
  }

  Future<HealthData> read(String deviceId) async {
    final cached = _memoryCache[deviceId];
    if (cached != null) return cached;
    final now = DateTime.now();
    final decoded = await query(
      deviceId,
      start: DateTime(now.year, now.month, now.day - 30),
      end: DateTime(now.year, now.month, now.day + 1),
    );
    return _memoryCache[deviceId] ?? decoded;
  }

  Future<HealthData> write(
    String deviceId,
    HealthData data, {
    bool flushImmediately = false,
  }) async => _cacheData(deviceId, data, notify: true);

  HealthData _cacheData(
    String deviceId,
    HealthData data, {
    bool notify = false,
    DateTime? synced,
  }) {
    if (_maintenance || _externallyPaused) {
      throw StateError('Health data maintenance is active');
    }
    final cached = _memoryCache[deviceId];

    final bool samplesUnchanged =
        cached != null && identical(data.samples, cached.samples);
    final bool activityUnchanged =
        cached != null &&
        identical(data.activitySamples, cached.activitySamples);
    final bool dailyUnchanged =
        cached != null && identical(data.daily, cached.daily);
    final bool sleepUnchanged =
        cached != null && identical(data.sleep, cached.sleep);
    final bool workoutsUnchanged =
        cached != null && identical(data.workouts, cached.workouts);
    final bool abnormalUnchanged =
        cached != null &&
        identical(data.abnormalHealthRecords, cached.abnormalHealthRecords);

    if (samplesUnchanged &&
        activityUnchanged &&
        dailyUnchanged &&
        sleepUnchanged &&
        workoutsUnchanged &&
        abnormalUnchanged &&
        cached.capabilities == data.capabilities &&
        cached.lastSyncedAt == (synced ?? data.lastSyncedAt)) {
      return cached;
    }

    final daily = dailyUnchanged
        ? cached.daily
        : ([..._deduplicateDaily(data.daily)]..sort(
                (a, b) => b.date.microsecondsSinceEpoch.compareTo(
                  a.date.microsecondsSinceEpoch,
                ),
              ))
              .take(_maxDailyRecords)
              .toList(growable: false);

    final samples = samplesUnchanged
        ? cached.samples
        : _capSamplesPerMetric(
            [..._deduplicateSamples(data.samples)]..sort(
              (a, b) => b.timestamp.microsecondsSinceEpoch.compareTo(
                a.timestamp.microsecondsSinceEpoch,
              ),
            ),
          );

    final activitySamples = activityUnchanged
        ? cached.activitySamples
        : _compactActivitySamples(data.activitySamples);

    final sleep = sleepUnchanged
        ? cached.sleep
        : ([..._deduplicateSleep(data.sleep)]..sort((a, b) {
                final endComparison = b.endedAt.microsecondsSinceEpoch
                    .compareTo(a.endedAt.microsecondsSinceEpoch);
                if (endComparison != 0) return endComparison;
                return b.startedAt.microsecondsSinceEpoch.compareTo(
                  a.startedAt.microsecondsSinceEpoch,
                );
              }))
              .take(_maxSleepRecords)
              .toList(growable: false);

    final workouts = workoutsUnchanged
        ? cached.workouts
        : [
            for (final workout
                in ([..._deduplicateWorkouts(data.workouts)]..sort(
                      (a, b) => b.startedAt.microsecondsSinceEpoch.compareTo(
                        a.startedAt.microsecondsSinceEpoch,
                      ),
                    ))
                    .take(_maxWorkoutRecords))
              workout,
          ];

    final abnormalHealthRecords = abnormalUnchanged
        ? cached.abnormalHealthRecords
        : ([..._deduplicateAbnormalHealthRecords(data.abnormalHealthRecords)]
                ..sort(
                  (a, b) => b.timestamp.microsecondsSinceEpoch.compareTo(
                    a.timestamp.microsecondsSinceEpoch,
                  ),
                ))
              .take(_maxAbnormalHealthRecords)
              .toList(growable: false);

    final normalized = HealthData(
      daily: daily,
      samples: samples,
      activitySamples: activitySamples,
      sleep: sleep,
      workouts: workouts,
      abnormalHealthRecords: abnormalHealthRecords,
      capabilities: data.capabilities,
      lastSyncedAt: synced ?? data.lastSyncedAt,
    );
    _memoryCache[deviceId] = normalized;
    if (notify) healthDataRevision.value++;

    return normalized;
  }

  @visibleForTesting
  static AppDataDirectory? activityStorageForTesting;
  static final _validated = <String>{};
  static bool _checkedLegacyProgress = false;

  static Future<AppDataDirectory> _openActivityStorage({
    bool migrate = true,
  }) async {
    final storage =
        activityStorageForTesting ?? await openAppDataDirectory('health/raw');
    final prefs = SharedPrefsService.instance;
    if (migrate && !_checkedLegacyProgress && prefs.isInitialized) {
      if (prefs.keys.any((key) => key.startsWith('health.oplus.'))) {
        await storage.exclusive(() => _migrateProgress(storage, prefs));
      }
      _checkedLegacyProgress = true;
    }
    return storage;
  }

  static Future<String> _oplusUserId() async {
    try {
      return (await const OPlusAccountSessionStore().load())?.userId ?? '';
    } on FormatException {
      return '';
    }
  }

  static Future<void> _migrateProgress(
    AppDataDirectory storage,
    SharedPrefsService prefs,
  ) async {
    final index = await HealthActivityIndex.load(storage);
    final obsolete = <String>[];
    for (final entry in index.devices.entries) {
      final device = entry.value;
      if (device.kind != 'oplus') continue;
      final prefix = 'health.oplus.${entry.key}.';
      final keys = prefs.keys
          .where((k) => k.startsWith('${prefix}cursor.'))
          .toList();
      if (device.cursor.isEmpty && keys.isNotEmpty) {
        final key = keys.length == 1
            ? keys.single
            : '${prefix}cursor.${await _oplusUserId()}';
        final raw = prefs.getString(key);
        if (raw != null) {
          device.cursor.addAll((jsonDecode(raw) as Map).cast<String, int>());
          index.dirty = true;
        }
      }
      final synced = prefs.getInt('${prefix}synced');
      if (device.synced == null && synced != null) {
        device.synced = DateTime.fromMillisecondsSinceEpoch(synced);
        index.dirty = true;
      }
      if (device.cursor.isNotEmpty) obsolete.addAll(keys);
      if (synced != null) obsolete.add('${prefix}synced');
    }
    await index.commit(storage);
    for (final key in obsolete) {
      await prefs.remove(key);
    }
  }

  Future<Map<String, int>> activityCursor(String deviceId) async {
    final storage = await _openActivityStorage();
    return storage.exclusive(() async {
      final index = await HealthActivityIndex.load(storage);
      return index.devices[deviceId]?.cursor ?? <String, int>{};
    });
  }

  Future<void> saveActivityFiles({
    required String deviceId,
    required DeviceKind kind,
    String? deviceCode,
    List<HealthRawFile> files = const [],
    List<ActivityRecord> records = const [],
    Map<String, int>? cursor,
    DateTime? synced,
  }) async {
    final days = <String, ActivitySegment>{};
    switch (kind) {
      case DeviceKind.xiaomi:
        if (records.isNotEmpty || cursor != null || synced != null) {
          throw ArgumentError('Unexpected OWS data');
        }
      case DeviceKind.oplus:
        if (files.isNotEmpty) {
          throw ArgumentError('Unexpected raw activity files');
        }
        for (final record in records) {
          final id = OPlusActivityFile.idFor(record);
          days.putIfAbsent(id, () => ActivitySegment()).records.add(record);
        }
      case DeviceKind.zepp:
        throw UnsupportedError('Health synchronization is unavailable');
    }
    if (files.isEmpty && days.isEmpty && synced == null) return;
    final storage = await _openActivityStorage();
    await storage.exclusive(() async {
      final index = await HealthActivityIndex.load(storage);
      final device = index.device(deviceId, kind.name, deviceCode);
      for (final file in files) {
        final path = activityPath(deviceId, file.id);
        final existing = await storage.read(path);
        if (existing == null || !listEquals(existing, file.data)) {
          await storage.write(path, file.data);
        }
        if (device.ids.add(file.id)) index.dirty = true;
      }
      for (final day in days.entries) {
        final path = activityPath(deviceId, day.key);
        await _appendDay(
          storage,
          path,
          day.key,
          day.value,
          !device.ids.contains(day.key),
        );
        if (device.ids.add(day.key)) index.dirty = true;
      }
      if (days.isNotEmpty && cursor != null) {
        device.cursor.addAll(cursor);
        index.dirty = true;
      }
      if (synced != null) {
        device.synced = synced;
        index.dirty = true;
      }
      await index.commit(storage);
      _validated.addAll(days.keys.map((id) => activityPath(deviceId, id)));
      _decodedThrough.remove(deviceId);
      _decoding.remove(deviceId);
      _latestWorkouts.remove(deviceId);
      if (kind == DeviceKind.oplus) _memoryCache.remove(deviceId);
    });
    if (kind == DeviceKind.oplus) healthDataRevision.value++;
  }

  Future<void> _appendDay(
    AppDataDirectory storage,
    String path,
    String id,
    ActivitySegment segment,
    bool first,
  ) async {
    if (!_validated.remove(path)) {
      final data = await storage.read(path);
      if (data != null) {
        final end = OPlusActivityFile.scan(id, data, allowShortTail: true);
        first = end == 7;
        if (!first && end != data.length) {
          await storage.write(path, Uint8List.sublistView(data, 0, end));
        }
      } else if (!first) {
        throw const FormatException('Missing OWS activity file');
      }
    }
    final bytes = OPlusActivityFile.encode(id, segment, first: first);
    if (first) {
      await storage.write(path, bytes);
    } else {
      await storage.writeStream(path, Stream.value(bytes), append: true);
    }
  }

  static List<String> _sorted(DeviceActivityIndex device) {
    final decoder = _decoder(device.kind);
    final times = {
      for (final id in device.ids)
        id: decoder.timestamp(id)?.millisecondsSinceEpoch ?? 0,
    };
    return device.ids.toList()..sort((a, b) => times[b]!.compareTo(times[a]!));
  }

  static HealthActivityDecoder _decoder(String kind) => switch (kind) {
    'xiaomi' => const XiaomiHealthActivityDecoder(),
    'oplus' => const OPlusActivityDecoder(),
    _ => throw UnsupportedError('Unknown activity source'),
  };

  Future<(HealthData, DateTime?)> _decodeRecentActivities(
    String deviceId, {
    required DateTime since,
  }) async {
    final storage = await _openActivityStorage();
    final raw = <HealthRawFile>[];
    DateTime? synced;
    final decoder = await storage.exclusive(() async {
      final device = (await HealthActivityIndex.load(storage))
          .devices[deviceId];
      if (device == null) return null;
      final decoder = _decoder(device.kind);
      final boundary = since.subtract(const Duration(days: 1));
      for (final id in _sorted(device)) {
        if (decoder.timestamp(id)?.isBefore(boundary) ?? false) break;
        final data = await storage.read(activityPath(deviceId, id));
        if (data != null) raw.add(HealthRawFile(id: id, data: data));
      }
      synced = device.synced;
      return decoder;
    });
    final data = decoder == null || raw.isEmpty
        ? const HealthData()
        : decoder.decode(raw);
    return (data, synced);
  }

  Future<HealthWorkoutSummary?> _decodeLatestWorkout(String deviceId) async {
    final storage = await _openActivityStorage();
    return storage.exclusive(() async {
      final device = (await HealthActivityIndex.load(storage))
          .devices[deviceId];
      if (device == null) return null;
      final decoder = _decoder(device.kind);
      for (final id in _sorted(device)) {
        if (!decoder.isWorkoutSummary(id)) continue;
        final bytes = await storage.read(activityPath(deviceId, id));
        if (bytes == null) continue;
        final records = decoder.decode([
          HealthRawFile(id: id, data: bytes),
        ]).workouts;
        if (records.isNotEmpty)
          return records.reduce(
            (a, b) => a.startedAt.isAfter(b.startedAt) ? a : b,
          );
      }
      return null;
    });
  }

  static Future<List<DeviceActivityFiles>> listActivityFiles() async {
    final storage = await _openActivityStorage();
    return storage.exclusive(() async {
      final index = await HealthActivityIndex.load(storage);
      final sizes = {for (final f in await storage.files()) f.path: f.bytes};
      return [
        for (final entry in index.devices.entries)
          DeviceActivityFiles(
            entry.key,
            entry.value.kind,
            entry.value.deviceCode,
            [
              for (final id in _sorted(entry.value))
                HealthActivityFile(
                  id,
                  activityPath(entry.key, id),
                  sizes[activityPath(entry.key, id)] ?? 0,
                ),
            ],
          ),
      ];
    });
  }

  static Future<int> activityStoredBytes() async {
    final storage = await _openActivityStorage();
    return storage.exclusive(
      () async =>
          (await storage.files()).fold<int>(0, (sum, f) => sum + f.bytes),
    );
  }

  /// Works without the index so users can always recover from a damaged one.
  static Future<void> clearActivityFiles() async {
    final storage = await _openActivityStorage(migrate: false);
    await storage.exclusive(() async {
      for (final file in await storage.files()) {
        await storage.remove(file.path);
      }
      // Unmigrated progress would make the next sync skip the cleared days.
      final prefs = SharedPrefsService.instance;
      if (prefs.isInitialized) {
        for (final key in prefs.keys.where(_isLegacyProgress).toList()) {
          await prefs.remove(key);
        }
      }
    });
    clearCache();
    healthDataRevision.value++;
  }

  static bool _isLegacyProgress(String key) =>
      key.startsWith('health.oplus.') &&
      (key.contains('.cursor.') || key.endsWith('.synced'));

  static Future<void> deleteActivityFiles({
    String? deviceId,
    String? fileId,
  }) async {
    final storage = await _openActivityStorage();
    await storage.exclusive(() async {
      final index = await HealthActivityIndex.load(storage);
      final paths = <String>[];
      for (final key in index.devices.keys.toList()) {
        if (deviceId != null && key != deviceId) continue;
        final device = index.devices[key]!;
        if (fileId != null && !device.ids.contains(fileId)) continue;
        for (final id in device.ids.toList()) {
          if (fileId != null && id != fileId) continue;
          paths.add(activityPath(key, id));
          device.ids.remove(id);
          index.dirty = true;
        }
        if (device.ids.isEmpty) {
          index.devices.remove(key);
          index.dirty = true;
        }
      }
      await index.commit(storage);
      for (final path in paths) {
        await storage.remove(path);
      }
      clearCache();
      healthDataRevision.value++;
    });
  }

  static Future<Uint8List> exportActivityZip({
    String? deviceId,
    String? fileId,
  }) async {
    final storage = await _openActivityStorage();
    return storage.exclusive(
      () async => (await HealthActivityArchive.export(
        storage,
        deviceId: deviceId,
        fileId: fileId,
      )).zip(),
    );
  }

  static Future<Map<String, Uint8List>> exportActivityFiles() async {
    final storage = await _openActivityStorage();
    return storage.exclusive(
      () async => (await HealthActivityArchive.export(storage)).files,
    );
  }

  static Future<Uint8List> exportActivityIndex() async {
    final storage = await _openActivityStorage();
    return storage.exclusive(
      () async => (await HealthActivityIndex.load(storage)).encode(),
    );
  }

  static Future<({String? deviceCode, int count})> importActivityZip(
    Uint8List bytes,
  ) async {
    final archive = await HealthActivityArchive.unzip(bytes);
    if (archive.files.isEmpty)
      throw const FormatException('Empty activity archive');
    final count = archive.files.length;
    await _mergeArchive(archive);
    return (
      deviceCode: archive.index.devices.values.first.deviceCode,
      count: count,
    );
  }

  static Future<void> _mergeArchive(HealthActivityArchive archive) async {
    final storage = await _openActivityStorage();
    await storage.exclusive(() async {
      final index = await HealthActivityIndex.load(storage);
      for (final e in archive.index.devices.entries) {
        final target = index.device(e.key, e.value.kind, e.value.deviceCode);
        if (e.value.kind == 'oplus') {
          for (final id in e.value.ids.intersection(target.ids)) {
            final path = activityPath(e.key, id);
            final old = await storage.read(path);
            final data = archive.files[path]!;
            if (old == null) continue;
            final common = old.length < data.length ? old.length : data.length;
            if (!listEquals(
              Uint8List.sublistView(old, 0, common),
              Uint8List.sublistView(data, 0, common),
            ))
              throw const FormatException('Conflicting OWS activity files');
            if (old.length >= data.length) archive.files.remove(path);
          }
        }
        target.ids.addAll(e.value.ids);
      }
      for (final e in archive.files.entries) {
        await storage.write(e.key, e.value);
      }
      index.dirty = true;
      await index.commit(storage);
      clearCache();
      healthDataRevision.value++;
    });
  }

  static Future<void> restoreActivityFiles(Map<String, Uint8List> files) async {
    if (files.isEmpty) return;
    final archive = await HealthActivityArchive.decode(files);
    if (!files.keys.any(
      (key) => key == 'index.json' || key.endsWith('/index.json'),
    ))
      return _mergeArchive(archive);
    final indexBytes = archive.index.encode();
    final rawFiles = archive.files;
    final storage = await _openActivityStorage();
    await storage.exclusive(() async {
      final previousIndex = await storage.read('index.json');
      final previousFiles = <String, Uint8List>{};
      for (final file in await storage.files()) {
        if (file.path == 'index.json') continue;
        final data = await storage.read(file.path);
        if (data != null) previousFiles[file.path] = data;
      }
      try {
        for (final entry in rawFiles.entries) {
          await storage.write(entry.key, entry.value);
        }
        await storage.write('index.json', indexBytes);
        final keep = {'index.json', ...rawFiles.keys};
        for (final file in await storage.files()) {
          if (!keep.contains(file.path)) await storage.remove(file.path);
        }
      } catch (_) {
        for (final file in await storage.files()) {
          await storage.remove(file.path);
        }
        for (final entry in previousFiles.entries) {
          await storage.write(entry.key, entry.value);
        }
        if (previousIndex != null) {
          await storage.write('index.json', previousIndex);
        }
        rethrow;
      }
    });
    clearCache();
    healthDataRevision.value++;
  }

  List<HealthDailySummary> _deduplicateDaily(List<HealthDailySummary> values) {
    final result = <int, HealthDailySummary>{};
    for (final value in values) {
      result[_dateKey(value.date)] ??= value;
    }
    return result.values.toList(growable: false);
  }

  List<HealthSample> _deduplicateSamples(List<HealthSample> values) {
    final result = <int, HealthSample>{};
    for (final value in values) {
      final key =
          (value.metric.index << 48) |
          (value.timestamp.millisecondsSinceEpoch & 0xffffffffffff);
      result[key] ??= value;
    }
    return result.values.toList(growable: false);
  }

  List<HealthActivitySample> _deduplicateActivitySamples(
    List<HealthActivitySample> values,
  ) {
    final result = <int, HealthActivitySample>{};
    for (final value in values) {
      final key = value.timestamp.millisecondsSinceEpoch;
      final existing = result[key];
      result[key] = existing == null
          ? value
          : HealthActivitySample(
              timestamp: value.timestamp,
              activityType: value.activityType ?? existing.activityType,
              activityStrength:
                  value.activityStrength ?? existing.activityStrength,
              sportType: value.sportType ?? existing.sportType,
              steps: value.steps ?? existing.steps,
              activeCalories: value.activeCalories ?? existing.activeCalories,
              distanceMeters: value.distanceMeters ?? existing.distanceMeters,
              heartRate: value.heartRate ?? existing.heartRate,
              energy: value.energy ?? existing.energy,
              caloriesDelta: value.caloriesDelta ?? existing.caloriesDelta,
              energyStatus: value.energyStatus ?? existing.energyStatus,
              energyStatusValue:
                  value.energyStatusValue ?? existing.energyStatusValue,
              bloodOxygen: value.bloodOxygen ?? existing.bloodOxygen,
              pressure: value.pressure ?? existing.pressure,
              lightSensation: value.lightSensation ?? existing.lightSensation,
              volumeMomentum: value.volumeMomentum ?? existing.volumeMomentum,
              floors: value.floors ?? existing.floors,
              stress: value.stress ?? existing.stress,
            );
    }
    return result.values.toList(growable: false);
  }

  List<HealthSleepSummary> _deduplicateSleep(List<HealthSleepSummary> values) {
    final result = <String, HealthSleepSummary>{};
    for (final value in values) {
      final key = [
        value.sourceSubtype ?? 8,
        value.sleepIndex ?? 0,
        value.startedAt.toUtc().millisecondsSinceEpoch ~/ 1000,
      ].join(':');
      final existing = result[key];
      if (existing == null ||
          value.endedAt.isAfter(existing.endedAt) ||
          (value.endedAt == existing.endedAt &&
              value.stages.length > existing.stages.length)) {
        result[key] = value;
      }
    }
    return result.values.toList(growable: false);
  }

  List<HealthWorkoutSummary> _deduplicateWorkouts(
    List<HealthWorkoutSummary> values,
  ) {
    final result = <int, HealthWorkoutSummary>{};
    for (final value in values) {
      final key =
          (value.activityType << 48) |
          (value.startedAt.millisecondsSinceEpoch & 0xffffffffffff);
      final existing = result[key];
      if (existing == null ||
          _workoutRichness(value) > _workoutRichness(existing)) {
        result[key] = value;
      }
    }
    return result.values.toList(growable: false);
  }

  int _workoutRichness(HealthWorkoutSummary value) {
    final summaries = <Object?>[
      value.distanceMeters,
      value.calories,
      value.averageHeartRate,
      value.totalDurationSeconds,
      value.averagePaceSecondsPerKilometer,
      value.averageSpeedKph,
      value.averageCadence,
      value.aerobicTrainingEffect,
      value.trainingLoad,
      value.averageSwolf,
      value.totalJumps,
      value.totalStrokes,
    ].whereType<Object>().length;
    return summaries * 2 +
        value.samples.length +
        value.route.length +
        value.heartRateZones.length +
        (value.recovery == null ? 0 : 4);
  }

  List<HealthAbnormalHealthRecord> _deduplicateAbnormalHealthRecords(
    List<HealthAbnormalHealthRecord> values,
  ) {
    final result = <String, HealthAbnormalHealthRecord>{};
    for (final value in values) {
      final key = [
        value.kind.name,
        value.timestamp.toIso8601String(),
        value.startedAt?.toIso8601String() ?? '',
        value.endedAt?.toIso8601String() ?? '',
      ].join('|');
      result[key] ??= value;
    }
    return result.values.toList(growable: false);
  }

  int _dateKey(DateTime value) {
    final local = value.toLocal();
    return local.year * 10000 + local.month * 100 + local.day;
  }
}

const _healthSampleRecordsPerMetric = 30 * 24 * 12;
const _healthRawSampleWindow = Duration(days: 7);
const _healthSampleBucket = Duration(minutes: 5);

final healthDataRevision = ValueNotifier<int>(0);

List<HealthSample> _capSamplesPerMetric(List<HealthSample> sortedDesc) {
  final newest = sortedDesc.isEmpty ? null : sortedDesc.first.timestamp;
  final remaining = <HealthMetric, int>{};
  final buckets = <(HealthMetric, int)>{};
  final result = <HealthSample>[];
  for (final sample in sortedDesc) {
    if (newest != null &&
        newest.difference(sample.timestamp) > _healthRawSampleWindow) {
      final bucket =
          sample.timestamp.millisecondsSinceEpoch ~/
          _healthSampleBucket.inMilliseconds;
      if (!buckets.add((sample.metric, bucket))) continue;
    }
    final budget = remaining.update(
      sample.metric,
      (value) => value - 1,
      ifAbsent: () => _healthSampleRecordsPerMetric,
    );
    if (budget <= 0) continue;
    result.add(sample);
  }
  return result;
}

List<HealthActivitySample> _compactActivitySamples(
  List<HealthActivitySample> values,
) {
  final sorted = [...HealthStore()._deduplicateActivitySamples(values)]
    ..sort(
      (a, b) => b.timestamp.microsecondsSinceEpoch.compareTo(
        a.timestamp.microsecondsSinceEpoch,
      ),
    );
  final newest = sorted.isEmpty ? null : sorted.first.timestamp;
  final buckets = <int>{};
  final result = <HealthActivitySample>[];
  for (final sample in sorted) {
    if (newest != null &&
        newest.difference(sample.timestamp) > _healthRawSampleWindow) {
      final bucket =
          sample.timestamp.millisecondsSinceEpoch ~/
          _healthSampleBucket.inMilliseconds;
      if (!buckets.add(bucket)) continue;
    }
    result.add(sample);
    if (result.length >= HealthStore._maxActivitySampleRecords) break;
  }
  return result;
}
