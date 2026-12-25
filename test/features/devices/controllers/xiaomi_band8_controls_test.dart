import '../../../support/test_credential_files.dart';

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/providers/bluetooth_platform_provider.dart';
import 'package:oronbox/src/core/models/bt_models.dart';
import 'package:oronbox/src/core/services/private_app_state.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/core/storage/app_data_directory_io.dart';
import 'package:oronbox/src/device/core/ble_requirement.dart';
import 'package:oronbox/src/device/core/bluetooth_platform.dart';
import 'package:oronbox/src/device/core/connect_type.dart';
import 'package:oronbox/src/device/xiaomi/protocol/crypto/miwear_crypto.dart';
import 'package:oronbox/src/device/xiaomi/protocol/generated/wear.pb.dart'
    as pb;
import 'package:oronbox/src/device/xiaomi/protocol/generated/wear_account.pb.dart'
    as account;
import 'package:oronbox/src/device/xiaomi/protocol/generated/wear_system.pb.dart'
    as system;
import 'package:oronbox/src/device/xiaomi/protocol/generated/wear_watch_face.pb.dart'
    as face;
import 'package:oronbox/src/device/xiaomi/utils/auth_utils.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _key = '00112233445566778899aabbccddeeff';
Uint8List _bytes(List<int> bytes) => Uint8List.fromList(bytes);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(useTestCredentialFiles);
  setUp(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    SharedPreferences.setMockInitialValues({});
    await SharedPrefsService.instance.init();
    FlutterSecureStorage.setMockInitialValues({});
    final root = await Directory.systemTemp.createTemp('band8-controls-');
    PrivateAppState.instanceForTesting = PrivateAppState(
      lock: IoAppDataDirectory(root),
    );
    await PrivateAppState.instance.initialize();
    addTearDown(() async {
      PrivateAppState.instanceForTesting = null;
      await root.delete(recursive: true);
    });
  });

  for (final success in [true, false]) {
    test(
      'watchface ${success ? 'success' : 'rejection'} gates controller state and list refresh',
      () async {
        final band = _Connection();
        final container = ProviderContainer(
          overrides: [
            bluetoothPlatformProvider.overrideWithValue(_Platform(band)),
            deviceManagerProvider.overrideWith(_Manager.new),
          ],
        );
        final manager = container.read(deviceManagerProvider.notifier);
        addTearDown(() async {
          await manager.disconnect();
          container.dispose();
        });
        await manager.connect(
          band.deviceId,
          band.deviceName,
          _key,
          connectType: 'ble',
        );
        (manager as _Manager).seedWatchfaces();
        final switching = manager.setWatchface(
          const WatchfaceInfo(id: 'new', name: 'New'),
        );
        // The page refreshes only after setWatchface returns.
        final completion = switching.then((_) => manager.fetchWatchfaces());
        final checked = success
            ? completion
            : expectLater(completion, throwsException);
        await Future<void>.delayed(Duration.zero);
        expect(band.faceCommands, [1]);
        expect(
          container.read(deviceManagerProvider).watchfaces.first.isCurrent,
          isTrue,
        );
        band.reply(
          pb.WearPacket(
            type: pb.WearPacket_Type.WATCH_FACE,
            id: 1,
            watchFace: face.WatchFace(success: success),
          ),
        );
        await checked;
        expect(band.faceCommands, success ? [1, 0] : [1]);
        expect(
          container.read(deviceManagerProvider).watchfaces.first.isCurrent,
          !success,
        );
      },
    );
  }

  for (final early in [true, false]) {
    test(
      'device stop ${early ? 'before' : 'after'} command ACK resets the actual controller',
      () async {
        final band = _Connection()..stopBeforeAck = early;
        final container = ProviderContainer(
          overrides: [
            bluetoothPlatformProvider.overrideWithValue(_Platform(band)),
            deviceManagerProvider.overrideWith(_Manager.new),
          ],
        );
        final manager = container.read(deviceManagerProvider.notifier);
        addTearDown(() async {
          await manager.disconnect();
          container.dispose();
        });
        await manager.connect(
          band.deviceId,
          band.deviceName,
          _key,
          connectType: 'ble',
        );
        await manager.setFindingWearable(true);
        if (!early) {
          expect(container.read(deviceManagerProvider).findingWearable, isTrue);
          band.reportStop();
          await Future<void>.delayed(Duration.zero);
        }
        expect(container.read(deviceManagerProvider).findingWearable, isFalse);
        await manager.disconnect();
      },
    );
  }
}

class _Manager extends LocalDeviceManager {
  void seedWatchfaces() => state = state.copyWith(
    watchfaces: const [
      WatchfaceInfo(id: 'old', name: 'Old', isCurrent: true),
      WatchfaceInfo(id: 'new', name: 'New'),
    ],
  );
  // Keep this test on finder state; initial inventory queries are unrelated.
  @override
  Future<void> syncDevice() async {}
}

class _Platform implements BluetoothPlatform {
  _Platform(this.band);
  final _Connection band;
  @override
  Stream<BluetoothEndpoint> get scanStream => const Stream.empty();
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<void> requestPermissions() async {}
  @override
  Future<void> startScan(BluetoothScanOptions options) async {}
  @override
  Future<List<BluetoothEndpoint>> stopScan() async => [];
  @override
  Future<BluetoothConnection> connect(
    String address,
    String name,
    BluetoothConnectOptions options,
  ) async => band;
  @override
  Future<void> cancelPendingSppConnection({bool secondaryOnly = false}) async {}
  @override
  Future<void> disconnect(String address) => band.dispose();
  @override
  Future<void> disconnectAll() => band.dispose();
}

class _Connection implements BluetoothConnection {
  final callbacks = <String, void Function(Uint8List)>{};
  final states = StreamController<bool>.broadcast();
  XiaomiAuthKeys? keys;
  bool stopBeforeAck = false;
  bool disposed = false;
  final faceCommands = <int>[];
  @override
  String get deviceId => 'AA:BB:CC:DD:EE:FF';
  @override
  String get deviceName => 'Xiaomi Smart Band 8 A1B2';
  @override
  ConnectType get connectType => ConnectType.ble;
  @override
  int get maxWriteLength => 244;
  @override
  Stream<Uint8List> get incomingData => const Stream.empty();
  @override
  Stream<bool> get connectionState => states.stream;
  @override
  bool supportsCharacteristic(BleRequiredCharacteristic c) =>
      xiaomiBleV1RequiredCharacteristics.any(
        (known) => known.characteristicUuid == c.characteristicUuid,
      );
  @override
  Future<void> subscribe({
    BleRequiredCharacteristic? characteristic,
    void Function(Uint8List)? onData,
  }) async {
    callbacks[characteristic!.characteristicUuid] = onData!;
  }

  @override
  Future<void> unsubscribe({BleRequiredCharacteristic? characteristic}) async {
    callbacks.remove(characteristic!.characteristicUuid);
  }

  void reply(pb.WearPacket packet) =>
      callbacks[xiaomiBleV1CommandRead.characteristicUuid]!(
        _bytes([0, 0, 2, 2, ...packet.writeToBuffer()]),
      );
  void reportStop() => reply(
    pb.WearPacket(
      type: pb.WearPacket_Type.SYSTEM,
      id: 18,
      system: system.System(findMode: system.FindMode.FIND_STOP),
    ),
  );

  @override
  Future<void> send(
    Uint8List data, {
    BleRequiredCharacteristic? characteristic,
    bool withResponse = false,
  }) async {
    if (characteristic?.characteristicUuid !=
            xiaomiBleV1CommandWrite.characteristicUuid ||
        data[2] != 2) {
      return;
    }
    var bytes = _bytes(data.sublist(4));
    if (data[3] == 1) {
      final nonce = Uint8List(12)..setRange(0, 4, keys!.encNonce);
      ByteData.sublistView(nonce)
          .setUint32(8, bytes[0] | (bytes[1] << 8), Endian.little);
      bytes = aes128CcmDecrypt(
        keys!.encKey,
        nonce,
        Uint8List(0),
        _bytes(bytes.sublist(2)),
      );
    }
    final packet = pb.WearPacket.fromBuffer(bytes);
    if (packet.type == pb.WearPacket_Type.ACCOUNT && packet.id == 26) {
      final phone = _bytes(packet.account.authAppVerify.appRandom);
      final watch = _bytes(List.filled(16, 5));
      final block = kdfMiwear(parseAuthKey(_key), phone, watch);
      keys = XiaomiAuthKeys(
        decKey: _bytes(block.sublist(0, 16)),
        encKey: _bytes(block.sublist(16, 32)),
        decNonce: _bytes(block.sublist(32, 36)),
        encNonce: _bytes(block.sublist(36, 40)),
      );
      reply(
        pb.WearPacket(
          type: packet.type,
          id: 26,
          account: account.Account(
            authDeviceVerify: account.Auth_DeviceVerify(
              deviceRandom: watch,
              deviceSign: hmacSha256(keys!.decKey, [watch, phone]),
            ),
          ),
        ),
      );
    } else if (packet.type == pb.WearPacket_Type.ACCOUNT && packet.id == 27) {
      reply(
        pb.WearPacket(
          type: packet.type,
          id: 27,
          account: account.Account(
            authDeviceConfirm: account.Auth_DeviceConfirm(confirmResult: true),
          ),
        ),
      );
    } else if (packet.type == pb.WearPacket_Type.WATCH_FACE) {
      faceCommands.add(packet.id);
      if (packet.id == 0) {
        reply(
          pb.WearPacket(
            type: packet.type,
            id: 0,
            watchFace: face.WatchFace(
              watchFaceList: face.WatchFaceItem_List(
                list: [
                  face.WatchFaceItem(id: 'old', isCurrent: false),
                  face.WatchFaceItem(id: 'new', isCurrent: true),
                ],
              ),
            ),
          ),
        );
      }
    } else if (packet.type == pb.WearPacket_Type.SYSTEM &&
        packet.id == 18 &&
        stopBeforeAck) {
      reportStop();
      await Future<void>.delayed(Duration.zero);
    }
    callbacks[xiaomiBleV1CommandWrite.characteristicUuid]!(
      _bytes([0, 0, 3, 0]),
    );
  }

  @override
  Future<void> dispose() async {
    if (disposed) return;
    disposed = true;
    callbacks.clear();
    await states.close();
  }
}
