part of 'oplus_network_system.dart';

class _MasSockets {
  _MasSockets(this.createClient, this.session);
  final HttpClient Function() createClient;
  final GlyphixMas Function() session;
  final _clients = <String, HttpClient>{};
  final _open = <String, WebSocket>{};

  int call(String method, Map args, Uint8List bytes) {
    final id = args['socket_id'];
    if (id is! String || id.isEmpty || utf8.encode(id).length > 255) return -1;
    try {
      if (method == 'mas_websocket_connect') {
        if (_clients.containsKey(id) || _clients.length >= 4) return -1;
        final uri = Uri.parse(args['url'] as String);
        if (uri.host.isEmpty ||
            (uri.hasPort && (uri.port < 1 || uri.port > 65535)) ||
            !(uri.scheme == 'ws' || uri.scheme == 'wss')) {
          return -1;
        }
        final headers = <String, String>{};
        final raw = args['header'] as String? ?? '';
        if (raw.trimLeft().startsWith('{')) {
          headers.addAll(Map<String, String>.from(jsonDecode(raw)));
        } else {
          for (final line in const LineSplitter().convert(raw)) {
            if (line.isEmpty) continue;
            final i = line.indexOf(':');
            if (i < 1) return -1;
            headers[line.substring(0, i)] = line.substring(i + 1).trim();
          }
        }
        final max = args['max_message_size'];
        final client = _clients[id] = createClient();
        unawaited(
          _listen(
            id,
            uri,
            headers,
            max is int && max > 0 ? min(max, 524288) : 524288,
            client,
          ),
        );
        return 0;
      }
      final socket = _open[id];
      if (socket == null) return -1;
      if (method == 'mas_websocket_close') {
        final code = args['code'] as int?;
        unawaited(
          socket.close(code, bytes.isEmpty ? null : utf8.decode(bytes)),
        );
        return 0;
      }
      if (method != 'mas_websocket_send' || args['len'] != bytes.length) {
        return -1;
      }
      switch (args['opcode']) {
        case 1:
          socket.add(utf8.decode(bytes));
        case 2:
          socket.add(bytes);
        default:
          return -1;
      }
      return 0;
    } catch (_) {
      return -1;
    }
  }

  Future<void> _listen(
    String id,
    Uri uri,
    Map<String, String> headers,
    int limit,
    HttpClient client,
  ) async {
    bool active() => identical(_clients[id], client);
    WebSocket? socket;
    try {
      final connecting = WebSocket.connect(
        uri.toString(),
        headers: headers,
        customClient: client,
      );
      socket = await connecting.timeout(
        OPlusNetworkSystem._timeout,
        onTimeout: () {
          unawaited(
            connecting.then<void>(
              (lateSocket) => lateSocket.close(),
              onError: (_) {},
            ),
          );
          throw TimeoutException('MAS WebSocket connect');
        },
      );
      if (!active()) return;
      _open[id] = socket;
      await session().socketEvent(id, 0, 200, 1, Uint8List(0));
      await for (final message in socket) {
        if (!active()) return;
        final text = message is String;
        final data = text ? utf8.encode(message) : message as Uint8List;
        if (data.length > limit) {
          await socket.close(1009);
          break;
        }
        await session().socketEvent(id, 1, 200, text ? 1 : 2, data);
      }
      if (active()) {
        await session().socketEvent(
          id,
          2,
          socket.closeCode ?? 1005,
          1,
          utf8.encode(socket.closeReason ?? ''),
        );
      }
    } catch (_) {
      if (active()) {
        try {
          await session().socketEvent(id, 3, -1, 1, Uint8List(0));
        } catch (_) {
          // The MAS link closed while delivering the error.
        }
      }
    } finally {
      if (active()) {
        _clients.remove(id);
        _open.remove(id);
      }
      client.close(force: true);
      unawaited(socket?.close());
    }
  }

  void close() {
    for (final client in _clients.values) {
      client.close(force: true);
    }
    _clients.clear();
    for (final socket in _open.values) {
      unawaited(socket.close());
    }
    _open.clear();
  }
}
