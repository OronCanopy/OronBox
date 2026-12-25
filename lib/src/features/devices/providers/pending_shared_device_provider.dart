import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oronbox/src/core/models/bt_models.dart';

class PendingSharedDeviceNotifier extends Notifier<DeviceRecord?> {
  @override
  DeviceRecord? build() => null;

  void set(DeviceRecord? device) => state = device;
}

final pendingSharedDeviceProvider =
    NotifierProvider<PendingSharedDeviceNotifier, DeviceRecord?>(
      PendingSharedDeviceNotifier.new,
    );
