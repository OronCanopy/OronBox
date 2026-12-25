import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:oronbox/src/core/storage/app_data_directory.dart';
import 'package:oronbox/src/core/storage/data_archive.dart';
import 'package:oronbox/src/device/oplus/protocol/oplus_activity_file.dart';

import 'health_activity_index.dart';

class HealthActivityArchive {
  HealthActivityArchive(this.index, this.files);
  final HealthActivityIndex index;
  final Map<String, Uint8List> files;

  Uint8List zip() {
    final archive = Archive();
    for (final entry in {...files, 'index.json': index.encode()}.entries) {
      archive.addFile(ArchiveFile(entry.key, entry.value.length, entry.value));
    }
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  static Future<HealthActivityArchive> export(
    AppDataDirectory storage, {
    String? deviceId,
    String? fileId,
  }) async {
    final source = await HealthActivityIndex.load(storage);
    final selected = HealthActivityIndex();
    final files = <String, Uint8List>{};
    for (final entry in source.devices.entries) {
      if (deviceId != null && entry.key != deviceId) continue;
      for (final id in entry.value.ids) {
        if (fileId != null && id != fileId) continue;
        final path = activityPath(entry.key, id);
        final data = await storage.read(path);
        if (data == null) {
          if (fileId != null) {
            throw const FormatException('Missing activity file');
          }
          // One lost file must not block backing up the others.
          continue;
        }
        files[path] = data;
        selected
            .device(entry.key, entry.value.kind, entry.value.deviceCode)
            .ids
            .add(id);
      }
    }
    return HealthActivityArchive(selected, files);
  }

  static Future<HealthActivityArchive> unzip(Uint8List bytes) => decode(
    readDataArchive(bytes, maxBytes: 128 * 1024 * 1024, maxFiles: 4096),
  );

  static Future<HealthActivityArchive> decode(
    Map<String, Uint8List> entries,
  ) async {
    final files = <String, Uint8List>{};
    Map? json;
    Map? manifest;
    for (final entry in entries.entries) {
      final path = entry.key.replaceFirst(RegExp(r'^(health/raw/|raw/)'), '');
      validateDataPath(path);
      if (path == 'index.json')
        json = jsonDecode(utf8.decode(entry.value)) as Map;
      if (path == 'manifest.json')
        manifest = jsonDecode(utf8.decode(entry.value)) as Map;
      if (path.endsWith('.bin')) files[path] = entry.value;
    }
    if (json == null) {
      final index = HealthActivityIndex();
      final normalized = <String, Uint8List>{};
      for (final entry in files.entries) {
        final parts = entry.key.split('/');
        final key =
            manifest?['deviceId'] as String? ??
            (parts.length >= 2 ? parts[parts.length - 2] : 'imported');
        final id = parts.last.substring(0, parts.last.length - 4);
        index
            .device(key, 'xiaomi', manifest?['deviceCode'] as String?)
            .ids
            .add(id);
        normalized[activityPath(key, id)] = entry.value;
      }
      return HealthActivityArchive(index, normalized);
    }
    final obsolete = <String>{};
    final legacy = json['version'] == 1;
    final index = legacy
        ? await HealthActivityIndex.migrate(json, (p) async => files[p], (
            p,
            b,
          ) async {
            files[p] = b;
          }, obsolete)
        : HealthActivityIndex.fromV2(json);
    for (final path in obsolete) {
      files.remove(path);
    }
    final expected = {
      for (final e in index.devices.entries)
        for (final id in e.value.ids) activityPath(e.key, id),
    };
    if (legacy) files.removeWhere((path, _) => !expected.contains(path));
    if (expected.length != files.length || !expected.containsAll(files.keys))
      throw const FormatException('Activity index does not match files');
    for (final e in index.devices.entries) {
      if (e.value.kind != 'oplus') continue;
      for (final id in e.value.ids) {
        OPlusActivityFile.scan(
          id,
          files[activityPath(e.key, id)]!,
          onSegment: (_) {},
        );
      }
    }
    return HealthActivityArchive(index, files);
  }
}
