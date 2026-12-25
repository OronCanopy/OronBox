import 'package:oronbox/src/device/core/device_kind.dart';

import 'dart:convert';

import 'package:oronbox/src/device/oplus/protocol/generated/oaf_pairing.pb.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:oronbox/src/features/devices/services/device_share_link.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/core/models/bt_models.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/device/core/connect_type.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:oronbox/src/features/devices/pages/switch/device_switch_page.dart';
import 'package:oronbox/src/host/application_host_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Devices extends LocalDeviceManager {
  @override
  DeviceManagerState build() => DeviceManagerState(
    pairedDevices: [
      DeviceRecord(
        name: 'Saved watch',
        addr: 'AA:BB:CC:DD:EE:FF',
        connectType: 'spp',
        kind: DeviceKind.oplus,
        authkey: base64Encode(
          KscRecord(
            remoteDeviceId: List.filled(6, 1),
            localDeviceId: List.filled(6, 2),
            alias: List.filled(6, 3),
            ksc: List.filled(16, 4),
          ).writeToBuffer(),
        ),
      ),
    ],
  );
  @override
  Future<void> startBluetoothScan({
    ConnectType connectType = ConnectType.ble,
  }) async {}
  @override
  Future<void> stopBluetoothScan() async {}
}

class _Host implements OronBoxCommandBus {
  final commands = <String>[];
  @override
  Stream<CommandEvent> get events => const Stream.empty();
  @override
  Future<void> close() async {}
  @override
  Future<CommandResult> execute(OronBoxCommand command) async {
    commands.add(command.method);
    return switch (command.method) {
      'account.list' => const CommandResult.success([]),
      'account.login' => const CommandResult.success({
        'provider': 'oplus',
        'signedIn': true,
      }),
      'account.devices.import' => const CommandResult.success({
        'provider': 'oplus',
        'signedIn': true,
        'importedDevices': 2,
      }),
      _ => const CommandResult.success(),
    };
  }
}

void main() {
  testWidgets(
    'add-device sheet imports OPlus from its bottom action without a login route',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await SharedPrefsService.instance.init();
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final host = _Host();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            deviceManagerProvider.overrideWith(_Devices.new),
            applicationHostProvider.overrideWithValue(host),
          ],
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const DeviceSwitchPage(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final sheet = find.byType(BottomSheet);
      expect(sheet, findsOneWidget);
      final context = tester.element(sheet);
      final l10n = AppLocalizations.of(context)!;
      final action = find.descendant(
        of: sheet,
        matching: find.text(l10n.deviceSwitchOPlusAccountImport),
      );
      expect(action, findsOneWidget);
      final titles = find.descendant(of: sheet, matching: find.byType(Text));
      expect(
        (tester.widgetList<Text>(titles).last).data,
        l10n.deviceSwitchOPlusAccountImport,
      );
      await tester.tap(action);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(BottomSheet), findsNothing);
      expect(
        host.commands.where((method) => method == 'account.devices.import'),
        hasLength(1),
      );
      expect(find.text(l10n.deviceAccountImportedDevices(2)), findsOneWidget);
      await tester.tap(find.text('Saved watch').first);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final input = tester.widget<TextField>(find.byType(TextField));
      expect(input.decoration?.hintText, l10n.authkeyPlaceholder);
      expect(input.controller!.text, hasLength(56));
      await tester.tap(find.byType(PopupMenuButton<String>).first);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text(l10n.deviceActionsShareQR));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      final qr = tester.widget<QrImageView>(find.byType(QrImageView));
      expect(qr, isNotNull);
      final links = tester.widgetList<SelectableText>(
        find.byType(SelectableText),
      );
      final link = links.first.data!;
      expect(DeviceShareLink.parse(link)?.kind, DeviceKind.oplus);
      expect(DeviceShareLink.parse(link)?.authkey, input.controller!.text);
      expect(find.text(l10n.deviceShareAstroBoxCompatibleCode), findsOneWidget);
      await tester.ensureVisible(
        find.text(l10n.deviceShareAstroBoxCompatibleCode),
      );
      await tester.tap(find.text(l10n.deviceShareAstroBoxCompatibleCode));
      await tester.pump();
      final compatible = tester
          .widgetList<SelectableText>(find.byType(SelectableText))
          .first
          .data!;
      expect(Uri.parse(compatible).host, 'astrobox.online');
      expect(
        DeviceShareLink.parse(compatible)?.authkey,
        input.controller!.text,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
