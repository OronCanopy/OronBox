import 'dart:convert';
import 'dart:io';

import 'package:oronbox/src/core/storage/managed_temporary_files.dart';

import 'package:oronbox/src/device/xiaomi/engineering/miwear_engineering_system.dart';

class MiWearEngineeringTransferFiles {
  final _files = <String, File>{};
  int _fileSequence = 0;

  Future<Map<String, Object?>> create() async {
    final id = '${++_fileSequence}';
    final path = await ManagedTemporaryFiles.create(
      TemporaryFilePurpose.downloads,
      'engineering-$id.bin',
      (path) async {
        await File(path).create();
      },
    );
    final file = File(path);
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
    if (file != null) await ManagedTemporaryFiles.release(file.path);
  }

  Future<void> dispose() async {
    for (final file in _files.values) {
      await ManagedTemporaryFiles.release(file.path);
    }
    _files.clear();
  }
}
