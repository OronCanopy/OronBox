import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/host/application_host_provider.dart';
import 'package:oronbox/src/features/resources/widgets/canopus_module_actions.dart';

class _Host implements OronBoxCommandBus {
  final commands = <String>[];
  bool failActivation = true;
  bool reboot = false;
  @override
  Stream<CommandEvent> get events => const Stream.empty();
  @override
  Future<void> close() async {}
  @override
  Future<CommandResult> execute(OronBoxCommand command) async {
    commands.add(command.method);
    if (command.method == 'device.canopus.activate') {
      if (failActivation) {
        failActivation = false;
        return const CommandResult.failure(
          CommandError('device_not_connected', 'Disconnected'),
        );
      }
      return CommandResult.success({'rebootRequired': reboot});
    }
    return const CommandResult.success();
  }
}

void main() {
  Future<void> mount(
    WidgetTester tester,
    _Host host, {
    bool activate = true,
    bool installed = false,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [applicationHostProvider.overrideWithValue(host)],
        child: MaterialApp(
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => installed
                    ? showCanopusRestart(context, 'Music', installed: true)
                    : enableCanopusModule(
                        context,
                        ref,
                        moduleId: 'music',
                        device: 'watch-address',
                        name: 'Music',
                        enable: true,
                        activate: activate,
                      ),
                child: const Text('start'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('start'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'activation retry preserves successful enable and reports success',
    (tester) async {
      final host = _Host();
      await mount(tester, host);
      expect(find.text('模块激活失败'), findsOneWidget);
      await tester.tap(find.text('重试激活'));
      await tester.pumpAndSettle();
      expect(host.commands, [
        'device.canopus.enable',
        'device.canopus.activate',
        'device.canopus.activate',
      ]);
      expect(find.text('模块 Music 已启用并激活'), findsOneWidget);
    },
  );
  testWidgets('enable only has its own success feedback', (tester) async {
    final host = _Host();
    await mount(tester, host, activate: false);
    expect(host.commands, ['device.canopus.enable']);
    expect(find.text('模块 Music 已启用\n重启设备后生效'), findsOneWidget);
  });
  testWidgets('reboot-required activation shows restart result', (
    tester,
  ) async {
    final host = _Host()
      ..failActivation = false
      ..reboot = true;
    await mount(tester, host);
    expect(find.text('需要重启设备'), findsOneWidget);
    expect(find.text('模块 Music 已启用\n请手动重启设备，使更改生效'), findsOneWidget);
  });
  for (final installed in [true, false]) {
    testWidgets('restart notice never sends commands (installed=$installed)', (
      tester,
    ) async {
      final host = _Host()
        ..failActivation = false
        ..reboot = true;
      await mount(tester, host, installed: installed);
      expect(find.text('重启设备'), findsNothing);
      expect(find.textContaining('请手动重启设备'), findsOneWidget);
      final commands = List<String>.of(host.commands);
      await tester.tap(find.text('知道了'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(host.commands, commands);
      expect(
        host.commands.where((m) => m.startsWith('miwear.engineering.')),
        isEmpty,
      );
    });
  }
}
