import 'systems/oplus_screenshot_system.dart';
import 'systems/oplus_settings_system.dart';

import 'package:oronbox/src/device/core/device_kind.dart';
import 'package:oronbox/src/device/core/entity.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/device/core/runtime.dart';
import 'package:oronbox/src/device/core/transport.dart';
import 'package:oronbox/src/device/oplus/systems/oplus_info_system.dart';

import 'oplus_node_session.dart';
import 'oplus_session_transport.dart';
import 'systems/oplus_resource_system.dart';
import 'systems/oplus_setup_system.dart';
import 'systems/oplus_network_system.dart';
import 'systems/oplus_weather_system.dart';
import 'systems/oplus_request_system.dart';
import 'systems/oplus_find_device_system.dart';
import 'systems/oplus_notification_system.dart';
import 'systems/oplus_recording_system.dart';
import 'systems/oplus_health_system.dart';
import 'systems/oplus_music_system.dart';

/// An established node session. Raw pairing links cannot carry DM requests.
abstract interface class OPlusSessionTransport implements Transport {
  String get bluetoothAddress;
  bool get isReady;
  int get linkagePhone;
  int get colorOsVersion;
  bool get alternateBatteryCommand;
  Stream<OPlusMessage> get messages;
  Future<void> sendMessage(OPlusMessage message);
}

class OPlusDeviceFactory implements DeviceEntityFactory {
  const OPlusDeviceFactory();

  @override
  DeviceEntity create({
    required String id,
    required String kind,
    required Transport transport,
    required DeviceEventBus eventBus,
  }) {
    if (deviceKindFromString(kind) != DeviceKind.oplus ||
        transport is! OPlusSessionTransport ||
        id.isEmpty ||
        transport.deviceId != id ||
        transport.bluetoothAddress.trim().isEmpty) {
      throw ArgumentError('Expected a matching OPlus node session');
    }
    final entity = DeviceEntity(
      id: id,
      kind: kind,
      transport: transport,
      eventBus: eventBus,
    );
    entity.registerSystem(
      OPlusInfoSystem(
        address: transport.bluetoothAddress,
        linkagePhone: transport.linkagePhone,
        colorOsVersion: transport.colorOsVersion,
        alternateBatteryCommand: transport.alternateBatteryCommand,
        messages: transport.messages,
        send: transport.sendMessage,
      ),
    );
    entity.registerSystem(OPlusSetupSystem());
    entity.registerSystem(OPlusSettingsSystem());
    if (transport is OPlusNodeSession) {
      entity.registerSystem(OPlusResourceSystem(transport.activeSession));
      entity.registerSystem(OPlusWeatherSystem(transport.activeSession));
      entity.registerSystem(OPlusRequestSystem(transport.activeSession));
      entity.registerSystem(OPlusRecordingSystem(transport.activeSession));
      entity.registerSystem(OPlusScreenshotSystem(transport.activeSession));
      entity.registerSystem(OPlusMusicSystem(transport.activeSession));
      entity.registerSystem(OPlusNotificationSystem(transport.activeSession));
    } else if (transport is OPlusSession) {
      entity.registerSystem(OPlusResourceSystem(() async => transport));
      entity.registerSystem(OPlusWeatherSystem(() async => transport));
      entity.registerSystem(OPlusRequestSystem(() async => transport));
      entity.registerSystem(OPlusRecordingSystem(() async => transport));
      entity.registerSystem(OPlusScreenshotSystem(() async => transport));
      entity.registerSystem(OPlusMusicSystem(() async => transport));
      entity.registerSystem(OPlusNotificationSystem(() async => transport));
    } else {
      return entity;
    }
    entity.registerSystem(OPlusHealthSystem());
    entity.registerSystem(OPlusFindDeviceSystem());
    entity.registerSystem(OPlusNetworkSystem(transport));
    return entity;
  }
}
