import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/command_bus/local_command_bus.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/core/services/private_app_state.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/device/oplus/models/oplus_cloud_device.dart';
import 'package:oronbox/src/device/oplus/oplus_device_store.dart';
import 'package:oronbox/src/features/accounts/services/oplus_health_cloud_client.dart';
import 'package:oronbox/src/features/accounts/application/host_accounts.dart';
import 'package:oronbox/src/features/accounts/models/mi_account_models.dart';
import 'package:oronbox/src/features/accounts/models/oplus_account_session.dart';
import 'package:oronbox/src/features/accounts/services/bandbbs_auth_service.dart';
import 'package:oronbox/src/features/accounts/services/mi_account_service.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_sdk_client.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_sdk_context.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_service.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:oronbox/src/host/application_host_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/memory_secure_storage.dart';
import '../support/oplus_sdk_test_server.dart';
import '../support/test_credential_files.dart';

class _Cloud extends Fake implements OPlusHealthCloudClient {
  bool fail = false;
  @override
  Future<List<OPlusCloudDevice>> devices() async {
    if (fail) throw StateError('fixture cloud failure');
    return [
      OPlusCloudDevice.fromJson({
        'deviceUniqueId': 'fixture-node',
        'model': 'fixture-model',
        'mac': '',
        'microMac': '01:23:45:67:89:AB',
        'bleSecretMetadata': 'fixture-link',
      }),
    ];
  }
}

class _Devices extends LocalDeviceManager {
  int imported = 0;
  @override
  Future<int> importOPlusCloudDevices(
    List<OPlusCloudDevice> devices, {
    required bool Function() isCurrent,
  }) async {
    expect(isCurrent(), true);
    expect(devices.single.address, '01:23:45:67:89:AB');
    return imported = devices.length;
  }

  @override
  DeviceManagerState build() => const DeviceManagerState();
  @override
  Stream<DeviceEvent> get deviceEvents => const Stream.empty();
  @override
  Future<void> disconnect([String? addr]) async {}
}

class _Auth extends BandBbsAuthNotifier {
  @override
  BandBbsAuthState build() => BandBbsAuthState.empty;
  @override
  Future<void> restoreCredentials() async {}
}

class _MiAccount extends Fake implements MiAccountService {
  MiAccountToken? stored;
  int fetched = 0;
  static const token = MiAccountToken(
    userId: 'fixture-mi-user',
    deviceId: 'fixture-mi-phone',
    ssecurity: 'fixture-security',
    serviceToken: 'fixture-service',
    cUserId: 'fixture-cuser',
    passToken: 'fixture-pass',
    psecurity: 'fixture-psecurity',
  );
  @override
  Future<MiAccountToken?> loadStoredToken() async => stored;
  @override
  Future<MiAccountToken> login({
    required String username,
    required String password,
    String userAgent = MiAccountService.defaultUserAgent,
    MiAccountRegion region = MiAccountRegion.cn,
  }) async => token;
  @override
  Future<MiAccountToken> completeTwoFactorLogin({
    required MiAccountTwoFactorRequired challenge,
    required String cookieHeader,
    String userAgent = MiAccountService.defaultUserAgent,
    MiAccountRegion region = MiAccountRegion.cn,
  }) async => token;
  @override
  Future<void> persistToken(MiAccountToken token) async {
    stored = token;
  }

  @override
  Future<List<MiCloudDevice>> fetchBoundDevices({
    required MiAccountToken token,
    String userAgent = MiAccountService.defaultUserAgent,
  }) async {
    fetched++;
    return const [];
  }
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUp(useTestCredentialFiles);
  test('OPlus uses the existing host commands and projects only public account state', () async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await SharedPrefsService.instance.init();
    await SharedPrefsService.instance.reload();
    PrivateAppState.instanceForTesting = PrivateAppState(
      secureStorage: MemorySecureStorage(),
    );
    await PrivateAppState.instance.initialize();
    final directory = await Directory.systemTemp.createTemp(
      'oronbox-oplus-command-',
    );
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (_) async => directory.path,
    );
    final server = OPlusSdkTestServer();
    server.onRequest = (request) => {
      'code': 200,
      'data': request.options.uri.path.endsWith('/system-configurations')
          ? {'version': 1}
          : oplusTestBusinessResponse(),
    };
    final dio = Dio(
      BaseOptions(baseUrl: OPlusAccountSdkContext.apiDomain.toString()),
    )..httpClientAdapter = server;
    final service = OPlusAccountService(
      client: OPlusAccountSdkClient(
        dio: dio,
        publicKey: OPlusSdkTestServer.pair.publicKey,
      ),
    );
    final cloud = _Cloud();
    final mi = _MiAccount();
    late LocalCommandBus bus;
    final container = ProviderContainer(
      overrides: [
        deviceManagerProvider.overrideWith(_Devices.new),
        bandBbsAuthProvider.overrideWith(_Auth.new),
        miAccountServiceProvider.overrideWithValue(mi),
        oplusAccountServiceProvider.overrideWithValue(service),
        oplusHealthCloudClientProvider.overrideWithValue(cloud),
        applicationHostProvider.overrideWith((_) => bus),
      ],
    );
    bus = LocalCommandBus(container);
    final states = <CommandEvent>[];
    final subscription = bus.events
        .where((event) => event.event == 'account.state')
        .listen(states.add);
    try {
      for (final command in [
        const OronBoxCommand(
          method: 'account.login',
          params: {
            'provider': 'xiaomi',
            'username': 'fixture',
            'password': 'fixture',
          },
        ),
        const OronBoxCommand(
          method: 'account.xiaomi.complete',
          params: {
            'url': 'https://fixture.test',
            'deviceId': 'fixture-mi-phone',
            'cookieHeader': 'fixture',
          },
        ),
        const OronBoxCommand(
          method: 'account.login',
          params: {'provider': 'xiaomi'},
        ),
      ]) {
        expect((await bus.execute(command)).ok, true);
        expect(mi.fetched, 0);
      }
      expect(
        (await bus.execute(
          const OronBoxCommand(
            method: 'account.devices.import',
            params: {'provider': 'xiaomi'},
          ),
        )).ok,
        true,
      );
      expect(mi.fetched, 1);
      final account = await container
          .read(hostAccountsProvider.notifier)
          .loginOPlus((request) async {
            expect(request.url.origin, 'https://muc.heytap.com');
            expect(request.environment, isNotEmpty);
            expect(container.read(hostAccountsProvider).oplus.isBusy, true);
            expect(service.status['signedIn'], false);
            return OPlusAccountSession.fromLoginResponse(oplusTestLogin());
          });
      expect(account.provider, 'oplus');
      expect(account.signedIn, true);
      expect(
        (container.read(deviceManagerProvider.notifier) as _Devices).imported,
        0,
      );
      expect(await const OPlusDeviceStore().load('fixture-user'), isEmpty);
      await container
          .read(hostAccountsProvider.notifier)
          .importDevices('oplus');
      expect(
        (container.read(deviceManagerProvider.notifier) as _Devices).imported,
        1,
      );
      expect(
        (await const OPlusDeviceStore().load('fixture-user'))
            .single
            .linkMetadata,
        'fixture-link',
      );
      expect(container.read(hostAccountsProvider).oplus.userId, 'fixture-user');
      final list = await bus.execute(
        const OronBoxCommand(method: 'account.list'),
      );
      expect(list.ok, true);
      expect(
        (list.value as List).whereType<Map>().map((row) => row['provider']),
        containsAll(['xiaomi', 'amazfit', 'bandbbs', 'oplus']),
      );
      final events = jsonEncode(states.map((event) => event.data).toList());
      expect(events, isNot(contains('fixture-access')));
      expect(events, isNot(contains('fixture-business-access')));
      cloud.fail = true;
      final failedImport = await bus.execute(
        const OronBoxCommand(
          method: 'account.devices.import',
          params: {'provider': 'oplus'},
        ),
      );
      expect(failedImport.ok, false);
      expect(service.status['signedIn'], true);
      expect(
        (await const OPlusDeviceStore().load('fixture-user')).single.id,
        'fixture-node',
      );
      await const OPlusDeviceStore().replace('fixture-user', [
        OPlusCloudDevice.fromJson({
          'deviceUniqueId': 'fixture-node',
          'model': 'fixture-model',
        }),
      ], isCurrent: service.accountGuard());
      expect(
        (await const OPlusDeviceStore().load('fixture-user'))
            .single
            .linkMetadata,
        'fixture-link',
      );
      await container.read(hostAccountsProvider.notifier).logout('oplus');
      expect(service.status['signedIn'], false);
      expect(container.read(hostAccountsProvider).oplus.signedIn, false);
    } finally {
      await subscription.cancel();
      await bus.close();
      container.dispose();
      service.dispose();
      binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
      await directory.delete(recursive: true);
    }
  });
}
