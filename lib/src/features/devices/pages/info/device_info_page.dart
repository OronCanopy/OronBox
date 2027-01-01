import 'package:oronbox/src/app/widgets/app_scaffold_messenger.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/widgets/page_container.dart';
import 'package:oronbox/src/app/widgets/sys_app_bar.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';
import 'package:oronbox/src/core/models/device.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:segmented_list/segmented_list.dart';

class DeviceInfoPage extends ConsumerStatefulWidget {
  const DeviceInfoPage({super.key});

  @override
  ConsumerState<DeviceInfoPage> createState() => _DeviceInfoPageState();
}

class _DeviceInfoPageState extends ConsumerState<DeviceInfoPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final manager = ref.read(deviceManagerProvider.notifier);
      try {
        await manager.refreshDeviceData();
      } catch (_) {
        // Saved device metadata is still useful when the watch is disconnected.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(deviceManagerProvider);
    final device = state.currentDevice;
    final unavailable = l10n.deviceValueUnavailable;
    String shown(String value) => value.trim().isEmpty ? unavailable : value;
    final code = device?.codename?.trim();
    final model = state.systemInfo?.model.trim();

    final sections = <AbstractSegmentedSection>[
      if (device != null)
        _infoSection(
          title: l10n.deviceInfoGroupDevice,
          tiles: [
            _infoTile(
              context,
              label: l10n.fieldName,
              value: device.localizedName(Localizations.localeOf(context)),
            ),
            _infoTile(context, label: l10n.fieldAddress, value: device.addr),
            _infoTile(
              context,
              label: l10n.fieldAuthkey,
              value: device.authkey ?? '-',
            ),
            _infoTile(
              context,

              label: l10n.fieldConnectionType,
              value: device.connectType,
            ),
            if (code != null &&
                code.isNotEmpty &&
                code.toLowerCase() != model?.toLowerCase())
              _infoTile(context, label: l10n.fieldCodename, value: code),
          ],
        ),
      if (state.systemInfo != null)
        _infoSection(
          title: l10n.deviceInfoGroupSystem,
          tiles: [
            _infoTile(
              context,

              label: l10n.fieldModel,
              value: shown(state.systemInfo!.model),
            ),
            if (state.systemInfo!.imei.trim().isNotEmpty)
              _infoTile(
                context,
                label: l10n.fieldImei,
                value: state.systemInfo!.imei,
              ),
            _infoTile(
              context,

              label: l10n.fieldSerial,
              value: shown(state.systemInfo!.serialNumber),
            ),
          ],
        ),
    ];

    return Scaffold(
      appBar: SysAppBar(
        secondary: true,
        title: Text(AppLocalizations.of(context)!.deviceAboutTitle),
      ),
      body: SegmentedList(
        maxWidth: StyleConstants.pageMaxWidth,
        contentPadding: EdgeInsets.only(bottom: bottomContentPadding(context)),
        sections: sections,
      ),
    );
  }

  SegmentedSection _infoSection({
    required String title,
    required List<AbstractSegmentedTile> tiles,
  }) => SegmentedSection(title: Text(title), tiles: tiles);

  SegmentedTile<void> _infoTile(
    BuildContext context, {
    required String label,
    required String value,
  }) => SegmentedTile(
    title: Text(label),
    description: Text(value, maxLines: 3, overflow: TextOverflow.ellipsis),
    trailing: const Icon(Icons.copy_outlined, size: 18),
    onPressed: (_) {
      Clipboard.setData(ClipboardData(text: value));
      appScaffoldMessengerOf(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.copied)),
      );
    },
  );
}
