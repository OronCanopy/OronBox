import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/device/oplus/oplus_session_transport.dart';
import 'package:oronbox/src/device/oplus/protocol/oaf_file_transfer.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/accessory.pb.dart'
    as pb;
import 'package:oronbox/src/device/oplus/protocol/generated/device_management.pb.dart'
    as dm;
import 'package:oronbox/src/device/oplus/systems/oplus_info_system.dart';
import 'package:oronbox/src/device/oplus/systems/oplus_resource_system.dart';

class _Session extends Fake implements OPlusSession {
  final responses = StreamController<OPlusMessage>.broadcast();
  final requests = StreamController<OPlusMessage>();

  @override
  bool supportsService(int service) => service == 267;
  @override
  Stream<OPlusMessage> get messages => responses.stream;

  @override
  Future<void> sendMessage(OPlusMessage message) async => requests.add(message);
}

void main() {
  test(
    'watch confirmation must remove the selected package from inventory',
    () async {
      final session = _Session();
      final resources = OPlusResourceSystem(() async => session);
      var confirmations = 0;
      final listener = session.requests.stream.listen((m) {
        if (m.service == 1) {
          confirmations++;
          expect(m.command, 141);
          final open = dm.PullAppRequest.fromBuffer(m.payload);
          expect((open.appName, open.winName), ('ota', 'ota_app_list'));
          session.responses.add((
            service: 1,
            command: 141,
            payload: Uint8List(0),
          ));
          for (final name in ['other', 'target']) {
            session.responses.add((
              service: 267,
              command: 6,
              payload: pb.AppMessage(
                header: pb.AppHeader(command: 6),
                body: pb.AppBody(
                  change: pb.AppChange(type: 2, app: pb.App(packageName: name)),
                ),
              ).writeToBuffer(),
            ));
          }
          return;
        }
        expect((m.service, m.command), (267, 3));
        final installed = confirmations < 2;
        final page = pb.AppMessage.fromBuffer(m.payload);
        page.body = pb.AppBody(
          list: pb.Apps(
            total: installed ? 1 : 0,
            count: installed ? 1 : 0,
            items: [if (installed) pb.App(packageName: 'target')],
          ),
        );
        session.responses.add((
          service: 267,
          command: 3,
          payload: page.writeToBuffer(),
        ));
      });
      try {
        await resources.apps();
        await expectLater(
          resources.uninstallApp('target'),
          throwsA(
            predicate((e) => e.toString() == 'oplus_uninstall_unconfirmed'),
          ),
        );
        var prompts = 0;
        await resources.uninstallApp(
          'target',
          onWatchSelectionRequired: () => prompts++,
        );
        expect(prompts, 1);
      } finally {
        await listener.cancel();
        await session.requests.close();
        await session.responses.close();
      }
    },
  );

  test('empty completion names resolve only the matching transfer', () async {
    final replies = StreamController<Uint8List>.broadcast();
    final ids = <String, int>{};
    final completed = <String>[];
    void reply(String file, String kind, [String name = '']) => replies.add(
      utf8.encode(
        jsonEncode({
          'transId': ids[file],
          'msgId': 'filetransfer-$kind',
          'fileName': name,
          'maxWindowSize': 10,
          'flowControlFlag': 2,
          'result': 0,
        }),
      ),
    );
    final sender = OafFileSender(
      container: 272,
      peer: 60,
      channels: 3,
      controlPackets: replies.stream,
      write: (channel, bytes) async {
        if (channel != 100) return;
        final event = jsonDecode(utf8.decode(bytes));
        final name = event['fileName'] as String;
        if (event['msgId'] == 'filetransfer-setup-req') {
          ids[name] = event['transId'];
          reply(name, 'setup-rsp');
        } else {
          completed.add(name);
        }
      },
    );
    final package = sender.send(
      channel: 102,
      name: 'pkg_app',
      uri: 'appstore_uri_package',
      bytes: Uint8List(3),
    );
    final icon = sender.send(
      channel: 101,
      name: 'icon_app',
      uri: 'appstore_uri_icon',
      bytes: Uint8List(2),
    );
    reply('icon_app', 'complete-req');
    await icon;
    expect(completed, ['icon_app']);
    reply('pkg_app', 'complete-req', 'wrong');
    await expectLater(package, throwsFormatException);
    expect(replies.hasListener, isFalse);
    await replies.close();
  });

  test(
    'assembles only matching app pages and rejects incomplete counts',
    () async {
      final session = _Session();
      var invalid = false;
      final resources = OPlusResourceSystem(() async => session);
      final listener = session.requests.stream.listen((request) {
        final header = pb.AppMessage.fromBuffer(request.payload).header;
        void page(String anchor, String name, int count) {
          session.responses.add((
            service: 267,
            command: 3,
            payload: pb.AppMessage(
              header: pb.AppHeader(anchor: anchor, command: 3),
              body: pb.AppBody(
                list: pb.Apps(
                  total: 2,
                  count: count,
                  items: [pb.App(packageName: name)],
                ),
              ),
            ).writeToBuffer(),
          ));
        }

        page('stale', 'old', 1);
        page(header.anchor, 'first', 1);
        page(header.anchor, 'second', invalid ? 2 : 1);
      });
      try {
        expect((await resources.apps()).map((e) => e.packageName), [
          'first',
          'second',
        ]);
        invalid = true;
        await expectLater(resources.apps(), throwsFormatException);
      } finally {
        await listener.cancel();
        await session.requests.close();
        await session.responses.close();
      }
    },
  );
}
