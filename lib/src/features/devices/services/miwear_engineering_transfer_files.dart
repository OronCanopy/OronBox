import 'dart:convert';
import 'dart:io';

import 'package:oronbox/src/device/xiaomi/engineering/miwear_engineering_system.dart';

class MiWearEngineeringTransferFiles {
  final _files = <String, File>{};
  Future<Directory>? _temporaryDirectory;
  int _fileSequence = 0;

  Future<Map<String, Object?>> create() async {
    final directory = await (_temporaryDirectory ??= Directory.systemTemp
        .createTemp('miwear-engineering-'));
    final id = '${++_fileSequence}';
    final file = File('${directory.path}/$id');
    await file.create();
    _files[id] = file;
    return {'id': id};
  }

  File file(String id) {
    final file = _files[id];
    if (file == null) {
      throw const MiWearEngineeringException(
        'engineering_response',
        'engineering_response',
      );
    }
    return file;
  }

  Future<void> append(String id, String data) =>
      file(id)
          .writeAsBytes(base64Decode(data), mode: FileMode.append, flush: true);

  Future<Map<String, Object?>> read(String id, int offset) async {
    final handle = await file(id).open();
    try {
      await handle.setPosition(offset);
      final data = await handle.read(64 * 1024);
      return {
        'bytes': base64Encode(data),
        'end': offset + data.length >= await handle.length(),
      };
    } finally {
      await handle.close();
    }
  }

  Future<void> release(String id) async {
    final file = _files.remove(id);
    if (file != null && await file.exists()) await file.delete();
  }

  Future<void> dispose() async {
    final pending = _temporaryDirectory;
    final directory = pending == null ? null : await pending;
    _temporaryDirectory = null;
    if (directory != null && await directory.exists()) {
      await directory.delete(recursive: true);
    }
    _files.clear();
  }
}
