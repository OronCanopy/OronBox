import 'package:oronbox/src/core/errors/coded_error.dart';
import 'package:oronbox/src/device/oplus/oplus_credentials.dart';

import 'dart:async';
import 'dart:convert';

import 'package:oronbox/src/device/core/bluetooth_platform.dart';
import 'package:oronbox/src/device/core/connect_type.dart';
import 'package:oronbox/src/device/oplus/models/oplus_cloud_device.dart';
import 'package:oronbox/src/device/oplus/oplus_connector.dart';
import 'package:oronbox/src/device/oplus/oplus_device_store.dart';
import 'package:oronbox/src/device/oplus/oplus_device_factory.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/device_management.pb.dart'
    as dm;
import 'package:oronbox/src/features/accounts/services/oplus_account_service.dart';
import 'package:oronbox/src/features/accounts/services/oplus_health_cloud_client.dart';

import 'oplus_device_binding.dart';

Future<OPlusSessionTransport> connectOPlusDevice({
  String? credential,
  required BluetoothPlatform bluetooth,
  required OPlusAccountService accounts,
  required OPlusHealthCloudClient cloud,
  required String address,
  required String name,
  required ConnectType connectType,
  required bool removeBond,
  required void Function() checkActive,
  required void Function(BluetoothConnection) onConnection,
}) async {
  const store = OPlusDeviceStore();
  await accounts.restore();
  checkActive();
  final userId = accounts.status['userId'] as String?;
  final nodes = userId == null
      ? <OPlusCloudDevice>[]
      : await store.load(userId);
  String canonical(String value) =>
      value.replaceAll(RegExp('[:-]'), '').toUpperCase();
  final node = nodes
      .where((node) => canonical(node.address) == canonical(address))
      .firstOrNull;
  final credentials = credential == null
      ? await store.loadLink(address)
      : OPlusCredentials.parse(credential);
  checkActive();
  // Existing link credentials remain usable offline and after account logout.
  final bound =
      credential != null || node != null || await store.linkIsBound(address);
  if (!bound) {
    await accounts.businessAuthorization();
  }
  checkActive();
  final isAccountCurrent = accounts.accountGuard();
  bool isCurrent() {
    try {
      checkActive();
      return true;
    } catch (_) {
      return false;
    }
  }

  final session = await OPlusConnector(bluetooth).connect(
    address: address,
    name: name,
    connectType: connectType,
    removeBond: removeBond,
    device: node,
    credentials: credentials,
    checkActive: checkActive,
    onConnection: onConnection,
    savePairing: (record) =>
        store.saveLink(address, record, isCurrent: isCurrent, bound: bound),
  );
  var failureCode = 'oplus_device_info_failed';
  try {
    checkActive();
    if (!bound) {
      final response = Completer<dm.ConnectDeviceInfo>();
      final messages = session.messages.listen(
        (message) {
          if (message.service != 1 ||
              message.command != 7 ||
              response.isCompleted) {
            return;
          }
          try {
            final info = dm.ConnectDeviceInfo.fromBuffer(message.payload);
            final matches = [
              info.deviceBtMac,
              info.bleMac,
            ].where((value) => value.isNotEmpty);
            if (info.model.isNotEmpty &&
                (matches.isEmpty ||
                    matches.any(
                      (value) => canonical(value) == canonical(address),
                    ))) {
              response.complete(info);
            }
          } catch (_) {
            response.completeError(
              const FormatException('Invalid OAF device identity'),
            );
          }
        },
        onDone: () {
          if (!response.isCompleted) {
            response.completeError(StateError('OAF session closed'));
          }
        },
      );
      try {
        final replies = await Future.wait<Object>([
          response.future,
          session
              .sendMessage((
                service: 1,
                command: 7,
                payload: dm.DeviceInfoRequest(
                  deviceBtMac: address,
                  linkagePhone: session.linkagePhone,
                  colorOsVersion: session.colorOsVersion,
                ).writeToBuffer(),
              ))
              .then((_) => true),
        ], eagerError: true).timeout(const Duration(seconds: 30));
        final info = replies.first as dm.ConnectDeviceInfo;
        void checkBinding() {
          checkActive();
          if (!session.isReady) throw StateError('OAF session closed');
          if (!isAccountCurrent()) throw StateError('OPlus account changed');
        }

        checkBinding();
        final detail = <String, Object?>{
          'deviceUniqueId': address,
          'model': info.model,
          'mac': info.deviceBtMac.isEmpty ? address : info.deviceBtMac,
          'microMac': info.bleMac,
          'bleMac': info.bleMac,
          if (info.hasDeviceType()) 'deviceType': '${info.deviceType}',
          if (info.hasSerial()) ...{'deviceSn': info.serial, 'sn': info.serial},
          if (info.hasSoftwareVersion())
            'firmwareVersion': info.softwareVersion,
          if (info.hasHardwareVersion())
            'hardwareVersion': info.hardwareVersion,
          if (info.hasOtaVersion()) 'otaVersion': info.otaVersion,
          if (info.hasOsVersion()) 'deviceOsVersion': info.osVersion,
          if (info.hasManufacturer()) 'manufacturer': info.manufacturer,
          if (info.hasBluetoothName()) 'bluetoothName': info.bluetoothName,
          if (info.hasSku()) ...{'sku': info.sku, 'skuCode': info.sku},
          if (info.hasBoardId()) 'boardId': info.boardId,
          if (info.hasProjectId()) 'projectId': info.projectId,
          if (info.hasGuid()) 'guid': info.guid,
          if (info.hasSsoid()) 'deviceSsoid': info.ssoid,
          if (info.hasImei()) 'imei': info.imei,
          'deviceName': info.name.isEmpty ? name : info.name,
          'bleSecretMetadata': base64Encode(
            (await store.loadLink(address))!.writeToBuffer(),
          ),
        };
        failureCode = 'oplus_binding_failed';
        await bindOPlusDevice(
          transport: session,
          cloud: cloud,
          detail: detail,
          checkActive: checkBinding,
        );
        checkBinding();
        await store.saveLink(
          address,
          (await store.loadLink(address))!,
          isCurrent: () => isCurrent() && isAccountCurrent(),
          bound: true,
        );
        checkBinding();
        final owner = accounts.status['userId']! as String;
        final existing = await store.load(owner);
        if (!await store.replace(owner, [
          ...existing.where((item) => item.id != address),
          OPlusCloudDevice.fromJson(detail),
        ], isCurrent: () => isCurrent() && isAccountCurrent())) {
          throw StateError('OPlus account changed');
        }
      } finally {
        await messages.cancel();
      }
    }
    checkActive();
    if (!session.isReady) throw StateError('OAF session closed');
    return session;
  } catch (error) {
    await session.dispose();
    checkActive();
    if (error is CodedError) rethrow;
    throw OPlusConnectionException(failureCode);
  }
}
