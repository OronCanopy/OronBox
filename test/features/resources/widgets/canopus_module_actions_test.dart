import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/host/application_host_provider.dart';
import 'package:oronbox/src/features/resources/widgets/canopus_module_actions.dart';

import 'package:oronbox/src/core/models/bt_models.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';

class _Devices extends LocalDeviceManager {
  _Devices(this.code);
  final String code;

  @override
  DeviceManagerState build() => DeviceManagerState(
    currentDevice: DeviceRecord(
      name: 'Current',
      addr: 'other',
      connectType: 'spp',
      codename: code == 'n67' ? 'o66' : 'n67',
    ),
    pairedDevices: [
      DeviceRecord(
        name: 'Target',
        addr: 'watch-address',
        connectType: 'spp',
        codename: code,
      ),
    ],
  );
}

class _Host implements OronBoxCommandBus {
  final commands = <String>[];
  final requests = <OronBoxCommand>[];
  Completer<CommandResult>? restartResult;
  bool failActivation = true;
  bool reboot = false;
  @override
  Stream<CommandEvent> get events => const Stream.empty();
  @override
  Future<void> close() async {}
  @override
  Future<CommandResult> execute(OronBoxCommand command) async {
    commands.add(command.method);
    requests.add(command);
    if (command.method == 'miwear.engineering.mode.set' &&
        restartResult != null) {
      return restartResult!.future;
    }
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
    String code = 'n67',
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          applicationHostProvider.overrideWithValue(host),
          deviceManagerProvider.overrideWith(() => _Devices(code)),
        ],
        child: MaterialApp(
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => installed
                    ? showCanopusRestart(
                        context,
                        'Music',
                        installed: true,
                        ref: ref,
                        device: 'watch-address',
                      )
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
    expect(find.text('模块 Music 已启用\n请重启设备，使更改生效'), findsOneWidget);
  });
  testWidgets('restart explicitly selects USER and retains the target device', (
    tester,
  ) async {
    final host = _Host()
      ..failActivation = false
      ..reboot = true;
    await mount(tester, host);
    await tester.tap(find.text('重启设备'));
    await tester.pumpAndSettle();
    final restart = host.requests.last;
    expect(restart.method, 'miwear.engineering.mode.set');
    expect(restart.params, {'mode': 0, 'device': 'watch-address'});
    expect(find.text('需要重启设备'), findsNothing);
  });
  testWidgets(
    'restart failure keeps the dialog and allows retry without duplicate sends',
    (tester) async {
      final pending = Completer<CommandResult>();
      final host = _Host()
        ..failActivation = false
        ..reboot = true
        ..restartResult = pending;
      await mount(tester, host);
      await tester.tap(find.text('重启设备'));
      await tester.pump();
      final acknowledge = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, '知道了'),
      );
      expect(acknowledge.onPressed, isNull);
      expect(
        host.commands.where(
          (method) => method == 'miwear.engineering.mode.set',
        ),
        hasLength(1),
      );
      pending.complete(
        const CommandResult.failure(
          CommandError('device_not_connected', 'Disconnected'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('需要重启设备'), findsOneWidget);
      expect(find.text('重启设备'), findsOneWidget);
      host.restartResult = null;
      await tester.tap(find.text('重启设备'));
      await tester.pumpAndSettle();
      expect(
        host.commands.where(
          (method) => method == 'miwear.engineering.mode.set',
        ),
        hasLength(2),
      );
      expect(find.text('需要重启设备'), findsNothing);
    },
  );

  for (final installed in [true, false]) {
    testWidgets('non-N67 only shows manual restart (installed=$installed)', (
      tester,
    ) async {
      final host = _Host()
        ..failActivation = false
        ..reboot = true;
      await mount(tester, host, installed: installed, code: 'o66');
      expect(find.text('重启设备'), findsNothing);
      expect(find.textContaining('请手动重启设备'), findsOneWidget);
      await tester.tap(find.text('知道了'));
      await tester.pumpAndSettle();
      expect(
        host.commands.where((m) => m.startsWith('miwear.engineering.')),
        isEmpty,
      );
    });
  }
  testWidgets('N67 installation keeps the restart action for the target', (
    tester,
  ) async {
    final host = _Host();
    await mount(tester, host, installed: true);
    expect(host.commands, isEmpty);
    await tester.tap(find.text('重启设备'));
    await tester.pumpAndSettle();
    expect(host.requests.single.method, 'miwear.engineering.mode.set');
    expect(host.requests.single.params, {'mode': 0, 'device': 'watch-address'});
  });
}
