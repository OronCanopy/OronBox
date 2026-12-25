import 'dart:async';
import 'dart:typed_data';

import 'package:oronbox/src/core/models/bt_models.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/device/core/entity.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/device/core/system.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/device_management.pb.dart'
    as dm;
import 'package:protobuf/protobuf.dart' show InvalidProtocolBufferException;

/// A node-scoped message after the link layer has demultiplexed services.
typedef OPlusMessage = ({int service, int command, Uint8List payload});

class OPlusInfoSystem extends System {
  OPlusInfoSystem({
    required this.address,
    required this.linkagePhone,
    required this.colorOsVersion,
    required this.alternateBatteryCommand,
    required this.messages,
    required this.send,
  });

  final String address;
  final int linkagePhone;
  final int colorOsVersion;
  final bool alternateBatteryCommand;
  final Stream<OPlusMessage> messages;
  final Future<void> Function(OPlusMessage) send;
  StreamSubscription<OPlusMessage>? _subscription;
  StreamSubscription<TransportDisconnected>? _disconnect;
  String? _bleAddress;
  String? _btAddress;
  String? displayName;
  String? guid;
  String? hardwareVersion;
  String? softwareVersion;
  String? manufacturer;
  String? storageDescription;
  BatteryStatus? _battery;
  int? _chargedAt;
  String get _chargeKey => 'oplus.lastCharge.${_canonical(address)}';

  @override
  void attach(DeviceEntity entity) {
    super.attach(entity);
    final prefs = SharedPrefsService.instance;
    if (prefs.isInitialized) _chargedAt = prefs.getInt(_chargeKey);
    _subscription = messages.listen(
      _receive,
      onDone: _close,
      onError: (Object _) => _close(),
    );
    _disconnect = entity.on<TransportDisconnected>().listen((_) => _close());
  }

  Future<void> _request(int command, Uint8List payload) {
    if (_subscription == null) throw StateError('Inactive OPlus session');
    return send((service: 1, command: command, payload: payload));
  }

  Future<void> requestInfo() => _request(
    7,
    dm.DeviceInfoRequest(
      deviceBtMac: address,
      linkagePhone: linkagePhone,
      colorOsVersion: colorOsVersion,
    ).writeToBuffer(),
  );

  Future<void> requestBattery() => _request(
    alternateBatteryCommand ? 147 : 8,
    dm.BatteryRequest(deviceBtMac: address).writeToBuffer(),
  );

  Future<void> requestSpace() => _request(29, Uint8List(0));

  Future<void> requestAbout() => _request(20, Uint8List(0));

  static String _canonical(String address) =>
      address.replaceAll(RegExp('[:-]'), '').toUpperCase();

  bool _matches(String mac) =>
      mac.isEmpty ||
      _canonical(mac) == _canonical(address) ||
      _canonical(mac) == _btAddress ||
      _canonical(mac) == _bleAddress;

  void _receive(OPlusMessage message) {
    if (_subscription == null) return;
    try {
      if (message.service != 1) return;
      switch (message.command) {
        case 7:
          final data = dm.ConnectDeviceInfo.fromBuffer(message.payload);
          if (data.model.trim().isEmpty ||
              ((data.deviceBtMac.isNotEmpty || data.bleMac.isNotEmpty) &&
                  _canonical(data.deviceBtMac) != _canonical(address) &&
                  _canonical(data.bleMac) != _canonical(address))) {
            return;
          }
          _btAddress = data.deviceBtMac.isEmpty
              ? null
              : _canonical(data.deviceBtMac);
          _bleAddress = data.bleMac.isEmpty ? null : _canonical(data.bleMac);
          displayName = [
            data.name,
            data.bluetoothName,
            data.model,
          ].map((v) => v.trim()).firstWhere((v) => v.isNotEmpty);
          guid = data.guid.isEmpty ? null : data.guid;
          softwareVersion = data.softwareVersion.isEmpty
              ? null
              : data.softwareVersion;
          hardwareVersion = data.hasHardwareVersion()
              ? data.hardwareVersion
              : null;
          manufacturer = data.hasManufacturer() ? data.manufacturer : null;
          entity.emit(
            DeviceInfoUpdated(
              deviceId: entity.id,
              info: SystemInfo(
                serialNumber: data.serial,
                imei: data.imei,
                model: data.model,
                firmwareVersion: data.otaVersion.isEmpty
                    ? data.softwareVersion
                    : data.otaVersion,
                productDevice: data.projectId.isEmpty ? null : data.projectId,
              ),
            ),
          );
        case 8:
        case 147:
          final data = dm.BatteryInfo.fromBuffer(message.payload);
          if (!_matches(data.deviceMac) ||
              !data.hasPercent() ||
              data.percent < 0 ||
              data.percent > 100) {
            return;
          }
          final status = switch (data.hasCharging() ? data.charging : null) {
            0 => ChargeStatus.notCharging,
            1 => ChargeStatus.charging,
            _ => ChargeStatus.unknown,
          };
          _publishBattery(
            BatteryStatus(capacity: data.percent, chargeStatus: status),
          );
        case 49:
          final notice = dm.BatteryNotification.fromBuffer(message.payload);
          if (notice.type != 2 || !notice.hasTimestamp()) return;
          final time = notice.timestamp;
          if (time < 946684800 ||
              time > DateTime.now().millisecondsSinceEpoch ~/ 1000 + 300) {
            return;
          }
          _saveCharge(time);
          if (_battery case final battery?) _publishBattery(battery);
        case 29:
          // Music transfer allowance, independent of the ROM label in DM20.
          final space = dm.StorageCapacity.fromBuffer(message.payload);
          if (space.hasRemainingMb() && space.remainingMb >= 0) {
            entity.emit(
              StorageRemainingUpdated(
                deviceId: entity.id,
                remainingMb: space.remainingMb,
              ),
            );
          }
        case 20:
          // AboutWatch contains a ROM label, not a pair of byte counters.
          final label = dm.AboutWatch.fromBuffer(message.payload).storageSize
              .trim();
          if (label.isNotEmpty) storageDescription = label;
      }
    } on InvalidProtocolBufferException {
      // A malformed response must not invalidate the last valid reading.
    }
  }

  void _saveCharge(int value) {
    if (value <= (_chargedAt ?? 0)) return;
    _chargedAt = value;
    final prefs = SharedPrefsService.instance;
    if (prefs.isInitialized) unawaited(prefs.setInt(_chargeKey, value));
  }

  void _publishBattery(BatteryStatus battery) {
    _battery = battery;
    entity.emit(
      BatteryUpdated(
        deviceId: entity.id,
        battery: _chargedAt == null
            ? battery
            : battery.copyWith(chargeInfo: ChargeInfo(timestamp: _chargedAt)),
      ),
    );
  }

  // Raw RFCOMM chunks do not have DM message boundaries.
  @override
  void onData(Uint8List data) {}

  Future<void> _close() async {
    final subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();
    await _disconnect?.cancel();
  }

  @override
  Future<void> dispose() => _close();
}
