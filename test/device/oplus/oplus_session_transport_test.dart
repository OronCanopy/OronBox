import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/services/private_app_state.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/device/core/bluetooth_platform.dart';
import 'package:oronbox/src/device/core/connect_type.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/device/core/transport.dart';
import 'package:oronbox/src/device/oplus/oplus_credentials.dart';
import 'package:oronbox/src/device/oplus/oplus_device_factory.dart';
import 'package:oronbox/src/device/oplus/oplus_device_store.dart';
import 'package:oronbox/src/device/oplus/systems/oplus_info_system.dart';
import 'package:oronbox/src/device/oplus/oplus_session_transport.dart';
import 'package:oronbox/src/features/accounts/models/oplus_account_session.dart';
import 'package:oronbox/src/features/accounts/models/oplus_business_authorization.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_service.dart';
import 'package:oronbox/src/features/accounts/services/oplus_health_cloud_client.dart';
import 'package:oronbox/src/features/devices/services/oplus_device_connection.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/memory_secure_storage.dart';
import '../../support/oplus_oaf_test_watch.dart';
import '../../support/oplus_sdk_test_server.dart';
import '../../support/test_credential_files.dart';

class _Bluetooth extends Fake implements BluetoothPlatform {
  final links = <OafTestBusinessLink>[];
  bool useMain = false;
  final bondResets = <bool>[];
  OafTestBusinessLink? auxiliary;
  Completer<void>? secondaryGate;
  Completer<void>? secondaryEntered;
  @override
  Future<void> cancelPendingSppConnection({bool secondaryOnly = false}) async {
    expect(secondaryOnly, true);
    if (secondaryGate?.isCompleted == false) secondaryGate!.complete();
  }

  @override
  Future<BluetoothConnection> connect(
    String address,
    String name,
    BluetoothConnectOptions options,
  ) async {
    final main =
        options.sppServiceUuid == 'a49eaa15-cb06-495c-9f4f-bb80a90cdf00';
    expect(options.sppFallbackChannels, isEmpty);
    expect(options.sppSecondary, main);
    bondResets.add(options.sppRemoveBond);
    if (main) {
      expect(auxiliary?.disposed, false);
      secondaryEntered?.complete();
      await secondaryGate?.future;
    }
    final link = OafTestBusinessLink(workMode: useMain ? 1 : 4);
    if (!main) auxiliary = link;
    links.add(link);
    return link;
  }
}

class _Accounts extends Fake implements OPlusAccountService {
  bool signedIn = true;
  @override
  Future<void> restore() async {}
  @override
  Map<String, Object?> get status => {
    'signedIn': signedIn,
    if (signedIn) 'userId': 'fixture-owner',
  };
  @override
  bool Function() accountGuard() =>
      () => signedIn;
  @override
  Future<OPlusBusinessAuthorization> businessAuthorization() async {
    if (!signedIn) throw StateError('Offline authorization attempted');
    return oplusTestBusiness(
      OPlusAccountSession.fromLoginResponse(oplusTestLogin()),
    );
  }
}

class _Cloud extends Fake implements OPlusHealthCloudClient {
  int challenges = 0, bindings = 0;
  bool fail = false;
  @override
  Future<String> bindKey(String id) async {
    challenges++;
    expect(id, '01:23:45:67:89:AB');
    return 'fixture-challenge';
  }

  @override
  Future<String> bindDevice(
    Map<String, Object?> detail, {
    bool secondary = false,
  }) async {
    bindings++;
    expect(detail['model'], 'fixture-model');
    expect(detail['bindKey'], 'fixture-challenge');
    expect(detail['sign'], 'fixture-proof');
    if (fail) throw StateError('Fixture cloud rejection');
    return 'fixture-owner';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(mockOafClock);
  setUp(useTestCredentialFiles);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPrefsService.instance.init();
    await SharedPrefsService.instance.reload();
    PrivateAppState.instanceForTesting = PrivateAppState(
      secureStorage: MemorySecureStorage(),
    );
    await PrivateAppState.instance.initialize();
  });
  test('authenticates, negotiates DM and exchanges Classic and BLE messages; bad proof closes link', () async {
    for (final bearer in ConnectType.values) {
      final link = OafTestBusinessLink(
        bearer: bearer,
        crossedOpen: bearer == ConnectType.spp,
      );
      final session = OPlusSession(
        link,
        linkagePhone: 1,
        colorOsVersion: 0,
        alternateBatteryCommand: false,
      );
      await session.start(link.record).timeout(const Duration(seconds: 5));
      if (bearer == ConnectType.spp) {
        expect(await session.requestWorkMode(), link.workMode);
        await session.sendMessage((
          service: 13,
          command: 7,
          payload: Uint8List(0),
        ));
        await session.sendMessage((
          service: 3,
          command: 101,
          payload: Uint8List.fromList([7]),
        ));
        expect(link.businessSessions, [link.launcherSession, 20]);
      }
      final bus = DeviceEventBus();
      final entity = const OPlusDeviceFactory().create(
        id: session.deviceId,
        kind: 'oplus',
        transport: session,
        eventBus: bus,
      );
      final info = entity.system<OPlusInfoSystem>()!;
      final battery = bus.stream
          .where((event) => event is BatteryUpdated)
          .first;
      await info.requestInfo();
      await info.requestBattery();
      await info.requestAbout();
      expect(
        (await battery.timeout(
          const Duration(seconds: 2),
        ) as BatteryUpdated).battery.capacity,
        42,
      );
      await pumpEventQueue();
      expect(info.displayName, 'Fixture');
      expect(info.storageDescription, '4 GB');
      if (bearer == ConnectType.spp) {
        for (final command in [40, 15, 52]) {
          final incoming = session.messages.firstWhere(
            (m) => m.service == 1 && m.command == command,
          );
          final payload = command == 15 ? [0, 0, 0, 0] : <int>[];
          link.serviceReply(link.session, [0, command, ...payload]);
          expect(
            (await incoming.timeout(const Duration(seconds: 2))).payload,
            payload,
          );
        }
      }
      await entity.dispose().timeout(const Duration(seconds: 5));
      bus.dispose();
      expect(link.disposed, true);
    }
    final failedSubscription = OafTestBusinessLink(
      bearer: ConnectType.ble,
      subscribeFailure: true,
    );
    final noNotifications = OPlusSession(
      failedSubscription,
      linkagePhone: 0,
      colorOsVersion: -1,
      alternateBatteryCommand: false,
    );
    await expectLater(
      noNotifications
          .start(failedSubscription.record)
          .timeout(const Duration(seconds: 2)),
      throwsStateError,
    );
    expect(failedSubscription.disposed, true);
    final invalid = OafTestBusinessLink(badProof: true);
    final rejected = OPlusSession(
      invalid,
      linkagePhone: 1,
      colorOsVersion: 0,
      alternateBatteryCommand: false,
    );
    await expectLater(rejected.start(invalid.record), throwsFormatException);
    expect(invalid.disposed, true);
    expect(rejected.failureCode, 'oplus_authentication_failed');
    expect(invalid.stage, 2);
  });
  test(
    'finishes cloud binding and reconnects from persisted KSC after logout',
    () async {
      const store = OPlusDeviceStore();
      final record = OafTestBusinessLink().record;
      await store.saveLink('01:23:45:67:89:AB', record, isCurrent: () => true);
      final bluetooth = _Bluetooth(), accounts = _Accounts(), cloud = _Cloud();
      Future<OPlusSessionTransport> connect({bool removeBond = false}) =>
          connectOPlusDevice(
            bluetooth: bluetooth,
            accounts: accounts,
            cloud: cloud,
            address: '01:23:45:67:89:AB',
            name: 'Fixture',
            connectType: ConnectType.spp,
            removeBond: removeBond,
            checkActive: () {},
            onConnection: (_) {},
          );
      cloud.fail = true;
      await expectLater(
        connect(),
        throwsA(
          isA<OPlusConnectionException>().having(
            (error) => error.code,
            'code',
            'oplus_binding_failed',
          ),
        ),
      );
      expect(await store.linkIsBound('01:23:45:67:89:AB'), false);
      expect(bluetooth.links.single.disposed, true);
      cloud.fail = false;
      final first = await connect();
      expect(cloud.bindings, 2);
      expect(cloud.challenges, 2);
      expect(await store.linkIsBound('01:23:45:67:89:AB'), true);
      expect((await store.load('fixture-owner')).single.model, 'fixture-model');
      await first.dispose();
      accounts.signedIn = false;
      bluetooth.useMain = true;
      final reconnected = await connect(removeBond: true);
      expect(cloud.bindings, 2);
      expect(cloud.challenges, 2);
      expect(bluetooth.links, hasLength(4));
      final auxiliary = bluetooth.links[2], main = bluetooth.links[3];
      Future<void> request() async {
        final response = reconnected.messages.firstWhere(
          (message) => message.command == 8,
        );
        await reconnected.sendMessage((
          service: 1,
          command: 8,
          payload: Uint8List(0),
        ));
        await response;
      }

      await request().timeout(const Duration(seconds: 2));
      expect(main.commands.last, 8);
      final modeChanged = reconnected.messages.firstWhere(
        (message) => message.command == 35,
      );
      auxiliary.notifyWorkMode(4);
      await modeChanged;
      await request().timeout(const Duration(seconds: 2));
      final traffic =
          await (reconnected as TrafficReportingTransport).traffic.first;
      expect(
        traffic.uploadBytesPerSecond,
        (main.receivedBytes + auxiliary.receivedBytes) / 3,
      );
      expect(
        traffic.downloadBytesPerSecond,
        (main.sentBytes + auxiliary.sentBytes) / 3,
      );
      expect(main.disposed, false);
      main.states.add(false);
      expect(auxiliary.disposed, false);
      expect(auxiliary.commands.last, 8);
      final nextMode = reconnected.messages.firstWhere(
        (message) => message.command == 35,
      );
      auxiliary.notifyWorkMode(2);
      await nextMode;
      await request().timeout(const Duration(seconds: 2));
      expect(bluetooth.links, hasLength(5));
      expect(bluetooth.bondResets, [false, false, true, false, false]);
      expect(bluetooth.links.last.commands.last, 8);
      expect(auxiliary.disposed, false);
      final disconnected = reconnected.connectionState.firstWhere(
        (connected) => !connected,
      );
      bluetooth.links.last.states.add(false);
      await disconnected.timeout(const Duration(seconds: 2));
      await reconnected.dispose().timeout(const Duration(seconds: 2));
      expect(bluetooth.links.every((link) => link.disposed), true);
      bluetooth.useMain = false;
      final cancellable = await connect();
      final cancelledAuxiliary = bluetooth.links.last;
      bluetooth.secondaryGate = Completer<void>();
      bluetooth.secondaryEntered = Completer<void>();
      cancelledAuxiliary.notifyWorkMode(1);
      await bluetooth.secondaryEntered!.future;
      final closing = cancellable.dispose();
      await closing.timeout(const Duration(seconds: 2));
      expect(bluetooth.links.every((link) => link.disposed), true);
    },
  );
}
