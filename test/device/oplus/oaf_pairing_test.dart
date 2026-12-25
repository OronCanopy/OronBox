import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/device/core/bluetooth_platform.dart';
import 'package:oronbox/src/device/core/connect_type.dart';
import 'package:oronbox/src/device/oplus/oplus_connector.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/oaf_pairing.pb.dart'
    as pb;
import 'package:oronbox/src/device/oplus/protocol/oaf_pairing.dart';
import 'package:oronbox/src/device/oplus/protocol/oaf_ukey2.dart';
import 'package:pointycastle/export.dart';

import '../../support/oplus_oaf_test_watch.dart';

Uint8List integer(BigInt value) => Uint8List.fromList([
  for (var i = 31; i >= 0; i--) ((value >> (i * 8)) & BigInt.from(255)).toInt(),
]);
List<int> coordinate(BigInt value) {
  final bytes = integer(value);
  return [if (bytes.first >= 128) 0, ...bytes];
}

List<int> hkdf(List<int> key, List<int> salt, List<int> info) => Hmac(
  sha256,
  Hmac(sha256, salt).convert(key).bytes,
).convert([...info, 1]).bytes;

class _Watch {
  final bool reject;
  _Watch({this.reject = false});
  late Uint8List clientInit, serverInit;
  late OafPairCipher cipher;
  late Map<int, pb.KscRecord> records;
  var stage = 0;
  List<int> local = [1, 2, 3, 4, 5, 6];
  final remote = [6, 5, 4, 3, 2, 1];

  Future<Uint8List> exchange(
    int characteristic,
    Uint8List request,
    Duration timeout,
  ) async {
    switch (stage++) {
      case 0:
        expect(characteristic, 1);
        expect(request.sublist(0, 7), [0, 0, 0, 0, 0, 0, 7]);
        return Uint8List.fromList([
          1,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
          30,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
        ]);
      case 1:
        expect(characteristic, 0x1001);
        expect(request.first, 16);
        clientInit = Uint8List.fromList(request.sublist(1));
        final curve = ECDomainParameters('prime256v1');
        final point = (curve.G * BigInt.two)!;
        serverInit = pb.UkeyMessage(
          type: 3,
          data: pb.ServerInit(
            version: 1,
            cipher: 100,
            random: List.filled(32, 1),
            publicKey: pb.PublicKey(
              type: 1,
              ec: pb.EcPublicKey(
                x: coordinate(point.x!.toBigInteger()!),
                y: coordinate(point.y!.toBigInteger()!),
              ),
            ).writeToBuffer(),
          ).writeToBuffer(),
        ).writeToBuffer();
        return Uint8List.fromList([17, ...serverInit]);
      case 2:
        expect(characteristic, 0x1001);
        final finished = request.sublist(17);
        final init = pb.ClientInit.fromBuffer(
          pb.UkeyMessage.fromBuffer(clientInit).data,
        );
        expect(
          init.commitments.single.commitment,
          sha512.convert(finished).bytes,
        );
        final finish = pb.ClientFinished.fromBuffer(
          pb.UkeyMessage.fromBuffer(finished).data,
        );
        final pub = pb.PublicKey.fromBuffer(finish.publicKey).ec;
        final curve = ECDomainParameters('prime256v1');
        BigInt decode(List<int> bytes) => bytes.fold(
          BigInt.zero,
          (value, byte) => value << 8 | BigInt.from(byte),
        );
        final point = curve.curve.createPoint(decode(pub.x), decode(pub.y));
        final shared = sha256
            .convert(integer((point * BigInt.two)!.x!.toBigInteger()!))
            .bytes;
        final next = hkdf(shared, utf8.encode('UKEY2 v1 next'), [
          ...clientInit,
          ...serverInit,
        ]);
        // D2D's fixed salt is SHA-256("D2D").
        final key = hkdf(
          next,
          sha256.convert(utf8.encode('D2D')).bytes,
          utf8.encode('client'),
        );
        cipher = OafPairCipher(key.sublist(0, 16), finish.iv);
        local = cipher.decrypt(request.sublist(1, 17)).sublist(0, 6);
        return cipher.encrypt([
          19,
          0xc0,
          0,
          ...List.filled(6, 0),
          ...remote,
          reject ? 2 : 1,
        ]);
      case 3:
        expect(characteristic, 0x1004);
        final keys = cipher.decrypt(request);
        expect(keys.sublist(0, 2), [12, 0xc0]);
        expect(keys, hasLength(46));
        records = {
          for (var i = 0; i < 2; i++)
            (i == 0 ? 0x8000 : 0x4000): pb.KscRecord(
              ksc: keys.sublist(2 + i * 22, 18 + i * 22),
              alias: keys.sublist(18 + i * 22, 24 + i * 22),
              localDeviceId: local,
              remoteDeviceId: remote,
            ),
        };
        return cipher.encrypt([13, 0, 0, ...List.filled(13, 5)]);
      default:
        throw StateError('Unexpected pairing message');
    }
  }
}

class _PairLink extends Fake implements BluetoothConnection {
  _PairLink(this.watch);
  final _Watch watch;
  final input = StreamController<Uint8List>.broadcast(sync: true);
  final states = StreamController<bool>.broadcast();
  bool disposed = false;
  @override
  Stream<Uint8List> get incomingData => input.stream;
  @override
  Stream<bool> get connectionState => states.stream;
  @override
  ConnectType get connectType => ConnectType.spp;
  @override
  Future<void> send(
    Uint8List data, {
    dynamic characteristic,
    bool withResponse = false,
  }) async {
    final target = switch (watch.stage) {
      0 => 1,
      1 || 2 => 0x1001,
      _ => 0x1004,
    };
    final response = await watch.exchange(
      target,
      data,
      const Duration(seconds: 30),
    );
    input.add(Uint8List.sublistView(response, 0, 5));
    input.add(Uint8List.sublistView(response, 5));
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    await input.close();
    await states.close();
  }
}

class _PairBluetooth extends Fake implements BluetoothPlatform {
  _PairBluetooth(this.pair, this.business);
  final _PairLink pair;
  final OafTestBusinessLink business;
  OafTestBusinessLink? main;
  var calls = 0;
  @override
  Future<BluetoothConnection> connect(
    String address,
    String name,
    BluetoothConnectOptions options,
  ) async {
    expect(options.sppFallbackChannels, isEmpty);
    expect(options.sppRemoveBond, calls == 0);
    if (calls++ == 0) {
      expect(options.sppServiceUuid, '0000aaff-0000-1000-8000-00805f9b34fb');
      return pair;
    }
    if (options.sppSecondary) {
      expect(pair.disposed, true);
      expect(business.disposed, false);
      expect(options.sppServiceUuid, 'a49eaa15-cb06-495c-9f4f-bb80a90cdf00');
      return main = OafTestBusinessLink()..record = business.record;
    }
    expect(options.sppServiceUuid, 'a49ebb15-cb06-495c-9f4f-bb80a90cdf00');
    return business;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(mockOafClock);
  test(
    'UKEY2 commitment, device agreement and KSC exchange complete one attempt',
    () async {
      final watch = _Watch();
      final pair = _PairLink(watch),
          business = OafTestBusinessLink(workMode: 1);
      final bluetooth = _PairBluetooth(pair, business);
      pb.KscRecord? saved;
      final session = await OPlusConnector(bluetooth).connect(
        address: business.deviceId,
        name: 'Fixture',
        connectType: ConnectType.spp,
        device: null,
        removeBond: true,
        checkActive: () {},
        onConnection: (_) {},
        savePairing: (record) async {
          saved = record;
          business.record = record;
        },
      );
      expect(pair.disposed, true);
      expect(saved!.writeToBuffer(), watch.records[0x8000]!.writeToBuffer());
      await session.dispose();
      expect(business.disposed, true);
      expect(bluetooth.main!.disposed, true);
      final rejected = _Watch(reject: true);
      await expectLater(
        OafPairing(
          localDeviceId: rejected.local,
          exchange: rejected.exchange,
        ).pair(phoneName: 'OronBox'),
        throwsFormatException,
      );
      expect(rejected.stage, 3);
    },
  );
}
