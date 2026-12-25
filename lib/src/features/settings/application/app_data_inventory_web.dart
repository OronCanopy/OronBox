import 'package:oronbox/src/features/plugins/storage/plugin_storage.dart';
import 'package:oronbox/src/features/plugins/storage/plugin_storage_web.dart';

import 'app_data_inventory.dart';

import 'dart:convert';

import 'package:web/web.dart' as web;
import 'package:oronbox/src/core/storage/app_data_directory_web.dart'
    show readExistingWebFileSizes;

Future<Map<AppDataCategory, int>> collectFileUsage() async {
  Map<PluginStorageArea, int> usage;
  try {
    usage = await collectWebPluginStorageUsage();
  } on StateError {
    return {AppDataCategory.compilation: 0};
  }
  return {
    AppDataCategory.plugins:
        (usage[PluginStorageArea.package] ?? 0) +
        (usage[PluginStorageArea.data] ?? 0),
    AppDataCategory.cache:
        (usage[PluginStorageArea.cache] ?? 0) +
        (usage[PluginStorageArea.temporary] ?? 0),
    AppDataCategory.compilation: 0,
  };
}

Future<AppDataInventory> collectFileInventory() async {
  final sizes = await collectFileUsage();
  final files = await readExistingWebFileSizes('oronbox.data');
  final unknown = <String>[];
  var unknownBytes = 0;
  final rules = {
    'health/': AppDataCategory.health,
    'creator/': AppDataCategory.creator,
    'ai/': AppDataCategory.models,
    'runtimes/': AppDataCategory.plugins,
    'private/': AppDataCategory.configuration,
    'credentials/': AppDataCategory.configuration,
    'tasks/': AppDataCategory.configuration,
    'storage/restore/': AppDataCategory.recovery,
    'wasm/': AppDataCategory.configuration,
    'webview/': AppDataCategory.configuration,
    'cache/imports/registered.json': AppDataCategory.configuration,
    'cache/imports/': AppDataCategory.downloads,
    'logs/': AppDataCategory.logs,
    'zeppos/': AppDataCategory.zeppos,
    'cache/documents/': AppDataCategory.documents,
  };
  for (final entry in (files ?? <String, int>{}).entries) {
    final category = rules.entries
        .where((r) => entry.key.startsWith(r.key))
        .firstOrNull
        ?.value;
    if (category == null) {
      unknown.add(entry.key);
      unknownBytes += entry.value;
      continue;
    }
    sizes[category] = (sizes[category] ?? 0) + entry.value;
  }
  var preferences = 0;
  for (var i = 0; i < web.window.localStorage.length; i++) {
    final key = web.window.localStorage.key(i)!;
    if (key.startsWith('flutter.')) {
      preferences +=
          utf8.encode(key).length +
          utf8.encode(web.window.localStorage.getItem(key) ?? '').length;
    }
  }
  sizes[AppDataCategory.configuration] =
      (sizes[AppDataCategory.configuration] ?? 0) + preferences;
  return AppDataInventory(
    [
      for (final c in appDataDisplayOrder)
        AppDataUsage(
          c,
          sizes[c],
          partial: files == null || c == AppDataCategory.configuration,
        ),
    ],
    unclassified: unknown,
    unclassifiedBytes: unknownBytes,
  );
}

Future<AppStorageSummary?> collectSystemSummary() async => null;
