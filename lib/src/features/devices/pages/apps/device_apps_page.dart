import 'package:oronbox/src/device/core/device_kind.dart';
import 'package:oronbox/src/features/settings/application/update_availability.dart';
import 'package:oronbox/src/features/settings/services/update_reminder_service.dart';
import 'package:oronbox/src/features/settings/widgets/update_action_button.dart';
import 'package:oronbox/src/core/logging/logging_service.dart';
import 'package:oronbox/src/app/widgets/app_scaffold_messenger.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/app/utils/picked_file.dart';
import 'package:oronbox/src/app/widgets/app_state_view.dart';
import 'package:oronbox/src/app/widgets/page_container.dart';
import 'package:oronbox/src/app/widgets/sys_app_bar.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';
import 'package:oronbox/src/core/models/bt_models.dart';
import 'package:oronbox/src/device/zeppos/app_side/zeppos_app_side_storage.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:oronbox/src/features/devices/pages/tools/zeppos_setting_viewer_page.dart';
import 'package:oronbox/src/features/resources/services/resource_payload_analyzer.dart';
import 'package:oronbox/src/features/resources/widgets/resource_install_confirmation.dart';
import 'package:oronbox/src/device/core/device_state.dart' as proto;

class DeviceAppsPage extends ConsumerStatefulWidget {
  const DeviceAppsPage({super.key});

  @override
  ConsumerState<DeviceAppsPage> createState() => _DeviceAppsPageState();
}

class _DeviceAppsPageState extends ConsumerState<DeviceAppsPage> {
  bool _loading = false;
  String? _error;
  bool _showSystemApps = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_refresh);
  }

  Future<void> _refresh({bool forceUpdates = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final previous = ref.read(deviceManagerProvider);
      await ref.read(deviceManagerProvider.notifier).fetchApps();
      if (!mounted) return;
      setState(() => _loading = false);
      final current = ref.read(deviceManagerProvider);
      final device = current.currentDevice;
      if (device != null && !device.disconnected) {
        if (!listEquals(
          previous.apps
              .map((app) => (app.packageName, app.versionCode))
              .toList(),
          current.apps
              .map((app) => (app.packageName, app.versionCode))
              .toList(),
        )) {
          ref.read(updateAvailabilityProvider.notifier).invalidate((
            UpdateReminderKind.resources,
            device.addr,
          ));
        }
        try {
          await ref
              .read(updateAvailabilityProvider.notifier)
              .check(
                (UpdateReminderKind.resources, device.addr),
                () => ref
                    .read(updateReminderServiceProvider)
                    .resources(
                      device.addr,
                      refreshInventory: false,
                      canRead: () =>
                          mounted &&
                          ref.read(deviceManagerProvider).currentDevice?.addr ==
                              device.addr &&
                          ref.read(deviceManagerProvider).protocolState ==
                              proto.ProtocolState.ready,
                    ),
                force: forceUpdates,
              );
        } catch (error, stack) {
          getLogger('DeviceResourceUpdates')
              .warning('Unable to check updates', error, stack);
        }
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _install() async {
    final file = await pickFileData(
      type: FileType.any,
      loadBytes: shouldLoadPickedFileData,
    );
    final selected = file?.xFile;
    if (selected == null || !mounted) return;
    await confirmAndEnqueueResourceFile(
      context: context,
      ref: ref,
      file: selected,
      selectedType: LocalDeviceInstallType.app,
    );
  }

  List<AppInfo> _filterApps(List<AppInfo> apps) {
    if (_showSystemApps) return apps;
    return apps
        .where((app) => !app.packageName.startsWith('com.xiaomi.miwear.'))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(deviceManagerProvider);
    final ready = state.protocolState == proto.ProtocolState.ready;
    final oplus =
        ref.read(deviceManagerProvider.notifier).currentDeviceKind ==
        DeviceKind.oplus;
    final displayedApps = oplus ? state.apps : _filterApps(state.apps);

    return Scaffold(
      appBar: SysAppBar(
        secondary: true,
        title: Text(l10n.appManagementTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: ready ? _install : null,
            tooltip: l10n.deviceFeaturesInstallApp,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _refresh(forceUpdates: true),
            tooltip: l10n.refresh,
          ),
          IconButton(
            icon: Icon(
              _showSystemApps
                  ? Icons.check_box_outlined
                  : Icons.check_box_outline_blank,
            ),
            onPressed: () => setState(() => _showSystemApps = !_showSystemApps),
            tooltip: l10n.appManagementShowSystemApps,
          ),
        ],
      ),
      body: !ready
          ? EmptyStateView(
              icon: Icons.bluetooth_disabled_outlined,
              title: l10n.deviceNotConnected,
            )
          : _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? ErrorStateView(
              message: localizedErrorMessage(l10n, _error),
              onRetry: _refresh,
            )
          : displayedApps.isEmpty
          ? EmptyStateView(
              icon: Icons.apps_outlined,
              title: state.apps.isEmpty
                  ? l10n.appManagementNone
                  : l10n.appManagementNoVisibleApps,
              action: state.apps.isEmpty
                  ? null
                  : TextButton(
                      onPressed: () => setState(() => _showSystemApps = true),
                      child: Text(l10n.appManagementShowSystemApps),
                    ),
            )
          : PageContainer(
              padding: EdgeInsets.zero,
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(
                  StyleConstants.pagePadding,
                  8,
                  StyleConstants.pagePadding,
                  bottomContentPadding(context, extra: 16),
                ),
                itemCount: displayedApps.length,
                itemBuilder: (context, index) {
                  final app = displayedApps[index];
                  return SectionCard(
                    margin: EdgeInsets.zero,
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      title: Text(app.appName),
                      subtitle: oplus && app.appName == app.packageName
                          ? null
                          : Text(app.packageName),
                      trailing: oplus && !app.canRemove
                          ? null
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (!oplus)
                                  if (state.currentDevice case final device?)
                                    UpdateActionButton(
                                      checkKey: (
                                        UpdateReminderKind.resources,
                                        device.addr,
                                      ),
                                      itemId:
                                          '${ref.read(deviceManagerProvider.notifier).currentDeviceKind == DeviceKind.zepp ? 'zepp_app' : 'quickapp'}:${app.packageName}',
                                    ),
                                _AppActions(
                                  app: app,
                                  onRefresh: () => _refresh(forceUpdates: true),
                                ),
                              ],
                            ),
                    ),
                  );
                },
                separatorBuilder: (context, index) =>
                    const SizedBox(height: StyleConstants.cardSpace),
              ),
            ),
    );
  }
}

class _AppActions extends StatelessWidget {
  const _AppActions({required this.app, required this.onRefresh});

  final AppInfo app;
  final VoidCallback onRefresh;

  int? get _zeppAppId {
    final value = app.packageName.toLowerCase();
    if (!value.startsWith('0x')) return null;
    return int.tryParse(value.substring(2), radix: 16);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer(
      builder: (context, ref, child) {
        final appId =
            ref.read(deviceManagerProvider.notifier).currentDeviceKind ==
                DeviceKind.zepp
            ? _zeppAppId
            : null;
        return FutureBuilder<bool>(
          future: appId == null
              ? Future.value(false)
              : ZeppOsAppSideStorage().settingExists(appId),
          builder: (context, snapshot) => PopupMenuButton<String>(
            onSelected: (value) async {
              final manager = ref.read(deviceManagerProvider.notifier);
              try {
                switch (value) {
                  case 'open':
                    await manager.openApp(app);
                  case 'uninstall':
                    await manager.uninstallApp(
                      app,
                      onWatchSelectionRequired: () {
                        if (!context.mounted) return;
                        appScaffoldMessengerOf(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.selectAppToUninstallOnWatch),
                          ),
                        );
                      },
                    );
                    onRefresh();
                  case 'settings':
                    await showZeppOsAppSettings(
                      context,
                      appId: appId!,
                      title: app.appName,
                    );
                }
              } catch (e) {
                if (!context.mounted) return;
                appScaffoldMessengerOf(context).showSnackBar(
                  SnackBar(content: Text(localizedErrorMessage(l10n, e))),
                );
              }
            },
            itemBuilder: (context) => [
              if (snapshot.data == true)
                PopupMenuItem(
                  value: 'settings',
                  child: Row(
                    children: [
                      Icon(Icons.tune),
                      SizedBox(width: 8),
                      Text(l10n.settingsTab),
                    ],
                  ),
                ),
              PopupMenuItem(
                value: 'open',
                child: Row(
                  children: [
                    const Icon(Icons.open_in_new),
                    const SizedBox(width: 8),
                    Text(l10n.open),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'uninstall',
                child: Row(
                  children: [
                    const Icon(Icons.delete_outline),
                    const SizedBox(width: 8),
                    Text(l10n.uninstall),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
