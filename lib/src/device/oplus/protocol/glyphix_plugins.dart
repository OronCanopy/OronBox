part of 'glyphix_mas.dart';

extension GlyphixPlugins on GlyphixMas {
  Future<AppDataDirectory> _pluginCache() {
    final key = sha256.convert(utf8.encode(deviceId!()));
    return openAppDataDirectory(
      'glyphix/$key',
      location: AppStorageLocation.cache,
    );
  }

  static const _maxScript = 512 * 1024;

  Future<void> updatePlugin(
    String app,
    Uint8List? source,
    String? version,
  ) async {
    if (deviceId == null || !validGlyphixId(app)) return;
    try {
      _starting.remove(app);
      await _workers.remove(app)?.close();
      final cache = await _pluginCache();
      if (source == null || source.length > _maxScript || version == null) {
        await cache.remove(app);
        return;
      }
      await _saveScript(cache, app, version, source);
    } on Exception catch (e) {
      getLogger('OPlusNetwork').fine('MAS plugin cache: ${e.runtimeType}');
    }
  }

  Future<void> _saveScript(
    AppDataDirectory cache,
    String app,
    String version,
    Uint8List source,
  ) {
    if (version.isEmpty || version.contains('\n')) {
      throw const FormatException();
    }
    final header = utf8.encode('$version\n${sha256.convert(source)}\n');
    return cache.write(
      app,
      (BytesBuilder(copy: false)
            ..add(header)
            ..add(source))
          .takeBytes(),
    );
  }

  static Uint8List? _cachedScript(Uint8List? bytes, String version) {
    if (bytes == null) return null;
    final end = bytes.indexOf(10);
    final digestEnd = bytes.indexOf(10, end + 1);
    if (end < 1 ||
        digestEnd <= end ||
        digestEnd + 1 >= bytes.length ||
        bytes.length - digestEnd - 1 > _maxScript ||
        utf8.decode(bytes.sublist(0, end), allowMalformed: true) != version) {
      return null;
    }
    final raw = Uint8List.sublistView(bytes, digestEnd + 1);
    final hash = ascii.decode(
      bytes.sublist(end + 1, digestEnd),
      allowInvalid: true,
    );
    return hash == sha256.convert(raw).toString() ? raw : null;
  }

  Future<Uint8List> _pullScript(String app, _PluginWorker worker) async {
    final fd = await _ffi('open', {'app': app});
    if (fd < 0) throw StateError('MAS plugin open failed ($fd)');
    try {
      final size = await _ffi('lseek', {'fd': fd, 'end': true});
      if (size <= 0 || size > _maxScript) {
        throw const FormatException('Invalid MAS plugin length');
      }
      await _invoke('lseek', {'fd': fd});
      final bytes = Uint8List(size);
      for (var offset = 0; offset < size;) {
        if (_workers[app] != worker) throw StateError('MAS plugin stopped');
        final length = (size - offset).clamp(1, _block);
        final chunk =
            (await _call('read_by_offset', {
                  'fd': fd,
                  'offset': offset,
                  'length': length,
                })).$1
                as Uint8List;
        if (chunk.isEmpty || chunk.length > length) {
          throw const FormatException('Invalid MAS plugin chunk');
        }
        bytes.setRange(offset, offset + chunk.length, chunk);
        offset += chunk.length;
      }
      return bytes;
    } finally {
      if (!_closed) await _discard('close', {'fd': fd});
    }
  }

  Future<_Message> _plugin(String method, _Message event) async {
    final app = event['app'] as String;
    if (!validGlyphixId(app) || _closed) return {'code': 9000};
    if (method == 'stop_js_plugin') {
      _starting.remove(app);
      await _workers.remove(app)?.close();
      return {'code': 200, 'msg': ''};
    }
    final pending = _starting[app];
    if (method == 'start_js_plugin') {
      if (pending != null) return pending;
      late final Future<_Message> start;
      start = _startPlugin(app).whenComplete(() {
        if (identical(_starting[app], start)) _starting.remove(app);
      });
      return _starting[app] = start;
    }
    final target = _workers[app];
    if (pending != null) await pending;
    if (target == null || target != _workers[app]) {
      return {'code': 9003, 'msg': 'no server is running'};
    }
    return _routePlugin(app, target, event);
  }

  Future<_Message> _startPlugin(String app) async {
    if (deviceId == null) return {'code': 9000};
    final existing = _workers[app];
    if (existing != null) return {'code': 200};
    final worker = _workers[app] = _PluginWorker();
    try {
      final version = (await appInventory())[app]?.version;
      if (version == null ||
          version.isEmpty ||
          version.contains('\n') ||
          _workers[app] != worker) {
        throw StateError('MAS plugin unavailable');
      }
      final cache = await _pluginCache();
      final bytes = await cache.read(app);
      if (_workers[app] != worker) throw StateError('MAS plugin stopped');
      final cached = _cachedScript(bytes, version);
      final raw = cached ?? await _pullScript(app, worker);
      if (_workers[app] != worker) throw StateError('MAS plugin stopped');
      if (cached == null &&
          (await appInventory(fresh: true))[app]?.version != version) {
        throw StateError('MAS plugin changed');
      }
      if (_workers[app] != worker) throw StateError('MAS plugin stopped');
      final script = utf8.decode(raw);
      final source = script.replaceAllMapped(
        _systemImport,
        (m) => 'const ${m[1]} = require("${m[2]}").default;',
      );
      await worker.js
          .start(
            owner: 'glyphix.$app',
            bootstrap: '$_bootstrap\n$source\n;void 0;',
            hostCall: (name, args) async {
              if (_workers[app] != worker || _closed) {
                throw StateError('MAS app closed');
              }
              if (name == 'exit') {
                unawaited(_workers.remove(app)?.close());
                return null;
              }
              if (name == 'network') return {'linkUp': _online};
              final options = args.single as Map;
              if (name != 'send') return worker.call(this, app, name, options);
              if (options['receiver'] == app) {
                final body = utf8.encode(options['message'] as String);
                if (body.length > 512 * 1024) throw const FormatException();
                await _message('channel', {
                  'app': app,
                  'task': app,
                  'topic': options['topic'] ?? '',
                }, body);
                return null;
              }
              throw UnsupportedError('Unknown Glyphix API');
            },
          )
          .timeout(const Duration(seconds: 7));
      if (_workers[app] != worker) throw StateError('MAS app closed');
      if (cached == null) {
        try {
          await _saveScript(cache, app, version, raw);
        } on Exception catch (e) {
          getLogger('OPlusNetwork').fine('MAS plugin cache: ${e.runtimeType}');
        }
      }
      if (_workers[app] != worker) throw StateError('MAS plugin stopped');
      return {'code': 200};
    } catch (e) {
      getLogger('OPlusNetwork').fine('MAS plugin start: ${e.runtimeType}');
      if (_workers[app] == worker) _workers.remove(app);
      await worker.close();
      return {'code': 9000};
    }
  }

  Future<_Message> _routePlugin(
    String app,
    _PluginWorker worker,
    _Message event,
  ) async {
    try {
      final result = await worker.js
          .invoke('__glyphixRoute', [event['route'], event['args']])
          .timeout(const Duration(seconds: 7));
      return {'code': 200, 'msg': '', 'data': result};
    } on TimeoutException {
      if (_workers[app] == worker) _workers.remove(app);
      await worker.close();
      return {'code': 9004, 'msg': 'exec timeout'};
    } catch (_) {
      return {'code': 9005, 'msg': 'route failed'};
    }
  }

  static final _systemImport = RegExp(
    r'''\bimport\s+([\w$]+)\s+from\s*['"](@system\.[\w-]+)['"]\s*;''',
  );
  static const _bootstrap = r'''
(() => {
  const routes = new Map();
  for (const level of ["log","info","warn","error","debug"]) console[level] = () => {};
  const host = (method,...args) => sendMessage("OronBoxHost", JSON.stringify({method,args}));
  const listeners = new Set();
  globalThis.__glyphixNetwork = linkUp => {
    for (const fn of listeners) fn({linkUp});
  };
  const bytes = value => value instanceof ArrayBuffer ? Array.from(new Uint8Array(value)) :
    ArrayBuffer.isView(value) ? Array.from(new Uint8Array(value.buffer,value.byteOffset,value.byteLength)) : value;
  const binary = value => Array.isArray(value) ? Uint8Array.from(value).buffer : value;
  const digest = method => o => host(method,{...o,data:bytes(o.data),key:bytes(o.key)}).then(binary);
  const messages = new Set();
  globalThis.__glyphixMessage = (topic,message) => {
    for (const fn of messages) fn({topic,message});
  };
  let next = 0;
  const modules = {
    "@system.file": {
      access: o => host("access",o), remove: o => host("remove",o),
      read: o => host("read",o).then(binary),
      write: o => host("write",{...o,data:bytes(o.data)})
    },
    "@system.cipher": {
      hash:digest("hash"), hmac:digest("hmac"),
      sign:digest("sign"), verify:digest("verify"), rsa:digest("rsa"),
      base64Encode:data=>host("base64Encode",{data:bytes(data)}),
      base64Decode:data=>host("base64Decode",{data}).then(binary)
    },
    "@system.request": {download: o => {
      const id = ++next;
      return {complete:host("download",{...o,id}),cancel:()=>host("cancel",{id})};
    }},
    "@system.image-utils": {crop: o => host("crop",o)},
    "@system.filetrans": {push: o => host("push",o)},
    "@system.server": {create: () => ({route: (name, fn) => routes.set(name, fn)})},
    "@system.fetch": {fetch: o => host("fetch",o).then(r=>o.responseType==="arraybuffer"?{...r,data:binary(r.data)}:r)},
    "@system.messageChannel": {send: options => host("send",options),subscribe:fn=>messages.add(fn),unsubscribe:fn=>messages.delete(fn)},
    "@system.launch": {exit: () => host("exit")},
    "@system.network": {subscribe: fn => {listeners.add(fn); return host("network").then(fn)}, unsubscribe: fn => listeners.delete(fn)}
  };
  globalThis.require = name => {
    if (!Object.hasOwn(modules, name)) throw Error("Unsupported Glyphix module");
    return {default: modules[name]};
  };
  globalThis.__glyphixRoute = (name, args) => {
    const handler = routes.get(name);
    if (!handler) throw Error("Unknown route");
    return handler(args);
  };
})();
''';
}
