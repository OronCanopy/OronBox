import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/features/plugins/application/plugin_sockets_io.dart';

void main() {
  test('disabling UDP broadcast does not request LAN access', () async {
    var authorizations = 0;
    final registry = PluginSockets(
      emit: (_, _) async {},
      authorizeLan: () async {
        authorizations++;
      },
    );
    addTearDown(registry.close);
    final info = await registry.handle('socket.udp-bind', [
      {'scope': 'loopback', 'port': 0, 'ipv6': false, 'reuse-address': false},
    ]) as Map;
    await registry.handle('socket.udp-set-broadcast', [info['id'], false]);
    expect(authorizations, 0);
    await registry.handle('socket.udp-set-broadcast', [info['id'], true]);
    expect(authorizations, 1);
  });
  test(
    'TCP EOF drains unread bytes and parallel accepts remain distinct',
    () async {
      final registry = PluginSockets(
        emit: (_, _) async {},
        authorizeLan: () async {},
      );
      addTearDown(registry.close);
      final listener = await registry.handle('socket.tcp-listen', [
        {'port': 0, 'ipv6': false, 'bind-all-interfaces': false},
      ]) as Map;
      final port = (listener['local-addr'] as Map)['port'] as int;
      final first = registry.handle('socket.tcp-accept', [
        listener['id'],
        1000,
        null,
        16384,
      ]);
      final second = registry.handle('socket.tcp-accept', [
        listener['id'],
        1000,
        null,
        16384,
      ]);
      final a = await Socket.connect(InternetAddress.loopbackIPv4, port);
      addTearDown(a.destroy);
      final b = await Socket.connect(InternetAddress.loopbackIPv4, port);
      addTearDown(b.destroy);
      final one = await first as Map;
      final two = await second as Map;
      expect(one['id'], isNot(two['id']));
      a.add([1, 2, 3]);
      await a.flush();
      await a.close();
      final data = await registry.handle('socket.tcp-read-exact', [
        one['id'],
        20,
        1000,
      ]) as Map;
      expect(data['data'], [1, 2, 3]);
      expect(data['eof'], true);
    },
  );
  test('exact read retains partial bytes across a timeout and close releases handles', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final accepted = Completer<Socket>();
    final subscription = server.listen(accepted.complete);
    final registry = PluginSockets(
      emit: (_, _) async {},
      authorizeLan: () async {},
    );
    addTearDown(() async {
      await registry.close();
      await subscription.cancel();
      await server.close();
    });
    final info = await registry.handle('socket.tcp-connect', [
      {
        'host': '127.0.0.1',
        'port': server.port,
        'ip-version': 'v4',
        'nodelay': true,
      },
    ]) as Map;
    final socket = await accepted.future;
    addTearDown(socket.destroy);
    socket.add([1, 2]);
    await socket.flush();
    expect(
      await registry.handle('socket.tcp-read-exact', [info['id'], 4, 30]),
      isNull,
    );
    socket.add([3, 4]);
    await socket.flush();
    final result = await registry.handle('socket.tcp-read-exact', [
      info['id'],
      4,
      1000,
    ]) as Map;
    expect(result['data'], [1, 2, 3, 4]);
    await registry.handle('socket.tcp-close', [info['id']]);
    expect(
      (await registry.handle('socket.list-sockets', []) as Map)['tcp-streams'],
      isEmpty,
    );
  });

  test('UDP peek does not consume a datagram', () async {
    final registry = PluginSockets(
      emit: (_, _) async {},
      authorizeLan: () async {},
    );
    addTearDown(registry.close);
    final info = await registry.handle('socket.udp-bind', [
      {'scope': 'loopback', 'port': 0, 'ipv6': false, 'reuse-address': false},
    ]) as Map;
    final sender = await RawDatagramSocket.bind(
      InternetAddress.loopbackIPv4,
      0,
    );
    addTearDown(sender.close);
    sender.send(
      [4, 5, 6],
      InternetAddress.loopbackIPv4,
      (info['local-addr'] as Map)['port'] as int,
    );
    final peek = await registry.handle('socket.udp-peek-from', [
      info['id'],
      1000,
    ]) as Map;
    final received = await registry.handle('socket.udp-recv-from', [
      info['id'],
      1000,
    ]) as Map;
    expect(peek['data'], [4, 5, 6]);
    expect(received['data'], peek['data']);
    expect(
      await registry.handle('socket.udp-recv-from', [info['id'], 10]),
      isNull,
    );
  });

  test('plugin shutdown wakes a pending TCP read', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    Socket? peer;
    final subscription = server.listen((socket) => peer = socket);
    final registry = PluginSockets(
      emit: (_, _) async {},
      authorizeLan: () async {},
    );
    addTearDown(() async {
      peer?.destroy();
      await registry.close();
      await subscription.cancel();
      await server.close();
    });
    final info = await registry.handle('socket.tcp-connect', [
      {
        'host': '127.0.0.1',
        'port': server.port,
        'ip-version': 'v4',
        'nodelay': true,
      },
    ]) as Map;
    final pending = registry.handle('socket.tcp-read', [info['id'], 10, null]);
    final expectation = expectLater(pending, throwsStateError);
    await registry.close();
    await expectation;
  });
}
