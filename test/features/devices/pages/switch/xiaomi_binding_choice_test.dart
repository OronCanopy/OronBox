import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/core/models/bt_models.dart';
import 'package:oronbox/src/features/devices/pages/switch/xiaomi_pairing_page.dart';
import 'package:oronbox/src/host/application_host_provider.dart';

class _Host implements OronBoxCommandBus {
  final commands = <OronBoxCommand>[];
  final response = Completer<CommandResult>();
  @override
  Stream<CommandEvent> get events => const Stream.empty();
  @override
  Future<CommandResult> execute(OronBoxCommand command) async {
    commands.add(command);
    return command.method.endsWith('cancel')
        ? const CommandResult.success()
        : response.future;
  }

  @override
  Future<void> close() async {}
}

void main() {
  for (final device in const [
    DeviceRecord(
      name: 'Renamed',
      addr: 'device',
      connectType: 'ble',
      codename: 'n67',
    ),
    DeviceRecord(
      name: 'Xiaomi Smart Band 9 Pro A1B2',
      addr: 'device',
      connectType: 'ble',
    ),
  ]) {
    testWidgets('N67 binding offers engineering restart for ${device.name}', (
      tester,
    ) async {
      final host = _Host();
      XiaomiDeviceAction? result;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [applicationHostProvider.overrideWithValue(host)],
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  result = await showXiaomiBindingChoice(
                    context,
                    title: '绑定设备',
                    device: device,
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(AlertDialog));
      final l10n = AppLocalizations.of(context)!;
      final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
      expect(
        dialog.actions!.map(
          (w) => ((w as ButtonStyleButton).child as Text).data,
        ),
        [l10n.cancel, l10n.engineeringRestartUnbound, l10n.pairingOnline],
      );
      await tester.tap(find.text(l10n.engineeringRestartUnbound));
      await tester.pump();
      expect(host.commands.single.method, 'miwear.engineering.restart-unbound');
      expect(host.commands.single.params['address'], 'device');
      expect(result, isNull);
      host.response.complete(const CommandResult.success());
      await tester.pumpAndSettle();
      expect(result, XiaomiDeviceAction.engineering);
    });
  }
  for (final online in [false, true]) {
    testWidgets(
      online
          ? 'online binding returns without engineering commands'
          : 'cancel closes without device commands',
      (tester) async {
        final host = _Host();
        XiaomiDeviceAction? result;
        var completed = false;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [applicationHostProvider.overrideWithValue(host)],
            child: MaterialApp(
              locale: const Locale('zh'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (context) => TextButton(
                  child: const Text('open'),
                  onPressed: () async {
                    result = await showXiaomiBindingChoice(
                      context,
                      title: '绑定设备',
                      device: DeviceRecord(
                        name: online ? 'Xiaomi Smart Band 10 A1B2' : 'Unknown',
                        addr: 'device',
                        connectType: 'ble',
                      ),
                    );
                    completed = true;
                  },
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(AlertDialog)),
        )!;
        expect(find.text(l10n.engineeringRestartUnbound), findsNothing);
        await tester.tap(find.text(online ? l10n.pairingOnline : l10n.cancel));
        await tester.pumpAndSettle();
        expect(completed, isTrue);
        expect(result, online ? XiaomiDeviceAction.online : isNull);
        expect(host.commands, isEmpty);
      },
    );
  }
}
