import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/core/storage/app_data_directory_io.dart';
import 'package:oronbox/src/device/core/device_kind.dart';
import 'package:oronbox/src/device/core/health_raw_file.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/activity_file.pb.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/fitness.pb.dart';
import 'package:oronbox/src/device/oplus/protocol/oplus_fitness.dart';
import 'package:oronbox/src/device/oplus/systems/oplus_health_system.dart';
import 'package:oronbox/src/device/xiaomi/systems/health_system.dart';
import 'package:oronbox/src/features/devices/health/health_models.dart';
import 'package:oronbox/src/features/devices/health/health_store.dart';
import 'package:oronbox/src/features/devices/health/oplus_health_sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Watch extends OPlusHealthSystem {
  final starts = <int>[];

  @override
  Future<Map<int, int>> timestamps() async => {};

  @override
  Future<FitnessResult> fetch(int type, int start) async {
    if (type == 3) throw StateError('sleep unavailable');
    if (type != 2) return (records: <ActivityRecord>[], cursor: 0);
    starts.add(start);
    return decodeFitnessPage(
      2,
      FitnessPage(
        startTime: start,
        data: [HeartRateItem(timeOffset: 10, heartRate: 62).writeToBuffer()],
      ),
    );
  }
}

class _FailedAppend extends IoAppDataDirectory {
  _FailedAppend(super.root);
  @override
  Future<void> writeStream(
    String path,
    Stream<List<int>> stream, {
    bool append = false,
  }) async {
    throw const FileSystemException('append failed');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late IoAppDataDirectory storage;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('oronbox-activity-test-');
    storage = IoAppDataDirectory(root);
    HealthStore.activityStorageForTesting = storage;
    HealthStore.clearCache();
  });

  tearDown(() async {
    HealthStore.activityStorageForTesting = null;
    HealthStore.clearCache();
    await root.delete(recursive: true);
  });

  test(
    'OWS migrates once and resumes only successful types after restart',
    () async {
      const start = 1797800100;
      const prefix = 'health.oplus.watch.';
      SharedPreferences.setMockInitialValues({
        '${prefix}cursor.owner': jsonEncode({'2': start, '3': start}),
        '${prefix}synced': start * 1000,
      });
      final prefs = SharedPrefsService.instance;
      await prefs.init();
      await storage.write(
        'index.json',
        utf8.encode(
          '{"version":2,"devices":{"watch":{"kind":"oplus","files":[]}}}',
        ),
      );
      final store = HealthStore();
      expect(
        (await store.read('watch')).lastSyncedAt?.millisecondsSinceEpoch,
        start * 1000,
      );
      expect(prefs.keys.where((key) => key.startsWith(prefix)), isEmpty);
      final watch = _Watch();
      final service = OPlusHealthSyncService(system: watch, deviceId: 'watch');
      final first = await service.sync();
      expect(first.warning, 'partial');
      HealthStore.clearCache();
      expect((await store.read('watch')).lastSyncedAt, first.data.lastSyncedAt);
      await service.sync();
      expect(watch.starts, [start, start + 10]);
      expect(await store.activityCursor('watch'), {
        '2': start + 20,
        '3': start,
      });
      expect(prefs.keys.where((key) => key.startsWith(prefix)), isEmpty);
      HealthStore.activityStorageForTesting = _FailedAppend(root);
      await expectLater(service.sync(), throwsA(isA<FileSystemException>()));
      expect(await store.activityCursor('watch'), {
        '2': start + 20,
        '3': start,
      });
    },
  );

  test(
    'empty sync and deleting one day preserve the remaining progress',
    () async {
      final store = HealthStore();
      final watch = _Watch();
      const start = 1797800100;
      final first = await watch.fetch(2, start);
      final next = await watch.fetch(2, start + 86400);
      await store.saveActivityFiles(
        deviceId: 'watch',
        kind: DeviceKind.oplus,
        records: [...first.records, ...next.records],
        cursor: {'2': next.cursor},
      );
      final synced = DateTime(2027);
      await store.saveActivityFiles(
        deviceId: 'watch',
        kind: DeviceKind.oplus,
        synced: synced,
      );
      expect((await store.read('watch')).lastSyncedAt, synced);
      final days = (await HealthStore.listActivityFiles()).single.files;
      expect(days, hasLength(2));
      await HealthStore.deleteActivityFiles(
        deviceId: 'watch',
        fileId: days.last.id,
      );
      expect(await store.activityCursor('watch'), {'2': next.cursor});
      await HealthStore.deleteActivityFiles(
        deviceId: 'watch',
        fileId: days.first.id,
      );
      expect(await store.activityCursor('watch'), isEmpty);
      expect((await store.read('watch')).lastSyncedAt, isNull);
    },
  );

  test('OWS activity ZIP does not transfer device progress', () async {
    final store = HealthStore();
    final watch = _Watch();
    final service = OPlusHealthSyncService(system: watch, deviceId: 'watch');
    await service.sync();
    final file = (await HealthStore.listActivityFiles()).single.files.single;
    final zip = await HealthStore.exportActivityZip(
      deviceId: 'watch',
      fileId: file.id,
    );
    await service.sync();
    final cursor = await store.activityCursor('watch');
    await HealthStore.importActivityZip(zip);
    expect(await store.activityCursor('watch'), cursor);
    await HealthStore.deleteActivityFiles(deviceId: 'watch');
    expect(await store.activityCursor('watch'), isEmpty);
    await HealthStore.importActivityZip(zip);
    expect(await store.activityCursor('watch'), isEmpty);
    expect((await store.read('watch')).lastSyncedAt, isNull);
  });

  test('rejects raw files for OPlus before creating an index', () async {
    await expectLater(
      HealthStore().saveActivityFiles(
        deviceId: 'watch',
        kind: DeviceKind.oplus,
        files: [HealthRawFile(id: 'abc', data: Uint8List(1))],
      ),
      throwsArgumentError,
    );
    expect(await storage.read('index.json'), isNull);
  });

  test(
    'OWS sleep spans two civil files and survives a partial final append',
    () async {
      final day = DateTime(2026, 1, 2);
      final midnight = day.millisecondsSinceEpoch ~/ 1000;
      final page = FitnessPage(
        startTime: midnight - 60,
        endTime: midnight + 60,
        data: [
          SleepDataItemV2(timeOffset: 0, state: 1).writeToBuffer(),
          SleepDataItemV2(timeOffset: 1, state: 2).writeToBuffer(),
        ],
      );
      final store = HealthStore();
      await store.saveActivityFiles(
        kind: DeviceKind.oplus,
        deviceId: 'AA:BB',
        deviceCode: 'OWW262',
        records: decodeFitnessPage(3, page).records,
      );
      final files = (await HealthStore.listActivityFiles()).single.files;
      expect(files, hasLength(2));
      final path = files.first.path;
      final original = (await storage.read(path))!;
      final index = (await storage.read('index.json'))!;
      expect(jsonDecode(utf8.decode(index)), {
        'version': 2,
        'devices': {
          'AA:BB': {
            'kind': 'oplus',
            'deviceCode': 'OWW262',
            'files': files.reversed.map((f) => f.id).toList(),
          },
        },
      });
      await storage.writeStream(
        path,
        Stream.value(Uint8List.fromList([8, 0])),
        append: true,
      );
      HealthStore.clearCache();
      page.startTime = midnight + 60;
      page.data.removeLast();
      await store.saveActivityFiles(
        kind: DeviceKind.oplus,
        deviceId: 'AA:BB',
        deviceCode: 'OWW262',
        records: decodeFitnessPage(3, page).records,
      );
      expect(await storage.read('index.json'), index);
      expect((await storage.read(path))!.take(original.length), original);
      final result = await store.query(
        'AA:BB',
        start: day,
        end: DateTime(2026, 1, 3),
      );
      expect(result.sleep.single.durationSeconds, 180);
      expect(result.sleep.single.deepSleepDurationSeconds, 60);
    },
  );

  test('v2 archive reads neutral file bytes after a cold start', () async {
    const id = '8101af6a1006d9';
    final bytes = await File('test/device/xiaomi/fixtures/$id.bin')
        .readAsBytes();
    await HealthStore().saveActivityFiles(
      kind: DeviceKind.xiaomi,
      deviceId: 'cold-start',
      files: [HealthRawFile(id: id, data: bytes)],
    );
    HealthStore.clearCache();
    final file = (await HealthStore.listActivityFiles()).single.files.single;
    expect(file.timestamp, DateTime.utc(2026, 9, 19, 21, 41, 21));
    expect((await HealthStore().overview('cold-start')).workouts, isNotEmpty);
  });

  test('saves activity files in flat readable paths', () async {
    final file = XiaomiActivityRawFile(
      id: '8101af6a1006d9',
      data: Uint8List.fromList(const [1, 2, 3, 4]),
    );

    await HealthStore().saveActivityFiles(
      kind: DeviceKind.xiaomi,
      deviceId: 'AA:BB:CC:DD:EE:FF',
      deviceCode: 'o66',
      files: [file],
    );

    final batches = await HealthStore.listActivityFiles();
    expect(batches, hasLength(1));
    expect(batches.single.deviceId, 'AA:BB:CC:DD:EE:FF');
    expect(batches.single.deviceCode, 'o66');
    expect(batches.single.files.single.id, '8101af6a1006d9');
    // Verify flat path pattern: {deviceId}/{fileId}.bin
    expect(batches.single.files.single.path, 'aabbccddeeff/8101af6a1006d9.bin');
  });

  test('exports and imports device files', () async {
    final file = XiaomiActivityRawFile(
      id: '8101af6a1006d9',
      data: Uint8List.fromList(const [5, 6, 7]),
    );

    await HealthStore().saveActivityFiles(
      kind: DeviceKind.xiaomi,
      deviceId: 'device-export-test',
      deviceCode: 'o66nfc',
      files: [file],
    );

    final batches = await HealthStore.listActivityFiles();
    final deviceId = batches.single.deviceId;
    final exportedBytes = await HealthStore.exportActivityZip(
      deviceId: deviceId,
    );
    expect(exportedBytes, isNotEmpty);

    final imported = await HealthStore.importActivityZip(exportedBytes);
    expect(imported.count, 1);

    expect(imported.deviceCode, 'o66nfc');

    final allBytes = await HealthStore.exportActivityZip();
    await HealthStore.clearActivityFiles();
    final importedAll = await HealthStore.importActivityZip(allBytes);
    expect(
      (await HealthStore.listActivityFiles()).single.deviceId,
      'device-export-test',
    );
    expect(importedAll.count, 1);
  });

  test('smoothly migrates legacy nested sha256 paths to flat paths', () async {
    const legacyPath = 'legacy_sha256_dir/sub_sha256_dir/digest123.bin';
    final legacyData = Uint8List.fromList(const [10, 20, 30]);
    final digest =
        '6951bbd9c2178b2a9d01714687307afda1eb6161ff8c398486a76683e7b42925';

    // Pre-populate legacy index and file
    await storage.write(legacyPath, legacyData);
    final legacyIndex = jsonEncode({
      'version': 1,
      'snapshots': [
        {
          'id': 'batch-legacy',
          'deviceId': 'device-legacy',
          'capturedAt': DateTime.now().toIso8601String(),
          'files': [
            {
              'id': '8101af6a1007da',
              'path': legacyPath,
              'bytes': legacyData.length,
              'sha256': digest,
            },
          ],
        },
      ],
    });
    await storage.write(
      'index.json',
      Uint8List.fromList(utf8.encode(legacyIndex)),
    );

    // Load batches should automatically trigger flat path migration
    final batches = await HealthStore.listActivityFiles();
    expect(batches, hasLength(1));
    expect(
      batches.single.files.single.path,
      'device-legacy/8101af6a1007da.bin',
    );

    // Confirm new file exists and old file is removed
    final migratedBytes = await storage.read(
      'device-legacy/8101af6a1007da.bin',
    );
    expect(migratedBytes, legacyData);
    final oldBytes = await storage.read(legacyPath);
    expect(oldBytes, isNull);
  });

  group('v1 index referencing lost files', () {
    const kept = '8101af6a1007da';
    const lost = '8101af6a1006d9';
    final data = Uint8List.fromList(const [10, 20, 30]);
    Uint8List index() => Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'version': 1,
          'snapshots': [
            for (final (device, id) in [
              ('watch', kept),
              ('watch', lost),
              ('gone', lost),
            ])
              {
                'deviceId': device,
                'files': [
                  {'id': id, 'path': '$device/$id.bin'},
                ],
              },
          ],
        }),
      ),
    );

    test('keeps the remaining files usable', () async {
      await storage.write('watch/$kept.bin', data);
      await storage.write('index.json', index());
      final devices = await HealthStore.listActivityFiles();
      expect(devices.single.deviceId, 'watch');
      expect(devices.single.files.single.id, kept);
      expect(await storage.read('watch/$kept.bin'), data);
      expect((await HealthStore.exportActivityFiles()).keys, [
        'watch/$kept.bin',
      ]);
    });

    test('restores a backup made from it', () async {
      await HealthStore.restoreActivityFiles({
        'index.json': index(),
        'watch/$kept.bin': data,
      });
      final devices = await HealthStore.listActivityFiles();
      expect(devices.single.files.single.id, kept);
    });

    test('conflicting copies keep the current path and lose nothing', () async {
      await storage.write('watch/$kept.bin', data);
      await storage.write('old/$kept.bin', Uint8List.fromList(const [1]));
      await storage.write(
        'index.json',
        Uint8List.fromList(
          utf8.encode(
            jsonEncode({
              'version': 1,
              'snapshots': [
                {
                  'deviceId': 'watch',
                  'files': [
                    {'id': kept, 'path': 'old/$kept.bin'},
                  ],
                },
              ],
            }),
          ),
        ),
      );
      expect(await HealthStore.listActivityFiles(), hasLength(1));
      expect(await storage.read('watch/$kept.bin'), data);
      expect(await storage.read('old/$kept.bin'), [1]);
    });
  });

  test('a lost v2 file does not block exporting the others', () async {
    final store = HealthStore();
    const ids = ['8101af6a1007da', '8101af6a1006d9'];
    await store.saveActivityFiles(
      deviceId: 'watch',
      kind: DeviceKind.xiaomi,
      files: [for (final id in ids) HealthRawFile(id: id, data: Uint8List(3))],
    );
    await storage.remove('watch/${ids.first}.bin');
    expect((await HealthStore.exportActivityFiles()).keys, [
      'watch/${ids.last}.bin',
    ]);
    await expectLater(
      HealthStore.exportActivityZip(deviceId: 'watch', fileId: ids.first),
      throwsFormatException,
    );
  });

  test('clearing recovers from an unreadable index', () async {
    await storage.write('index.json', Uint8List.fromList(utf8.encode('{')));
    await HealthStore.clearActivityFiles();
    expect(await HealthStore.listActivityFiles(), isEmpty);
  });

  test('failed operation does not poison the serialization queue', () async {
    await expectLater(
      storage.exclusive(() async => throw StateError('fail')),
      throwsStateError,
    );
    expect(await storage.exclusive(() async => 42), 42);
  });

  test('overview finds a workout older than its recent window', () async {
    final bytes = await File(
      '${Directory.current.path}/test/device/xiaomi/fixtures/8101af6a1006d9.bin',
    ).readAsBytes();
    await HealthStore().saveActivityFiles(
      kind: DeviceKind.xiaomi,
      deviceId: 'old-workout',
      files: [
        XiaomiActivityRawFile(
          id: '8101af6a1006d9',
          data: Uint8List.fromList(bytes),
        ),
      ],
    );

    final overview = await HealthStore().overview('old-workout');
    expect(overview.workouts, isNotEmpty);

    final historical = await HealthStore().query(
      'old-workout',
      start: DateTime(2026, 9, 19),
      end: DateTime(2026, 9, 21),
      kinds: const ['workouts'],
    );
    expect(historical.workouts, isNotEmpty);
  });

  test(
    'historical workout overview settles without changing stored data',
    () async {
      const deviceId = 'overview-reload';
      final store = HealthStore();
      final bytes = await File('test/device/xiaomi/fixtures/8101af6a1006d9.bin')
          .readAsBytes();
      await store.saveActivityFiles(
        kind: DeviceKind.xiaomi,
        deviceId: deviceId,
        files: [XiaomiActivityRawFile(id: '8101af6a1006d9', data: bytes)],
      );
      final now = DateTime.now();
      final recentDay = DateTime(now.year, now.month, now.day);
      final oldDay = recentDay.subtract(const Duration(days: 30));
      await store.write(
        deviceId,
        XiaomiHealthData(
          daily: [
            HealthDailySummary(date: recentDay, steps: 1234),
            HealthDailySummary(date: oldDay, steps: 5678),
          ],
        ),
      );
      var notifications = 0;
      final pending = <Future<XiaomiHealthData>>[];
      void onStoredChange() {
        notifications++;
        if (notifications < 6) pending.add(store.overview(deviceId));
      }

      healthDataRevision.addListener(onStoredChange);
      addTearDown(() => healthDataRevision.removeListener(onStoredChange));

      final overview = await store.overview(deviceId);
      while (pending.isNotEmpty) {
        final batch = List.of(pending);
        pending.clear();
        await Future.wait(batch);
      }

      expect(overview.workouts, isNotEmpty);
      expect(overview.capabilities.workouts, isTrue);
      expect(overview.daily.single.steps, 1234);
      expect(HealthStore.getCached(deviceId)!.daily, hasLength(2));
      expect(notifications, 0);
    },
  );

  for (final latestState in [
    'valid',
    'corrupt',
    'missing',
    'truncated',
    'empty',
  ]) {
    test(
      'historical lookup reads only needed summaries, latest=$latestState',
      () async {
        const deviceId = 'indexed-workout';
        final store = HealthStore();
        final bytes = await File(
          'test/device/xiaomi/fixtures/8101af6a1006d9.bin',
        ).readAsBytes();
        final invalidLatest = latestState != 'valid';
        final candidate = Uint8List.fromList(bytes);
        candidate[0] = 0x82;
        if (latestState == 'empty') {
          final empty = Uint8List(11)..setRange(0, 7, candidate);
          ByteData.sublistView(empty).setUint32(
            7,
            crc32(Uint8List.sublistView(empty, 0, 7)),
            Endian.little,
          );
          candidate.setAll(0, empty);
        }
        final latestBytes = latestState == 'empty'
            ? Uint8List.sublistView(candidate, 0, 11)
            : candidate;
        final files = <XiaomiActivityRawFile>[
          XiaomiActivityRawFile(id: '8101af6a1006d9', data: bytes),
          for (var i = 0; i < 100; i++)
            XiaomiActivityRawFile(
              id: '${(0x82 + i).toRadixString(16).padLeft(2, '0')}01af6a100400',
              data: Uint8List.fromList([0]),
            ),
          XiaomiActivityRawFile(
            id: '8201af6a1005d8',
            data: Uint8List.fromList([0]),
          ),
          XiaomiActivityRawFile(
            id: '8201af6a1002da',
            data: Uint8List.fromList([0]),
          ),
          if (invalidLatest)
            XiaomiActivityRawFile(id: '8201af6a1006d9', data: latestBytes),
        ];
        await store.saveActivityFiles(
          kind: DeviceKind.xiaomi,
          deviceId: deviceId,
          files: files,
        );
        await store.saveActivityFiles(
          kind: DeviceKind.xiaomi,
          deviceId: 'other-device',
          files: [XiaomiActivityRawFile(id: '8301af6a1006d9', data: bytes)],
        );
        if (latestState == 'missing') {
          await storage.remove('$deviceId/8201af6a1006d9.bin');
        } else if (latestState == 'truncated') {
          await storage.write('$deviceId/8201af6a1006d9.bin', Uint8List(1));
        }
        final counting = _CountingActivityStorage(root);
        HealthStore.activityStorageForTesting = counting;
        final overview = await store.overview(deviceId);
        expect(overview.workouts, hasLength(1));
        expect(counting.fileReads, [
          if (invalidLatest) '$deviceId/8201af6a1006d9.bin',
          '$deviceId/8101af6a1006d9.bin',
        ]);
        counting.fileReads.clear();
        await store.overview(deviceId);
        expect(counting.fileReads, isEmpty);
      },
    );
  }

  test(
    'historical lookup without summaries reads no activity contents',
    () async {
      final bytes = await File('test/device/xiaomi/fixtures/8101af6a1005d8.bin')
          .readAsBytes();
      await HealthStore().saveActivityFiles(
        kind: DeviceKind.xiaomi,
        deviceId: 'no-summary',
        files: [XiaomiActivityRawFile(id: '8101af6a1005d8', data: bytes)],
      );
      final counting = _CountingActivityStorage(root);
      HealthStore.activityStorageForTesting = counting;
      expect((await HealthStore().overview('no-summary')).workouts, isEmpty);
      expect(counting.fileReads, isEmpty);
    },
  );

  test(
    'concurrent queries preserve a synchronization completed during decoding',
    () async {
      const deviceId = 'concurrent-query';
      final store = HealthStore();
      final bytes = await File('test/device/xiaomi/fixtures/8101af6a1005d8.bin')
          .readAsBytes();
      await store.saveActivityFiles(
        kind: DeviceKind.xiaomi,
        deviceId: deviceId,
        files: [XiaomiActivityRawFile(id: '8101af6a1005d8', data: bytes)],
      );
      final today = DateTime.now();
      await store.write(
        deviceId,
        XiaomiHealthData(daily: [HealthDailySummary(date: today, steps: 10)]),
      );
      final blocked = _BlockingActivityStorage(root);
      HealthStore.activityStorageForTesting = blocked;
      final first = store.query(
        deviceId,
        start: DateTime(2020),
        end: DateTime(2030),
      );
      await blocked.started.future;
      final second = store.query(
        deviceId,
        start: DateTime(2020),
        end: DateTime(2030),
      );
      await store.write(
        deviceId,
        XiaomiHealthData(daily: [HealthDailySummary(date: today, steps: 20)]),
      );
      blocked.resume.complete();

      final results = await Future.wait([first, second]);
      expect(results.map((data) => data.daily.single.steps), everyElement(20));
      expect(HealthStore.getCached(deviceId)!.daily.single.steps, 20);
      expect(blocked.fileReads, 1);
    },
  );

  test(
    'saving activity files invalidates an empty historical workout lookup',
    () async {
      const deviceId = 'new-workout';
      final store = HealthStore();
      expect((await store.overview(deviceId)).workouts, isEmpty);
      final bytes = await File('test/device/xiaomi/fixtures/8101af6a1006d9.bin')
          .readAsBytes();
      await store.saveActivityFiles(
        kind: DeviceKind.xiaomi,
        deviceId: deviceId,
        files: [XiaomiActivityRawFile(id: '8101af6a1006d9', data: bytes)],
      );
      expect((await store.overview(deviceId)).workouts, isNotEmpty);
      await HealthStore.clearActivityFiles();
      expect((await store.overview(deviceId)).workouts, isEmpty);
    },
  );
}

class _BlockingActivityStorage extends IoAppDataDirectory {
  _BlockingActivityStorage(super.root);

  final started = Completer<void>();
  final resume = Completer<void>();
  int fileReads = 0;

  @override
  Future<Uint8List?> read(String path) async {
    if (path == 'index.json' && !started.isCompleted) {
      started.complete();
      await resume.future;
    }
    if (path.endsWith('.bin')) fileReads++;
    return super.read(path);
  }
}

class _CountingActivityStorage extends IoAppDataDirectory {
  _CountingActivityStorage(super.root);

  final fileReads = <String>[];

  @override
  Future<Uint8List?> read(String path) async {
    if (path.endsWith('.bin')) fileReads.add(path);
    return super.read(path);
  }
}
