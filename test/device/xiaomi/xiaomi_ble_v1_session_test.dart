import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/device/core/ble_requirement.dart';
import 'package:oronbox/src/device/core/entity.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/device/core/transport.dart';
import 'package:oronbox/src/device/xiaomi/protocol/crypto/miwear_crypto.dart';
import 'package:oronbox/src/device/xiaomi/protocol/generated/wear.pb.dart'
    as pb;
import 'package:oronbox/src/device/xiaomi/protocol/generated/wear_account.pb.dart'
    as account;
import 'package:oronbox/src/device/xiaomi/protocol/generated/wear_mass.pb.dart'
    as mass;
import 'package:oronbox/src/device/xiaomi/protocol/packet/mass_packet.dart';
import 'package:oronbox/src/device/xiaomi/protocol/generated/wear_watch_face.pb.dart'
    as face;
import 'package:oronbox/src/device/xiaomi/protocol/generated/wear_common.pbenum.dart'
    as common;
import 'package:oronbox/src/device/core/device_state.dart';
import 'package:oronbox/src/device/xiaomi/systems/install_system.dart';
import 'package:oronbox/src/device/xiaomi/systems/info_system.dart';
import 'package:oronbox/src/device/xiaomi/systems/sync_system.dart';
import 'package:oronbox/src/device/xiaomi/protocol/generated/wear_system.pb.dart'
    as system;
import 'package:oronbox/src/device/xiaomi/protocol/generated/wear_clock.pb.dart'
    as clock;
import 'package:oronbox/src/device/xiaomi/systems/auth_system.dart';
import 'package:oronbox/src/device/xiaomi/systems/bind_system.dart';
import 'package:oronbox/src/device/xiaomi/systems/mass_system.dart';
import 'package:oronbox/src/device/xiaomi/systems/xiaomi_device_component.dart';
import 'package:oronbox/src/device/xiaomi/utils/auth_utils.dart';
import 'package:oronbox/src/device/xiaomi/xiaomi_device_factory.dart';
import 'package:oronbox/src/features/accounts/models/mi_account_models.dart';
import 'package:oronbox/src/features/accounts/services/mi_account_service.dart';
import 'package:oronbox/src/features/devices/services/xiaomi_device_binding.dart';

const _authKey = '00112233445566778899aabbccddeeff';
Uint8List _bytes(List<int> b) => Uint8List.fromList(b);

void main() {
  late _Band transport;
  late DeviceEntity entity;
  late DeviceEventBus bus;
  late XiaomiDeviceComponent component;

  setUp(() async {
    transport = _Band();
    bus = DeviceEventBus();
    entity = XiaomiDeviceFactory().create(
      id: 'band',
      kind: 'xiaomi-ble-v1',
      transport: transport,
      eventBus: bus,
    );
    component = entity.getRequired<XiaomiDeviceComponent>();
    transport.keys = () => component.authKeys;
    entity.startListening();
    await component.startSession(spp: false);
  });
  tearDown(() async {
    await entity.dispose();
    await component.dispose();
    bus.dispose();
  });

  test(
    'PSK activation reuses cloud binding then logs in over BLE V1',
    () async {
      final binding = entity.system<XiaomiBindSystem>()!;
      final cloud = _Cloud();
      final info = await binding.query();
      expect(info.model, 'miwear.watch.m66');
      var waited = false;
      XiaomiBindingCredential? remembered;
      XiaomiOnlineBinding? online;
      final credential = await bindXiaomiDevice(
        system: binding,
        info: info,
        interaction: XiaomiBindingInteraction(
          ensureAccount: () async => _Cloud.token,
          confirmCode: (_) async => true,
          waitForDevice: () => waited = true,
          locale: 'zh_CN',
          authenticating: () {},
          binding: (_) {},
          rememberCredential: (c) => remembered = c,
          onlineBindingCompleted: (b) => online = b,
        ),
        accounts: cloud,
        address: 'AA:BB:CC:DD:EE:FF',
        checkActive: () {},
      );
      expect(cloud.steps, ['hello', 'ecdh', 'bind']);
      expect(cloud.model, 'miwear.watch.m66');
      expect(waited, isTrue);
      expect(remembered, credential);
      expect(online?.userId, _Cloud.token.userId);
      expect(
        transport.commands
            .where((p) => [17, 18, 19, 25].contains(p.id))
            .map((p) => p.id),
        [17, 18, 19, 25],
      );
      expect(transport.commandEncryption, everyElement(isFalse));

      // A failed login may already have installed session keys before binding.
      // The bind-result envelope must still be unauth, with only its inner data encrypted.
      final encrypted =
          transport.commands.last.account.bindResultV2.encryptResultInfo;
      final result = account.BindPsk_ResultInfo.fromBuffer(
        aes128CcmDecrypt(
          _Cloud.deviceKey,
          _bytes(List.generate(12, (i) => 16 + i)),
          _bytes(ascii.encode('bind-data')),
          _bytes(encrypted),
        ),
      );
      expect(result.userId, _Cloud.token.userId);
      await entity.system<XiaomiAuthSystem>()!.authenticate(credential.authKey);
      await component.sendPbPacket(
        pb.WearPacket(type: pb.WearPacket_Type.SYSTEM, id: 1),
      );
      expect(transport.commandEncryption.last, isTrue);
      expect(
        transport.commands.where(
          (p) => p.type == pb.WearPacket_Type.ACCOUNT && p.id == 31,
        ),
        isEmpty,
      );
    },
  );

  test('binding remains unencrypted even when previous authentication installed keys', () async {
    component.authKeys = _testKeys;
    await entity.system<XiaomiBindSystem>()!.query();
    await entity.system<XiaomiBindSystem>()!.finish(
      resultKey: _Cloud.deviceKey,
      resultInfo: _bytes([8, 1]),
    );
    expect(transport.commandEncryption, [false, false]);
  });

  for (final entry in <int?, String>{
    1: 'device_busy',
    2: 'file_already_exists',
    3: 'install_low_storage',
    4: 'install_low_battery',
    5: 'file_transfer_failed',
    6: 'unsupported',
    7: 'install_quantity_limit',
    8: 'network_error',
    9: 'file_transfer_failed',
    10: 'file_transfer_failed',
    255: 'file_transfer_failed',
    null: 'file_transfer_failed',
  }.entries) {
    test('Band 8 stops before upload on prepare status ${entry.key}', () async {
      component.authKeys = _testKeys;
      transport.prepareStatus = entry.key;
      await expectLater(
        entity.system<XiaomiInstallSystem>()!.installWatchface(
          Uint8List(256)..setRange(0, 4, [0x5a, 0xa5, 0x34, 0x12]),
          watchfaceId: '987654321',
        ),
        throwsA(
          isA<XiaomiMassPrepareException>().having(
            (e) => e.code,
            'queue code',
            entry.value,
          ),
        ),
      );
      expect(transport.uploads, isEmpty);
    });
  }

  test(
    'Band 8 uses MiFitness prepare bytes and falls back on command NOT_SUPPORT',
    () async {
      component.authKeys = _testKeys;
      transport.massError = common.ErrorCode.NOT_SUPPORT;
      await entity.system<XiaomiMassSystem>()!.sendFile(
        fileData: _bytes(ascii.encode('abc')),
        dataType: MassDataType.watchface,
      );
      final request = transport.commands.singleWhere((p) => p.hasMass());
      expect(request.writeToBuffer(), [
        8,
        22,
        16,
        0,
        0xc2,
        1,
        24,
        10,
        22,
        8,
        16,
        18,
        16,
        0x90,
        0x01,
        0x50,
        0x98,
        0x3c,
        0xd2,
        0x4f,
        0xb0,
        0xd6,
        0x96,
        0x3f,
        0x7d,
        0x28,
        0xe1,
        0x7f,
        0x72,
        24,
        3,
      ]);
      expect(transport.uploads, hasLength(1));
    },
  );

  test(
    'Band 8 reports command failures separately from prepare status',
    () async {
      component.authKeys = _testKeys;
      transport.massError = common.ErrorCode.PARAM_ERROR;
      await expectLater(
        entity.system<XiaomiMassSystem>()!.sendFile(
          fileData: _bytes([1, 2, 3]),
          dataType: MassDataType.watchface,
        ),
        throwsA(
          isA<XiaomiMassPrepareException>().having(
            (e) => e.code,
            'code',
            'file_transfer_failed',
          ),
        ),
      );
      expect(transport.uploads, isEmpty);
    },
  );

  for (final length in [null, 0]) {
    test(
      'BLE V1 uses the 4096-byte default for slice length $length',
      () async {
        component.authKeys = _testKeys;
        transport.sliceLength = length;
        await entity.system<XiaomiMassSystem>()!.sendFile(
          fileData: Uint8List(2200),
          dataType: MassDataType.watchface,
        );
        expect(transport.uploads, hasLength(1));
      },
    );
  }

  test(
    'resumed upload uses 55, original file size, CRC and acknowledged progress',
    () async {
      component.authKeys = _testKeys;
      final file = _bytes(List.generate(90, (i) => i));
      transport.resume = 20;
      final progress = <double>[];
      await entity.system<XiaomiMassSystem>()!.sendFile(
        fileData: file,
        dataType: MassDataType.watchface,
        expectedSliceLength: 512,
        onProgress: (p) => progress.add(p.progress),
      );
      expect(transport.uploads.length, greaterThan(1));
      final payload = _bytes([
        for (final part in transport.uploads) ...part.skip(4),
      ]);
      expect(payload[1], 16);
      expect(ByteData.sublistView(payload).getUint32(18, Endian.little), 90);
      expect(payload.sublist(22, payload.length - 4), file.sublist(20));
      expect(
        ByteData.sublistView(payload)
            .getUint32(payload.length - 4, Endian.little),
        calculateCrc32(_bytes(payload.sublist(0, payload.length - 4))),
      );
      expect(progress.last, 1);
    },
  );

  test(
    'watchface install waits for the matching device result after upload',
    () async {
      component.authKeys = _testKeys;
      final binary = Uint8List(256)..setRange(0, 4, [0x5a, 0xa5, 0x34, 0x12]);
      var completed = false;
      final installed = entity.system<XiaomiInstallSystem>()!.installWatchface(
        binary,
        watchfaceId: '987654321',
      );
      unawaited(installed.then((_) => completed = true));
      await Future<void>.delayed(Duration.zero);
      expect(transport.uploads, isNotEmpty);
      final last = ByteData.sublistView(transport.uploads.last);
      expect(
        last.getUint16(0, Endian.little),
        last.getUint16(2, Endian.little),
      );
      expect(completed, isFalse);
      transport.reply(
        pb.WearPacket(
          type: pb.WearPacket_Type.WATCH_FACE,
          id: 5,
          watchFace: face.WatchFace(
            installResult: face.InstallResult(
              id: '987654321',
              code: face.InstallResult_Code.INSTALL_SUCCESS,
            ),
          ),
        ),
      );
      expect(await installed, '987654321');
      final uploaded = _bytes([
        for (final part in transport.uploads) ...part.skip(4),
      ]);
      expect(
        ascii.decode(uploaded.sublist(22 + 0x28, 22 + 0x28 + 9)),
        '987654321',
      );
    },
  );

  test(
    'a stale result for another watchface cannot complete installation',
    () async {
      component.authKeys = _testKeys;
      final binary = Uint8List(256)..setRange(0, 4, [0x5a, 0xa5, 0x34, 0x12]);
      final installed = entity.system<XiaomiInstallSystem>()!.installWatchface(
        binary,
        watchfaceId: '987654321',
      );
      final assertion = expectLater(
        installed,
        throwsA(isA<ProtocolException>()),
      );
      await Future<void>.delayed(Duration.zero);
      transport.reply(
        pb.WearPacket(
          type: pb.WearPacket_Type.WATCH_FACE,
          id: 5,
          watchFace: face.WatchFace(
            installResult: face.InstallResult(
              id: '987654322',
              code: face.InstallResult_Code.INSTALL_SUCCESS,
            ),
          ),
        ),
      );
      await assertion;
    },
  );

  test('53 activity data reaches health channel and disposal closes all subscriptions', () async {
    final received = <Uint8List>[];
    component.onActivityPayload = received.add;
    transport.notify(xiaomiBleV1Activity, _bytes([0, 0, 2, 2, 8, 6, 7]));
    expect(received.single, [8, 6, 7]);
    await entity.dispose();
    expect(transport.receivers, isEmpty);
    await expectLater(
      component.sendPbPacket(
        pb.WearPacket(type: pb.WearPacket_Type.SYSTEM, id: 1),
      ),
      throwsStateError,
    );
  });

  test('app arrangement never publishes an installed-app count', () async {
    component.authKeys = _testKeys;
    final events = <AppListUpdated>[];
    final subscription = bus.stream
        .where((e) => e is AppListUpdated)
        .cast<AppListUpdated>()
        .listen(events.add);
    addTearDown(subscription.cancel);
    final info = entity.system<XiaomiInfoSystem>()!;
    final ordered = await info.fetchOrderedApps();
    expect(ordered.map((a) => a.packageName), ['sport', 'weather']);
    await info.setOrderedApps(ordered.reversed.toList());
    await Future<void>.delayed(Duration.zero);
    expect(
      events,
      isEmpty,
      reason: 'built-in launcher entries are not installed third-party apps',
    );
  });

  test(
    'alarm removal uses the supported list-delete command with the actual ID',
    () async {
      component.authKeys = _testKeys;
      await entity.system<XiaomiInfoSystem>()!.removeAlarm(7);
      final command = transport.commands.last;
      expect(command.id, clock.Clock_ClockID.REMOVE_CLOCKS.value);
      expect(command.clock.clockIdList.id, [7]);
    },
  );

  test(
    'numeric device finder stop reports are not dropped by enum parsing',
    () async {
      final events = <XiaomiFindWearableRequested>[];
      final subscription = bus.stream
          .where((e) => e is XiaomiFindWearableRequested)
          .cast<XiaomiFindWearableRequested>()
          .listen(events.add);
      addTearDown(subscription.cancel);
      entity.system<XiaomiSyncSystem>()!.onWearPacket(
        pb.WearPacket(
          type: pb.WearPacket_Type.SYSTEM,
          id: 18,
          system: system.System.fromBuffer([0x28, 2]),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(events, hasLength(1));
      expect(events.single.finding, isFalse);
    },
  );
}

final _testKeys = XiaomiAuthKeys(
  encKey: _bytes(List.filled(16, 1)),
  decKey: _bytes(List.filled(16, 2)),
  encNonce: _bytes([3, 4, 5, 6]),
  decNonce: _bytes([7, 8, 9, 10]),
);

class _Cloud extends MiAccountService {
  _Cloud() : super(dio: Dio());
  static final deviceKey = _bytes(List.filled(16, 7));
  static const token = MiAccountToken(
    userId: '10001',
    deviceId: 'phone',
    ssecurity: '',
    serviceToken: '',
    cUserId: '',
    passToken: '',
    psecurity: '',
  );
  final steps = <String>[];
  String? model;

  @override
  Future<Map<String, dynamic>> requestDeviceBinding({
    required MiAccountToken token,
    required String step,
    required Map<String, Object?> data,
    String? locale,
  }) async {
    steps.add(step);
    if (step == 'hello') {
      model = data['model'] as String;
      return {
        'bind_did': 'did',
        'bind_index': 'index',
        'pub_s': base64Encode(List.filled(64, 1)),
        'random_s': base64Encode(List.filled(16, 2)),
        'sign_s': base64Encode(List.filled(64, 3)),
      };
    }
    if (step == 'ecdh') {
      return {
        'device_key': base64Encode(deviceKey),
        'bind_key': 'test-key',
        'oob_code': 123456,
      };
    }
    return {'ret': 1};
  }

  @override
  Future<List<MiCloudDevice>> fetchBoundDevices({
    required MiAccountToken token,
    String userAgent = '',
  }) async => const [
    MiCloudDevice(
      name: 'Band',
      model: 'miwear.watch.m66',
      mac: 'AA:BB:CC:DD:EE:FF',
      authKey: _authKey,
      firmwareVersion: '1.8.124',
      serialNumber: '',
    ),
  ];
}

/// Minimal peripheral with independent command/upload GATT channels.
class _Band implements CharacteristicTransport {
  final incoming = StreamController<Uint8List>.broadcast(sync: true);
  final connections = StreamController<bool>.broadcast(sync: true);
  final receivers = <BleRequiredCharacteristic, void Function(Uint8List)>{};
  final commands = <pb.WearPacket>[];
  final commandEncryption = <bool>[];
  final uploads = <Uint8List>[];
  final chunks = <BleRequiredCharacteristic, BytesBuilder>{};
  final counts = <BleRequiredCharacteristic, int>{};
  final encrypted = <BleRequiredCharacteristic, bool>{};
  late XiaomiAuthKeys? Function() keys;
  int resume = 0;
  int? prepareStatus = 0;
  int? sliceLength = 50;
  common.ErrorCode? massError;
  bool disposed = false;

  @override
  String get deviceId => 'band';
  @override
  String get deviceName => 'Xiaomi Smart Band 8 A1B2';
  @override
  int get maxWriteLength => 40;
  @override
  Stream<Uint8List> get incomingData => incoming.stream;
  @override
  Stream<bool> get connectionState => connections.stream;
  @override
  Future<void> send(Uint8List data) async =>
      throw StateError('Must use GATT characteristic');
  @override
  Future<StreamSubscription<Uint8List>?> subscribeToCharacteristic(
    BleRequiredCharacteristic c,
    void Function(Uint8List) onData,
  ) async {
    receivers[c] = onData;
    return null;
  }

  void notify(BleRequiredCharacteristic c, Uint8List data) {
    if (c == xiaomiBleV1CommandRead) {
      incoming.add(data);
    } else {
      receivers[c]!(data);
    }
  }

  @override
  Future<void> sendToCharacteristic(
    Uint8List data,
    BleRequiredCharacteristic c, {
    bool? withResponse,
  }) async {
    expect(withResponse, isFalse);
    if (c == xiaomiBleV1CommandRead || c == xiaomiBleV1Activity) return;
    final index = data[0] | (data[1] << 8);
    if (index != 0) {
      chunks[c]!.add(data.sublist(2));
      if (index == counts[c]) {
        final payload = chunks.remove(c)!.takeBytes();
        notify(c, _bytes([0, 0, 1, 0]));
        _payload(c, payload, encrypted[c]!);
      }
    } else if (data[2] == 0) {
      counts[c] = data[4] | (data[5] << 8);
      chunks[c] = BytesBuilder();
      encrypted[c] = data[3] == 1;
      scheduleMicrotask(() => notify(c, _bytes([0, 0, 1, 1])));
    } else if (data[2] == 2) {
      scheduleMicrotask(() {
        notify(c, _bytes([0, 0, 3, 0]));
        _payload(c, _bytes(data.sublist(4)), data[3] == 1);
      });
    }
  }

  void _payload(BleRequiredCharacteristic c, Uint8List data, bool encrypted) {
    if (encrypted) {
      final auth = keys()!;
      final nonce = Uint8List(12)..setRange(0, 4, auth.encNonce);
      if (c == xiaomiBleV1CommandWrite) {
        ByteData.sublistView(nonce)
            .setUint32(8, data[0] | (data[1] << 8), Endian.little);
        data = _bytes(data.sublist(2));
      }
      data = aes128CcmDecrypt(auth.encKey, nonce, _bytes([]), data);
    }
    if (c == xiaomiBleV1Upload) {
      uploads.add(data);
      return;
    }
    final command = pb.WearPacket.fromBuffer(data);
    commands.add(command);
    commandEncryption.add(encrypted);
    if (command.type == pb.WearPacket_Type.MASS) {
      final response = mass.PrepareResponse(
        dataId: command.mass.prepareRequest.dataId,
        expectedSliceLength: sliceLength,
        remainedDataLength: resume,
      );
      if (prepareStatus case final status?) {
        final known = common.PrepareStatus.valueOf(status);
        if (known != null) {
          response.prepareStatus = known;
        } else {
          response.mergeFromBuffer([0x10, status]);
        }
      }
      reply(
        pb.WearPacket(
          type: command.type,
          id: command.id,
          errorCode: massError,
          mass: massError == null ? mass.Mass(prepareResponse: response) : null,
        ),
      );
    } else if (command.type == pb.WearPacket_Type.SYSTEM &&
        command.id == system.System_SystemID.GET_ORDERED_APP_LIST.value) {
      reply(
        pb.WearPacket(
          type: command.type,
          id: command.id,
          system: system.System(
            appList: system.App_List(
              list: [
                system.App(id: 'sport', name: 'Sport'),
                system.App(id: 'weather', name: 'Weather'),
              ],
            ),
          ),
        ),
      );
    } else if (command.type == pb.WearPacket_Type.WATCH_FACE &&
        command.id == 4) {
      reply(
        pb.WearPacket(
          type: command.type,
          id: 4,
          watchFace: face.WatchFace(prepareStatus: common.PrepareStatus.READY),
        ),
      );
    } else if (command.type == pb.WearPacket_Type.WATCH_FACE &&
        command.id == 0) {
      reply(
        pb.WearPacket(
          type: command.type,
          id: 0,
          watchFace: face.WatchFace(
            watchFaceList: face.WatchFaceItem_List(list: []),
          ),
        ),
      );
    } else if (command.type == pb.WearPacket_Type.ACCOUNT) {
      final value = switch (command.id) {
        17 => account.Account(
          bindInfoV2: account.BindInfoV2(
            verifyMode: account.VerifyMode.SERVER_PSK,
            oobMode: account.OOBMode.BUTTON_CONFIRM,
            model: 'miwear.watch.m66',
            mac: 'AA:BB:CC:DD:EE:FF',
          ),
        ),
        18 => account.Account(
          pskDeviceVerify: account.BindPsk_DeviceVerify(
            devicePublicKey: List.filled(64, 1),
            deviceSign: List.filled(32, 2),
          ),
        ),
        19 => account.Account(
          pskDeviceConfirm: account.BindPsk_DeviceConfirm(
            deviceRandom: List.filled(16, 8),
            deviceSign: hmacSha256(_Cloud.deviceKey, [
              _bytes(List.filled(16, 8)),
              _bytes(ascii.encode('123456')),
            ]),
            bindSign: [1, 2, 3],
          ),
        ),
        25 => account.Account(errorCode: account.Account_ErrorCode.NO_ERROR),
        26 => _login(command.account.authAppVerify.appRandom),
        27 => account.Account(
          authDeviceConfirm: account.Auth_DeviceConfirm(confirmResult: true),
        ),
        _ => null,
      };
      if (value != null) {
        reply(
          pb.WearPacket(type: command.type, id: command.id, account: value),
        );
      }
    }
  }

  account.Account _login(List<int> appRandom) {
    final watch = _bytes(List.filled(16, 5));
    final block = kdfMiwear(parseAuthKey(_authKey), _bytes(appRandom), watch);
    return account.Account(
      authDeviceVerify: account.Auth_DeviceVerify(
        deviceRandom: watch,
        deviceSign: hmacSha256(_bytes(block.sublist(0, 16)), [
          watch,
          _bytes(appRandom),
        ]),
      ),
    );
  }

  void reply(pb.WearPacket packet) {
    final data = packet.writeToBuffer();
    final count = (data.length + 17) ~/ 18;
    notify(xiaomiBleV1CommandRead, _bytes([0, 0, 0, 2, count, 0]));
    for (var i = 0; i < count; i++) {
      notify(
        xiaomiBleV1CommandRead,
        _bytes([
          i + 1,
          0,
          ...data.sublist(i * 18, ((i + 1) * 18).clamp(0, data.length)),
        ]),
      );
    }
  }

  @override
  Future<void> dispose() async {
    if (disposed) return;
    disposed = true;
    receivers.clear();
    await incoming.close();
    await connections.close();
  }
}
