import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:oronbox/src/core/storage/app_storage_paths_io.dart';
import 'package:oronbox/src/core/storage/managed_temporary_files_io.dart'
    show registeredImports;

import 'app_data_inventory.dart';

Future<Map<AppDataCategory, int>> collectFileUsage() async => {
  for (final usage in (await collectFileInventory()).usage)
    if (usage.bytes != null) usage.category: usage.bytes!,
};

Future<AppStorageSummary?> collectSystemSummary() async {
  if (defaultTargetPlatform != TargetPlatform.android) return null;
  try {
    final result = await appStorageChannel.invokeMapMethod<String, Object?>(
      'summary',
    );
    if (result == null) return null;
    final app = (result['app'] as num).toInt();
    final data = (result['data'] as num).toInt();
    final cache = (result['cache'] as num).toInt();
    if (app < 0 || data < 0 || cache < 0 || cache > data) return null;
    return AppStorageSummary(app: app, data: data, cache: cache);
  } on MissingPluginException {
    return null;
  } on PlatformException {
    return null;
  }
}

Future<AppDataInventory> collectFileInventory({AppStoragePaths? paths}) async {
  final p = paths ?? await AppStoragePaths.current();
  final rules = <String, AppDataCategory>{};
  void add(AppDataCategory category, String path) =>
      rules[_path(path)] = category;
  for (final entry in {
    'creator': AppDataCategory.creator,
    'health': AppDataCategory.health,
    'zeppos': AppDataCategory.zeppos,
    'logs': AppDataCategory.logs,
    'storage/restore': AppDataCategory.recovery,
    'runtimes': AppDataCategory.plugins,
    'ai/models': AppDataCategory.models,
    'ai/runtimes': AppDataCategory.models,
    'tasks': AppDataCategory.configuration,
    'apk': AppDataCategory.downloads,
    'private': AppDataCategory.configuration,
    'credentials': AppDataCategory.configuration,
    'webview': AppDataCategory.configuration,
    'local-server': AppDataCategory.configuration,
    'debug-server': AppDataCategory.configuration,
    'wasm': AppDataCategory.configuration,
    'storage/maintenance': AppDataCategory.configuration,
    'shared_preferences.json': AppDataCategory.configuration,
  }.entries) {
    add(entry.value, '${p.support}/${entry.key}');
  }
  add(AppDataCategory.plugins, '${p.pluginSupport}/plugins');
  add(AppDataCategory.plugins, '${p.pluginSupport}/plugin_metadata');
  add(AppDataCategory.cache, '${p.pluginCache}/plugins');
  add(AppDataCategory.compilation, '${p.cache}/wasm/compiled');
  add(AppDataCategory.documents, '${p.cache}/documents');
  add(AppDataCategory.downloads, '${p.cache}/imports');
  add(AppDataCategory.configuration, '${p.cache}/imports/registered.json');
  add(AppDataCategory.images, '${p.temporary}/oronbox/images');
  add(AppDataCategory.downloads, '${p.temporary}/oronbox/managed');
  for (final name in ['libCachedImageData', 'oronboxImageCache']) {
    for (final suffix in [
      '.db',
      '.db-wal',
      '.db-shm',
      '.db-journal',
      '.json',
    ]) {
      add(AppDataCategory.images, '${p.support}/$name$suffix');
    }
  }
  add(
    AppDataCategory.documents,
    '${p.support}/xiaomi_device_catalog_cache.json',
  );
  final sharedTemporary = p.temporaryShared;
  if (!sharedTemporary) {
    add(AppDataCategory.images, '${p.temporary}/libCachedImageData');
    for (final name in ['file_picker', 'flutter_file_picker', 'file_open']) {
      add(AppDataCategory.downloads, '${p.temporary}/$name');
    }
  }
  for (final root in p.webviews) {
    add(AppDataCategory.webview, root);
  }
  for (final root in p.runtimeCaches) {
    add(AppDataCategory.runtime, root);
  }
  for (final name in [
    'profileInstalled',
    'profileinstaller_profileWrittenFor_lastUpdateTime.dat',
    'oauth.lock',
  ]) {
    add(AppDataCategory.configuration, '${p.support}/$name');
  }
  add(AppDataCategory.logs, '${p.cache}/Crash Reports');
  for (final root in p.additional) {
    if (root.endsWith('.plist')) add(AppDataCategory.configuration, root);
    for (final name in ['shared_prefs', 'no_backup']) {
      add(AppDataCategory.configuration, '$root/$name');
    }
  }
  final roots = <String>{
    p.support,
    p.cache,
    p.pluginSupport,
    p.pluginCache,
    '${p.temporary}/oronbox',
    ...p.additional,
    ...p.webviews,
    ...p.runtimeCaches,
    if (!sharedTemporary) p.temporary,
  }.map(_path).toSet();
  if (paths == null) {
    for (final path in await registeredImports()) {
      roots.add(_path(path));
      add(AppDataCategory.downloads, path);
    }
  }
  // Shared temporary roots are enumerated only for our explicit filename prefixes.
  for (final root in {p.temporary, Directory.systemTemp.path}) {
    if (!await Directory(root).exists()) continue;
    await for (final file in Directory(root).list(followLinks: false)) {
      final leaf = file.uri.pathSegments.where((s) => s.isNotEmpty).last;
      if (leaf.startsWith('miwear-engineering-') ||
          leaf.startsWith('oronbox_queue_') ||
          leaf == 'oronbox_downloads') {
        roots.add(_path(file.path));
        add(AppDataCategory.downloads, file.path);
      } else if (leaf.startsWith('oronbox-plugin-window-icon-')) {
        roots.add(_path(file.path));
        add(AppDataCategory.cache, file.path);
      }
    }
  }
  for (final rule in rules.entries.toList()) {
    try {
      rules[_path(await File(rule.key).resolveSymbolicLinks())] = rule.value;
    } on FileSystemException {
      // Missing categories have no files to count.
    }
  }
  final entries = rules.entries.toList()
    ..sort((a, b) => b.key.length.compareTo(a.key.length));
  final sizes = {for (final c in AppDataCategory.values) c: 0};
  final partial = <AppDataCategory>{};
  final unknown = <String>[];
  var unknownBytes = 0;
  final visited = <String>{};
  Future<void> record(File file) async {
    final path = _path(file.path);
    final identity = _path(await file.resolveSymbolicLinks());
    if (!visited.add(identity)) return;
    final match = entries
        .where((rule) => _within(identity, rule.key))
        .firstOrNull;
    AppDataCategory? category = match?.value;
    if (path.endsWith('/.lock') ||
        RegExp(r'/(?:managed/[^/]+/[^/]+|plugins-[^/]+)/\.(?:owner|lease)$')
                .hasMatch(path) &&
            _within(path, _path('${p.temporary}/oronbox'))) {
      category = AppDataCategory.configuration;
    }
    if (category == null &&
        path.startsWith(_path('${p.temporary}/oronbox/plugins-'))) {
      category = AppDataCategory.cache;
    }
    if (category == null) {
      unknown.add(path);
      unknownBytes += await file.length();
      return;
    }
    try {
      sizes[category] = sizes[category]! + await file.length();
    } on FileSystemException {
      if (await file.exists()) partial.add(category);
    }
  }

  final minimalRoots = roots.where(
    (root) => !roots.any((other) => root != other && _within(root, other)),
  );
  for (final root in minimalRoots) {
    try {
      final type = await FileSystemEntity.type(root, followLinks: false);
      if (type == FileSystemEntityType.file) {
        await record(File(root));
      }
      if (type != FileSystemEntityType.directory) continue;
      await for (final entry in Directory(
        root,
      ).list(recursive: true, followLinks: false)) {
        if (await FileSystemEntity.type(entry.path, followLinks: false) ==
            FileSystemEntityType.file) {
          await record(File(entry.path));
        }
      }
    } on FileSystemException {
      partial.addAll(AppDataCategory.values);
    }
  }
  if (!p.webviewsComplete) partial.add(AppDataCategory.webview);
  if (sharedTemporary) partial.add(AppDataCategory.downloads);
  if (sharedTemporary &&
      await File('${p.support}/libCachedImageData.json').exists()) {
    partial.add(AppDataCategory.images);
  }
  unknown.sort();
  return AppDataInventory(
    [
      for (final c in appDataDisplayOrder)
        AppDataUsage(
          c,
          c == AppDataCategory.webview && p.webviews.isEmpty ? null : sizes[c],
          partial: partial.contains(c),
        ),
    ],
    unclassified: unknown,
    unclassifiedBytes: unknownBytes,
  );
}

String _path(String path) {
  final value = File(path).absolute.uri
      .normalizePath()
      .toFilePath()
      .replaceAll('\\', '/')
      .replaceAll(RegExp(r'/+'), '/');
  return Platform.isWindows ? value.toLowerCase() : value;
}

bool _within(String path, String root) =>
    path == root || path.startsWith('$root/');
