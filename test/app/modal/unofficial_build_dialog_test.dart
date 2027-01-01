import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/modal/global_modal_coordinator.dart';
import 'package:oronbox/src/app/modal/global_modal_models.dart';
import 'package:oronbox/src/app/modal/unofficial_build_dialog.dart';
import 'package:oronbox/src/core/services/build_capabilities.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final previous = BuildCapabilities.debugOverride;
  const official = BuildCapabilities(
    oronBoxServer: true,
    oplusKeys: OPlusBuildKeys(
      businessAppKey: 'a',
      sdkAppKey: 'b',
      sdkTransportKey: 'c',
      healthSigningKey: 'd',
    ),
  );
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPrefsService.instance.init();
    await SharedPrefsService.instance.reload();
  });
  tearDown(() => BuildCapabilities.debugOverride = previous);

  Future<AppLocalizations> pump(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );
    await tester.pumpAndSettle();
    return AppLocalizations.of(tester.element(find.byWidget(child)))!;
  }

  Widget opener() => Builder(
    builder: (context) => TextButton(
      onPressed: () => showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => UnofficialBuildDialog(onComplete: () {}),
      ),
      child: const Text('open'),
    ),
  );

  test('official builds are never reminded', () {
    BuildCapabilities.debugOverride = official;
    expect(UnofficialBuildReminder.shouldShow, isFalse);
  });

  testWidgets('lists only what is missing and returns on the next launch', (
    tester,
  ) async {
    BuildCapabilities.debugOverride = const BuildCapabilities(
      oronBoxServer: true,
    );
    final l10n = await pump(tester, opener());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.unofficialFeatureOPlus), findsOneWidget);
    expect(find.text(l10n.unofficialFeatureBandBbsLogin), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(l10n.unofficialBuildTitle), findsOneWidget);
    await tester.tap(find.text(l10n.unofficialBuildContinue));
    await tester.pumpAndSettle();
    expect(find.text(l10n.unofficialBuildTitle), findsNothing);
    expect(UnofficialBuildReminder.shouldShow, isTrue);
  });

  testWidgets('the checkbox silences this version', (tester) async {
    BuildCapabilities.debugOverride = const BuildCapabilities(
      oronBoxServer: false,
    );
    final l10n = await pump(tester, opener());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.updateReminderSilence));
    await tester.pump();
    await tester.tap(find.text(l10n.unofficialBuildContinue));
    await tester.pumpAndSettle();
    expect(UnofficialBuildReminder.shouldShow, isFalse);
  });

  testWidgets('a blocked feature explains itself, an available one proceeds', (
    tester,
  ) async {
    BuildCapabilities.debugOverride = const BuildCapabilities(
      oronBoxServer: false,
    );
    final results = <bool>[];
    final l10n = await pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => results.add(
            await ensureOfficialFeature(context, OfficialFeature.bandBbsLogin),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        l10n.unofficialFeatureOfficialOnly(l10n.unofficialFeatureBandBbsLogin),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text(l10n.understood));
    await tester.pumpAndSettle();
    BuildCapabilities.debugOverride = official;
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(results, [false, true]);
  });

  test('an urgent prompt preempts the reminder without dropping it', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final modals = container.read(globalModalCoordinatorProvider.notifier)
      ..enqueue(UnofficialBuildModalRequest())
      ..showDeviceWifiPrompt(
        deviceId: 'watch',
        ssid: 'wifi',
        authMode: 0,
        frequency: 0,
        onConnect: (_) {},
        onCancel: () {},
      );
    expect(
      container.read(globalModalCoordinatorProvider).activeModal,
      isA<DeviceWifiPasswordModalRequest>(),
    );
    modals.dismiss('wifi-watch-wifi');
    expect(
      container.read(globalModalCoordinatorProvider).activeModal,
      isA<UnofficialBuildModalRequest>(),
    );
  });
}
