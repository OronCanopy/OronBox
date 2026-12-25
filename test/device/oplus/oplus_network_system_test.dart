import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/device/oplus/oplus_node_session.dart';
import 'package:oronbox/src/device/oplus/oplus_session_transport.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/accessory.pb.dart'
    as pb;
import 'package:oronbox/src/device/oplus/protocol/glyphix_mas.dart';
import 'package:oronbox/src/device/oplus/systems/oplus_info_system.dart';
import 'package:oronbox/src/device/oplus/systems/oplus_network_system.dart';

class _Link extends Fake implements OPlusSession {
  final input = StreamController<OPlusMessage>.broadcast();
  final output = StreamController<OPlusMessage>();
  final states = StreamController<bool>.broadcast();
  @override
  bool get isReady => true;
  @override
  bool supportsService(int service) => service == 101;
  @override
  Future<int> requestWorkMode() async => 4;
  @override
  Stream<bool> get connectionState => states.stream;
  @override
  Stream<Uint8List> get incomingData => const Stream.empty();
  @override
  Stream<OPlusMessage> get messages => input.stream;
  @override
  Future<void> sendMessage(OPlusMessage message) async => output.add(message);
  @override
  Future<void> dispose() async {
    await input.close();
    await states.close();
    await output.close();
  }

  void part(int number) => input.add((
    service: 101,
    command: 20,
    payload: pb.HttpChunk(total: 2, number: number, data: [8]).writeToBuffer(),
  ));
}

class _NetworkIo extends HttpOverrides {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'MAS disconnect releases shared inventory and ignores late frames',
    () async {
      final first = Completer<Uint8List>();
      final mas = GlyphixMas((frame) async {
        first.complete(frame);
      });
      final query = mas.appInventory();
      expect(mas.appInventory(), same(query));
      final failed = expectLater(query, throwsStateError);
      final packet = await first.future.timeout(const Duration(seconds: 5));
      mas.close();
      await failed;
      expect(await mas.receive(packet), isNull);
    },
  );
  test('HTTP proxy uses URL ports and resolves hostnames and IPv6 without address filtering', () async {
    await HttpOverrides.runWithHttpOverrides(() async {
      for (final address in [
        InternetAddress.loopbackIPv4,
        InternetAddress.loopbackIPv6,
      ]) {
        final server = await HttpServer.bind(address, 0);
        server.listen((request) async {
          expect(request.headers.value('cookie'), 'session=fixture');
          if (request.uri.path == '/redirect') {
            request.response.statusCode = 302;
            request.response.headers.set('location', '/fixture');
          } else {
            request.response.write('ok');
          }
          await request.response.close();
        });
        final link = _Link();
        final proxy = OPlusNetworkSystem(link);
        final messages = StreamIterator(link.output.stream);
        try {
          await proxy.start();
          expect(await messages.moveNext(), true);
          for (final host in [
            address.address,
            if (address.type == InternetAddressType.IPv4) 'localhost',
          ]) {
            final url = Uri(
              scheme: 'http',
              host: host,
              port: server.port,
              path: '/redirect',
            );
            link.input.add((
              service: 101,
              command: 20,
              payload: pb.HttpChunk(
                total: 1,
                number: 1,
                data: pb.HttpRequest(
                  url: url.toString(),
                  method: 1,
                  headers: {'Cookie': 'session=fixture'}.entries,
                ).writeToBuffer(),
              ).writeToBuffer(),
            ));
            expect(
              await messages.moveNext().timeout(const Duration(seconds: 5)),
              true,
            );
            final chunk = pb.HttpChunk.fromBuffer(messages.current.payload);
            expect(
              pb.HttpResponse.fromBuffer(chunk.data).code,
              200,
              reason: url.toString(),
            );
            expect(pb.HttpResponse.fromBuffer(chunk.data).body, [111, 107]);
          }
        } finally {
          await proxy.dispose();
          await messages.cancel();
          await link.dispose();
          await server.close(force: true);
        }
      }
    }, _NetworkIo());
  });
  test('network fragments never cross a work mode transition', () async {
    final aux = _Link(), main = _Link();
    final node = OPlusNodeSession(aux, (opening) async => main, () async {});
    final proxy = OPlusNetworkSystem(node);
    final a = StreamIterator(aux.output.stream),
        b = StreamIterator(main.output.stream);
    try {
      await node.start();
      await proxy.start();
      expect(await a.moveNext(), isTrue);
      expect(a.current.command, 4);
      aux.part(1);
      aux.input.add((
        service: 1,
        command: 35,
        payload: Uint8List.fromList([8, 1]),
      ));
      expect(await b.moveNext(), isTrue);
      expect(b.current.command, 4);
      main.part(2);
      expect(await b.moveNext(), isTrue);
      expect(b.current.command, 20);
      final reply = pb.HttpChunk.fromBuffer(b.current.payload);
      expect(pb.HttpResponse.fromBuffer(reply.data).code, 3);
    } finally {
      await proxy.dispose();
      await a.cancel();
      await b.cancel();
      await node.dispose();
    }
  });
}
