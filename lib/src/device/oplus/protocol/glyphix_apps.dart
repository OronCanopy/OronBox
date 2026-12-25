part of 'glyphix_mas.dart';

typedef GlyphixApp = ({String name, String version});

extension GlyphixApps on GlyphixMas {
  Future<Map<String, GlyphixApp>> appInventory({bool fresh = false}) {
    final pending = _inventory;
    if (!fresh && pending != null) return pending;
    late final Future<Map<String, GlyphixApp>> query;
    query = _queryInventory().whenComplete(() {
      if (identical(_inventory, query)) _inventory = null;
    });
    return _inventory = query;
  }

  Future<Map<String, GlyphixApp>> _queryInventory() async {
    await _ensureReady();
    final apps = (await _call('inventory')).$1 as List;
    return {
      for (final entry in apps)
        entry['id'] as String: (
          name: entry['name'] as String,
          version: entry['version'] as String,
        ),
    };
  }

  static String _iconPath(String id) {
    final path = '/user/jsapps/$id.png';
    if (!validGlyphixId(id) || path.length >= 128) {
      throw const FormatException('Invalid Glyphix icon path');
    }
    return path;
  }

  Future<void> uninstallBundle(String id) async {
    _iconPath(id);
    await _ensureReady();
    await _invoke('user_app_uninstall', {'path': id});
  }

  Future<bool> _hasIcon(String path) async {
    final status = await _ffi('access', {'path': path});
    if (status == -1) return false;
    if (status != 0) throw StateError('MAS icon lookup failed ($status)');
    return true;
  }

  Future<void> removeDesktopIcon(String id) async {
    final path = _iconPath(id);
    if (!await _hasIcon(path)) return;
    await _invoke('remove', {'path': path});
    if (await _hasIcon(path)) {
      throw StateError('MAS icon removal not confirmed');
    }
  }

  Future<Map<String, GlyphixApp>> installBundle(
    OPlusBundle bundle,
    void Function(double)? progress,
  ) async {
    await _ensureReady();
    final directory = _mass;
    if (directory == null) {
      throw UnsupportedError('MAS installation unavailable');
    }
    final id = bundle.id;
    if (bundle.version == null || !validGlyphixId(id)) {
      throw const FormatException('Invalid Glyphix application');
    }
    final icon = glyphixDesktopIcon(bundle.icon);
    if (bundle.icon != null && icon == null) {
      throw const FormatException(
        'Invalid or unsupported Glyphix desktop icon',
      );
    }
    final iconPath = _iconPath(id);
    final stagedIconPath = '$iconPath.oronbox-next';
    if (icon != null &&
        (iconPath.length + '.cache'.length >= 128 ||
            stagedIconPath.length + '.cache'.length >= 128)) {
      throw const FormatException('MAS icon path too long');
    }
    final path =
        '$directory/oronbox-${DateTime.now().microsecondsSinceEpoch}.pkg';
    final previous = (await appInventory())[id]?.version;
    await _upload(directory, path, bundle.package, progress);
    var pending = false;
    try {
      // Supply missing icons before registration, but preserve existing ones on rejection.
      final prepare = icon != null && !await _hasIcon(iconPath);
      if (prepare) {
        await _upload('/user/jsapps', iconPath, icon, null);
        if (!await _hasIcon(iconPath)) throw StateError('MAS icon missing');
      }
      pending = true;
      try {
        final status = await _ffi('user_app_install', {'path': path});
        pending = false;
        if (status != 0) {
          if (prepare) await _discard('remove', {'path': iconPath});
          throw StateError('MAS installation rejected ($status)');
        }
      } on TimeoutException {
        if (previous == bundle.version) rethrow;
      }
      final installed = await appInventory(fresh: true);
      if (installed[id]?.version != bundle.version) {
        throw StateError('MAS installation not confirmed');
      }
      pending = false;
      if (!prepare && icon != null && previous != bundle.version) {
        await _upload('/user/jsapps', stagedIconPath, icon, null);
        await _discard('remove', {'path': iconPath});
        await _invoke('rename', {'from': stagedIconPath, 'path': iconPath});
      }
      await updatePlugin(id, bundle.server, bundle.version);
      return installed;
    } finally {
      // A timed-out installer may still be reading its input.
      if (!pending) await _discard('remove', {'path': path});
    }
  }

  Future<void> _discard(String method, _Message args) async {
    if (_closed) return;
    try {
      await _invoke(method, args);
    } catch (_) {
      // Cleanup must not mask the transfer result.
    }
  }

  Future<String> _cover(_Message args) async {
    var stage = 'invalid';
    try {
      await _ensureReady();
      final directory = _mass;
      if (directory == null) return stage;
      final file = args['file'] as String;
      final name = file.split('/').last;
      final path = '$directory/$name';
      if (file != path && file != 'internal://mass/$name') return stage;
      stage = 'download';
      final bytes = await loadCover?.call(args['url']);
      if (bytes == null || _closed) return stage;
      stage = 'resize';
      final png = await Isolate.run(() {
        final decoder = img.findDecoderForData(bytes);
        final info = decoder?.startDecode(bytes);
        if (info == null || info.width * info.height > 16000000) {
          throw const FormatException();
        }
        final source = decoder!.decodeFrame(0)!;
        return img.encodePng(
          img.copyResize(
            source,
            width: args['width'],
            height: args['height'],
            interpolation: img.Interpolation.linear,
          ),
        );
      });
      stage = 'upload';
      await _upload(directory, path, png, null);
      return 'ok';
    } catch (_) {
      return stage;
    }
  }

  Future<void> _upload(
    String directory,
    String path,
    Uint8List bytes,
    void Function(double)? progress,
  ) {
    final job = _writes.then(
      (_) => _writeFile(directory, path, bytes, progress),
    );
    _writes = job.catchError((Object _) {});
    return job;
  }

  Future<void> _writeFile(
    String directory,
    String path,
    Uint8List bytes,
    void Function(double)? progress,
  ) async {
    final cache = '$path.cache';
    if (cache.length >= 128) throw const FormatException('MAS path too long');
    final fd = await _ffi('prefix_open', {
      'directory': directory,
      'cache': cache,
    });
    if (fd <= 0) throw StateError('MAS file open failed ($fd)');
    var closing = false;
    try {
      var offset = 0;
      while (offset < bytes.length) {
        final size = (bytes.length - offset).clamp(1, _block);
        final written = await _ffi('write_by_offset', {
          'fd': fd,
          'offset': offset,
        }, Uint8List.sublistView(bytes, offset, offset + size));
        if (written <= 0 || written > size) {
          throw StateError('MAS file write failed ($written)');
        }
        offset += written;
        progress?.call(offset / bytes.length);
      }
      closing = true;
      await _invoke('suffix_close', {'fd': fd, 'cache': cache, 'path': path});
    } catch (_) {
      if (!closing) await _discard('close', {'fd': fd});
      await _discard('remove', {'path': cache});
      rethrow;
    }
  }
}
