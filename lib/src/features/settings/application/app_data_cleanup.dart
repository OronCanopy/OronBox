import 'package:oronbox/src/core/javascript/runtime_asset_maintenance.dart';
import 'package:oronbox/src/core/asr/asr_runtime.dart';
import 'package:oronbox/src/core/javascript/python_runtime_assets.dart';
import 'package:oronbox/src/core/wasm/wasm_compilation_cache.dart';

import 'dart:convert';

import 'package:oronbox/src/core/services/app_image_cache.dart';
import 'package:flutter/painting.dart';
import 'package:oronbox/src/features/plugins/storage/plugin_storage.dart';
import 'package:oronbox/src/features/plugins/storage/plugin_storage_factory.dart';

import 'package:oronbox/src/core/asr/asr_model_store.dart';

import 'package:oronbox/src/core/storage/app_data_directory.dart';
import 'package:oronbox/src/core/storage/managed_temporary_files.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/features/devices/health/health_store.dart';

import 'package:oronbox/src/app/webview/app_webview_session.dart';

import 'app_data_inventory.dart';
import 'app_data_cleanup_stub.dart'
    if (dart.library.io) 'app_data_cleanup_io.dart'
    as platform;

Future<bool> cleanupApplicationDataCategory(AppDataCategory category) async {
  switch (category) {
    case AppDataCategory.webview:
      return AppWebViewSession.clearCache();
    case AppDataCategory.creator:
      await _clearDirectory(await openAppDataDirectory('creator'));
    case AppDataCategory.health:
      await HealthStore.maintenance(() async {
        await HealthStore.clearActivityFiles();
        final prefs = SharedPrefsService.instance;
        for (final key
            in prefs.keys
                .where((key) => key.startsWith('health_data_v'))
                .toList()) {
          await prefs.remove(key);
        }
        await HealthStore.deleteLegacyDatabaseFiles();
        HealthStore.clearCache();
        healthDataRevision.value++;
      });
    case AppDataCategory.cache:
      await _clearPluginCache();
    case AppDataCategory.compilation:
      await WasmCompilationCache.clear();
      await RuntimeAssetMaintenance.cleanupObsolete();
      await PythonRuntimeAssets.cleanupUnused(clearStaging: true);
    case AppDataCategory.images:
      await clearAppImageCache(clearLegacy: platform.canClearLegacyImages);
      PaintingBinding.instance.imageCache.clear();
    case AppDataCategory.models:
      await AsrModelStore.deleteAll();
      await cleanupAsrRuntimes();
    case AppDataCategory.documents:
      await platform.cleanupAuxiliaryData(category);
      await _clearDirectory(
        await openAppDataDirectory(
          'documents/legal',
          location: AppStorageLocation.cache,
        ),
      );
    case AppDataCategory.downloads:
      await _clearUnusedDownloads();
    case AppDataCategory.logs:
      await _clearDirectory(await openAppDataDirectory('logs'));
      await platform.cleanupAuxiliaryData(category);
    case AppDataCategory.zeppos:
      await _clearDirectory(await openAppDataDirectory('zeppos'));
    case AppDataCategory.plugins:
      final plugins = await createPluginStorage();
      try {
        final installed = await plugins.loadInstalled();
        for (final plugin in installed) {
          await plugins.removePlugin(plugin.manifest.id);
        }
      } finally {
        await plugins.close();
      }
      await PythonRuntimeAssets.clearDownloaded();
      await RuntimeAssetMaintenance.cleanupObsolete();
    case AppDataCategory.runtime:
    case AppDataCategory.configuration:
    case AppDataCategory.recovery:
      throw UnsupportedError('This application data category is protected');
  }
  return false;
}

Future<void> _clearDirectory(AppDataDirectory directory) async {
  await directory.exclusive(() async {
    for (final file in await directory.files(includeTemporary: true)) {
      await directory.remove(file.path);
    }
  });
}

Future<void> _clearPluginCache() async {
  final plugins = await createPluginStorage();
  try {
    for (final plugin in await plugins.loadInstalled()) {
      for (final area in ['cache', 'temp']) {
        for (final file in await plugins.listDirectory(
          plugin.manifest.id,
          PluginStoragePath.parse('/$area'),
        )) {
          await plugins.removeFile(
            plugin.manifest.id,
            PluginStoragePath.parse(file.path),
          );
        }
      }
    }
  } finally {
    await plugins.close();
  }
  await cleanupPluginTemporaryFiles();
  await platform.cleanupAuxiliaryData(AppDataCategory.cache);
}

/// Only expired, unowned files are reclaimable. Queued paths remain intact.
Future<bool> cleanupApplicationCache() async {
  await WasmCompilationCache.clear();
  await RuntimeAssetMaintenance.cleanupObsolete();
  await PythonRuntimeAssets.cleanupUnused(clearStaging: true);
  await clearAppImageCache(clearLegacy: platform.canClearLegacyImages);
  PaintingBinding.instance.imageCache.clear();
  await _clearPluginCache();
  await AsrModelStore.cleanupUnused();
  await cleanupAsrRuntimes();
  await _clearUnusedDownloads();
  await _clearDirectory(
    await openAppDataDirectory(
      'documents/legal',
      location: AppStorageLocation.cache,
    ),
  );
  await platform.cleanupAuxiliaryData(AppDataCategory.documents);
  return AppWebViewSession.clearCache();
}

Future<void> _clearUnusedDownloads() async {
  final tasks = await openAppDataDirectory('tasks');
  final paths = <String>{};
  await tasks.exclusive(() async {
    final bytes = await tasks.read('state.json');
    void visit(Object? value) {
      if (value is String) {
        paths.add(value);
        if (value.trimLeft().startsWith('{') ||
            value.trimLeft().startsWith('[')) {
          visit(jsonDecode(value));
        }
      }
      if (value is Map) value.values.forEach(visit);
      if (value is List) value.forEach(visit);
    }

    if (bytes != null) visit(jsonDecode(utf8.decode(bytes)));
    await ManagedTemporaryFiles.cleanup(protectedPaths: paths);
    await ManagedTemporaryFiles.cleanupImports(protectedPaths: paths);
    await platform.cleanupAuxiliaryData(
      AppDataCategory.downloads,
      protectedPaths: paths,
    );
  });
}
