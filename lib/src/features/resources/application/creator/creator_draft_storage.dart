import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:oronbox/src/core/storage/app_data_directory.dart';

abstract interface class CreatorDraftStorage {
  Future<Uint8List?> read(String key);
  Future<void> write(String key, Uint8List bytes);
  Future<void> remove(String key);
  Future<List<String>> keys();
  Future<void> close();
}

Future<CreatorDraftStorage> createCreatorDraftStorage() async =>
    _ManagedDraftStorage(await openAppDataDirectory('creator'));

class _ManagedDraftStorage implements CreatorDraftStorage {
  _ManagedDraftStorage(this.directory);
  final _lockZone = Object();
  Future<T> locked<T>(Future<T> Function() action) {
    if (Zone.current[_lockZone] == true) return action();
    return directory.exclusive(
      () => runZoned(action, zoneValues: {_lockZone: true}),
    );
  }

  final AppDataDirectory directory;
  String _path(String key) => 'files/${sha256.convert(utf8.encode(key))}';
  Future<Map<String, dynamic>> _index() async {
    final bytes = await directory.read('index.json');
    return bytes == null
        ? {}
        : (jsonDecode(utf8.decode(bytes)) as Map).cast<String, dynamic>();
  }

  Future<void> _save(Map<String, dynamic> index) => directory.write(
    'index.json',
    Uint8List.fromList(utf8.encode(jsonEncode(index))),
  );
  @override
  Future<Uint8List?> read(String key) =>
      locked(() => directory.read(_path(key)));
  @override
  Future<void> write(String key, Uint8List bytes) => locked(() async {
    final index = await _index();
    await directory.write(_path(key), bytes);
    index[key] = true;
    await _save(index);
  });
  @override
  Future<void> remove(String key) => locked(() async {
    final index = await _index();
    index.remove(key);
    await _save(index);
    await directory.remove(_path(key));
  });
  @override
  Future<List<String>> keys() => locked(() async {
    final index = await _index();
    final paths = index.keys.map(_path).toSet();
    // Recover payloads left between the atomic payload and index writes.
    for (final file in await directory.files()) {
      if (file.path.startsWith('files/') && !paths.contains(file.path)) {
        await directory.remove(file.path);
      }
    }
    return index.keys.toList();
  });
  @override
  Future<void> close() async {}
}

Future<T> creatorStorageTransaction<T>(
  CreatorDraftStorage storage,
  Future<T> Function() action,
) => storage is _ManagedDraftStorage ? storage.locked(action) : action();
