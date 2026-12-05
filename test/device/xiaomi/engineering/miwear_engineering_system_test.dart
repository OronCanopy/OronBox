import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/device/core/entity.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/device/core/transport.dart';
import 'package:oronbox/src/device/xiaomi/engineering/miwear_engineering_system.dart';

class _Link implements Transport, WriteModeTransport {
  Future<void> Function(Uint8List)? onSend;
  final sent = <Uint8List>[];
  final writeModes = <bool>[];
  @override
  String get deviceId => 'engineering-test';
  @override
  String get deviceName => 'N67-FACTEST';
  @override
  Stream<Uint8List> get incomingData => const Stream.empty();
  @override
  Stream<bool> get connectionState => const Stream.empty();
  @override
  Future<void> send(Uint8List bytes) async {
    sent.add(Uint8List.fromList(bytes));
    await onSend?.call(bytes);
  }

  @override
  Future<void> sendWithResponse(
    Uint8List bytes, {
    required bool withResponse,
  }) async {
    writeModes.add(withResponse);
    await send(bytes);
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  late _Link link;
  late MiWearEngineeringSystem system;
  late DeviceEntity entity;
  late DeviceEventBus events;
  setUp(() {
    link = _Link();
    events = DeviceEventBus();
    entity = DeviceEntity(
      id: link.deviceId,
      kind: 'miwear-engineering',
      transport: link,
      eventBus: events,
    );
    system = MiWearEngineeringSystem(ble: true, writeLength: 180);
    entity.registerSystem(system);
  });
  tearDown(() async {
    await entity.dispose();
    events.dispose();
  });
  void reply(String text) =>
      system.onData(Uint8List.fromList(ascii.encode(text)));

  test(
    'directory entries exclude the terminator and preserve unknown node types',
    () async {
      link.onSend = (_) async => reply('F /data/a.txt\n/data/log\n^LS=OK\r\n');
      final entries = await system.listDirectory('/data');
      expect(entries.map((entry) => entry.path), ['/data/a.txt', '/data/log']);
      expect(entries.map((entry) => entry.file), [true, false]);
    },
  );

  test(
    'directory failure is returned immediately with its raw reply',
    () async {
      link.onSend = (_) async => reply('LS=ERROR\r\n');
      await expectLater(
        system.listDirectory('/missing'),
        throwsA(
          isA<MiWearEngineeringException>().having(
            (error) => error.details,
            'raw reply',
            'LS=ERROR',
          ),
        ),
      );
    },
  );

  test('multi-line output is not truncated at 64 KiB', () async {
    final lines = List.generate(3000, (index) => 'F /data/entry-$index.txt');
    link.onSend = (_) async {
      for (final line in lines) {
        reply('$line\n');
      }
      reply('^LS=OK\r\n');
    };
    expect((await system.listDirectory('/data')).length, 3000);
  });

  test('query preserves diagnostic lines before its completion', () async {
    link.onSend = (_) async =>
        reply('charge status : charging\nCHARGE_STATUS=OK\r\n');
    expect(await system.atLines('AT^CHARGE_STATUS', 'CHARGE_STATUS='), [
      'charge status : charging',
      'CHARGE_STATUS=OK',
    ]);
  });

  Uint8List header(int size) {
    final data = Uint8List(5)..[0] = 0x40;
    ByteData.sublistView(data).setUint32(1, size, Endian.big);
    return data;
  }

  Uint8List downloadBlock(List<int> bytes, {bool corrupt = false}) {
    final data = Uint8List(bytes.length + 9)
      ..setAll(0, header(bytes.length))
      ..setAll(5, bytes);
    ByteData.sublistView(data).setUint32(
      bytes.length + 5,
      bytes.fold<int>(0, (sum, byte) => sum + byte) + (corrupt ? 1 : 0),
      Endian.big,
    );
    return data;
  }

  test(
    'download accepts fragmented headers and the automatic first block',
    () async {
      final payload = List.generate(4493, (index) => index % 256);
      final received = <int>[];
      final progress = <(int, int)>[];
      link.onSend = (bytes) async {
        final command = ascii.decode(bytes);
        if (command.startsWith('061')) {
          final packet = [
            ...header(payload.length),
            ...downloadBlock(payload.take(4480).toList()),
          ];
          for (var offset = 0; offset < packet.length; offset += 17) {
            system.onData(
              Uint8List.fromList(
                packet.sublist(offset, (offset + 17).clamp(0, packet.length)),
              ),
            );
          }
        } else {
          expect(command, '062');
          system.onData(downloadBlock(payload.sublist(4480)));
        }
      };
      await system.downloadFile(
        '/data/test.dat',
        received.addAll,
        (sent, total) => progress.add((sent, total)),
      );
      expect(received, payload);
      expect(progress.last, (payload.length, payload.length));
    },
  );

  test('download retries a corrupt non-final block with 063', () async {
    final payload = List.generate(4481, (index) => index % 256);
    final received = <int>[];
    link.onSend = (bytes) async {
      switch (ascii.decode(bytes)) {
        case '061/data/file':
          system.onData(
            Uint8List.fromList([
              ...header(payload.length),
              ...downloadBlock(payload.take(4480).toList(), corrupt: true),
            ]),
          );
        case '063':
          system.onData(downloadBlock(payload.take(4480).toList()));
        case '062':
          system.onData(downloadBlock(payload.sublist(4480)));
      }
    };
    await system.downloadFile('/data/file', received.addAll, (_, _) {});
    expect(received, payload);
    expect(link.sent.map(ascii.decode), ['061/data/file', '063', '062']);
  });

  test('download rejects a corrupt final block without requesting impossible retry', () async {
    link.onSend = (_) async => system.onData(
      Uint8List.fromList([
        ...header(3),
        ...downloadBlock([1, 2, 3], corrupt: true),
      ]),
    );
    await expectLater(
      system.downloadFile('/data/file', (_) {}, (_, _) {}),
      throwsA(isA<MiWearEngineeringException>()),
    );
    expect(link.sent.length, 1);
  });

  test('empty download succeeds only after a zero length header', () async {
    link.onSend = (_) async => system.onData(header(0));
    await system.downloadFile(
      '/data/empty',
      (_) => fail('unexpected data'),
      (_, _) {},
    );
    link.onSend = (_) async => reply('AT^FILE_EXPORT_OVER\x00');
    await expectLater(
      system.downloadFile('/missing', (_) {}, (_, _) {}),
      throwsA(isA<MiWearEngineeringException>()),
    );
  });

  test('disconnect cancels a waiting binary transfer', () async {
    final pending = system.downloadFile('/data/file', (_) {}, (_, _) {});
    final expectation = expectLater(
      pending,
      throwsA(
        isA<MiWearEngineeringException>().having(
          (error) => error.code,
          'code',
          'cancelled',
        ),
      ),
    );
    await system.dispose();
    await expectation;
  });

  test(
    'ordinary upload uses the selected path and never requests an OTA restart',
    () async {
      final commands = <String>[];
      link.onSend = (bytes) async {
        if (commands.length < 2 || bytes.length == 2) {
          final command = ascii.decode(bytes);
          commands.add(command);
          reply(
            command == '300'
                ? '300'
                : command.startsWith('33')
                ? '330'
                : '320',
          );
        } else {
          final data = bytes.sublist(0, bytes.length - 4);
          expect(data, [1, 2, 3]);
          reply('310');
        }
      };
      await system.uploadFile(
        '/data/test.txt',
        Stream.value([1, 2, 3]),
        3,
        (_, _) {},
      );
      expect(commands, ['300', '33FILE,/data/test.txt,3', '32']);
    },
  );

  test(
    'zero byte upload still sends the CRC block before finalizing',
    () async {
      var stage = 0;
      link.onSend = (bytes) async {
        switch (stage++) {
          case 0:
            expect(ascii.decode(bytes), '300');
            reply('300');
          case 1:
            expect(ascii.decode(bytes), '33FILE,/data/empty,0');
            reply('330');
          case 2:
            expect(bytes, [0, 0, 0, 0]);
            reply('310');
          case 3:
            expect(ascii.decode(bytes), '32');
            reply('320');
        }
      };
      await system.uploadFile(
        '/data/empty',
        const Stream.empty(),
        0,
        (_, _) {},
      );
      expect(stage, 4);
    },
  );

  test(
    'cancelling a multi-line response retains output received so far',
    () async {
      final pending = system.atLines('AT^FUTURE', 'FUTURE=', timeout: null);
      final expectation = expectLater(
        pending,
        throwsA(
          isA<MiWearEngineeringException>().having(
            (error) => error.details,
            'partial output',
            contains('first line'),
          ),
        ),
      );
      reply('first line\n');
      system.cancel();
      await expectation;
    },
  );

  test('response collects trailing lines in the same notification', () async {
    link.onSend = (_) async => reply('GET_RAW_ACCEL=OK,\n1,2,3\n4,5,6\n');
    expect(await system.atLines('AT^GET_RAW_ACCEL', 'GET_RAW_ACCEL='), [
      'GET_RAW_ACCEL=OK,',
      '1,2,3',
      '4,5,6',
    ]);
  });

  test(
    'AT response survives fragmented notifications and uses the factory prefix',
    () async {
      link.onSend = (_) async {
        reply('GETBAT');
        reply('PERCENT=OK,');
        reply('87\r');
        reply('\n');
      };
      expect(
        await system.at('AT^GETBATPERCENT', 'GETBATPERCENT='),
        'GETBATPERCENT=OK,87',
      );
      expect(ascii.decode(link.sent.single), '00AT^GETBATPERCENT');
    },
  );

  test(
    'an unrelated line cannot hide an AT reply in the same notification',
    () async {
      link.onSend = (_) async => reply('notice\r\nGETBATPERCENT=OK,87\r\n');
      expect(
        await system.at('AT^GETBATPERCENT', 'GETBATPERCENT='),
        'GETBATPERCENT=OK,87',
      );
    },
  );

  test('file status is recognized after a diagnostic error prefix', () async {
    link.onSend = (data) async =>
        reply(ascii.decode(data) == '300' ? '300' : 'open error:-1, 331');
    await expectLater(
      system.uploadFirmware(Uint8List(30), (_) {}),
      throwsA(
        isA<MiWearEngineeringException>().having(
          (e) => e.code,
          'code',
          'engineering_response',
        ),
      ),
    );
  });

  test(
    'upload retries the same CRC block and only advances acknowledged bytes',
    () async {
      final payload = Uint8List.fromList(List.generate(9013, (i) => i % 251));
      final uploaded = <int>[];
      final block = <int>[];
      var retried = false;
      var receiving = false;
      final progress = <double>[];
      link.onSend = (data) async {
        if (!receiving) {
          final control = ascii.decode(data);
          if (control == '300') {
            reply('3');
            reply('00');
          } else if (control.startsWith('33')) {
            expect(control, '33OTA,/data/ota/b283_ota.bin,9013');
            receiving = true;
            reply('330');
          } else {
            expect(control, '32');
            reply('320');
          }
          return;
        }
        block.addAll(data);
        final length = (payload.length - uploaded.length).clamp(0, 4480);
        if (block.length < length + 4) return;
        expect(block.length, length + 4);
        expect(
          ByteData.sublistView(Uint8List.fromList(block))
              .getUint32(length, Endian.little),
          getCrc32(block.sublist(0, length)),
        );
        expect(
          block.sublist(0, length),
          payload.sublist(uploaded.length, uploaded.length + length),
        );
        if (!retried) {
          retried = true;
          block.clear();
          reply('311');
          return;
        }
        uploaded.addAll(block.take(length));
        block.clear();
        if (uploaded.length == payload.length) receiving = false;
        reply('310');
      };
      await system.uploadFirmware(payload, progress.add);
      expect(uploaded, payload);
      expect(link.writeModes, isNotEmpty);
      expect(link.writeModes, everyElement(isFalse));
      expect(progress, [4480 / 9013, 8960 / 9013, 1]);
      expect(retried, isTrue);
    },
  );

  test(
    'device rejection stops upload before data or restart commands',
    () async {
      link.onSend = (data) async =>
          reply(ascii.decode(data) == '300' ? '300' : '331');
      await expectLater(
        system.uploadFirmware(Uint8List(30), (_) {}),
        throwsA(isA<MiWearEngineeringException>()),
      );
      expect(link.sent.length, 2);
      expect(
        link.sent.any((d) => ascii.decode(d).contains('OTA_UPDATE')),
        isFalse,
      );
    },
  );

  test(
    'disconnect releases a pending request and rejects further commands',
    () async {
      final pending = system.at('AT^SWVER=APP', 'SWVER=');
      final expectation = expectLater(
        pending,
        throwsA(
          isA<MiWearEngineeringException>().having(
            (e) => e.code,
            'code',
            'cancelled',
          ),
        ),
      );
      await system.dispose();
      await expectation;
      await expectLater(
        system.at('AT^GETBATPERCENT', 'GETBATPERCENT='),
        throwsA(isA<MiWearEngineeringException>()),
      );
    },
  );

  test('a second operation cannot replace a pending AT waiter', () async {
    final first = system.at('AT^SWVER=APP', 'SWVER=');
    await expectLater(
      system.at('AT^GETBATPERCENT', 'GETBATPERCENT='),
      throwsA(
        isA<MiWearEngineeringException>().having(
          (e) => e.code,
          'code',
          'engineering_busy',
        ),
      ),
    );
    reply('SWVER=OK,3.1.190\r\n');
    expect(await first, 'SWVER=OK,3.1.190');
  });

  test('reads the N67 factory PSN through AT^PSN?', () async {
    link.onSend = (data) async {
      expect(ascii.decode(data), '00AT^PSN?');
      reply('PSN=OK,N67CN0001\r\n');
    };
    expect(await system.readPsn(), 'N67CN0001');
  });

  test('writes the PSN and verifies it with a readback', () async {
    final commands = <String>[];
    link.onSend = (data) async {
      final command = ascii.decode(data);
      commands.add(command);
      if (command == '00AT^PSN=N67CN0002') {
        reply('PSN=OK\r\n');
      } else {
        expect(command, '00AT^PSN?');
        reply('PSN=OK,N67CN0002\r\n');
      }
    };
    expect(await system.writePsn('N67CN0002'), 'N67CN0002');
    expect(commands, ['00AT^PSN=N67CN0002', '00AT^PSN?']);
  });

  test(
    'rejects a PSN when readback differs from the requested value',
    () async {
      link.onSend = (data) async {
        final command = ascii.decode(data);
        reply(
          command == '00AT^PSN=N67CN0003' ? 'PSN=OK\r\n' : 'PSN=OK,OTHER\r\n',
        );
      };
      await expectLater(
        system.writePsn('N67CN0003'),
        throwsA(
          isA<MiWearEngineeringException>().having(
            (e) => e.code,
            'code',
            'engineering_response',
          ),
        ),
      );
    },
  );

  test('rejects empty, oversized, and non-ASCII PSNs before sending', () async {
    for (final value in ['', '123456789012345678901', 'N67\n']) {
      await expectLater(
        system.writePsn(value),
        throwsA(
          isA<MiWearEngineeringException>().having(
            (e) => e.code,
            'code',
            'engineering_psn',
          ),
        ),
      );
    }
    expect(link.sent, isEmpty);
  });
}
