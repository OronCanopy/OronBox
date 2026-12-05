import 'dart:async';

import 'package:oronbox/src/core/services/ble_gatt_driver.dart';

import 'package:oronbox/src/device/core/ble_transport.dart';
import 'package:oronbox/src/device/core/bluetooth_platform.dart';
import 'package:oronbox/src/device/core/entity.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/device/xiaomi/engineering/miwear_engineering_system.dart';
import 'package:oronbox/src/device/xiaomi/systems/factory_system.dart';
import 'package:oronbox/src/device/xiaomi/systems/xiaomi_device_component.dart';
import 'package:oronbox/src/device/xiaomi/systems/xiaomi_dispatcher.dart';

/// A short normal-protocol session that never authenticates or binds.
class MiWearEngineeringRestart {
  MiWearEngineeringRestart(this.bluetooth);

  final BluetoothPlatform bluetooth;
  final _cancelled = Completer<void>();

  void cancel() {
    if (!_cancelled.isCompleted) _cancelled.complete();
  }

  Future<T> _wait<T>(Future<T> action) => Future.any([
    action,
    _cancelled.future.then<T>((_) {
      throw const MiWearEngineeringException('cancelled', 'cancelled');
    }),
  ]);

  Future<void> run(
    String address,
    String name,
    void Function(String) phase,
  ) async {
    BluetoothConnection? connection;
    DeviceEntity? entity;
    XiaomiDeviceComponent? component;
    final events = DeviceEventBus();
    try {
      if (_cancelled.isCompleted) {
        throw const MiWearEngineeringException('cancelled', 'cancelled');
      }
      phase('connecting');
      final pending = bluetooth.connect(
        address,
        name,
        const BluetoothConnectOptions(
          connectType: ConnectType.ble,
          bleAttemptPair: false,
          bleDesiredMtu: 247,
          bleRequiredCharacteristics: [
            BleRequiredCharacteristic(
              serviceUuid: '0000fe95-0000-1000-8000-00805f9b34fb',
              characteristicUuid: '0000005e-0000-1000-8000-00805f9b34fb',
            ),
            BleRequiredCharacteristic(
              serviceUuid: '0000fe95-0000-1000-8000-00805f9b34fb',
              characteristicUuid: '0000005f-0000-1000-8000-00805f9b34fb',
            ),
          ],
        ),
      );
      var abandoned = false;
      unawaited(
        pending.then<void>((value) async {
          if (abandoned) await value.dispose();
        }, onError: (Object _, StackTrace _) {}),
      );
      try {
        connection = await _wait(pending.timeout(const Duration(seconds: 20)));
      } finally {
        abandoned = connection == null;
      }
      final transport = BleTransport.xiaomiBluetooth(connection!);
      entity = DeviceEntity(
        id: address,
        kind: 'xiaomi',
        transport: transport,
        eventBus: events,
      );
      component = XiaomiDeviceComponent(transport: transport, sppV1: false);
      component.onTransportFailure = (error, stack) {
        component?.sar.abortPendingTransmissions(error);
      };
      entity.set(component);
      final dispatcher = XiaomiDispatcher(component);
      component.onL2Payload = dispatcher.onL2Payload;
      entity.setDispatcher(dispatcher);
      final factory = XiaomiFactorySystem();
      entity.registerSystem(factory);
      entity.startListening();
      await _wait(transport.start().timeout(const Duration(seconds: 10)));
      phase('restarting');
      await _wait(component.startSession(spp: false));
      await _wait(factory.restartEngineeringUnbound());
    } finally {
      await component?.dispose();
      if (entity != null) {
        await entity.dispose();
      } else {
        await connection?.dispose();
      }
      events.dispose();
    }
  }
}
