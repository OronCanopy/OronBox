import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:protobuf/protobuf.dart' show InvalidProtocolBufferException;
import 'package:dio/io.dart';
import 'package:oronbox/src/core/logging/logging_service.dart';
import 'package:oronbox/src/core/network/app_http_transport.dart';
import 'package:oronbox/src/core/network/client_attestation_interceptor.dart';
import 'package:oronbox/src/device/core/system.dart';
import 'package:oronbox/src/device/core/entity.dart';

import '../oplus_device_factory.dart';
import '../oplus_node_session.dart';
import '../oplus_session_transport.dart';
import '../protocol/generated/accessory.pb.dart' as pb;
import '../protocol/glyphix_mas.dart';
import 'oplus_info_system.dart';
import 'oplus_resource_system.dart';

part 'oplus_udbd_http.dart';
part 'oplus_websocket.dart';

class OPlusNetworkSystem extends System {
  OPlusNetworkSystem(this.transport, {this.adapter, this.socketClient});
  final HttpClientAdapter? adapter;
  final HttpClient Function()? socketClient;
  final OPlusSessionTransport transport;
  OPlusSession? _link;
  GlyphixMas? _mas;
  _UdbdHttp? _http;
  _MasSockets? _sockets;

  GlyphixMas? glyphix(OPlusSession session) =>
      identical(session, _link) ? _mas : null;
  StreamSubscription<OPlusMessage>? _mode;
  Timer? _refresh;
  int? _networkType, _reportedType;
  bool? _masOnline;
  int _generation = 0;
  bool _closed = false, _attached = false;
  final _pending = <String, ({List<pb.HttpChunk> parts, Timer timer})>{};
  final _queued = <String, GlyphixFetch>{};
  final _running = <String, CancelToken>{};
  StreamSubscription<OPlusMessage>? _subscription;
  static const _chunk = 10240;
  // The MCU reassembles at most eight chunks including protobuf headers.
  static const _maxResponse = 8 * _chunk;
  static const _timeout = Duration(seconds: 15);
  final _client = createAppHttpTransport(
    options: BaseOptions(
      followRedirects: true,
      maxRedirects: 20,
      connectTimeout: _timeout,
      receiveTimeout: _timeout,
      sendTimeout: _timeout,
      validateStatus: (status) => status != null,
      responseType: ResponseType.stream,
    ),
  );

  @override
  void attach(DeviceEntity entity) {
    super.attach(entity);
    _attached = true;
  }

  Future<void> start() async {
    if (_closed || _mode != null || !transport.isReady) return;
    _client.interceptors.removeWhere((i) => i is ClientAttestationInterceptor);
    _client.httpClientAdapter =
        adapter ?? IOHttpClientAdapter(createHttpClient: _newClient);
    _mode = transport.messages
        .where((m) => m.service == 1 && m.command == 35)
        .listen((_) => unawaited(_selectLink()), onDone: dispose);
    await _selectLink();
  }

  HttpClient _newClient() => HttpClient();

  Future<void> _selectLink() async {
    if (_closed) return;
    final generation = ++_generation;
    try {
      final node = transport;
      final session = node is OPlusNodeSession
          ? await node.activeSession()
          : node as OPlusSession;
      if (_closed || generation != _generation || identical(_link, session)) {
        return;
      }
      _detach();
      if (session.supportsService(102)) {
        final http = _http = _UdbdHttp(_client);
        late final GlyphixMas mas;
        final sockets = _sockets = _MasSockets(
          socketClient ?? _newClient,
          () => mas,
        );
        _mas = mas = GlyphixMas(
          (bytes) =>
              session.sendMessage((service: 102, command: 1, payload: bytes)),
          deviceId: () => session.deviceId,
          http: http.call,
          loadCover: _loadCover,
          pluginFetch: _pluginFetch,
          webSocket: sockets.call,
          isInstalled: (name) async =>
              Platform.isAndroid &&
              await const MethodChannel('org.oroncanopy.oronbox/notifications')
                      .invokeMethod<bool>('isPackageInstalled', name) ==
                  true,
        );
      } else if (!session.supportsService(101)) {
        return;
      }
      _link = session;
      _subscription = session.messages.listen((m) {
        if (_link != session) return;
        if (m.service == 101 && m.command == 20) _receive(m);
        if (m.service == 102 && m.command == 1 && _mas != null) {
          unawaited(_fetch(_mas!, m.payload));
        }
      });
      await _notifyNetwork(session);
    } catch (_) {
      if (!_closed && generation == _generation) _detach();
    }
  }

  Future<void> _notifyNetwork(OPlusSession session) async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.any,
      );
      if (_link != session) return;
      final wifi = interfaces.any(
        (n) => n.name.startsWith('wlan') || n.name == 'en0',
      );
      final type = interfaces.isEmpty
          ? -1
          : wifi
          ? 1
          : 0;
      _networkType = type;
      final mas = _mas;
      await Future.wait([
        if (session.supportsService(101) && _reportedType != type)
          session
              .sendMessage((
                service: 101,
                command: 4,
                payload: pb.NetworkState(
                  enabled: type >= 0,
                  type: type,
                  name: type < 0
                      ? ''
                      : wifi
                      ? 'WIFI'
                      : 'MOBILE',
                ).writeToBuffer(),
              ))
              .then((_) {
                if (_link == session) _reportedType = type;
              }),
        if (mas != null && _masOnline != (type >= 0))
          mas.network(type >= 0).then((_) {
            if (_mas == mas) _masOnline = type >= 0;
          }),
      ]);
    } catch (_) {
      // Retry only the service that failed on the next refresh.
    } finally {
      if (_link == session && session.isReady) {
        _refresh = Timer(
          const Duration(seconds: 30),
          () => _notifyNetwork(session),
        );
      }
    }
  }

  int _pluginRequest = 0;
  Future<Map<String, dynamic>> _pluginFetch(
    Map args,
    CancelToken cancel,
  ) async {
    final method = const {
      'GET': 1,
      'POST': 2,
      'HEAD': 3,
      'PUT': 4,
      'DELETE': 5,
      'PATCH': 9,
    }[(args['method'] as String? ?? 'GET').toUpperCase()];
    if (method == null || _running.length >= 4) {
      throw StateError('MAS fetch unavailable');
    }
    final data = args['data'];
    final request = pb.HttpRequest(
      url: args['url'] as String,
      method: method,
      headers: Map<String, String>.from(args['header'] as Map? ?? {}).entries,
      body: data == null
          ? null
          : utf8.encode(data is String ? data : jsonEncode(data)),
    );
    final key = 'plugin/${++_pluginRequest}';
    _running[key] = cancel;
    try {
      final response = await _forward(
        request,
        cancel,
        limit: args['responseType'] == 'arraybuffer'
            ? 4 * 1024 * 1024
            : 512 * 1024,
      ).timeout(_timeout);
      if (response.code < 100) throw StateError('MAS fetch failed');
      if (args['responseType'] == 'arraybuffer') {
        return {
          'code': response.code,
          'headers': response.headers,
          'data': Uint8List.fromList(response.body),
        };
      }
      final text = utf8.decode(response.body);
      return {
        'code': response.code,
        'headers': response.headers,
        'data': args['responseType'] == 'json' ? jsonDecode(text) : text,
      };
    } finally {
      cancel.cancel();
      _finish(key, cancel);
    }
  }

  Future<Uint8List?> _loadCover(String url) async {
    const key = 'mas-cover';
    if (_running.length >= 4 || _running.containsKey(key)) return null;
    final cancel = _running[key] = CancelToken();
    try {
      final response = await _forward(
        pb.HttpRequest(url: url, method: 1),
        cancel,
        limit: 4 * 1024 * 1024,
      ).timeout(_timeout);
      return response.code == 200 ? Uint8List.fromList(response.body) : null;
    } finally {
      cancel.cancel();
      _finish(key, cancel);
    }
  }

  Future<void> _fetch(GlyphixMas mas, Uint8List data) async {
    try {
      final fetch = await mas.receive(data);
      if (fetch == null || _mas != mas) return;
      final key = 'mas/${fetch.task}';
      if (_running.containsKey(key) || _queued.containsKey(key)) return;
      if (_queued.length >= 16) {
        await mas.respond(fetch, 6, {}, []);
        return;
      }
      _queued[key] = fetch;
      _drain();
    } catch (error) {
      if (_mas == mas) {
        getLogger('OPlusNetwork')
            .fine('MAS receive failed: ${error.runtimeType}');
      }
    }
  }

  void _drain() {
    final mas = _mas;
    if (mas == null) return;
    while (_queued.isNotEmpty && _running.length < 4) {
      final key = _queued.keys.first;
      final fetch = _queued.remove(key)!;
      final cancel = _running[key] = CancelToken();
      unawaited(
        _forwardMas(
          mas,
          fetch,
          cancel,
        ).whenComplete(() => _finish(key, cancel)),
      );
    }
  }

  void _finish(String key, CancelToken cancel) {
    if (!identical(_running[key], cancel)) return;
    _running.remove(key);
    _drain();
  }

  Future<void> _forwardMas(
    GlyphixMas mas,
    GlyphixFetch fetch,
    CancelToken cancel,
  ) async {
    try {
      final params = fetch.params;
      var response = pb.HttpResponse(code: 3);
      var streaming = false;
      try {
        final method = const {0: 1, 1: 2, 2: 4, 3: 5}[params['method']];
        final payload = params['payload'] ?? '';
        if (method != null && params['url'] is String && payload is String) {
          final ms = params['timeout'];
          final request = pb.HttpRequest(
            url: params['url'],
            method: method,
            body: utf8.encode(payload),
          );
          if (params['headers'] case final Map<String, dynamic> headers) {
            // Preserve the app's Accept before the runtime's wildcard default.
            for (final entry in headers.entries) {
              final value = entry.value;
              if (value is! String) continue;
              final name = entry.key.toLowerCase() == 'accept'
                  ? 'accept'
                  : entry.key;
              request.headers.putIfAbsent(name, () => value);
            }
          }
          final timeout = Duration(
            milliseconds: ms is int && ms > 0 ? min(ms, 60000) : 10000,
          );
          if (fetch.download) {
            final result = await _open(request, cancel).timeout(timeout);
            if (result != null) {
              final headers = _headers(result);
              final size = result.headers.value('content-length');
              final length =
                  result.headers.value('content-encoding') == null &&
                      size != null
                  ? int.tryParse(size)
                  : null;
              if (_mas != mas || cancel.isCancelled) return;
              streaming = true;
              await mas.download(
                fetch,
                result.statusCode!,
                headers,
                result.data!.stream.timeout(
                  timeout,
                  onTimeout: (sink) {
                    sink.addError(TimeoutException('MAS download stalled'));
                    sink.close();
                  },
                ),
                length,
              );
              return;
            }
          } else {
            response = await _forward(
              request,
              cancel,
              limit: 512 * 1024,
            ).timeout(timeout);
          }
        }
      } catch (error) {
        if (streaming) rethrow;
        response.code = error is TimeoutException ? 4 : 5;
      } finally {
        cancel.cancel();
      }
      if (_mas == mas) {
        await mas.respond(
          fetch,
          response.code,
          response.headers,
          response.body,
        );
      }
    } catch (error) {
      if (_mas == mas) {
        getLogger('OPlusNetwork')
            .fine('MAS request failed: ${error.runtimeType}');
      }
    }
  }

  void _receive(OPlusMessage message) {
    try {
      final part = pb.HttpChunk.fromBuffer(message.payload);
      final key = part.id.toString();
      if (_running.containsKey(key)) return;
      final parts = _pending.remove(key);
      parts?.timer.cancel();
      final chunks = parts?.parts ?? <pb.HttpChunk>[];
      if (_pending.length >= 8 || _running.length >= 4) {
        unawaited(_respond(part, pb.HttpResponse(code: 6)));
        return;
      }
      if (part.total < 1 ||
          part.total > 128 ||
          part.number != chunks.length + 1 ||
          part.number > part.total ||
          part.data.length > _chunk ||
          (chunks.isNotEmpty && chunks.first.total != part.total)) {
        unawaited(_respond(part, pb.HttpResponse(code: 3)));
        return;
      }
      chunks.add(part);
      if (part.number != part.total) {
        _pending[key] = (
          parts: chunks,
          timer: Timer(const Duration(seconds: 10), () {
            _pending.remove(key);
            unawaited(_respond(part, pb.HttpResponse(code: 3)));
          }),
        );
        return;
      }
      final cancel = _running[key] = CancelToken();
      unawaited(_run(chunks, cancel).whenComplete(() => _finish(key, cancel)));
    } on InvalidProtocolBufferException {
      return;
    }
  }

  Future<void> _run(List<pb.HttpChunk> parts, CancelToken cancel) async {
    pb.HttpResponse response;
    try {
      final request = pb.HttpRequest.fromBuffer(
        parts.expand((p) => p.data).toList(),
      );
      final seconds = request.timeout <= 0 ? 10 : request.timeout.clamp(1, 60);
      response = await _forward(
        request,
        cancel,
      ).timeout(Duration(seconds: seconds));
    } on TimeoutException {
      response = pb.HttpResponse(code: 4);
    } on DioException catch (error) {
      final timeout = const {
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      }.contains(error.type);
      response = pb.HttpResponse(code: timeout ? 4 : 5);
    } on InvalidProtocolBufferException {
      response = pb.HttpResponse(code: 3);
    } on FormatException {
      response = pb.HttpResponse(code: 3);
    } catch (_) {
      response = pb.HttpResponse(code: 5);
    } finally {
      cancel.cancel();
    }
    if (_running[parts.first.id.toString()] == cancel) {
      await _respond(parts.first, response);
    }
  }

  Future<void> _respond(pb.HttpChunk request, pb.HttpResponse response) async {
    final session = _link;
    if (session == null) return;
    var data = response.writeToBuffer();
    if (data.length > _maxResponse) {
      data = pb.HttpResponse(code: 3).writeToBuffer();
    }
    final count = (data.length + _chunk - 1) ~/ _chunk;
    for (var i = 0; i < count && _link == session; i++) {
      final chunk = pb.HttpChunk(
        id: request.id,
        total: count,
        number: i + 1,
        data: Uint8List.sublistView(
          data,
          i * _chunk,
          min(data.length, (i + 1) * _chunk),
        ),
      );
      try {
        await session.sendMessage((
          service: 101,
          command: 20,
          payload: chunk.writeToBuffer(),
        ));
      } catch (_) {
        return;
      }
    }
  }

  Future<pb.HttpResponse> _forward(
    pb.HttpRequest request,
    CancelToken cancel, {
    int limit = _maxResponse,
  }) async {
    if (_networkType == -1) return pb.HttpResponse(code: 1);
    final result = await _open(request, cancel);
    if (result == null) return pb.HttpResponse(code: 3);
    final bytes = BytesBuilder(copy: false);
    await for (final block in result.data!.stream) {
      if (bytes.length + block.length > limit) return pb.HttpResponse(code: 3);
      bytes.add(block);
    }
    return pb.HttpResponse(
      code: result.statusCode,
      body: bytes.takeBytes(),
      headers: _headers(result).entries,
    );
  }

  Map<String, String> _headers(Response<ResponseBody> result) => {
    for (final e in result.headers.map.entries) e.key: e.value.join(', '),
  };

  Future<Response<ResponseBody>?> _open(
    pb.HttpRequest request,
    CancelToken cancel,
  ) async {
    final uri = Uri.parse(request.url);
    final method = const {
      1: 'GET',
      2: 'POST',
      3: 'HEAD',
      4: 'PUT',
      5: 'DELETE',
      9: 'PATCH',
    }[request.method];
    if (method == null ||
        !(uri.scheme == 'https' || uri.scheme == 'http') ||
        uri.host.isEmpty ||
        uri.port < 1 ||
        uri.port > 65535) {
      return null;
    }
    return _client.requestUri<ResponseBody>(
      uri,
      cancelToken: cancel,
      data: method == 'GET' || method == 'HEAD'
          ? null
          : Uint8List.fromList(request.body),
      options: Options(
        method: method,
        // The official client forwards the watch request headers unchanged.
        headers: Map<String, String>.from(request.headers),
      ),
    );
  }

  @override
  void onData(Uint8List data) {}
  void _detach() {
    if (_attached) {
      unawaited(entity.system<OPlusResourceSystem>()?.cancelTransfers());
    }
    _refresh?.cancel();
    _sockets?.close();
    _sockets = null;
    _http?.close();
    _http = null;
    _mas?.close();
    _mas = null;
    _link = null;
    _networkType = _reportedType = null;
    _masOnline = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
    for (final pending in _pending.values) {
      pending.timer.cancel();
    }
    _queued.clear();
    _pending.clear();
    for (final request in _running.values) {
      request.cancel();
    }
    _running.clear();
  }

  @override
  Future<void> dispose() async {
    if (_closed) return;
    _closed = true;
    _detach();
    _client.close(force: true);
    await _mode?.cancel();
  }
}
