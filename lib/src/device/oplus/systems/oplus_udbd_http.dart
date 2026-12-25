part of 'oplus_network_system.dart';

// UDBD keeps a response open across independent MAS calls.
class _UdbdHttp {
  _UdbdHttp(this.client);
  final Dio client;
  final _sockets = <int, _HttpSocket>{};
  int _next = 65536;

  void close() {
    for (final socket in _sockets.values) {
      socket.close();
    }
    _sockets.clear();
  }

  void _release(int id) => _sockets.remove(id)?.close();

  Future<Object> call(String method, Map args) async {
    final id = args['socket'];
    final socket = _sockets[id];
    try {
      if (method == 'udbd_http_request' && _sockets.length < 4) {
        final opened = _HttpSocket(args);
        final key = _next++;
        _sockets[key] = opened;
        opened.touch(() => _release(key));
        return key;
      }
      if (id is int && socket != null) {
        socket.touch(() => _release(id));
        switch (method) {
          case 'udbd_http_close':
            _release(id);
            return Uint8List(0);
          case 'udbd_http_send':
            final data = args['data'] as Uint8List;
            if (data.length != args['size'] ||
                socket.input.length + data.length > 512 * 1024 ||
                socket.reader != null) {
              throw const FormatException();
            }
            socket.input.add(data);
            return data.length;
          case 'udbd_http_getresponse':
            return await socket.open(client).timeout(socket.timeout);
          case 'udbd_http_read':
          case 'udbd_http_read_with_result':
            return await socket
                .read(args['size'] as int)
                .timeout(socket.timeout);
        }
      }
    } catch (_) {
      if (id is int) _release(id);
    }
    return -1;
  }
}

class _HttpSocket {
  _HttpSocket(Map args) : uri = Uri.parse(args['url'] as String) {
    if (!(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.host.isEmpty ||
        uri.port < 1 ||
        uri.port > 65535) {
      throw const FormatException();
    }
    final lines = const LineSplitter().convert(args['header'] as String);
    method = lines.first.split(' ').first;
    if (!const {
      'GET',
      'HEAD',
      'POST',
      'PUT',
      'DELETE',
      'PATCH',
    }.contains(method)) {
      throw const FormatException();
    }
    for (final line in lines.skip(1)) {
      if (line.isEmpty) break;
      final split = line.indexOf(':');
      if (split <= 0) throw const FormatException();
      headers[line.substring(0, split)] = line.substring(split + 1).trim();
    }
    final ms = args['timeout'];
    timeout = Duration(
      milliseconds: ms is int && ms > 0 ? min(ms, 60000) : 10000,
    );
  }

  final Uri uri;
  late final String method;
  late final Duration timeout;
  final headers = <String, String>{};
  final input = BytesBuilder(copy: false);
  final cancel = CancelToken();
  StreamIterator<Uint8List>? reader;
  Uint8List _rest = Uint8List(0);
  Timer? _idle;
  bool _busy = false, _done = false;

  void touch(void Function() expire) {
    _idle?.cancel();
    _idle = Timer(timeout + const Duration(seconds: 15), expire);
  }

  Future<Map<String, Object?>> open(Dio client) async {
    if (_busy || reader != null) throw const FormatException();
    _busy = true;
    final response = await client.requestUri<ResponseBody>(
      uri,
      options: Options(method: method, headers: headers),
      data: input.isEmpty ? null : input.takeBytes(),
      cancelToken: cancel,
    );
    final stream = StreamIterator(response.data!.stream);
    if (cancel.isCancelled) {
      await stream.cancel();
      throw const FormatException();
    }
    reader = stream;
    _busy = false;
    final header = StringBuffer();
    response.headers.forEach((key, values) {
      for (final value in values) {
        header.write('$key: $value\n');
      }
    });
    header.write('\r\n');
    final raw = header.toString();
    final length = int.tryParse(response.headers.value('content-length') ?? '');
    return {
      'status': response.statusCode,
      'full_url': response.realUri.toString(),
      'header_len': utf8.encode(raw).length,
      'header': raw,
      if (length != null)
        'content_length': length
      else
        'transfer_encoding': 'chunked',
    };
  }

  Future<Uint8List> read(int size) async {
    if (_busy || reader == null || size <= 0 || size > 19900) {
      throw const FormatException();
    }
    _busy = true;
    final bytes = BytesBuilder(copy: false);
    while (bytes.length < size && !_done) {
      if (_rest.isEmpty) {
        if (!await reader!.moveNext()) {
          _done = true;
          break;
        }
        _rest = reader!.current;
      }
      final count = min(size - bytes.length, _rest.length);
      bytes.add(Uint8List.sublistView(_rest, 0, count));
      _rest = Uint8List.sublistView(_rest, count);
    }
    _busy = false;
    return bytes.takeBytes();
  }

  void close() {
    _idle?.cancel();
    cancel.cancel();
    unawaited(reader?.cancel());
  }
}
