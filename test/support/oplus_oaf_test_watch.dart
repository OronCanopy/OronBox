import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/device/core/ble_requirement.dart';
import 'package:oronbox/src/device/core/bluetooth_platform.dart';
import 'package:oronbox/src/device/core/connect_type.dart';
import 'package:oronbox/src/device/oplus/oplus_session_transport.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/device_management.pb.dart'
    as dm;
import 'package:oronbox/src/device/oplus/protocol/generated/oaf_pairing.pb.dart'
    as pb;
import 'package:oronbox/src/device/oplus/protocol/oaf_afp.dart';
import 'package:oronbox/src/device/oplus/protocol/oaf_authentication.dart';
import 'package:oronbox/src/device/oplus/protocol/oaf_service_protocol.dart';

void mockOafClock() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('org.oroncanopy.oronbox/system_info'),
        (call) async => switch (call.method) {
          'elapsedRealtime' => 12345678,
          'deviceIdentity' => {'model': 'TestHost', 'manufacturer': 'Vendor'},
          _ => throw MissingPluginException(),
        },
      );
}

class OafTestBusinessLink extends Fake implements BluetoothConnection {
  late final incoming = StreamController<Uint8List>.broadcast(
    sync: true,
    onListen: () => scheduleMicrotask(_offer),
  );
  final states = StreamController<bool>.broadcast();
  late final frames = OafRfcommFrames(
    lengthBytes: bearer == ConnectType.ble ? 1 : 2,
  );
  late final afp = OafAfp(
    maxPayloadLength: bearer == ConnectType.ble ? 235 : 980,
  );
  final ConnectType bearer;
  void Function(Uint8List)? notification;
  late OafSessionCipher cipher;
  pb.KscRecord record = pb.KscRecord(
    localDeviceId: [1, 2, 3, 4, 5, 6],
    remoteDeviceId: [6, 5, 4, 3, 2, 1],
    alias: List.filled(6, 2),
    ksc: List.filled(16, 3),
  );
  var stage = 0, session = 0;
  int sentBytes = 0, receivedBytes = 0;
  bool disposed = false;
  final bool crossedOpen;
  final bool badProof;
  final int workMode;
  final commands = <int>[];
  final bool subscribeFailure;
  OafTestBusinessLink({
    this.crossedOpen = false,
    this.badProof = false,
    this.workMode = 4,
    this.bearer = ConnectType.spp,
    this.subscribeFailure = false,
  });
  @override
  String get deviceId => '01:23:45:67:89:AB';
  @override
  String get deviceName => 'Fixture';
  @override
  ConnectType get connectType => bearer;
  @override
  int? get maxWriteLength => 20;
  @override
  Future<void> subscribe({
    BleRequiredCharacteristic? characteristic,
    void Function(Uint8List)? onData,
  }) async {
    expect(
      characteristic?.characteristicUuid,
      OPlusSession.readCharacteristic.characteristicUuid,
    );
    if (subscribeFailure) throw StateError('Fixture notification failure');
    notification = onData;
    stage = -1;
    reply([3, 3, 3, ...utf8.encode(_peer)]);
  }

  static const _peer = '00000000-0000-4000-8000-000000000000';

  void _offer() {
    if (disposed) return;
    // Captured Offer layout with synthetic device information.
    reply([
      1,
      0,
      0,
      ...utf8.encode(_peer),
      16,
      13,
      ...[1, 0, 0, 80, 0, 3, 0, 60, 4, 39, 16, 2, 3, 212, 5, 0, 10],
      ...[
        11,
        2,
        13,
        0,
        10,
        7,
        12,
        bearer == ConnectType.spp ? 0 : OafServiceProtocol.profiles.length + 1,
      ],
      ...[8, 7, ...utf8.encode('Fixture')],
      ...[7, 4, ...utf8.encode('Test')],
      ...[6, 4, ...utf8.encode('Node')],
      ...[14, 0, 1, 2, 3, 4, 5],
      if (bearer == ConnectType.spp) ...[0, 0, 0, 0],
    ]);
  }

  @override
  Stream<Uint8List> get incomingData => incoming.stream;
  @override
  Stream<bool> get connectionState => states.stream;

  void reply(List<int> payload) {
    final frame = frames.encode(payload);
    sentBytes += frame.length;
    // Exercise stream boundaries independently of RFCOMM packet boundaries.
    final deliver = bearer == ConnectType.ble ? notification! : incoming.add;
    deliver(Uint8List.sublistView(frame, 0, 1));
    deliver(Uint8List.sublistView(frame, 1));
  }

  void serviceReply(int sid, List<int> payload) {
    for (final frame in afp.encode(sid, payload)) {
      reply(frame);
    }
  }

  @override
  Future<void> send(
    Uint8List data, {
    dynamic characteristic,
    bool withResponse = false,
  }) async {
    receivedBytes += data.length;
    frames.add(data);
    if (bearer == ConnectType.ble) {
      expect(
        characteristic?.characteristicUuid,
        OPlusSession.writeCharacteristic.characteristicUuid,
      );
      expect(withResponse, true);
    }
    final packet = frames.take();
    if (packet == null) return;
    if (stage == -1) {
      stage = 0;
      expect(packet, [4, 3, 3, 3]);
      _offer();
      return;
    }
    final decoded = stage >= 3 ? afp.decode(packet) : null;
    if (decoded?.acknowledgment case final ack?) reply(ack);
    if (stage >= 3 && (decoded == null || decoded.payload.isEmpty)) return;
    switch (stage++) {
      case 0:
        expect(packet.take(3), [2, 0, 1]);
        expect(packet.skip(39), [
          0,
          bearer == ConnectType.ble ? 8 : 6,
          if (bearer == ConnectType.ble) ...[1, 0, 0, 30, 0, 2, 0, 235],
          6,
          8,
          ...utf8.encode('TestHost'),
          7,
          6,
          ...utf8.encode('Vendor'),
          8,
          7,
          ...utf8.encode('OronBox'),
          10,
          8,
          12,
          OafServiceProtocol.profiles.length,
          13,
          0,
        ]);
      case 1:
        expect(packet, hasLength(38));
        // The peer identifies the phone by the local ID saved during pairing.
        expect(packet.sublist(26, 32), record.localDeviceId);
        expect(packet.sublist(32, 38), record.alias);
        final challenge = packet.sublist(2, 10);
        final time = ByteData.sublistView(packet, 10, 18).getUint64(0);
        expect(time, 12345);
        final serverChallenge = List.filled(8, 7);
        final serverTime = ByteData(8)..setUint64(0, 123, Endian.little);
        final response = Uint8List.fromList([
          17,
          1,
          0,
          ...serverChallenge,
          ...oafNumber(123, 8),
          ...Hmac(sha512, record.ksc)
              .convert([
                ...challenge,
                ...serverChallenge,
                ...serverTime.buffer.asUint8List(),
              ])
              .bytes
              .take(8),
        ]);
        final auth = OafAuthentication(
          deviceId: record.localDeviceId,
          alias: record.alias,
          ksc: record.ksc,
          elapsedSeconds: time,
          challenge: challenge,
        );
        expect(auth.request(), packet);
        auth.confirm(response);
        cipher = auth.cipher;
        if (badProof) response[26] ^= 1;
        reply(response);
      case 2:
        expect(packet.first, 18);
        if (bearer == ConnectType.ble) {
          stage = 4;
          return;
        }
        final query = [
          1,
          2,
          0,
          0,
          0,
          0,
          58,
          for (var i = 0; i < 57; i++)
            ...oafText('fixture.$i'.padRight(i < 40 ? 18 : 17, 'x')),
          ...oafText(OafServiceProtocol.profile),
        ];
        final fragments = afp.encode(2, query).toList();
        expect(fragments.map((frame) => frame.length), [982, 114]);
        for (final frame in fragments) {
          reply(frame);
        }
      case 3:
        final message = decoded!;
        expect(message.session, 2);
        expect(message.payload.take(2), [2, 2]);
        expect(
          utf8.decode(message.payload, allowMalformed: true),
          contains('wear:devicemanager;'),
        );
      case 4:
        final message = decoded!;
        expect(message.session, 2);
        expect(message.payload.take(2), [1, 3]);
        serviceReply(2, [
          2,
          3,
          0,
          0,
          0,
          0,
          0,
          1,
          ...oafText(''),
          ...oafText(''),
          ...oafNumber(crossedOpen ? 3 : 1),
          for (final key in [
            1,
            if (crossedOpen) ...[13, 3],
          ]) ...[
            ...oafNumber(key == 1 ? 9 : key),
            ...oafText(OafServiceProtocol.profiles[key]!),
            ...oafNumber(bearer == ConnectType.spp ? 0 : 0x100),
            key == 3 ? 1 : 0,
            ...oafNumber(10),
          ],
        ]);
      case 5:
        final message = decoded!;
        expect(message.session, 1);
        final reader = OafReader(message.payload);
        expect(reader.number(), 1);
        expect(reader.number(2), 9);
        expect(reader.number(2), 1);
        expect(reader.text(), OafServiceProtocol.profile);
        expect(reader.number(2), 1);
        session = reader.number(2);
        serviceReply(2, [
          1,
          3,
          0,
          0,
          0,
          0,
          1,
          ...oafText(OafServiceProtocol.profile),
        ]);
      case 6:
        final message = decoded!;
        expect(message.session, 2);
        expect(message.payload.first, 2);
        if (bearer == ConnectType.spp) {
          serviceReply(1, [8, 0, 0, 0, 0, 1, 0, 6]);
        }
        if (crossedOpen) _peerOpen(1, 9, [17]);
        _accept(1, 9, session);
      default:
        final message = decoded!;
        if (crossedOpen && message.session == 1) {
          final r = OafReader(message.payload);
          final type = r.number();
          final remote = r.number(2);
          final service = r.number(2);
          expect(r.text(), OafServiceProtocol.profiles[service]);
          if (type == 2) {
            expect(
              service,
              3,
              reason: 'A crossed consumer OPEN must not be accepted',
            );
            expect(r.number(), 0);
            expect(r.number(2), 2);
            expect([r.number(2), r.number(2)], [19, 20]);
          } else if (service == 13) {
            expect(r.number(2), 1);
            _peerOpen(service, remote, [18]);
            launcherSession = r.number(2);
            _accept(service, remote, launcherSession);
          } else {
            expect(service, 3);
            _peerOpen(service, remote, [19, 20]);
          }
          return;
        }
        if (crossedOpen && message.session != session) {
          expect(message.payload, [0, 7]);
          businessSessions.add(message.session);
          return;
        }
        expect(message.session, session);
        final encrypted = message.payload.first == 4;
        final plain = encrypted
            ? cipher.decrypt(message.payload.sublist(1))
            : message.payload.sublist(1);
        expect(
          message.payload.first,
          bearer == ConnectType.ble || plain.first == 99 ? 4 : 0,
        );
        if (plain.first == 132) {
          expect(
            dm.PhoneDisplay.fromBuffer(plain.sublist(1)).width,
            greaterThan(0),
          );
          return;
        }
        if (plain.first == 35) {
          expect(plain, [35, 16, 1, 32, 1, 40, 1]);
          serviceReply(session, [0, 132]);
          serviceReply(session, [0, 154]);
        }
        commands.add(plain.first);
        final payload = switch (plain.first) {
          35 => dm.WatchModeInfo(
            workMode: workMode,
            requestSeq: 1,
            replaySeq: 1,
            phoneMac: [0xfe, 1, 2, 3, 4, 5],
          ).writeToBuffer(),
          7 => dm.ConnectDeviceInfo(
            model: 'fixture-model',
            name: 'Fixture',
            deviceBtMac: deviceId,
          ).writeToBuffer(),
          99 => dm.BindKey(secretBindKey: 'fixture-proof').writeToBuffer(),
          8 => dm.BatteryInfo(percent: 42, deviceMac: deviceId).writeToBuffer(),
          20 => dm.AboutWatch(storageSize: '4 GB').writeToBuffer(),
          _ => throw StateError('Unexpected DM command'),
        };
        final response = [plain.first, ...payload];
        serviceReply(
          session,
          encrypted ? [4, ...cipher.encrypt(response)] : [0, ...response],
        );
    }
  }

  int launcherSession = -1;
  final businessSessions = <int>[];

  void _peerOpen(int service, int remote, List<int> ids) {
    serviceReply(1, [
      1,
      ...oafNumber(service),
      ...oafNumber(remote),
      ...oafText(OafServiceProtocol.profiles[service]!),
      ...oafNumber(ids.length),
      for (final id in ids) ...oafNumber(id),
      for (var i = 0; i < ids.length; i++)
        ...oafNumber(service == 3 ? 100 + i : 1),
      for (final _ in ids) ...[4, 2, 0],
      0,
    ]);
  }

  void _accept(int service, int remote, int sid) {
    serviceReply(1, [
      2,
      ...oafNumber(service),
      ...oafNumber(remote),
      ...oafText(OafServiceProtocol.profiles[service]!),
      0,
      0,
      1,
      ...oafNumber(sid),
      if (bearer == ConnectType.spp) 0,
    ]);
  }

  void notifyWorkMode(int mode) {
    serviceReply(session, [
      0,
      35,
      ...dm.WatchModeInfo(workMode: mode, replaySeq: 2).writeToBuffer(),
    ]);
  }

  @override
  Future<void> dispose() async {
    if (disposed) return;
    disposed = true;
    await incoming.close();
    await states.close();
  }
}
