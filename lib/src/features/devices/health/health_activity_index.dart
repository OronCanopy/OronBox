import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:oronbox/src/core/logging/logging_service.dart';
import 'package:oronbox/src/core/storage/app_data_directory.dart';

String activityPath(String deviceId, String id) {
  final clean = deviceId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
  if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(id)) {
    throw const FormatException('Invalid activity file ID');
  }
  return '${clean.isEmpty ? "default" : clean.toLowerCase()}/$id.bin';
}

class HealthActivityFile {
  const HealthActivityFile(this.id, this.path, this.bytes);
  final String id;
  final String path;
  final int bytes;
  DateTime? get timestamp {
    if (id.length != 14) return null;
    final seconds = int.tryParse(
      [for (var i = 6; i >= 0; i -= 2) id.substring(i, i + 2)].join(),
      radix: 16,
    );
    return seconds == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
  }
}

class DeviceActivityFiles {
  DeviceActivityFiles(this.deviceId, this.kind, this.deviceCode, this.files);
  final String deviceId;
  final String kind;
  final String? deviceCode;
  final List<HealthActivityFile> files;
}

class DeviceActivityIndex {
  DeviceActivityIndex(this.kind, this.deviceCode);
  final String kind;
  String? deviceCode;
  final ids = <String>{};
  final cursor = <String, int>{};
  DateTime? synced;

  Map<String, Object> toJson() => {
    'kind': kind,
    if (deviceCode != null) 'deviceCode': deviceCode!,
    'files': ids.toList(),
    if (cursor.isNotEmpty) 'cursor': cursor,
    if (synced != null) 'synced': synced!.millisecondsSinceEpoch,
  };
}

class HealthActivityIndex {
  final devices = <String, DeviceActivityIndex>{};
  bool dirty = false;

  DeviceActivityIndex device(String id, String kind, String? code) {
    if (id.isEmpty || !{'xiaomi', 'oplus'}.contains(kind))
      throw const FormatException('Invalid activity source');
    final device = devices.putIfAbsent(id, () {
      dirty = true;
      return DeviceActivityIndex(kind, code);
    });
    if (device.kind != kind)
      throw const FormatException('Activity source mismatch');
    if (code != null && code.isNotEmpty && code != device.deviceCode) {
      device.deviceCode = code;
      dirty = true;
    }
    return device;
  }

  Uint8List encode() =>
      utf8.encode(jsonEncode({'version': 2, 'devices': devices}));
  Future<void> commit(AppDataDirectory storage) async {
    if (dirty) await storage.write('index.json', encode());
  }

  static Future<HealthActivityIndex> load(AppDataDirectory storage) async {
    final bytes = await storage.read('index.json');
    if (bytes == null) return HealthActivityIndex();
    final data = jsonDecode(utf8.decode(bytes)) as Map;
    if (data['version'] == 2) return fromV2(data);
    final legacy = <String>{};
    final index = await migrate(data, storage.read, storage.write, legacy);
    await index.commit(storage);
    for (final path in legacy) {
      await storage.remove(path);
    }
    return index;
  }

  static HealthActivityIndex fromV2(Map data) {
    if (data['version'] != 2)
      throw const FormatException('Unknown activity index format');
    final index = HealthActivityIndex();
    for (final entry in (data['devices'] as Map).entries) {
      final value = entry.value as Map;
      final device = index.device(
        entry.key as String,
        value['kind'] as String,
        value['deviceCode'] as String?,
      );
      if (value['cursor'] case final Map cursor) {
        device.cursor.addAll(cursor.cast<String, int>());
      }
      if (value['synced'] case final int time) {
        device.synced = DateTime.fromMillisecondsSinceEpoch(time);
      }
      for (final id in (value['files'] as List).cast<String>()) {
        activityPath(entry.key as String, id);
        device.ids.add(id);
      }
    }
    index.dirty = false;
    return index;
  }

  // V1 may have multiple references to a single file, some with obsolete paths.
  // Its files could go missing on disk, so an unusable one drops only itself.
  static Future<HealthActivityIndex> migrate(
    Map data,
    Future<Uint8List?> Function(String) read,
    Future<void> Function(String, Uint8List) write,
    Set<String> obsolete,
  ) async {
    if (data['version'] != 1)
      throw const FormatException('Unknown activity index format');
    final rows = (data['snapshots'] ?? data['batches']) as List;
    final index = HealthActivityIndex()..dirty = true;
    final paths = <String, Set<String>>{};
    final owners = <String, (String, String)>{};
    var missing = 0, conflicts = 0;
    for (final row in rows.cast<Map>()) {
      final key = row['deviceId'] as String;
      final device = index.device(
        key,
        'xiaomi',
        index.devices[key]?.deviceCode ?? row['deviceCode'] as String?,
      );
      for (final file in (row['files'] as List).cast<Map>()) {
        final id = file['id'] as String;
        final target = activityPath(key, id);
        device.ids.add(id);
        owners[target] = (key, id);
        (paths[target] ??= <String>{target}).add(file['path'] as String);
      }
    }
    for (final entry in paths.entries) {
      Uint8List? selected;
      var exists = false;
      for (final path in entry.value) {
        validateDataPath(path);
        if (!path.endsWith('.bin'))
          throw const FormatException('Invalid activity path');
        final bytes = await read(path);
        if (bytes == null) continue;
        if (selected != null && !listEquals(selected, bytes)) {
          // The current path is read first; leave the other copy on disk.
          conflicts++;
          continue;
        }
        selected = bytes;
        if (path == entry.key) {
          exists = true;
        } else if (!paths.containsKey(path)) {
          obsolete.add(path);
        }
      }
      if (selected == null) {
        missing++;
        final (key, id) = owners[entry.key]!;
        final device = index.devices[key]!..ids.remove(id);
        if (device.ids.isEmpty) index.devices.remove(key);
        continue;
      }
      if (!exists) await write(entry.key, selected);
    }
    if (missing > 0 || conflicts > 0) {
      getLogger('HealthActivityIndex').warning(
        'Legacy activity index repaired missing=$missing conflicts=$conflicts',
      );
    }
    return index;
  }
}
