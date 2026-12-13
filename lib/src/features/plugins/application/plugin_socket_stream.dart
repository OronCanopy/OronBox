part of 'plugin_sockets_io.dart';

class _TcpStream {
  _TcpStream(this.id, this.socket, this.host, this.emit, this.onClosed) {
    _listen();
  }
  final int id;
  RawSocket socket;
  final String host;
  final Future<void> Function(String, Map<String, Object?>) emit;
  final void Function() onClosed;
  StreamSubscription<RawSocketEvent>? _subscription;
  Completer<void> _changed = Completer<void>();
  final _buffer = <int>[];
  bool closed = false, eof = false, push = false;
  Object? failure;
  Future<void> _writing = Future.value(), _reading = Future.value();

  void _notify() {
    final old = _changed;
    _changed = Completer<void>();
    if (!old.isCompleted) old.complete();
  }

  void _listen() {
    socket.writeEventsEnabled = false;
    _subscription = socket.listen(
      (event) {
        if (event == RawSocketEvent.read) socket.readEventsEnabled = false;
        if (event == RawSocketEvent.write) socket.writeEventsEnabled = false;
        if (event == RawSocketEvent.readClosed ||
            event == RawSocketEvent.closed) {
          eof = true;
        }
        _notify();
      },
      onError: (Object error) {
        failure = error;
        eof = true;
        _notify();
      },
      onDone: () {
        eof = true;
        _notify();
      },
    );
  }

  Map<String, Object?> get info => {
    'id': id,
    'local-addr': _addr(socket.address, socket.port),
    'peer-addr': _addr(socket.remoteAddress, socket.remotePort),
    'tls': socket is RawSecureSocket,
    'alpn-protocol': socket is RawSecureSocket
        ? (socket as RawSecureSocket).selectedProtocol
        : null,
    'push-mode': push,
  };

  Future<int> write(Uint8List bytes, Duration timeout) {
    final task = _writing.then((_) async {
      final deadline = DateTime.now().add(timeout);
      var sent = 0;
      while (sent < bytes.length) {
        if (closed) throw StateError('TCP socket closed');
        if (failure != null) throw failure!;
        final count = socket.write(bytes, sent);
        sent += count;
        if (sent < bytes.length) {
          final signal = _changed.future;
          socket.writeEventsEnabled = true;
          await signal.timeout(_remaining(deadline));
        }
      }
      return sent;
    });
    _writing = task.then<void>((_) {}, onError: (_, _) {});
    return task;
  }

  Future<void> flush(Duration timeout) => _writing.timeout(timeout);

  Future<Map<String, Object?>?> read(
    int max, {
    int? timeout,
    bool exact = false,
    bool peek = false,
    List<int>? delimiter,
  }) {
    if (push) throw StateError('TCP socket is in push mode');
    _range(max, 1, peek ? 65536 : 4 * 1024 * 1024);
    if (delimiter != null) _range(delimiter.length, 1, 256);
    if (timeout != null && timeout < 0) {
      throw ArgumentError('Invalid read timeout');
    }
    final task = _reading.then(
      (_) => _read(
        max,
        timeout: timeout,
        exact: exact,
        peek: peek,
        delimiter: delimiter,
      ),
    );
    _reading = task.then<void>((_) {}, onError: (_, _) {});
    return task;
  }

  Future<Map<String, Object?>?> _read(
    int max, {
    int? timeout,
    bool exact = false,
    bool peek = false,
    List<int>? delimiter,
  }) async {
    final deadline = timeout == null
        ? null
        : DateTime.now().add(Duration(milliseconds: timeout));
    while (true) {
      if (closed) throw StateError('TCP socket closed');
      var count = 0;
      if (delimiter != null) {
        for (
          var i = 0;
          i + delimiter.length <= _buffer.length && i + delimiter.length <= max;
          i++
        ) {
          var matches = true;
          for (var j = 0; j < delimiter.length; j++) {
            if (_buffer[i + j] != delimiter[j]) {
              matches = false;
              break;
            }
          }
          if (matches) {
            count = i + delimiter.length;
            break;
          }
        }
        if (count == 0 && _buffer.length >= max) {
          throw StateError('Delimiter was not found within max-bytes');
        }
      } else if (exact) {
        if (_buffer.length >= max) count = max;
      } else if (_buffer.isNotEmpty) {
        count = _buffer.length.clamp(0, max);
      }
      if (count == 0) {
        final bytes = socket.read((max - _buffer.length).clamp(1, max));
        if (bytes != null && bytes.isNotEmpty) {
          _buffer.addAll(bytes);
          continue;
        }
      }
      if (count > 0 || eof) {
        if (count == 0) count = _buffer.length.clamp(0, max);
        final data = Uint8List.fromList(_buffer.take(count).toList());
        if (!peek) _buffer.removeRange(0, count);
        if (failure != null && data.isEmpty) throw failure!;
        return {'data': data, 'eof': eof && _buffer.isEmpty};
      }
      if (deadline != null && !deadline.isAfter(DateTime.now())) return null;
      final signal = _changed.future;
      socket.readEventsEnabled = true;
      try {
        if (deadline == null) {
          await signal;
        } else {
          await signal.timeout(_remaining(deadline));
        }
      } on TimeoutException {
        return null;
      }
    }
  }

  Future<void> secure(Map<String, dynamic> options, Duration timeout) async {
    if (push || socket is RawSecureSocket) {
      throw StateError('TLS upgrade requires a plaintext pull socket');
    }
    if (_buffer.isNotEmpty) {
      throw StateError('Read buffered bytes before upgrading TLS');
    }
    await flush(timeout);
    final certificates = (options['ca-certs-pem'] as List? ?? [])
        .cast<String>();
    final context = SecurityContext(withTrustedRoots: certificates.isEmpty);
    for (final certificate in certificates) {
      context.setTrustedCertificatesBytes(utf8.encode(certificate));
    }
    final name = options['server-name'] as String? ?? host;
    if (name.isEmpty) throw ArgumentError('TLS server name is required');
    try {
      socket = await RawSecureSocket.secure(
        socket,
        subscription: _subscription,
        host: name,
        context: context,
        supportedProtocols: (options['alpn-protocols'] as List? ?? [])
            .cast<String>(),
      ).timeout(timeout);
      _subscription = null;
      _listen();
    } catch (_) {
      await close();
      rethrow;
    }
  }

  void startPush(String event, int chunk) {
    if (push) throw StateError('TCP socket is already in push mode');
    _range(chunk, 1, 65536);
    if (event.isEmpty) throw ArgumentError('Event name is required');
    push = true;
    unawaited(_push(event, chunk));
  }

  Future<void> _push(String event, int chunk) async {
    String? error;
    try {
      await _reading;
      while (!closed) {
        final result = await _read(chunk);
        final bytes = result?['data'] as Uint8List?;
        if (bytes != null && bytes.isNotEmpty) {
          await emit(event, {
            'id': id,
            'type': 'tcp-data',
            'data': base64Encode(bytes),
          });
        }
        if (result?['eof'] == true) break;
      }
    } catch (e) {
      error = e.toString();
    }
    if (!closed) {
      try {
        await emit(event, {
          'id': id,
          'type': 'tcp-closed',
          'eof': eof,
          'error': error,
        });
      } catch (_) {
        // A plugin may stop while a final push event is being delivered.
      } finally {
        onClosed();
        await close();
      }
    }
  }

  Future<void> close() async {
    if (closed) return;
    closed = true;
    _notify();
    await socket.close();
    await _subscription?.cancel();
  }
}

Duration _remaining(DateTime deadline) {
  final duration = deadline.difference(DateTime.now());
  if (duration <= Duration.zero) {
    throw TimeoutException('Socket operation timed out');
  }
  return duration;
}

class _TcpListener {
  _TcpListener(this.id, this.socket, this.options)
    : iterator = StreamIterator(socket);
  final int id;
  final RawServerSocket socket;
  final Map<String, dynamic> options;
  final StreamIterator<RawSocket> iterator;
  Future<bool>? _pending;
  Future<void> _accepting = Future.value();
  bool push = false, closed = false;
  Map<String, Object?> get info => {
    'id': id,
    'local-addr': _addr(socket.address, socket.port),
    'bind-all-interfaces': options['bind-all-interfaces'] == true,
    'push-mode': push,
  };
  Future<RawSocket?> accept(int? timeout) {
    if (timeout != null && timeout < 0) {
      throw ArgumentError('Invalid accept timeout');
    }
    final task = _accepting.then((_) => _accept(timeout));
    _accepting = task.then<void>((_) {}, onError: (_, _) {});
    return task;
  }

  Future<RawSocket?> _accept(int? timeout) async {
    if (closed) throw StateError('Listener closed');
    final future = _pending ??= iterator.moveNext();
    bool available;
    try {
      available = timeout == null
          ? await future
          : await future.timeout(Duration(milliseconds: timeout));
    } on TimeoutException {
      return null;
    }
    _pending = null;
    return available ? iterator.current : null;
  }

  Future<void> close() async {
    if (closed) return;
    closed = true;
    await socket.close();
    await iterator.cancel();
  }
}

class _UdpSocket {
  _UdpSocket(this.id, this.socket, this.scope, this.emit, this.lanGranted) {
    socket.writeEventsEnabled = false;
    subscription = socket.listen(
      (event) {
        if (event == RawSocketEvent.read) socket.readEventsEnabled = false;
        _notify();
      },
      onError: (Object error) {
        failure = error;
        _notify();
      },
      onDone: _notify,
    );
  }
  final int id;
  final RawDatagramSocket socket;
  final String scope;
  final bool Function() lanGranted;
  final Future<void> Function(String, Map<String, Object?>) emit;
  late final StreamSubscription<RawSocketEvent> subscription;
  Completer<void> changed = Completer<void>();
  bool push = false, closed = false, lan = false;
  _Address? peer;
  Datagram? pending;
  Object? failure;
  Future<void> _reading = Future.value();
  void _notify() {
    final old = changed;
    changed = Completer<void>();
    if (!old.isCompleted) old.complete();
  }

  Map<String, Object?> get info => {
    'id': id,
    'local-addr': _addr(socket.address, socket.port),
    'peer-addr': peer == null ? null : _addr(peer!.ip, peer!.port),
    'scope': scope,
    'push-mode': push,
  };
  Future<Map<String, Object?>?> receive(int? timeout, {bool peek = false}) {
    if (push) throw StateError('UDP socket is in push mode');
    final task = _reading.then((_) => _receive(timeout, peek: peek));
    _reading = task.then<void>((_) {}, onError: (_, _) {});
    return task;
  }

  Future<Map<String, Object?>?> _receive(
    int? timeout, {
    bool peek = false,
  }) async {
    final deadline = timeout == null
        ? null
        : DateTime.now().add(Duration(milliseconds: timeout));
    while (!closed) {
      if (failure != null) throw failure!;
      final datagram = pending ?? socket.receive();
      if (datagram != null) {
        if (scope == 'public-client' &&
            !lan &&
            !lanGranted() &&
            !_public(datagram.address)) {
          pending = null;
          continue;
        }
        if (peer != null &&
            (peer!.ip.address != datagram.address.address ||
                peer!.port != datagram.port)) {
          pending = null;
          continue;
        }
        pending = peek ? datagram : null;
        return {
          'data': datagram.data,
          'sender': _addr(datagram.address, datagram.port),
        };
      }
      if (deadline != null && !deadline.isAfter(DateTime.now())) return null;
      final signal = changed.future;
      socket.readEventsEnabled = true;
      try {
        if (deadline == null) {
          await signal;
        } else {
          await signal.timeout(_remaining(deadline));
        }
      } on TimeoutException {
        return null;
      }
    }
    throw StateError('UDP socket closed');
  }

  void startPush(String event) {
    if (event.isEmpty) throw ArgumentError('Event name is required');
    push = true;
    unawaited(_push(event));
  }

  Future<void> _push(String event) async {
    String? error;
    try {
      await _reading;
      while (!closed) {
        final data = await _receive(null);
        if (data != null) {
          await emit(event, {
            'id': id,
            'type': 'udp-datagram',
            'data': base64Encode(data['data'] as Uint8List),
            'from': data['sender'],
          });
        }
      }
    } catch (e) {
      error = e.toString();
    }
    if (!closed) {
      try {
        await emit(event, {'id': id, 'type': 'udp-closed', 'error': error});
      } catch (_) {
        // Disposal can race the final push event.
      } finally {
        await close();
      }
    }
  }

  Future<void> close() async {
    if (closed) return;
    closed = true;
    _notify();
    socket.close();
    await subscription.cancel();
  }
}
