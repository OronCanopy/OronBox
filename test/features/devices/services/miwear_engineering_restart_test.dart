import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/services/ble_gatt_driver.dart';
import 'package:oronbox/src/device/core/bluetooth_platform.dart';
import 'package:oronbox/src/device/xiaomi/engineering/miwear_engineering_system.dart';
import 'package:oronbox/src/device/xiaomi/protocol/generated/wear.pb.dart';
import 'package:oronbox/src/device/xiaomi/protocol/packet/l1_packet.dart';
import 'package:oronbox/src/device/xiaomi/protocol/packet/l1cmd_packet.dart';
import 'package:oronbox/src/device/xiaomi/protocol/packet/l2_packet.dart';
import 'package:oronbox/src/features/devices/services/miwear_engineering_restart.dart';

class _Connection implements BluetoothConnection {
  void Function(Uint8List)? receive;
  final commands = <WearPacket>[];
  final sent = Completer<L1Packet>();
  bool disposed = false;
  bool reject = false;
  @override
  String get deviceId => 'device';
  @override
  String get deviceName => 'Vela device';
  @override
  ConnectType get connectType => ConnectType.ble;
  @override
  int get maxWriteLength => 247;
  @override
  Stream<Uint8List> get incomingData => const Stream.empty();
  @override
  Stream<bool> get connectionState => const Stream.empty();
  @override
  bool supportsCharacteristic(BleRequiredCharacteristic characteristic) => true;
  @override
  Future<void> subscribe({
    BleRequiredCharacteristic? characteristic,
    void Function(Uint8List)? onData,
  }) async {
    receive = onData;
  }

  void reply(L1Packet packet) =>
      scheduleMicrotask(() => receive?.call(packet.toBytes()));
  @override
  Future<void> send(
    Uint8List data, {
    BleRequiredCharacteristic? characteristic,
    bool withResponse = false,
  }) async {
    if (reject) throw StateError('write failed');
    final packet = L1Packet.fromBytes(data);
    if (packet.pktType == L1DataType.cmd) {
      reply(
        L1Packet(
          pktType: L1DataType.cmd,
          frx: false,
          seq: 0,
          payload: L1CmdBuilder()
              .cmd(CmdCode.cmdL1startRsp)
              .version(1, 0, 0)
              .mps(247)
              .txWin(32)
              .sendTimeout(10000)
              .build()
              .toPayloadBytes(),
        ),
      );
    } else if (packet.pktType == L1DataType.data) {
      final l2 = L2Packet.fromBytes(packet.payload);
      expect(l2.opcode, L2OpCode.write);
      commands.add(l2.toWearPacket());
      if (!sent.isCompleted) sent.complete(packet);
    }
  }

  @override
  Future<void> unsubscribe({BleRequiredCharacteristic? characteristic}) async {}
  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

class _Platform implements BluetoothPlatform {
  final connection = _Connection();
  Completer<BluetoothConnection>? pending;
  BluetoothConnectOptions? options;
  @override
  Future<BluetoothConnection> connect(
    String address,
    String name,
    BluetoothConnectOptions options,
  ) async {
    this.options = options;
    return pending == null ? connection : pending!.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('unbound restart sends only plaintext ENG and waits for transport confirmation', () async {
    final platform = _Platform();
    final restart = MiWearEngineeringRestart(platform);
    var complete = false;
    final running = restart
        .run('device', 'Vela device', (_) {})
        .then((_) => complete = true);
    final sent = await platform.connection.sent.future;
    expect(complete, isFalse);
    expect(platform.options!.connectType, ConnectType.ble);
    expect(platform.options!.bleAttemptPair, isFalse);
    final command = platform.connection.commands.single;
    expect(command.type, WearPacket_Type.FACTORY);
    expect(command.id, 0);
    expect(command.factory.mode.value, 2);
    platform.connection.reply(
      L1Packet(
        pktType: L1DataType.ack,
        frx: false,
        seq: sent.seq,
        payload: Uint8List(0),
      ),
    );
    await running;
    expect(platform.connection.disposed, isTrue);
  });

  test(
    'cancel while connecting disposes a connection that arrives later',
    () async {
      final platform = _Platform()..pending = Completer<BluetoothConnection>();
      final restart = MiWearEngineeringRestart(platform);
      final running = restart.run('device', 'Vela device', (_) {});
      final expectation = expectLater(
        running,
        throwsA(
          isA<MiWearEngineeringException>().having(
            (e) => e.code,
            'code',
            'cancelled',
          ),
        ),
      );
      restart.cancel();
      await expectation;
      platform.pending!.complete(platform.connection);
      await Future<void>.delayed(Duration.zero);
      expect(platform.connection.disposed, isTrue);
      expect(platform.connection.commands, isEmpty);
    },
  );

  test('cancel after sending cleans up without pretending the request was confirmed', () async {
    final platform = _Platform();
    final restart = MiWearEngineeringRestart(platform);
    final running = restart.run('device', 'Vela device', (_) {});
    final expectation = expectLater(
      running,
      throwsA(isA<MiWearEngineeringException>()),
    );
    await platform.connection.sent.future;
    restart.cancel();
    await expectation;
    expect(platform.connection.disposed, isTrue);
  });
}
