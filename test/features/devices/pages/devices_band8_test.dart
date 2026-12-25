import 'package:oronbox/src/device/core/device_kind.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/core/models/bt_models.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/device/core/device_state.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:oronbox/src/features/devices/pages/devices_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final oplus in [false, true]) {
    testWidgets(
      '${oplus ? 'OPlus' : 'Vela'} retains supported feature entries',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        await SharedPrefsService.instance.init();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              deviceManagerProvider.overrideWith(
                oplus ? _OPlus.new : _Watch.new,
              ),
            ],
            child: MaterialApp(
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const DevicesPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.apps_outlined), findsOneWidget);
        expect(find.byIcon(Icons.storage_outlined), findsOneWidget);
        expect(find.byIcon(Icons.music_note_outlined), findsOneWidget);
        expect(find.byIcon(Icons.mic_none), findsOneWidget);
        expect(
          find.byIcon(Icons.alarm_outlined),
          oplus ? findsNothing : findsOneWidget,
        );
        expect(find.byIcon(Icons.screenshot_outlined), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'Band 8 shows battery and watchfaces in one row without unsupported features',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await SharedPrefsService.instance.init();
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [deviceManagerProvider.overrideWith(_Band8.new)],
          child: MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const DevicesPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(DevicesPage)),
      )!;
      expect(find.byIcon(Icons.apps_outlined), findsNothing);
      expect(find.byIcon(Icons.storage_outlined), findsNothing);
      expect(find.byIcon(Icons.music_note_outlined), findsNothing);
      expect(find.byIcon(Icons.mic_none), findsNothing);
      expect(find.text(l10n.deviceHealthTitle), findsOneWidget);
      expect(find.text(l10n.weatherSyncTitle), findsOneWidget);
      expect(find.text(l10n.alarmManagementTitle), findsOneWidget);
      final battery = tester.getTopLeft(find.text(l10n.fieldBattery));
      final watchfaces = tester.getTopLeft(find.text(l10n.watchfaces));
      expect((battery.dy - watchfaces.dy).abs(), lessThan(1));
      expect(watchfaces.dx, greaterThan(battery.dx));
      expect(tester.takeException(), isNull);
    },
  );
}

class _Band8 extends LocalDeviceManager {
  @override
  Stream<DeviceEvent> get deviceEvents => const Stream.empty();

  @override
  DeviceManagerState build() => const DeviceManagerState(
    currentDevice: DeviceRecord(
      name: 'Xiaomi Smart Band 8',
      addr: 'band',
      connectType: 'ble',
      codename: 'm66',
    ),
    protocolState: ProtocolState.ready,
    battery: BatteryStatus(capacity: 73),
    apps: [AppInfo(packageName: 'sport', appName: 'Sport')],
    appsLoaded: true,
  );
}

class _Watch extends _Band8 {
  @override
  DeviceManagerState build() => super.build().copyWith(
    currentDevice: const DeviceRecord(
      name: 'Xiaomi Watch S5',
      addr: 'watch',
      connectType: 'spp',
      codename: 'p62',
    ),
  );
}

class _OPlus extends _Watch {
  @override
  DeviceManagerState build() => super.build().copyWith(
    currentDevice: const DeviceRecord(
      name: 'Watch',
      addr: 'oplus-watch',
      connectType: 'spp',
      kind: DeviceKind.oplus,
    ),
  );
}
