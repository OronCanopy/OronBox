part of 'glyphix_mas.dart';

class _PluginWorker {
  final js = QuickJsWasmRuntime();
  final _files = <String, Uint8List>{};
  final _requests = <Object, CancelToken>{};
  bool _closed = false;
  Future<void> _fileQueue = Future.value();

  Future<void> close() {
    _closed = true;
    for (final request in _requests.values) {
      request.cancel();
    }
    _files.clear();
    return js.close();
  }

  static Uint8List _bytes(Object? data) {
    if (data is String) return utf8.encode(data);
    if (data is! List || data.any((n) => n is! int || n < 0 || n > 255)) {
      throw const FormatException();
    }
    return Uint8List.fromList(data.cast<int>());
  }

  Future<AppDataDirectory?> _directory(
    GlyphixMas mas,
    String app,
    String path,
  ) async {
    if (path.startsWith('memory://') ||
        path.startsWith('tmp://') ||
        path.startsWith('internal://tmp/')) {
      return null;
    }
    if (mas.deviceId == null) return null;
    final device = sha256.convert(utf8.encode(mas.deviceId!()));
    return openAppDataDirectory(
      'glyphix/$device/files/$app',
      location:
          path.startsWith('cache://') || path.startsWith('internal://cache/')
          ? AppStorageLocation.cache
          : AppStorageLocation.data,
    );
  }

  String _fileKey(String path) => sha256.convert(utf8.encode(path)).toString();

  Future<Uint8List?> _read(GlyphixMas mas, String app, String path) async {
    final existing = _files[path];
    if (existing != null) return existing;
    final store = await _directory(mas, app, path);
    final data = await store?.read(_fileKey(path));
    if (data != null) _remember(path, data);
    return data;
  }

  Future<void> _save(
    GlyphixMas mas,
    String app,
    String path,
    Uint8List data,
  ) async {
    _remember(path, data);
    final store = await _directory(mas, app, path);
    if (store != null) {
      await store.exclusive(() async {
        if (_closed) throw StateError('Plugin stopped');
        await store.write(_fileKey(path), data);
      });
    }
  }

  void _remember(String path, Uint8List data) {
    if (_closed) throw StateError('Plugin stopped');
    final used = _files.values.fold(0, (n, b) => n + b.length);
    if (path.isEmpty ||
        path.length > 512 ||
        (!_files.containsKey(path) && _files.length >= 128) ||
        used - (_files[path]?.length ?? 0) + data.length > 16 * 1024 * 1024) {
      throw StateError('Plugin storage limit');
    }
    _files[path] = data;
  }

  Future<Object?> call(GlyphixMas mas, String app, String name, Map o) {
    if (const {'access', 'remove', 'read', 'write'}.contains(name)) {
      final job = _fileQueue.then((_) => _call(mas, app, name, o));
      _fileQueue = job.then<void>((_) {}, onError: (Object _, StackTrace _) {});
      return job;
    }
    return _call(mas, app, name, o);
  }

  Future<Object?> _call(GlyphixMas mas, String app, String name, Map o) async {
    if (_closed) throw StateError('Plugin stopped');
    switch (name) {
      case 'rsa':
      case 'sign':
      case 'verify':
        final (meta, bytes) = mas._run(
          await mas._module,
          'rsa',
          {
            'method': name,
            'seed': _cipherSeed(),
            'key': o['key'],
            'algorithm': o['algorithm'],
            'signature': o['signature'],
            'action': o['action'],
            'transformation': o['transformation'],
          },
          name == 'rsa' && o['action'] == 'decrypt' && o['data'] is String
              ? base64Decode(o['data'])
              : _bytes(o['data']),
        );
        return meta['value'] ?? bytes;
      case 'hash':
      case 'hmac':
      case 'base64Encode':
      case 'base64Decode':
        final (meta, value) = mas._run(await mas._module, 'digest', {
          'method': name,
          'algorithm': o['algorithm'],
          'encode': o['encode'],
          if (name == 'hmac') 'key': base64Encode(_bytes(o['key'])),
        }, _bytes(o['data']));
        return meta['value'] ?? value;
      case 'access':
        return await _read(mas, app, o['uri']) != null;
      case 'remove':
        final path = o['uri'] as String;
        final found = await _read(mas, app, path) != null;
        final store = await _directory(mas, app, path);
        if (store != null) {
          await store.exclusive(() async {
            if (_closed) throw StateError('Plugin stopped');
            await store.remove(_fileKey(path));
          });
        }
        _files.remove(path);
        return found;
      case 'read':
        final file = (await _read(mas, app, o['uri']))!;
        final offset = o['position'] as int? ?? 0;
        final length = o['length'] as int? ?? file.length - offset;
        return Uint8List.sublistView(file, offset, offset + length);
      case 'write':
        final path = o['uri'] as String;
        final data = _bytes(o['data']);
        final old = await _read(mas, app, path);
        await _save(
          mas,
          app,
          path,
          old != null && o['append'] == true
              ? (BytesBuilder(copy: false)
                      ..add(old)
                      ..add(data))
                    .takeBytes()
              : data,
        );
        return data.length;
      case 'cancel':
        _requests[o['id']]?.cancel();
        return null;
      case 'download':
      case 'fetch':
        final download = name == 'download';
        final id = download ? o['id'] as int : Object();
        if (_requests.containsKey(id)) throw StateError('Duplicate request');
        final token = _requests[id] = CancelToken();
        try {
          final result = await mas.pluginFetch!(
            download ? {...o, 'responseType': 'arraybuffer'} : o,
            token,
          );
          if (!download) return result;
          if (result['code'] != 200) throw StateError('Plugin download failed');
          await _save(mas, app, o['filename'], result['data']);
          return o['filename'];
        } finally {
          _requests.remove(id);
        }
      case 'crop':
        final bytes = (await _read(mas, app, o['src']))!;
        final width = o['destWidth'] as int, height = o['destHeight'] as int;
        final radius = o['borderRadius'] as int? ?? 0;
        if (width < 1 || height < 1 || width > 2048 || height > 2048) {
          throw const FormatException();
        }
        await _save(
          mas,
          app,
          o['dest'],
          await _cropInIsolate(bytes, width, height, radius),
        );
        return o['dest'];
      case 'push':
        final remote = o['remote'] as String;
        if (!remote.startsWith('remote://')) throw const FormatException();
        final parts = remote.substring(9).split('/');
        if (parts.length < 2 ||
            !const {'tmp', 'files', 'cache'}.contains(parts.first) ||
            !parts.every(
              (s) => RegExp(r'^[a-zA-Z0-9_-][a-zA-Z0-9_.-]*$').hasMatch(s),
            )) {
          throw const FormatException();
        }
        final root = mas._directories[parts.first] as String;
        final path = [root, app, ...parts.skip(1)].join('/');
        final data = (await _read(mas, app, o['local']))!;
        await mas._upload(
          path.substring(0, path.lastIndexOf('/')),
          path,
          data,
          null,
        );
        return null;
      default:
        throw UnsupportedError('Unknown Glyphix API');
    }
  }

  static Future<Uint8List> _cropInIsolate(
    Uint8List bytes,
    int width,
    int height,
    int radius,
  ) => Isolate.run(() => _crop(bytes, width, height, radius));

  static Uint8List _crop(Uint8List bytes, int width, int height, int radius) {
    final decoder = img.findDecoderForData(bytes);
    final info = decoder?.startDecode(bytes);
    if (info == null || info.width * info.height > 16000000) {
      throw const FormatException();
    }
    final source = decoder!.decodeFrame(0)!;
    final ratio = width / height;
    final w = (source.height * ratio).round().clamp(1, source.width);
    final h = (source.width / ratio).round().clamp(1, source.height);
    final crop = img.copyCrop(
      source,
      x: (source.width - w) ~/ 2,
      y: (source.height - h) ~/ 2,
      width: w,
      height: h,
    );
    final output = img.copyResize(
      crop,
      width: width,
      height: height,
      interpolation: img.Interpolation.linear,
    );
    return img.encodePng(
      radius <= 0
          ? output
          : img.copyCrop(
              output.convert(numChannels: 4),
              x: 0,
              y: 0,
              width: width,
              height: height,
              radius: radius.clamp(0, width ~/ 2).clamp(0, height ~/ 2),
            ),
    );
  }
}
