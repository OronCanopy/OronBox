import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

part 'plugin_socket_stream.dart';

typedef _Address = ({InternetAddress ip, int port});

class PluginSockets {
  PluginSockets({required this.emit, required this.authorizeLan});
  final Future<void> Function(String, Map<String, Object?>) emit;
  final Future<void> Function() authorizeLan;
  final _tcp = <int, _TcpStream>{};
  final _listeners = <int, _TcpListener>{};
  final _udp = <int, _UdpSocket>{};
  final _pendingConnects = <ConnectionTask<RawSocket>>{};
  var _nextId = 0;
  var _closed = false;
  var _lanGranted = false;
  Future<void> _authorizeLan() async {
    await authorizeLan();
    _lanGranted = true;
  }

  void _setNoDelay(RawSocket socket, bool enabled) {
    if (!socket.setOption(SocketOption.tcpNoDelay, enabled)) {
      throw const SocketException('Failed to set TCP_NODELAY');
    }
  }

  Future<Object?> handle(String method, List<Object?> arguments) async {
    if (_closed) throw StateError('Plugin sockets closed');
    final args = arguments;
    final op = method.substring('socket.'.length);
    int number(int index) => (args[index] as num).toInt();
    _TcpStream tcp() =>
        _tcp[number(0)] ?? (throw StateError('No such TCP socket'));
    _UdpSocket udp() =>
        _udp[number(0)] ?? (throw StateError('No such UDP socket'));
    switch (op) {
      case 'authorize-wasi':
        final ip = InternetAddress(args[0] as String);
        final port = (args[1] as num).toInt();
        final usage = args[2] as String;
        final binding = const {
          'TcpBind',
          'TcpListen',
          'UdpBind',
        }.contains(usage);
        if (binding && port > 0 && port < 1024) return false;
        if (binding && ip.rawAddress.every((byte) => byte == 0)) {
          if (usage != 'TcpBind' && !(usage == 'UdpBind' && port == 0)) {
            await _authorizeLan();
          }
          return true;
        }
        if (_scope(ip) == 0) return false;
        if (!_public(ip) &&
            usage != 'TcpAccept' &&
            !(binding && ip.isLoopback)) {
          await _authorizeLan();
        }
        return true;
      case 'resolve-host':
        final addresses = await _resolve(
          args[0] as String,
          args[1] as String,
          (args[2] as num?)?.toInt() ?? 10000,
        );
        if (addresses.any((ip) => !_public(ip))) await _authorizeLan();
        return addresses.map((ip) => ip.address).toList();
      case 'tcp-connect':
        return _connect((args.single as Map).cast<String, dynamic>());
      case 'tcp-write':
        final data = Uint8List.fromList((args[1] as List).cast<int>());
        _range(data.length, 0, 4 * 1024 * 1024);
        return tcp().write(data, _writeTimeout(args[2]));
      case 'tcp-flush':
        await tcp().flush(_writeTimeout(args[1]));
        return null;
      case 'tcp-read':
      case 'tcp-read-exact':
      case 'tcp-peek':
        return tcp().read(
          number(1),
          timeout: (args[2] as num?)?.toInt(),
          exact: op == 'tcp-read-exact',
          peek: op == 'tcp-peek',
        );
      case 'tcp-read-until':
        return tcp().read(
          number(2),
          timeout: (args[3] as num?)?.toInt(),
          delimiter: (args[1] as List).cast<int>(),
        );
      case 'tcp-upgrade-tls':
        final stream = tcp();
        await stream.secure(
          (args[1] as Map).cast<String, dynamic>(),
          _writeTimeout(args[2]),
        );
        return stream.info;
      case 'tcp-start-push':
        final stream = tcp();
        stream.startPush(
          args[1] as String,
          (args[2] as num?)?.toInt() ?? 16384,
        );
        return stream.info;
      case 'tcp-shutdown':
        tcp().socket.shutdown(switch (args[1]) {
          'read' => SocketDirection.receive,
          'write' => SocketDirection.send,
          _ => SocketDirection.both,
        });
        return null;
      case 'tcp-set-nodelay':
        _setNoDelay(tcp().socket, args[1] as bool);
        return null;
      case 'tcp-set-ttl':
        _setTtl(tcp().socket, tcp().socket.address.type, number(1));
        return null;
      case 'tcp-set-keepalive':
        _keepalive(tcp().socket, args[1] as Map?);
        return null;
      case 'get-tcp-info':
        return tcp().info;
      case 'tcp-close':
        await _tcp.remove(number(0))?.close();
        return null;
      case 'tcp-listen':
        return _listen((args.single as Map).cast<String, dynamic>());
      case 'tcp-accept':
        final listener =
            _listeners[number(0)] ?? (throw StateError('No such TCP listener'));
        if (listener.push) throw StateError('Listener is in push mode');
        return _accept(
          listener,
          (args[1] as num?)?.toInt(),
          args[2] as String?,
          (args[3] as num?)?.toInt() ?? 16384,
        );
      case 'get-tcp-listener-info':
        return _listeners[number(0)]?.info ??
            (throw StateError('No such TCP listener'));
      case 'tcp-listener-close':
        await _listeners.remove(number(0))?.close();
        return null;
      case 'udp-bind':
        return _bind((args.single as Map).cast<String, dynamic>());
      case 'udp-connect':
        final target = await _target(args[1] as String, number(2));
        udp().lan = !_public(target.ip) || udp().lan;
        udp().peer = target;
        return _addr(target.ip, target.port);
      case 'udp-send-to':
        final target = await _target(args[1] as String, number(2));
        udp().lan = !_public(target.ip) || udp().lan;
        return _send(udp(), target, (args[3] as List).cast<int>());
      case 'udp-send':
        final socket = udp();
        return _send(
          socket,
          socket.peer ?? (throw StateError('UDP socket is not connected')),
          (args[1] as List).cast<int>(),
        );
      case 'udp-recv-from':
      case 'udp-recv':
      case 'udp-peek-from':
        final data = await udp().receive(
          (args[1] as num?)?.toInt(),
          peek: op == 'udp-peek-from',
        );
        return op == 'udp-recv' ? (data == null ? null : data['data']) : data;
      case 'udp-set-broadcast':
        if (args[1] == true) await _authorizeLan();
        udp().socket.broadcastEnabled = args[1] as bool;
        return null;
      case 'udp-set-ttl':
        _setTtl(udp().socket, udp().socket.address.type, number(1));
        return null;
      case 'udp-set-multicast-ttl-v4':
        _range(number(1), 0, 255);
        udp().socket.multicastHops = number(1);
        return null;
      case 'udp-set-multicast-loop-v4':
      case 'udp-set-multicast-loop-v6':
        udp().socket.multicastLoopback = args[1] as bool;
        return null;
      case 'udp-join-multicast-v4':
      case 'udp-leave-multicast-v4':
      case 'udp-join-multicast-v6':
      case 'udp-leave-multicast-v6':
        await _authorizeLan();
        final group = InternetAddress(args[1] as String);
        NetworkInterface? interface;
        if (args[2] != null && args[2] != 0) {
          final interfaces = await NetworkInterface.list(includeLoopback: true);
          interface = interfaces
              .where(
                (item) => op.endsWith('v6')
                    ? item.index == number(2)
                    : item.addresses.any((ip) => ip.address == args[2]),
              )
              .firstOrNull;
          if (interface == null) {
            throw ArgumentError('Network interface not found');
          }
        }
        if (op.contains('-join-')) {
          udp().socket.joinMulticast(group, interface);
        } else {
          udp().socket.leaveMulticast(group, interface);
        }
        return null;
      case 'get-udp-info':
        return udp().info;
      case 'udp-close':
        await _udp.remove(number(0))?.close();
        return null;
      case 'list-sockets':
        return {
          'tcp-streams': _tcp.values.map((s) => s.info).toList(),
          'tcp-listeners': _listeners.values.map((s) => s.info).toList(),
          'udp-sockets': _udp.values.map((s) => s.info).toList(),
        };
      default:
        throw UnsupportedError(method);
    }
  }

  Future<List<InternetAddress>> _resolve(
    String host,
    String version,
    int milliseconds,
  ) async {
    _range(milliseconds, 100, 60000);
    final values = await InternetAddress.lookup(
      host,
      type: switch (version) {
        'v4' => InternetAddressType.IPv4,
        'v6' => InternetAddressType.IPv6,
        _ => InternetAddressType.any,
      },
    ).timeout(Duration(milliseconds: milliseconds));
    final usable = values.where((ip) => _scope(ip) != 0).toList();
    if (usable.isEmpty) throw const SocketException('No usable host addresses');
    return usable;
  }

  Future<_Address> _target(String host, int port) async {
    _range(port, 1, 65535);
    final ips = await _resolve(host, 'any', 10000);
    if (ips.isEmpty) throw const SocketException('Host has no addresses');
    if (ips.any((ip) => !_public(ip))) await _authorizeLan();
    return (ip: ips.first, port: port);
  }

  Future<Map<String, Object?>> _connect(Map<String, dynamic> options) async {
    if (_tcp.length >= 32) throw StateError('TCP stream quota exceeded');
    final timeout = (options['timeout-ms'] as num?)?.toInt() ?? 15000;
    _range(timeout, 100, 120000);
    final watch = Stopwatch()..start();
    final host = options['host'] as String;
    final port = (options['port'] as num).toInt();
    _range(port, 1, 65535);
    final addresses = await _resolve(
      host,
      options['ip-version'] as String? ?? 'any',
      timeout.clamp(100, 60000),
    );
    if (_closed) throw StateError('Plugin sockets closed');
    addresses.removeWhere((ip) => _scope(ip) == 2 || _scope(ip) == 3);
    if (addresses.any((ip) => !_public(ip))) await _authorizeLan();
    RawSocket? raw;
    Object? error;
    for (final ip in addresses) {
      if (_closed) throw StateError('Plugin sockets closed');
      try {
        final task = await RawSocket.startConnect(ip, port);
        if (_closed) {
          task.cancel();
          throw StateError('Plugin sockets closed');
        }
        _pendingConnects.add(task);
        try {
          raw = await task.socket.timeout(
            Duration(
              milliseconds: (timeout - watch.elapsedMilliseconds).clamp(
                1,
                timeout,
              ),
            ),
            onTimeout: () {
              task.cancel();
              throw TimeoutException('Connection timed out');
            },
          );
        } finally {
          _pendingConnects.remove(task);
        }
        break;
      } catch (e) {
        error = e;
      }
    }
    if (raw == null) {
      throw error ?? const SocketException('No addresses available');
    }
    if (_closed || _tcp.length >= 32) {
      await raw.close();
      throw StateError('Plugin sockets closed or stream quota exceeded');
    }
    final id = ++_nextId;
    final stream = _TcpStream(id, raw, host, emit, () => _tcp.remove(id));
    _tcp[stream.id] = stream;
    try {
      _setNoDelay(raw, options['nodelay'] == true);
      _keepalive(raw, options['keepalive'] as Map?);
      if (options['tls'] is Map) {
        await stream.secure(
          (options['tls'] as Map).cast<String, dynamic>(),
          Duration(
            milliseconds: (timeout - watch.elapsedMilliseconds).clamp(
              1,
              timeout,
            ),
          ),
        );
      }
      if (options['event-name'] is String) {
        stream.startPush(
          options['event-name'] as String,
          (options['push-chunk-size'] as num?)?.toInt() ?? 16384,
        );
      }
      return stream.info;
    } catch (_) {
      _tcp.remove(stream.id);
      await stream.close();
      rethrow;
    }
  }

  Future<Map<String, Object?>> _listen(Map<String, dynamic> options) async {
    if (_listeners.length >= 8) throw StateError('TCP listener quota exceeded');
    final port = (options['port'] as num).toInt();
    _bindPort(port);
    final all = options['bind-all-interfaces'] == true;
    if (all) await _authorizeLan();
    final ipv6 = options['ipv6'] == true;
    final address = ipv6
        ? (all ? InternetAddress.anyIPv6 : InternetAddress.loopbackIPv6)
        : (all ? InternetAddress.anyIPv4 : InternetAddress.loopbackIPv4);
    final backlog = (options['backlog'] as num?)?.toInt() ?? 64;
    _range(backlog, 1, 128);
    final raw = await RawServerSocket.bind(
      address,
      port,
      backlog: backlog,
      v6Only: ipv6,
    );
    if (_closed || _listeners.length >= 8) {
      await raw.close();
      throw StateError('Plugin sockets closed or listener quota exceeded');
    }
    final listener = _TcpListener(++_nextId, raw, options);
    _listeners[listener.id] = listener;
    if (options['event-name'] is String) {
      listener.push = true;
      unawaited(_pushAccept(listener));
    }
    return listener.info;
  }

  Future<Map<String, Object?>?> _accept(
    _TcpListener listener,
    int? timeout,
    String? event,
    int chunk,
  ) async {
    final raw = await listener.accept(timeout);
    if (raw == null) return null;
    if (_closed || listener.closed) {
      await raw.close();
      throw StateError('Listener closed');
    }
    if (_tcp.length >= 32) {
      await raw.close();
      throw StateError('TCP stream quota exceeded');
    }
    try {
      _setNoDelay(raw, listener.options['nodelay'] == true);
    } catch (_) {
      await raw.close();
      rethrow;
    }
    final id = ++_nextId;
    final stream = _TcpStream(id, raw, '', emit, () => _tcp.remove(id));
    _tcp[id] = stream;
    if (event != null) stream.startPush(event, chunk);
    return stream.info;
  }

  Future<void> _pushAccept(_TcpListener listener) async {
    String? error;
    try {
      while (!listener.closed && !_closed) {
        final connection = await _accept(
          listener,
          null,
          listener.options['connection-event-name'] as String?,
          (listener.options['push-chunk-size'] as num?)?.toInt() ?? 16384,
        );
        if (connection == null) break;
        await emit(listener.options['event-name'] as String, {
          'id': listener.id,
          'type': 'tcp-accepted',
          'connection': _camelInfo(connection),
        });
      }
    } catch (e) {
      error = e.toString();
    }
    if (!listener.closed && !_closed) {
      try {
        await emit(listener.options['event-name'] as String, {
          'id': listener.id,
          'type': 'tcp-listener-closed',
          'error': error,
        });
      } catch (_) {
      } finally {
        _listeners.remove(listener.id);
        await listener.close();
      }
    }
  }

  Future<Map<String, Object?>> _bind(Map<String, dynamic> options) async {
    if (_udp.length >= 16) throw StateError('UDP socket quota exceeded');
    final scope = options['scope'] as String;
    final port = (options['port'] as num).toInt();
    _bindPort(port);
    if (scope == 'public-client' && port != 0) {
      throw ArgumentError('Public client requires an ephemeral port');
    }
    if (scope == 'all-interfaces') await _authorizeLan();
    if (options['reuse-address'] == true && scope != 'all-interfaces') {
      throw ArgumentError('Address reuse requires all-interfaces scope');
    }
    final ipv6 = options['ipv6'] == true;
    final loopback = scope == 'loopback';
    final raw = await RawDatagramSocket.bind(
      ipv6
          ? (loopback ? InternetAddress.loopbackIPv6 : InternetAddress.anyIPv6)
          : (loopback ? InternetAddress.loopbackIPv4 : InternetAddress.anyIPv4),
      port,
      reuseAddress: options['reuse-address'] == true,
    );
    if (_closed || _udp.length >= 16) {
      raw.close();
      throw StateError('Plugin sockets closed or UDP quota exceeded');
    }
    final socket = _UdpSocket(++_nextId, raw, scope, emit, () => _lanGranted);
    _udp[socket.id] = socket;
    if (options['event-name'] is String) {
      socket.startPush(options['event-name'] as String);
    }
    return socket.info;
  }

  int _send(_UdpSocket socket, _Address target, List<int> bytes) {
    _range(bytes.length, 0, 65507);
    final sent = socket.socket.send(bytes, target.ip, target.port);
    if (sent != bytes.length) {
      throw const SocketException('Datagram send would block');
    }
    return sent;
  }

  Future<void> close() async {
    _closed = true;
    for (final task in _pendingConnects.toList()) {
      task.cancel();
    }
    _pendingConnects.clear();
    await Future.wait([
      ..._tcp.values.map((s) => s.close()),
      ..._listeners.values.map((s) => s.close()),
      ..._udp.values.map((s) => s.close()),
    ]);
    _tcp.clear();
    _listeners.clear();
    _udp.clear();
  }
}

Map<String, Object?> _addr(InternetAddress address, int port) => {
  'ip': address.address,
  'port': port,
};
Map<String, Object?> _camelInfo(Map<String, Object?> info) => {
  for (final e in info.entries)
    e.key.replaceAllMapped(RegExp(r'-([a-z])'), (m) => m[1]!.toUpperCase()):
        e.value,
};
void _range(int value, int min, int max) {
  if (value < min || value > max) throw RangeError.range(value, min, max);
}

void _bindPort(int port) {
  _range(port, 0, 65535);
  if (port > 0 && port < 1024) throw ArgumentError('Privileged listen port');
}

Duration _writeTimeout(Object? value) {
  final ms = (value as num?)?.toInt() ?? 30000;
  _range(ms, 100, 120000);
  return Duration(milliseconds: ms);
}

bool _public(InternetAddress address) => _scope(address) == 4;

// Matches AstroBox's address scopes, including embedded IPv4 transition forms.
int _scope(InternetAddress address) {
  final bytes = address.rawAddress;
  if (address.type == InternetAddressType.IPv4) {
    final a = bytes[0], b = bytes[1], c = bytes[2];
    if (a == 0) return 0;
    if (bytes.every((value) => value == 255)) return 3;
    if (a >= 240) return 0;
    if (a >= 224) return 2;
    if (a == 127 ||
        a == 10 ||
        a == 100 && b >= 64 && b <= 127 ||
        a == 169 && b == 254 ||
        a == 172 && b >= 16 && b <= 31 ||
        a == 192 && (b == 168 || b == 0 && (c == 0 || c == 2)) ||
        a == 198 && (b == 18 || b == 19 || b == 51 && c == 100) ||
        a == 203 && b == 0 && c == 113) {
      return 1;
    }
    return 4;
  }
  final segments = [
    for (var i = 0; i < 16; i += 2) (bytes[i] << 8) | bytes[i + 1],
  ];
  int embedded(List<int> value) =>
      _scope(InternetAddress.fromRawAddress(Uint8List.fromList(value)));
  if (segments.take(5).every((v) => v == 0) && segments[5] == 0xffff) {
    return embedded(bytes.sublist(12));
  }
  if (bytes.every((v) => v == 0)) return 0;
  if (bytes.take(15).every((v) => v == 0) && bytes[15] == 1) return 1;
  if (bytes[0] == 255) return 2;
  if (segments[0] == 0x100 && segments.sublist(1, 4).every((v) => v == 0)) {
    return 0;
  }
  if ((segments[0] & 0xfe00) == 0xfc00 ||
      (segments[0] & 0xffc0) == 0xfe80 ||
      (segments[0] & 0xffc0) == 0xfec0 ||
      segments[0] == 0x2001 && segments[1] == 0xdb8) {
    return 1;
  }
  if (segments.take(4).every((v) => v == 0) &&
      segments[4] == 0xffff &&
      segments[5] == 0) {
    return embedded(bytes.sublist(12)) == 0 ? 0 : 1;
  }
  if (segments[0] == 0x64 && segments[1] == 0xff9b) {
    if (segments.sublist(2, 6).every((v) => v == 0)) {
      return embedded(bytes.sublist(12));
    }
    if (segments[2] == 1) return 1;
  }
  if (segments[0] == 0x2002) return embedded(bytes.sublist(2, 6));
  if (segments[0] == 0x2001 && segments[1] == 0) {
    return embedded(bytes.sublist(12).map((v) => v ^ 255).toList());
  }
  return (segments[0] & 0xe000) == 0x2000 ? 4 : 1;
}

void _setTtl(dynamic socket, InternetAddressType type, int ttl) {
  _range(ttl, 1, 255);
  final ipv6 = type == InternetAddressType.IPv6;
  socket.setRawOption(
    RawSocketOption.fromInt(
      ipv6 ? RawSocketOption.levelIPv6 : RawSocketOption.levelIPv4,
      ipv6
          ? (Platform.isLinux || Platform.isAndroid ? 16 : 4)
          : (Platform.isLinux || Platform.isAndroid ? 2 : 4),
      ttl,
    ),
  );
}

void _keepalive(RawSocket socket, Map? config) {
  final linux = Platform.isLinux || Platform.isAndroid;
  if (config != null) {
    final idle = (config['time-ms'] as num).toInt();
    final interval = (config['interval-ms'] as num?)?.toInt();
    if (idle < 5000 || interval != null && interval < 1000) {
      throw ArgumentError('Invalid keepalive timing');
    }
  }
  socket.setRawOption(
    RawSocketOption.fromBool(
      RawSocketOption.levelSocket,
      linux ? 9 : 8,
      config != null,
    ),
  );
  if (config == null) return;
  final idle = (config['time-ms'] as num).toInt();
  if (idle < 5000) {
    throw ArgumentError('Keepalive time must be at least 5000ms');
  }
  socket.setRawOption(
    RawSocketOption.fromInt(
      RawSocketOption.levelTcp,
      linux
          ? 4
          : Platform.isWindows
          ? 3
          : 16,
      (idle + 999) ~/ 1000,
    ),
  );
  if (config['interval-ms'] is num) {
    final interval = (config['interval-ms'] as num).toInt();
    if (interval < 1000) {
      throw ArgumentError('Keepalive interval must be at least 1000ms');
    }
    socket.setRawOption(
      RawSocketOption.fromInt(
        RawSocketOption.levelTcp,
        linux
            ? 5
            : Platform.isWindows
            ? 17
            : 0x101,
        (interval + 999) ~/ 1000,
      ),
    );
  }
}
