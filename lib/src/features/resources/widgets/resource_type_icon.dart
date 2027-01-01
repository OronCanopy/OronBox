import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/features/resources/services/resource_payload_analyzer.dart';

IconData resourceTypeIcon(LocalDeviceInstallType type) => switch (type) {
  LocalDeviceInstallType.app => Icons.apps_outlined,
  LocalDeviceInstallType.watchface => Icons.watch_outlined,
  LocalDeviceInstallType.firmware => Icons.memory_outlined,
  LocalDeviceInstallType.canopus => Icons.extension_outlined,
  LocalDeviceInstallType.resPack => Icons.inventory_2_outlined,
};
