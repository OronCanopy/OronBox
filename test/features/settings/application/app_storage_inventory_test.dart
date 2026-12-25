import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/storage/app_storage_paths_io.dart';
import 'package:oronbox/src/features/settings/application/app_data_inventory.dart';
import 'package:oronbox/src/features/settings/application/app_data_inventory_io.dart';
import 'package:oronbox/src/features/settings/application/app_data_cleanup_io.dart';
import 'package:oronbox/src/features/settings/application/app_data_cleanup.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late AppStoragePaths paths;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('oronbox-inventory-complete-');
    paths = AppStoragePaths(
      support: '${root.path}/data',
      cache: '${root.path}/cache',
      temporary: '${root.path}/cache',
      pluginSupport: '${root.path}/data',
      pluginCache: '${root.path}/cache',
      webviews: ['${root.path}/webview', '${root.path}/cache/WebView'],
      webviewsComplete: true,
      additional: ['${root.path}/cache/../cache'],
      runtimeCaches: [
        '${root.path}/code_cache',
        '${root.path}/cache/oat_primary',
        '${root.path}/de_cache',
      ],
    );
  });
  tearDown(() => root.delete(recursive: true));
  Future<File> write(String name, int size) async {
    final file = File('${root.path}/$name');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(List.filled(size, 1));
    return file;
  }

  Map<AppDataCategory, AppDataUsage> values(AppDataInventory result) => {
    for (final usage in result.usage) usage.category: usage,
  };

  test(
    'metadata, image index, profiles and protected state have unique owners',
    () async {
      for (final entry in {
        'data/plugins/a/package/main.wasm': 11,
        'data/plugin_metadata/a/config.json': 7,
        'data/libCachedImageData.db': 13,
        'cache/libCachedImageData/picture': 17,
        'cache/WebView/Default/cache': 19,
        'webview/Profile 1/cookie': 23,
        'data/private/state.json': 29,
        'data/credentials/oauth.json': 31,
        'data/tasks/state.json': 37,
        'data/apk/old.apk': 41,
        'data/xiaomi_device_catalog_cache.json': 43,
        'data/unknown-future.bin': 47,
        'cache/imports/registered.json': 2,
        'code_cache/flutter.impeller.vkcache': 53,
        'cache/oat_primary/base.art': 59,
        'de_cache/com.android.opengl.shaders_cache': 61,
        'de_cache/com.android.skia.shaders_cache': 67,
        'cache/Crash Reports/report': 71,
        'data/profileInstalled': 73,
      }.entries) {
        await write(entry.key, entry.value);
      }
      final before = await root
          .list(recursive: true)
          .map((e) => e.path)
          .toList();
      final result = await collectFileInventory(paths: paths);
      for (final category in [
        AppDataCategory.configuration,
        AppDataCategory.runtime,
      ]) {
        await expectLater(
          cleanupApplicationDataCategory(category),
          throwsUnsupportedError,
        );
      }
      final usage = values(result);
      expect(usage[AppDataCategory.plugins]!.bytes, 18);
      expect(usage[AppDataCategory.images]!.bytes, 30);
      expect(usage[AppDataCategory.webview]!.bytes, 42);
      expect(usage[AppDataCategory.configuration]!.bytes, 172);
      expect(usage[AppDataCategory.runtime]!.bytes, 240);
      expect(usage[AppDataCategory.logs]!.bytes, 71);
      expect(usage[AppDataCategory.downloads]!.bytes, 41);
      expect(usage[AppDataCategory.documents]!.bytes, 43);
      expect(result.unclassified, ['${root.path}/data/unknown-future.bin']);
      expect(result.unclassifiedBytes, 47);
      expect(
        await root.list(recursive: true).map((e) => e.path).toList(),
        before,
      );
    },
  );

  test(
    'overlapping cache roots count each file once and ignore symbolic links',
    () async {
      await write('cache/oronbox/managed/downloads/lease/payload', 9);
      await write('cache/oronbox/managed/downloads/lease/.lease', 5);
      await write('cache/oronbox/managed/downloads/lease/.owner', 1);
      await write('outside', 100);
      await Link('${root.path}/cache/escape').create('${root.path}/outside');
      final usage = values(await collectFileInventory(paths: paths));
      expect(usage[AppDataCategory.downloads]!.bytes, 9);
      expect(usage[AppDataCategory.configuration]!.bytes, 6);
      expect(usage.values.fold<int>(0, (sum, u) => sum + (u.bytes ?? 0)), 15);
    },
  );

  test(
    'partial WebView coverage is never reported as an exact total',
    () async {
      await write('webview/default', 19);
      final partialPaths = AppStoragePaths(
        support: paths.support,
        cache: paths.cache,
        temporary: paths.temporary,
        pluginSupport: paths.pluginSupport,
        pluginCache: paths.pluginCache,
        webviews: paths.webviews,
      );
      final usage = values(await collectFileInventory(paths: partialPaths));
      expect(usage[AppDataCategory.webview]!.bytes, 19);
      expect(usage[AppDataCategory.webview]!.partial, isTrue);
    },
  );

  test(
    'shared temporary files of other apps are neither scanned nor claimed',
    () async {
      final temp = Directory('${root.path}/shared');
      await temp.create();
      await write('shared/libCachedImageData/foreign', 99);
      await write('shared/file_picker/foreign', 88);
      await write('shared/oronbox/images/ours', 7);
      final sharedPaths = AppStoragePaths(
        support: paths.support,
        cache: paths.cache,
        temporary: temp.path,
        pluginSupport: paths.pluginSupport,
        pluginCache: paths.pluginCache,
        temporaryShared: true,
      );
      final result = values(await collectFileInventory(paths: sharedPaths));
      expect(result[AppDataCategory.images]!.bytes, 7);
      expect(result[AppDataCategory.downloads]!.bytes, 0);
      expect(result[AppDataCategory.downloads]!.partial, isTrue);
    },
  );

  test('stale APKs and orphan cache clear while referenced and installed data survive', () async {
    final old = DateTime.now().subtract(const Duration(days: 3));
    for (final path in [
      'data/apk/stale.apk',
      'data/apk/queued.apk',
      'data/apk/linked.apk',
      'cache/Crash Reports/expired',
      'cache/plugins/orphan/payload',
      'cache/plugins/installed/payload',
    ]) {
      await (await write(path, 10)).setLastModified(old);
    }
    await write('data/plugins/installed/package/manifest.json', 1);
    await write('data/plugin_metadata/orphan/config.json', 2);
    await write('data/private/state.json', 3);
    await write('data/apk/current.apk', 4);
    await write('cache/Crash Reports/current', 5);
    final alias = await Link('${root.path}/queued-alias.apk')
        .create('${root.path}/data/apk/linked.apk');
    await cleanupAuxiliaryData(
      AppDataCategory.downloads,
      paths: paths,
      protectedPaths: {'${root.path}/data/apk/../apk/queued.apk', alias.path},
    );
    await cleanupAuxiliaryData(AppDataCategory.cache, paths: paths);
    await cleanupAuxiliaryData(AppDataCategory.logs, paths: paths);
    expect(
      await File('${root.path}/cache/Crash Reports/expired').exists(),
      isFalse,
    );
    expect(await File('${root.path}/data/apk/stale.apk').exists(), isFalse);
    expect(
      await File('${root.path}/cache/plugins/orphan/payload').exists(),
      isFalse,
    );
    for (final path in [
      'data/apk/queued.apk',
      'data/apk/current.apk',
      'data/apk/linked.apk',
      'cache/Crash Reports/current',
      'cache/plugins/installed/payload',
      'data/plugin_metadata/orphan/config.json',
      'data/private/state.json',
    ]) {
      expect(await File('${root.path}/$path').exists(), isTrue, reason: path);
    }
  });
}
