import 'dart:io';

import 'package:oronbox/src/core/storage/app_storage_paths_io.dart';

import 'app_data_inventory.dart';

Future<void> cleanupAuxiliaryData(
  AppDataCategory category, {
  Set<String> protectedPaths = const {},
  AppStoragePaths? paths,
  Duration minimumAge = const Duration(days: 1),
}) async {
  final p = paths ?? await AppStoragePaths.current();
  final cutoff = DateTime.now().subtract(minimumAge);
  Future<String> identity(String path) async {
    final file = File(path);
    String resolved;
    try {
      resolved = await file.resolveSymbolicLinks();
    } on FileSystemException {
      resolved = file.absolute.uri.normalizePath().toFilePath();
    }
    return Platform.isWindows ? resolved.toLowerCase() : resolved;
  }

  final protected = {for (final path in protectedPaths) await identity(path)};
  Future<void> staleFiles(Directory root) async {
    if (await FileSystemEntity.type(root.path, followLinks: false) !=
        FileSystemEntityType.directory) {
      return;
    }
    await for (final entry in root.list(recursive: true, followLinks: false)) {
      if (await FileSystemEntity.type(entry.path, followLinks: false) !=
          FileSystemEntityType.file) {
        continue;
      }
      if (protected.contains(await identity(entry.path))) continue;
      try {
        if ((await entry.stat()).modified.isBefore(cutoff)) {
          await entry.delete();
        }
      } on FileSystemException {
        if (await entry.exists()) rethrow;
      }
    }
  }

  if (category == AppDataCategory.logs) {
    await staleFiles(Directory('${p.cache}/Crash Reports'));
  }
  if (category == AppDataCategory.documents) {
    final catalog = File('${p.support}/xiaomi_device_catalog_cache.json');
    if (await catalog.exists()) await catalog.delete();
  }
  if (category == AppDataCategory.downloads) {
    await staleFiles(Directory('${p.support}/apk'));
    await staleFiles(Directory('${p.temporary}/oronbox_downloads'));
  }
  if (category == AppDataCategory.cache) {
    final cache = Directory('${p.pluginCache}/plugins');
    if (await cache.exists()) {
      await for (final entry in cache.list(followLinks: false)) {
        if (entry is! Directory) continue;
        final id = entry.uri.pathSegments.where((s) => s.isNotEmpty).last;
        // A package directory may be installing or recovering; retain its cache.
        if (await Directory('${p.pluginSupport}/plugins/$id').exists()) {
          continue;
        }
        await staleFiles(entry);
      }
    }
    for (final root in {p.temporary, Directory.systemTemp.path}) {
      if (!await Directory(root).exists()) continue;
      await for (final entry in Directory(root).list(followLinks: false)) {
        final name = entry.uri.pathSegments.where((s) => s.isNotEmpty).last;
        if (entry is! File || !name.startsWith('oronbox-plugin-window-icon-')) {
          continue;
        }
        final owner = int.tryParse(name.split('-').last.split('.').first);
        if (owner == pid || protected.contains(await identity(entry.path))) {
          continue;
        }
        if ((await entry.stat()).modified.isBefore(cutoff)) {
          await entry.delete();
        }
      }
    }
  }
}

bool get canClearLegacyImages => !(Platform.isWindows || Platform.isLinux);
