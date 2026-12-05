import 'dart:async';
import 'dart:convert';

import 'package:cross_file/cross_file.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/device/xiaomi/engineering/engineering_operations.dart';
import 'package:oronbox/src/features/settings/application/engineering_tools_controller.dart';
import 'package:oronbox/src/host/application_host_provider.dart';

class EngineeringTestHost implements OronBoxCommandBus {
  final controller = StreamController<CommandEvent>.broadcast(sync: true);
  final commands = <OronBoxCommand>[];
  FutureOr<CommandResult> Function(OronBoxCommand)? onExecute;
  @override
  Stream<CommandEvent> get events => controller.stream;
  @override
  Future<CommandResult> execute(OronBoxCommand command) async {
    commands.add(command);
    if (command.method == 'miwear.engineering.status') {
      return const CommandResult.success({'connected': true});
    }
    return await onExecute?.call(command) ?? const CommandResult.success();
  }

  @override
  Future<void> close() => controller.close();
}

void main() {
  late EngineeringTestHost host;
  late ProviderContainer container;
  late EngineeringToolsController controller;
  setUp(() async {
    host = EngineeringTestHost();
    container = ProviderContainer(
      overrides: [applicationHostProvider.overrideWithValue(host)],
    );
    container.listen(engineeringToolsProvider, (_, _) {});
    controller = container.read(engineeringToolsProvider.notifier);
    await Future<void>.delayed(Duration.zero);
  });
  tearDown(() async {
    container.dispose();
    await host.close();
  });

  test(
    'device rejection preserves raw output alongside localized error code',
    () async {
      host.onExecute = (_) => const CommandResult.failure(
        CommandError(
          'engineering_response',
          'engineering_response',
          details: 'detail\nKEY=ERROR',
        ),
      );
      final operation = engineeringOperations.firstWhere(
        (operation) => operation.name == 'KEY',
      );
      await controller.execute(operation, 'literal,value');
      final result = container
          .read(engineeringToolsProvider)
          .results[operation.id]!;
      expect(result.output, 'detail\nKEY=ERROR');
      expect(result.error, isA<CommandError>());
      expect(host.commands.last.params['command'], 'AT^KEY=literal,value');
      expect(container.read(engineeringToolsProvider).busy, isFalse);
    },
  );

  test(
    'a reply from an earlier connection cannot populate the new session',
    () async {
      final reply = Completer<CommandResult>();
      host.onExecute = (_) => reply.future;
      final operation = engineeringOperations.firstWhere(
        (operation) => operation.name == 'SWVER',
      );
      final pending = controller.execute(operation, 'APP');
      host.controller.add(
        const CommandEvent(
          'miwear.engineering.state',
          data: {'generation': 2, 'connected': true},
        ),
      );
      reply.complete(
        const CommandResult.success({'reply': 'SWVER=OK,old', 'value': 'old'}),
      );
      await pending;
      expect(container.read(engineeringToolsProvider).results, isEmpty);
      expect(container.read(engineeringToolsProvider).busy, isFalse);
    },
  );

  test('timeout remains visible after the host disconnects', () async {
    host.onExecute = (_) {
      host.controller.add(
        const CommandEvent(
          'miwear.engineering.state',
          data: {'generation': 2, 'connected': false},
        ),
      );
      return const CommandResult.failure(
        CommandError(
          'engineering_timeout',
          'engineering_timeout',
          details: 'partial device output',
        ),
      );
    };
    final operation = engineeringOperations.firstWhere(
      (operation) => operation.name == 'SWVER',
    );
    await expectLater(
      controller.execute(operation, 'APP'),
      throwsA(
        isA<CommandError>()
            .having((error) => error.code, 'code', 'engineering_timeout')
            .having(
              (error) => error.details,
              'details',
              'partial device output',
            ),
      ),
    );
    expect(container.read(engineeringToolsProvider).busy, isFalse);
  });

  test(
    'host transfer chunks preserve bytes and release downloaded file',
    () async {
      final payload = List.generate(70000, (index) => index % 256);
      host.onExecute = (command) {
        switch (command.method) {
          case 'miwear.engineering.file.download':
            return const CommandResult.success({'id': 'download'});
          case 'miwear.engineering.file.read':
            final offset = command.params['offset'] as int;
            final end = (offset + 65536).clamp(0, payload.length);
            return CommandResult.success({
              'bytes': base64Encode(payload.sublist(offset, end)),
              'end': end == payload.length,
            });
          default:
            return const CommandResult.success();
        }
      };
      expect(await controller.download('/arbitrary/device/path'), payload);
      expect(host.commands.last.method, 'miwear.engineering.file.release');
    },
  );

  test('cancelling staging prevents a subsequent device upload and releases the file', () async {
    final appending = Completer<CommandResult>();
    host.onExecute = (command) {
      if (command.method == 'miwear.engineering.file.create') {
        return const CommandResult.success({'id': 'upload'});
      }
      if (command.method == 'miwear.engineering.file.append') {
        return appending.future;
      }
      return const CommandResult.success();
    };
    final upload = controller.upload(
      XFile.fromData(base64Decode('AQID'), name: 'file'),
      '/data/file',
    );
    final expectation = expectLater(
      upload,
      throwsA(
        isA<CommandError>().having((error) => error.code, 'code', 'cancelled'),
      ),
    );
    while (!host.commands.any(
      (command) => command.method == 'miwear.engineering.file.append',
    )) {
      await Future<void>.delayed(Duration.zero);
    }
    await controller.stop();
    appending.complete(const CommandResult.success());
    await expectation;
    expect(
      host.commands.any(
        (command) => command.method == 'miwear.engineering.file.upload',
      ),
      isFalse,
    );
    expect(host.commands.last.method, 'miwear.engineering.file.release');
  });
}
