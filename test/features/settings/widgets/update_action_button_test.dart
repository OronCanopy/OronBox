import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/core/models/bt_models.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:oronbox/src/features/resources/services/install_queue_notifier.dart';
import 'package:oronbox/src/features/settings/application/update_availability.dart';
import 'package:oronbox/src/features/settings/services/update_reminder_service.dart';
import 'package:oronbox/src/features/settings/widgets/update_action_button.dart';

void main() {
  testWidgets('list update action follows queue and installed versions', (
    tester,
  ) async {
    final devices = _Devices();
    final queue = _Queue();
    final container = ProviderContainer(
      overrides: [
        deviceManagerProvider.overrideWith(() => devices),
        installQueueProvider.overrideWith(() => queue),
      ],
    );
    addTearDown(container.dispose);
    var installs = 0;
    const key = (UpdateReminderKind.resources, 'device');
    await container
        .read(updateAvailabilityProvider.notifier)
        .check(
          key,
          () async => (
            items: [
              UpdateReminderItem(
                id: 'app',
                name: 'App',
                version: '2',
                revision: '2',
                available: () =>
                    container
                        .read(deviceManagerProvider)
                        .apps
                        .single
                        .versionCode <
                    2,
                taskProgress: () =>
                    container.read(installQueueProvider).hasActiveTasks
                    ? (status: ResourceTaskStatus.pending, progress: 0.0)
                    : null,
                install: () async {
                  installs++;
                  queue.setPending(true);
                  return true;
                },
              ),
            ],
            complete: true,
          ),
        );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: UpdateActionButton(checkKey: key, itemId: 'app'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(
      tester.element(find.byType(UpdateActionButton)),
    )!;
    await tester.tap(find.text(l10n.updateReminderInstall));
    await tester.pumpAndSettle();
    expect(installs, 1);
    expect(find.text(l10n.queueStatusPending), findsOneWidget);
    expect(
      tester.widget<TextButton>(find.byType(TextButton)).onPressed,
      isNull,
    );
    devices.setVersion(2);
    queue.setPending(false);
    await tester.pumpAndSettle();
    expect(find.byType(TextButton), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

class _Devices extends LocalDeviceManager {
  @override
  DeviceManagerState build() => const DeviceManagerState(
    apps: [AppInfo(packageName: 'app', appName: 'App', versionCode: 1)],
  );
  void setVersion(int version) => state = state.copyWith(
    apps: [AppInfo(packageName: 'app', appName: 'App', versionCode: version)],
  );
}

class _Queue extends InstallQueueNotifier {
  @override
  InstallQueueState build() => const InstallQueueState(loaded: true);
  void setPending(bool pending) => state = InstallQueueState(
    loaded: true,
    tasks: [
      if (pending)
        const InstallTask(
          id: 'task',
          name: 'App',
          description: '',
          type: LocalDeviceInstallType.app,
          filePath: '',
        ),
    ],
  );
}
