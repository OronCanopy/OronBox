import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:math' show Random;
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/services.dart' show rootBundle, MethodChannel;
import 'package:image/image.dart' as img;

import 'package:oronbox/src/core/javascript/quickjs_wasm_runtime.dart';
import 'package:oronbox/src/core/storage/app_data_directory.dart';
import 'package:oronbox/src/core/logging/logging_service.dart';
import 'package:oronbox/src/core/wasm/wasm_runtime.dart';

import 'oplus_package.dart';

part 'glyphix_apps.dart';
part 'glyphix_plugins.dart';
part 'glyphix_plugin_io.dart';

typedef _Message = Map<String, dynamic>;
typedef _Frame = (_Message, Uint8List);

String _cipherSeed() {
  final random = Random.secure();
  return base64Encode(List.generate(32, (_) => random.nextInt(256)));
}

class GlyphixMas {
  GlyphixMas(
    this.send, {
    this.http,
    this.isInstalled,
    this.webSocket,
    this.loadCover,
    this.deviceId,
    this.pluginFetch,
  });
  final String Function()? deviceId;
  final Future<Map<String, dynamic>> Function(Map, CancelToken)? pluginFetch;
  final _starting = <String, Future<_Message>>{};
  final _workers = <String, _PluginWorker>{};
  Map _directories = const {};
  final Future<Uint8List?> Function(String)? loadCover;
  final Future<bool> Function(String)? isInstalled;
  Future<void> _writes = Future.value();
  bool _coverBusy = false;
  final int Function(String, Map, Uint8List)? webSocket;

  final Future<Object> Function(String, Map)? http;
  final Future<void> Function(Uint8List) send;
  final _scope = WasmRuntime.shared.openScope('glyphix_mas');
  static const _asset = 'assets/wasm/glyphix_mas.wasm';
  late final _module = _scope.instantiateAsset(_asset);
  late final _sdk = _sdkInfo();
  final _unsupported = <String>{};
  final _pending = <int, Completer<Object>>{};
  final _uptime = Stopwatch()..start();
  int _token = 0;
  bool _online = false, _initialized = false;
  bool get _closed => _scope.isDisposed;
  Future<void>? _ready;
  Future<void> _messageTail = Future.value();
  Future<Map<String, GlyphixApp>>? _inventory;
  String? _mass;
  late int _block;

  // One synchronous exchange per instance. Binary bodies follow the JSON metadata.
  _Frame _run(
    ScopedWasmInstance module,
    String op,
    _Message args, [
    Uint8List? body,
  ]) {
    final meta = utf8.encode(jsonEncode({'op': op, ...args}));
    final ptr = module.call('mas_input', [
      meta.length + (body?.length ?? 0),
    ]).single;
    if (ptr == 0) throw const FormatException('MAS input too large');
    final memory = module.memory();
    memory.write(ptr, meta);
    if (body != null && body.isNotEmpty) memory.write(ptr + meta.length, body);
    final n = module.call('mas_execute', [meta.length]).single;
    if (n == 0) throw FormatException('Invalid MAS $op');
    final start = module.call('mas_output').single;
    final size = module.call('mas_length').single;
    final output = memory.read(start, size);
    return (
      jsonDecode(utf8.decode(Uint8List.sublistView(output, 0, n))) as _Message,
      Uint8List.sublistView(output, n),
    );
  }

  Future<(Object, bool)> _call(
    String op, [
    _Message args = const {},
    Uint8List? body,
  ]) async {
    final module = await _module;
    if (_closed) throw StateError('MAS disconnected');
    final token = ++_token;
    final input = {'token': token, ...args};
    final (meta, packet) = _run(module, op, input, body);
    final timeout = Duration(
      seconds: switch (op) {
        'inventory' => 20,
        'user_app_install' => 30,
        _ => 10,
      },
    );
    if (meta['wait'] == false) {
      await send(packet).timeout(timeout);
      return (true, true);
    }
    final reply = _pending[token] = Completer<Object>();
    Timer? retry;
    var expired = false;
    try {
      if (meta['retry'] == true) {
        retry = Timer(const Duration(seconds: 10), () async {
          if (reply.isCompleted || _closed) return;
          try {
            await send(_run(module, op, {...input, 'retry': true}).$2);
          } catch (e, st) {
            if (!reply.isCompleted) reply.completeError(e, st);
          }
        });
      }
      final results = await Future.wait<Object>([
        reply.future,
        Future.sync(() => send(packet)).then((_) => true),
      ], eagerError: true).timeout(timeout);
      return (results.first, meta['done'] as bool);
    } on TimeoutException {
      expired = true;
      throw TimeoutException('MAS $op', timeout);
    } finally {
      retry?.cancel();
      _pending.remove(token);
      if (!_closed && (expired || !reply.isCompleted)) {
        _run(module, 'finish', {'token': token, 'timeout': expired});
      }
    }
  }

  Future<void> _init() async {
    final env = (await _call('_link_up2', {'online': _online})).$1 as Map;
    _directories = env;
    _mass = env['mass'];
    _block = env['block'];
  }

  Future<void> _ensureReady() async {
    final ready = _ready ??= _init();
    try {
      await ready;
    } catch (_) {
      if (identical(ready, _ready)) _ready = null;
      rethrow;
    }
  }

  Future<int> _ffi(String op, _Message args, [Uint8List? data]) async =>
      (await _call(op, args, data)).$1 as int;
  Future<void> _invoke(String op, _Message args) async {
    final status = await _ffi(op, args);
    if (status != 0) throw StateError('MAS $op rejected ($status)');
  }

  Future<void> network(bool online) async {
    if (_online != online) {
      _online = online;
      for (final worker in _workers.values) {
        unawaited(
          worker.js
              .invoke('__glyphixNetwork', [online])
              .then<void>((_) {}, onError: (_) {}),
        );
      }
    }
    await _ensureReady();
    await _invoke('svc_update_net_status', {'online': online});
    if (!_initialized) {
      final now = DateTime.now();
      await Future.wait([
        _call('_dev_info'),
        _call('time_sync_svc', {
          'seconds': now.millisecondsSinceEpoch ~/ 1000,
          'minutes': now.timeZoneOffset.inMinutes,
        }),
      ]);
      _initialized = true;
    }
  }

  Future<void> launch(String name) async {
    await _ensureReady();
    await _invoke('app_launch', {'path': name});
  }

  Future<void> socketEvent(
    String id,
    int event,
    int code,
    int opcode,
    Uint8List data,
  ) => _message('websocket', {
    'task': id,
    'event': event,
    'code': code,
    'opcode': opcode,
  }, data);

  static Future<_Message> _sdkInfo() async {
    final asset = await rootBundle.load(_asset);
    Map<String, String>? host;
    try {
      host = await const MethodChannel('org.oroncanopy.oronbox/system_info')
          .invokeMapMethod<String, String>('deviceIdentity');
    } on Exception {
      // Desktop hosts may not provide device identity.
    }
    return {
      'manufacturer': host?['manufacturer'] ?? '',
      'model': host?['model'] ?? '',
      'hash': sha256.convert(Uint8List.sublistView(asset)).toString(),
    };
  }

  Future<GlyphixFetch?> receive(Uint8List packet) async {
    if (_closed) return null;
    final module = await _module;
    if (_closed) return null;
    final frame = _run(module, 'receive', const {}, packet);
    final (meta, bytes) = frame.$1['needsEntropy'] == true
        ? _run(module, 'receive', {'seed': _cipherSeed()}, packet)
        : frame;
    final reply = _pending[meta['token']];
    if (reply != null && !reply.isCompleted) {
      final result = meta['result'];
      if (result == null) {
        reply.completeError(const FormatException('Invalid MAS response'));
      } else {
        reply.complete(meta['binary'] == true ? bytes : result);
      }
    }
    if (meta.containsKey('token')) return null;
    if (meta['plugin'] case final String method) {
      if (bytes.isNotEmpty) await send(bytes);
      final result = await _plugin(method, meta);
      if (_closed) return null;
      if (meta['ack'] == true) {
        await send(
          _run(module, 'plugin', {'id': meta['id'], 'result': result}).$2,
        );
      } else if (meta['task'] case final String task) {
        await _message('route', {'task': task, 'result': result});
      }
      return null;
    }
    if (meta['unsupported'] case final String service) {
      if (_unsupported.add(service)) {
        getLogger(
          'OPlusNetwork',
        ).fine('MAS $service: ${meta['reason']} (version ${meta['version']})');
      }
      return null;
    }
    if (meta['sdk'] case final int id) {
      final info = await _sdk;
      if (!_closed) await send(_run(module, 'sdk', {'id': id, ...info}).$2);
      return null;
    }
    if (meta.containsKey('cover')) {
      var stage = 'invalid';
      if (!_coverBusy && meta['cover'] is Map) {
        _coverBusy = true;
        try {
          stage = await _cover(meta['cover']);
        } finally {
          _coverBusy = false;
        }
      }
      if (!_closed && meta['ack'] == true) {
        await send(
          _run(module, 'cover', {'stage': stage, 'id': meta['id']}).$2,
        );
      }
      return null;
    }
    if ((meta['http'] ?? meta['socket']) case final String method) {
      final args = meta['args'] as Map;
      if (meta['binary'] == true) args['data'] = bytes;
      final result = meta['socket'] != null
          ? webSocket?.call(method, args, bytes) ?? -1
          : await http?.call(method, args);
      if (!_closed && meta['ack'] == true && result != null) {
        final data = result is Uint8List ? result : null;
        await send(
          _run(module, 'http', {
            'id': meta['id'],
            'method': method,
            'response': data?.length ?? result,
          }, data).$2,
        );
      }
      return null;
    }
    if (bytes.isNotEmpty) await send(bytes);
    if (meta['channel'] case final String app) {
      final worker = _workers[app];
      await _starting[app];
      if (worker != null && _workers[app] == worker) {
        await worker.js
            .invoke('__glyphixMessage', [meta['topic'], meta['messageText']])
            .timeout(const Duration(seconds: 7));
      }
    }
    if (meta['message'] case final String message) {
      await _message('control', {
        'receiver': meta['receiver'],
        'message': message,
      });
    }
    if (meta['check'] case final String name) {
      final installed = await isInstalled?.call(name);
      if (!_closed && installed != null) {
        await _message('installed', {
          'receiver': meta['receiver'],
          'installed': installed,
        });
      }
    }
    if (meta['params'] case final String raw) {
      final params = jsonDecode(raw) as _Message;
      return GlyphixFetch(params['taskId'], params, meta['download']);
    }
    return null;
  }

  Future<void> download(
    GlyphixFetch request,
    int status,
    Map<String, String> headers,
    Stream<List<int>> stream,
    int? length,
  ) async {
    var sent = 0;
    final buffer = BytesBuilder(copy: false);
    Future<bool> emit(String op, {bool last = false}) async {
      final data = buffer.takeBytes();
      final result = await _call(op, {
        'task': request.task,
        'offset': sent,
        'length': length,
        'last': last,
        if (op == 'status') ...{
          'headers': [
            for (final entry in headers.entries) {entry.key: entry.value},
          ],
          'status': status,
        },
      }, data);
      sent += data.length;
      return result.$1 == true;
    }

    if (!await emit('start')) return;
    int? failure;
    // Keep the last block until EOF so the watch can acknowledge it.
    await for (final part in stream.handleError((Object e) {
      failure = e is TimeoutException ? 4 : 5;
    })) {
      if (failure != null) break;
      var offset = 0;
      while (offset < part.length) {
        if (buffer.length == 4096 && !await emit('chunk')) return;
        final end = (offset + 4096 - buffer.length).clamp(0, part.length);
        buffer.add(part.sublist(offset, end));
        offset = end;
      }
    }
    if (failure != null || length != null && length != sent + buffer.length) {
      status = failure ?? 5;
      buffer.clear();
    } else if (buffer.isNotEmpty && !await emit('chunk', last: true)) {
      return;
    }
    if (await emit('end')) await emit('status');
  }

  Future<void> respond(
    GlyphixFetch request,
    int status,
    Map<String, String> headers,
    List<int> body,
  ) async {
    if (request.download) {
      return download(
        request,
        status,
        headers,
        Stream.value(body),
        body.length,
      );
    }
    await _message('fetch', {
      'task': request.task,
      'status': status,
      'headers': jsonEncode(headers),
    }, body is Uint8List ? body : Uint8List.fromList(body));
  }

  Future<void> _message(String op, _Message args, [Uint8List? body]) async {
    // The watch has one reassembly buffer for all messages.
    final previous = _messageTail;
    final done = Completer<void>();
    _messageTail = done.future;
    try {
      await previous;
      var result = await _call(op, {
        ...args,
        'timestamp': _uptime.elapsedMicroseconds,
      }, body);
      while (!result.$2) {
        result = await _call('next');
      }
    } finally {
      done.complete();
    }
  }

  void close() {
    _scope.dispose();
    for (final worker in _workers.values) {
      unawaited(worker.close());
    }
    _workers.clear();
    _starting.clear();
    for (final reply in _pending.values) {
      if (!reply.isCompleted) {
        reply.completeError(StateError('MAS disconnected'));
      }
    }
    _pending.clear();
  }
}

class GlyphixFetch {
  GlyphixFetch(this.task, this.params, this.download);
  final String task;
  final bool download;
  final Map<String, dynamic> params;
}
