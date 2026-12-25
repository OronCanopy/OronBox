import 'package:image/image.dart' as image;
import 'package:oronbox/src/device/oplus/systems/oplus_screenshot_system.dart';
import 'package:oronbox/src/device/oplus/systems/oplus_settings_system.dart';

import 'dart:async';
import 'dart:convert';

import 'package:pointycastle/export.dart' as pc;
import 'package:oronbox/src/device/oplus/protocol/oplus_notification_cipher.dart';

import 'package:fixnum/fixnum.dart';

import 'package:oronbox/src/device/oplus/protocol/oaf_file_transfer.dart';

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/device/core/entity.dart';
import 'package:oronbox/src/device/core/phone_notification.dart';
import 'package:oronbox/src/device/oplus/systems/oplus_find_device_system.dart';
import 'package:oronbox/src/device/oplus/systems/oplus_notification_system.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/notification.pb.dart'
    as ntf;
import 'package:oronbox/src/device/oplus/protocol/generated/device_management.pb.dart'
    as dm;
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/device/oplus/oplus_session_transport.dart';
import 'package:oronbox/src/device/oplus/systems/oplus_info_system.dart';
import 'package:oronbox/src/device/oplus/systems/oplus_music_system.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/recorder.pb.dart'
    as recording;
import 'package:oronbox/src/device/oplus/systems/oplus_recording_system.dart';
import 'package:oronbox/src/device/oplus/protocol/oaf_file_receiver.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/music.pb.dart'
    as music;
import 'package:oronbox/src/device/oplus/systems/oplus_request_system.dart';
import 'package:oronbox/src/device/oplus/systems/oplus_weather_system.dart';
import 'package:oronbox/src/features/devices/models/xiaomi_device_features.dart';

class _Session extends Fake implements OPlusSession {
  final cipher = OPlusNotificationCipher();
  Uint8List? notificationSecret;
  bool rejectVerification = false;
  final received = StreamController<OPlusMessage>.broadcast();
  final sent = <OPlusMessage>[];
  final openedServices = <int>[];
  @override
  Stream<OPlusMessage> get messages => received.stream;
  @override
  bool supportsService(int service) =>
      service == 1 ||
      service == 2 ||
      service == 43 ||
      service == 143 ||
      service == 8 ||
      service == 9 ||
      service == 10;
  final centers = {
    47: dm.SettingsCenter(
      data: [
        dm.SettingsItem(id: 5, name: 'fixed', state: 1),
        dm.SettingsItem(id: 7, name: 'edit', state: 1),
      ],
    ),
    74: dm.SettingsCenter(
      data: [
        dm.SettingsItem(id: 0, name: 'fixed', state: 1),
        dm.SettingsItem(id: 25, name: 'fixed2', state: 1),
        dm.SettingsItem(id: 26, name: 'edit', state: 1),
      ],
    ),
  };
  bool musicControlEnabled = false;
  final songs = [
    music.MusicFileInfo(musicName: 'one.mp3', musicTitle: 'One'),
    music.MusicFileInfo(musicName: 'two.mp3', musicTitle: 'Two'),
  ];
  final incomingFiles = StreamController<(int, Uint8List)>.broadcast();
  final progress = <int>[];
  var recordBytes = Uint8List.fromList([4, 5, 6]);
  late final receiver = OafFileReceiver(
    packets: incomingFiles.stream,
    channels: () => 2,
    write: (port, data) async {
      final m = jsonDecode(utf8.decode(data)) as Map<String, dynamic>;
      if (m['msgId'] == 'filetransfer-setup-rsp') {
        if (m['fileName'].toString().endsWith('.jpeg')) {
          expect(m['flowControlFlag'], -1);
          expect(m['maxWindowSize'], 0);
        }
        for (var pos = 0; pos < recordBytes.length; pos += 978) {
          incomingFiles.add((
            101,
            Uint8List.fromList([1, ...recordBytes.skip(pos).take(978)]),
          ));
        }
      } else if (m['msgId'] == 'filetransfer-receive-progress') {
        progress.add(m['progress'] as int);
      }
      if (m['msgId'] == 'filetransfer-complete-req') {
        incomingFiles.add((
          100,
          Uint8List.fromList(
            utf8.encode(
              jsonEncode({
                'msgId': 'filetransfer-complete-rsp',
                'transId': 8,
                'result': 0,
              }),
            ),
          ),
        ));
      }
    },
  );
  @override
  OafFileReceiver get fileReceiver => receiver;
  final uploaded = <String, Uint8List>{};
  @override
  Future<OafFileSender> fileSender(int service) async {
    expect(service, 108);
    final control = StreamController<Uint8List>.broadcast();
    late Map<String, dynamic> setup;
    final bytes = BytesBuilder();
    void reply(Map<String, dynamic> value) => control.add(
      Uint8List.fromList(
        utf8.encode(jsonEncode({'transId': setup['transId'], ...value})),
      ),
    );
    return OafFileSender(
      container: 108,
      peer: 6,
      channels: 2,
      controlPackets: control.stream,
      write: (channel, data) async {
        if (channel == 100) {
          final command = jsonDecode(utf8.decode(data)) as Map<String, dynamic>;
          if (command['msgId'] == 'filetransfer-setup-req') {
            setup = command;
            expect(setup['fileInfo'], 'media');
            reply({
              'msgId': 'filetransfer-setup-rsp',
              'result': 0,
              'flowControlFlag': 2,
              'maxWindowSize': 4096,
            });
          } else if (command['msgId'] == 'filetransfer-complete-rsp') {
            uploaded[setup['fileName']] = bytes.toBytes();
            unawaited(control.close());
          }
        } else {
          expect(data.first, 1);
          bytes.add(data.sublist(1));
          if (bytes.length == setup['fileSize']) {
            reply({'msgId': 'filetransfer-complete-req', 'fileName': ''});
          }
        }
      },
    );
  }

  @override
  Future<void> openService(int service) async => openedServices.add(service);
  @override
  Future<void> sendMessage(OPlusMessage message) async {
    sent.add(message);
    if (message.service == 1) {
      if (centers.containsKey(message.command)) {
        received.add((
          service: 1,
          command: message.command,
          payload: centers[message.command]!.writeToBuffer(),
        ));
      } else if (message.command == 48 || message.command == 75) {
        centers[message.command - 1] = dm.SettingsCenter.fromBuffer(
          message.payload,
        );
        received.add((
          service: 1,
          command: message.command,
          payload: dm.CommonError(errorCode: 100000).writeToBuffer(),
        ));
      }
    }
    if (message.service == 8 && message.command == 16) {
      final request = music.DeviceMusicControlConfig.fromBuffer(
        message.payload,
      );
      if (request.type == 1) musicControlEnabled = request.showControlView;
      received.add((
        service: 8,
        command: 16,
        payload: music.DeviceMusicControlConfig(
          type: request.type,
          showControlView: musicControlEnabled,
        ).writeToBuffer(),
      ));
    }
    if (message.service == 26 && message.command == 3) {
      received.add((
        service: 26,
        command: 1,
        payload: Uint8List.fromList([
          0x12,
          0x11,
          ...utf8.encode('watch_screen_shot'),
        ]),
      ));
    }
    if (message.service == 2 && message.command == 210) {
      final request = ntf.Negotiate.fromBuffer(message.payload);
      notificationSecret = cipher.agree(Uint8List.fromList(request.pubKey));
      received.add((
        service: 2,
        command: message.command,
        payload: ntf.Negotiate(
          uuid: request.uuid,
          pubKey: cipher.publicKey,
          mode: message.command == 210 && rejectVerification ? 0 : 1,
        ).writeToBuffer(),
      ));
    }
    if (message.service == 43) {
      if (message.command == 1) {
        final request = recording.RecordListRequest.fromBuffer(message.payload);
        expect(request.pageNo, 1);
        received.add((
          service: 43,
          command: 1,
          payload: recording.RecordListResponse(
            code: 0,
            totalSize: 1,
            recordInfoList: [
              recording.RecordInfo(
                fileId: Int64(15),
                fileName: 'memo.opus',
                fileSize: 3,
              ),
            ],
          ).writeToBuffer(),
        ));
      } else if (message.command == 2) {
        expect(
          recording.RecordTransferRequest.fromBuffer(message.payload).fileId,
          Int64(15),
        );
        received.add((
          service: 43,
          command: 2,
          payload: recording.RecordResponse(code: 0).writeToBuffer(),
        ));
        incomingFiles.add((
          100,
          Uint8List.fromList(
            utf8.encode(
              jsonEncode({
                'msgId': 'filetransfer-setup-req',
                'transId': 8,
                'fileName': 'memo.opus',
                'fileSize': 3,
                'channelId': '101',
              }),
            ),
          ),
        ));
      }
    }
    if (message.service == 26) {
      expect(message.command, 3);
      expect(message.payload, isEmpty);
      incomingFiles.add((
        100,
        Uint8List.fromList(
          utf8.encode(
            jsonEncode({
              'msgId': 'filetransfer-setup-req',
              'transId': 8,
              'fileName': 'watch_screen_shot_fixture.jpeg',
              'fileInfo': 'watch_screen_shot',
              'fileSize': recordBytes.length,
              'channelId': '101',
            }),
          ),
        ),
      ));
    }
    if (message.service == 8) {
      void reply(Uint8List bytes) =>
          received.add((service: 8, command: message.command, payload: bytes));
      switch (message.command) {
        case 10:
          reply(music.MusicTransErrorCode(errorCode: 100000).writeToBuffer());
        case 11:
          final p = music.SyncMusicFiles.fromBuffer(message.payload);
          if (p.dataIndex == 1) songs.clear();
          songs.addAll(p.musicFiles);
        case 13:
          final total = songs.isEmpty ? 1 : songs.length;
          for (var i = total; i >= 1; i--) {
            reply(
              music.RspMusicFiles(
                packTotal: total,
                dataIndex: i,
                musicFiles: songs.isEmpty ? [] : [songs[i - 1]],
              ).writeToBuffer(),
            );
          }
        case 12:
          final p = music.DelMusicFiles.fromBuffer(message.payload);
          songs.removeWhere(
            (s) => p.musicFiles.any((d) => d.musicName == s.musicName),
          );
      }
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'settings preserve complete tables and fixed entries and verify writes',
    () async {
      final session = _Session();
      final bus = DeviceEventBus();
      final entity = DeviceEntity(
        id: 'watch',
        kind: 'oplus',
        eventBus: bus,
        transport: session,
      );
      final requests = OPlusRequestSystem(() async => session);
      final settings = OPlusSettingsSystem();
      entity.registerSystem(requests);
      entity.registerSystem(settings);
      final result = await settings.setCenter(
        quick: false,
        items: [(id: 7, state: 0), (id: 5, state: 1)],
      );
      expect(result.data.map((i) => i.name), ['edit', 'fixed']);
      final writes = session.sent.where((m) => m.command == 48).length;
      await expectLater(
        settings.setCenter(
          quick: false,
          items: [(id: 7, state: 0), (id: 5, state: 0)],
        ),
        throwsArgumentError,
      );
      expect(session.sent.where((m) => m.command == 48).length, writes);
      expect((await settings.readCenter(quick: true)).data.length, 3);
      expect(await settings.musicControl(), false);
      expect(await settings.musicControl(true), true);
      await requests.dispose();
      await session.received.close();
      bus.dispose();
    },
  );

  test(
    'weather rejects foreign provider IDs before writing a city table',
    () async {
      final session = _Session();
      final system = OPlusWeatherSystem(() async => session);
      final bus = DeviceEventBus();
      final entity = DeviceEntity(
        id: 'weather',
        kind: 'oplus',
        transport: session,
        eventBus: bus,
      );
      entity.registerSystem(system);
      try {
        await expectLater(
          system.sync(
            const DeviceWeatherData(
              locationKey: 'weathercn:101041300',
              cityName: '万州区',
              locationName: '万州区',
              publishedAt: '2026-12-19T00:00:00Z',
              conditionCode: 0,
              temperature: 0,
              humidity: 0,
              windSpeedBeaufort: 0,
              windDirection: 0,
              uvIndex: 0,
              aqi: null,
              pressureHpa: 1000,
              daily: [],
              hourly: [],
              source: WeatherSource.xiaomi,
            ),
          ),
          throwsFormatException,
        );
        expect(session.sent, isEmpty);
      } finally {
        await system.dispose();
        await session.received.close();
        bus.dispose();
      }
    },
  );

  test(
    'screenshot requests the capture service and preserves JPEG bytes',
    () async {
      final jpeg = Uint8List.fromList(
        image.encodeJpg(image.Image(width: 2, height: 2)),
      );
      final received = Uint8List(38141)
        ..setAll(0, jpeg)
        ..[0] = jpeg[0]
        ..[1] = jpeg[1]
        ..[2] = jpeg[2];
      final session = _Session()..recordBytes = received;
      final bus = DeviceEventBus();
      final entity = DeviceEntity(
        id: 'screenshot',
        kind: 'oplus',
        transport: session,
        eventBus: bus,
      );
      final screenshots = OPlusScreenshotSystem(() async => session);
      entity.registerSystem(screenshots);
      try {
        final screenshot = await screenshots.capture();
        expect(session.openedServices, [26, 103]);
        expect(session.progress, [
          4890,
          9780,
          14670,
          19560,
          24450,
          29340,
          34230,
          38141,
        ]);
        expect(screenshot, orderedEquals(received));
        expect(screenshot.take(3), [0xff, 0xd8, 0xff]);
      } finally {
        await screenshots.dispose();
        await session.incomingFiles.close();
        await session.received.close();
        bus.dispose();
      }
    },
  );

  test('notification withdrawal uses the same identity and watch stop resets finder', () async {
    final session = _Session();
    final bus = DeviceEventBus();
    final entity = DeviceEntity(
      id: 'test',
      kind: 'oplus',
      transport: session,
      eventBus: bus,
    );
    final notification = OPlusNotificationSystem(() async => session);
    final finder = OPlusFindDeviceSystem();
    final requests = OPlusRequestSystem(() async => session);
    entity.registerSystem(requests);
    entity.registerSystem(notification);
    entity.registerSystem(finder);
    final item = PhoneNotification(
      key: 'key',
      package: 'test.app',
      appName: 'Test',
      title: 'Title',
      body: 'Body',
      timestamp: DateTime.utc(2026, 12, 18),
    );
    expect(await notification.send(item, removed: false), true);
    expect(await notification.send(item, removed: true), true);
    final posted = ntf.ParsedNotificationProto.fromBuffer(
      session.sent[0].payload,
    );
    final removed = ntf.DismissNotificationProto.fromBuffer(
      session.sent[1].payload,
    ).ntfs.single;
    expect(
      (posted.id, posted.key, posted.packageName),
      (removed.id, removed.key, removed.pkgName),
    );
    expect(posted.style.standardStyle.body, 'Body');
    final verified = PhoneNotification(
      key: 'otp',
      package: 'sms',
      appName: 'SMS',
      title: 'Code',
      body: 'Your code',
      timestamp: DateTime.utc(2026),
      verificationCode: '123456',
    );
    await notification.send(verified, removed: false);
    final encrypted = ntf.ParsedNotificationProto.fromBuffer(
      session.sent.last.payload,
    ).style.verifyCode;
    expect(encrypted.verifyCode, '');
    expect(encrypted.uuidKey, isNotEmpty);
    final raw = Uint8List.fromList(encrypted.verifyCodeEncode);
    final aes = pc.CTRStreamCipher(pc.AESEngine())
      ..init(
        false,
        pc.ParametersWithIV(
          pc.KeyParameter(session.notificationSecret!.sublist(0, 16)),
          raw.sublist(0, 16),
        ),
      );
    expect(utf8.decode(aes.process(raw.sublist(16))), '123456');
    final events = <bool>[];
    final sub = bus.stream
        .where((e) => e is FindWearableUpdated)
        .listen((e) => events.add((e as FindWearableUpdated).finding));
    await finder.setFinding(true);
    expect(session.sent.last.command, 40);
    session.received.add((service: 1, command: 40, payload: Uint8List(0)));
    await pumpEventQueue();
    expect(events, [true, false]);
    await finder.setFinding(false);
    expect(session.sent.last.payload, isEmpty);
    final phone = <bool>[];
    final phoneSub = bus.stream.where((e) => e is FindPhoneRequested).listen((
      e,
    ) {
      if ((e as FindPhoneRequested).finding) expect(e.oneShot, true);
      phone.add(e.finding);
    });
    session.received.add((service: 1, command: 15, payload: Uint8List(4)));
    await pumpEventQueue();
    expect(phone, [true]);
    expect(
      (session.sent.last.command, session.sent.last.payload.length),
      (52, 0),
    );
    await finder.setFindingPhone(false);
    await pumpEventQueue();
    expect(phone, [true, false]);
    expect(session.sent.last.payload, [8, 1]);
    await phoneSub.cancel();
    final fallback = OPlusNotificationSystem(() async => session);
    entity.registerSystem(fallback);
    session.rejectVerification = true;
    await fallback.send(verified, removed: false);
    final plain = ntf.ParsedNotificationProto.fromBuffer(
      session.sent.last.payload,
    ).style.verifyCode;
    expect(plain.verifyCode, '123456');
    expect(plain.hasUuidKey(), false);
    await fallback.dispose();
    await finder.dispose();
    await notification.dispose();
    await requests.dispose();
    await sub.cancel();
    await session.received.close();
    bus.dispose();
  });
  test(
    'music aggregates numbered pages and keeps OPlus playlists unsupported',
    () async {
      final session = _Session();
      final system = OPlusMusicSystem(() async => session);
      final library = await system.load();
      expect(library.songs.map((s) => s.name), ['One', 'Two']);
      expect(library.supportsPlaylists, isFalse);
      expect(library.playlists, isEmpty);
      expect(
        session.sent.where((m) => m.command == 14 || m.command == 15),
        isEmpty,
      );
      final bus = DeviceEventBus();
      final entity = DeviceEntity(
        id: 'music',
        kind: 'oplus',
        transport: session,
        eventBus: bus,
      );
      final requests = OPlusRequestSystem(() async => session);
      entity.registerSystem(requests);
      entity.registerSystem(system);
      await system.upload(
        Uint8List.fromList([1, 2, 3, 4]),
        title: 'New',
        artist: 'Artist',
      );
      final installed = await system.load();
      expect(installed.songs.map((s) => s.name), ['One', 'Two', 'New']);
      expect(session.uploaded.values.single, [1, 2, 3, 4]);
      await requests.dispose();
      bus.dispose();
      await system.dispose();
      await session.received.close();
    },
  );
  test(
    'recording list requests the matching file and completes inbound transfer',
    () async {
      final session = _Session();
      final bus = DeviceEventBus();
      final entity = DeviceEntity(
        id: 'recording',
        kind: 'oplus',
        transport: session,
        eventBus: bus,
      );
      final requests = OPlusRequestSystem(() async => session);
      final system = OPlusRecordingSystem(() async => session);
      entity.registerSystem(requests);
      entity.registerSystem(system);
      final files = await system.list();
      expect(files.single.fileName, 'memo.opus');
      expect(
        await system.download(files.single.fileId.toString()),
        session.recordBytes,
      );
      await system.dispose();
      await requests.dispose();
      await session.received.close();
      await session.incomingFiles.close();
      bus.dispose();
    },
  );
}
