import 'package:oronbox/src/features/settings/application/update_availability.dart';
import 'package:oronbox/src/features/settings/services/update_reminder_service.dart';
import 'package:oronbox/src/features/settings/widgets/update_action_button.dart';
import 'package:oronbox/src/core/logging/logging_service.dart';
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
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:oronbox/src/features/resources/services/resource_payload_analyzer.dart';
import 'package:oronbox/src/features/resources/widgets/resource_install_confirmation.dart';
import 'package:oronbox/src/device/core/device_state.dart' as proto;

class DeviceWatchfacesPage extends ConsumerStatefulWidget {
  const DeviceWatchfacesPage({super.key});

  @override
  ConsumerState<DeviceWatchfacesPage> createState() =>
      _DeviceWatchfacesPageState();
}

class _DeviceWatchfacesPageState extends ConsumerState<DeviceWatchfacesPage> {
  bool _loading = false;
  String? _error;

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
      await ref.read(deviceManagerProvider.notifier).fetchWatchfaces();
      if (!mounted) return;
      setState(() => _loading = false);
      final current = ref.read(deviceManagerProvider);
      final device = current.currentDevice;
      if (device != null && !device.disconnected) {
        if (!listEquals(
          previous.watchfaces
              .map((face) => (face.id, face.versionCode))
              .toList(),
          current.watchfaces
              .map((face) => (face.id, face.versionCode))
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
      selectedType: LocalDeviceInstallType.watchface,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(deviceManagerProvider);
    final ready = state.protocolState == proto.ProtocolState.ready;

    return Scaffold(
      appBar: SysAppBar(
        secondary: true,
        title: Text(l10n.watchfaceManagementTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: ready ? _install : null,
            tooltip: l10n.deviceFeaturesInstallWatchface,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _refresh(forceUpdates: true),
            tooltip: l10n.refresh,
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
          : state.watchfaces.isEmpty
          ? EmptyStateView(
              icon: Icons.watch_outlined,
              title: l10n.watchfaceManagementNone,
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
                itemCount: state.watchfaces.length,
                itemBuilder: (context, index) {
                  final watchface = state.watchfaces[index];
                  return SectionCard(
                    margin: EdgeInsets.zero,
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      title: Text(watchface.name),
                      subtitle: watchface.isCurrent
                          ? Text(
                              'ID: ${watchface.id} · ${l10n.currentWatchface}',
                            )
                          : Text('ID: ${watchface.id}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (state.currentDevice case final device?)
                            UpdateActionButton(
                              checkKey: (
                                UpdateReminderKind.resources,
                                device.addr,
                              ),
                              itemId: 'watchface:${watchface.id}',
                            ),
                          _WatchfaceActions(
                            watchface: watchface,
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

class _WatchfaceActions extends StatelessWidget {
  const _WatchfaceActions({required this.watchface, required this.onRefresh});

  final WatchfaceInfo watchface;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Consumer(
      builder: (context, ref, child) {
        return PopupMenuButton<String>(
          onSelected: (value) async {
            final manager = ref.read(deviceManagerProvider.notifier);
            if (value == 'enable') {
              await manager.setWatchface(watchface);
              onRefresh();
            } else if (value == 'uninstall') {
              await manager.uninstallWatchface(watchface);
              onRefresh();
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'enable',
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline),
                  const SizedBox(width: 8),
                  Text(l10n.enable),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'uninstall',
              enabled: watchface.canRemove,
              child: Row(
                children: [
                  const Icon(Icons.delete_outline),
                  const SizedBox(width: 8),
                  Text(l10n.uninstall),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
