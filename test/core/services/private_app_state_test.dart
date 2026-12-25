import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../../support/memory_secure_storage.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/services/private_app_state.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/core/storage/app_data_directory_io.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late MemorySecureStorage secure;
  late _FaultDirectory files;
  late PrivateAppState store;
  final prefs = SharedPrefsService.instance;
  final device = jsonEncode({
    'addr': 'AA:BB:CC:DD:EE:FF',
    'authkey': 'test-key',
    'extra': 7,
  });
  PrivateAppState reopen() =>
      PrivateAppState(secureStorage: secure, lock: files);
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('oronbox-private-test-');
    secure = MemorySecureStorage();
    files = _FaultDirectory(directory);
    SharedPreferences.setMockInitialValues({
      'mi.account.token': 'current-xiaomi-session',
      'mi_account.session': 'older-xiaomi-session',
      'huami.account.token': 'huami-session',
      'huami.account.username': 'user',
      'paired_devices': [device],
      'app_theme_mode': 'dark',
    });
    await prefs.init();
    await prefs.reload();
    store = reopen();
  });
  tearDown(() async => directory.delete(recursive: true));
  test(
    'migrates exact records before removing only scoped preferences',
    () async {
      await store.initialize();
      expect(
        store.readString(PrivateAppState.miToken),
        'current-xiaomi-session',
      );
      expect(store.readStringList(PrivateAppState.pairedDevices), [device]);
      expect(prefs.value('mi.account.token'), isNull);
      expect(prefs.value('mi_account.session'), isNull);
      expect(prefs.value('paired_devices'), isNull);
      expect(prefs.getString('app_theme_mode'), 'dark');
      final restarted = reopen();
      await restarted.initialize();
      expect(restarted.readString(PrivateAppState.huamiToken), 'huami-session');
      expect(restarted.readStringList(PrivateAppState.pairedDevices), [device]);
    },
  );
  test('removes retired cloud notification keys without changing account or device records', () async {
    await store.initialize();
    await store.update({
      PrivateAppState.oplusToken: 'account',
      PrivateAppState.oplusBusinessToken: 'business',
    });
    await store.update({PrivateAppState.oplusDeviceRecords: 'device-records'});
    final file = File('${directory.path}/state.json');
    final vault = jsonDecode(await file.readAsString()) as Map;
    (vault['groups']['devices'] as Map)['oplus.notification.records'] =
        'retired-keys';
    await file.writeAsString(jsonEncode(vault));
    final restored = reopen();
    await restored.initialize();
    expect(restored.readString(PrivateAppState.oplusToken), 'account');
    expect(restored.readString(PrivateAppState.oplusBusinessToken), 'business');
    expect(
      restored.readString(PrivateAppState.oplusDeviceRecords),
      'device-records',
    );
    expect(restored.readStringList(PrivateAppState.pairedDevices), [device]);
    expect(
      restored.readString(PrivateAppState.miToken),
      'current-xiaomi-session',
    );
    expect(
      (jsonDecode(await file.readAsString()) as Map)['groups']['devices'],
      isNot(contains('oplus.notification.records')),
    );
  });
  test('failed file writes retain the original preferences', () async {
    files.failWrites = true;
    await expectLater(
      store.initialize(),
      throwsA(isA<PrivateStateException>()),
    );
    expect(prefs.getString('mi.account.token'), 'current-xiaomi-session');
    expect(prefs.getStringList('paired_devices'), [device]);
    files.failWrites = false;
    await store.initialize();
    expect(store.readStringList(PrivateAppState.pairedDevices), [device]);
  });
  test('readback mismatch never deletes the legacy source', () async {
    files.mismatch = true;
    await expectLater(
      store.initialize(),
      throwsA(isA<PrivateStateException>()),
    );
    expect(prefs.getString('mi.account.token'), 'current-xiaomi-session');
    expect(prefs.getStringList('paired_devices'), [device]);
  });
  test(
    'a partial migration resumes without losing completed or pending groups',
    () async {
      secure.values['oronbox.private.xiaomi.v1'] = jsonEncode({
        'version': 1,
        'values': {PrivateAppState.miToken: 'current-xiaomi-session'},
      });
      await prefs.remove('mi.account.token');
      await prefs.remove('mi_account.session');
      expect(prefs.getStringList('paired_devices'), [device]);

      await store.initialize();
      expect(
        store.readString(PrivateAppState.miToken),
        'current-xiaomi-session',
      );
      expect(store.readString(PrivateAppState.huamiToken), 'huami-session');
      expect(store.readStringList(PrivateAppState.pairedDevices), [device]);
      expect(prefs.getStringList('paired_devices'), isNull);

      final restarted = reopen();
      await restarted.initialize();
      expect(
        restarted.readString(PrivateAppState.miToken),
        'current-xiaomi-session',
      );
      expect(restarted.readString(PrivateAppState.huamiToken), 'huami-session');
      expect(restarted.readStringList(PrivateAppState.pairedDevices), [device]);
    },
  );
  test(
    'corrupt protected state does not fall back to or erase legacy data',
    () async {
      secure.values['oronbox.private.vault.v1'] = 'corrupt';
      await expectLater(
        store.initialize(),
        throwsA(isA<PrivateStateException>()),
      );
      expect(prefs.getString('mi.account.token'), 'current-xiaomi-session');
    },
  );
  test('logout tombstones prevent reimport and keep other accounts', () async {
    await store.initialize();
    await store.update({PrivateAppState.miToken: null});
    await prefs.setString('mi_account.session', 'stale-session');
    final restarted = reopen();
    await restarted.initialize();
    expect(restarted.readString(PrivateAppState.miToken), isNull);
    expect(restarted.readString(PrivateAppState.huamiToken), 'huami-session');
    expect(restarted.readStringList(PrivateAppState.pairedDevices), [device]);
  });
  test('separate instances merge serialized account updates', () async {
    await store.initialize();
    final other = reopen();
    await other.initialize();
    await Future.wait([
      store.update({PrivateAppState.huamiToken: 'new-session'}),
      other.update({PrivateAppState.huamiUsername: 'new-user'}),
    ]);
    final restarted = reopen();
    await restarted.initialize();
    expect(restarted.readString(PrivateAppState.huamiToken), 'new-session');
    expect(restarted.readString(PrivateAppState.huamiUsername), 'new-user');
  });
  test(
    'reloading with corrupt vault throws and preserves in-memory state',
    () async {
      await store.initialize();
      await File('${directory.path}/state.json').writeAsString('corrupt');
      await expectLater(
        store.reload(key: PrivateAppState.huamiToken),
        throwsA(isA<PrivateStateException>()),
      );
      expect(
        store.readString(PrivateAppState.miToken),
        'current-xiaomi-session',
      );
    },
  );
  test('migrated local state no longer depends on the system vault', () async {
    await store.initialize();
    secure.values.clear();
    secure.throwOnRead = true;
    final restarted = reopen();
    await restarted.initialize();
    expect(
      restarted.readString(PrivateAppState.miToken),
      'current-xiaomi-session',
    );
    expect(restarted.readStringList(PrivateAppState.pairedDevices), [device]);
    expect(secure.writes, 0);
    expect(secure.deletes, 0);
  });
  test(
    'old presence markers without recoverable data do not create empty state',
    () async {
      SharedPreferences.setMockInitialValues({});
      await prefs.init();
      await prefs.reload();
      await files.write('vault.present', Uint8List.fromList([1]));
      await expectLater(
        store.initialize(),
        throwsA(isA<PrivateStateException>()),
      );
      expect(await files.read('state.json'), isNull);
    },
  );
  test(
    'conditional invalidation cannot delete a newly replaced session',
    () async {
      await store.initialize();
      final other = reopen();
      await other.initialize();
      await other.update({PrivateAppState.miToken: 'new-session'});
      final removed = await store.update(
        {PrivateAppState.miToken: null},
        when: (current) =>
            current[PrivateAppState.miToken] == 'current-xiaomi-session',
      );
      expect(removed, false);
      await store.reload();
      expect(store.readString(PrivateAppState.miToken), 'new-session');
    },
  );
  test(
    'failed updates preserve the previous in-memory and durable state',
    () async {
      await store.initialize();
      files.failWrites = true;
      await expectLater(
        store.update({PrivateAppState.pairedDevices: <String>[]}),
        throwsA(isA<PrivateStateException>()),
      );
      expect(store.readStringList(PrivateAppState.pairedDevices), [device]);
      files.failWrites = false;
      final restarted = reopen();
      await restarted.initialize();
      expect(restarted.readStringList(PrivateAppState.pairedDevices), [device]);
    },
  );
  test(
    'legacy read failure leaves migration retryable and preserves preferences',
    () async {
      secure.failReadCount = 1;
      await expectLater(
        store.initialize(),
        throwsA(isA<PrivateStateException>()),
      );
      expect(await files.read('state.json'), isNull);
      expect(prefs.getString('mi.account.token'), 'current-xiaomi-session');
      await store.initialize();
      expect(
        store.readString(PrivateAppState.miToken),
        'current-xiaomi-session',
      );
      expect(store.readString(PrivateAppState.huamiToken), 'huami-session');
      expect(store.readStringList(PrivateAppState.pairedDevices), [device]);
    },
  );
  test('resetCorruptedState writes an authoritative empty state without system access', () async {
    await store.initialize();
    secure.throwOnRead = true;
    await store.resetCorruptedState();
    expect(store.isReady, isTrue);
    expect(store.readString(PrivateAppState.miToken), isNull);
    expect(store.readStringList(PrivateAppState.pairedDevices), isNull);
    expect(await File('${directory.path}/vault.present').exists(), isFalse);
  });
}

class _FaultDirectory extends IoAppDataDirectory {
  _FaultDirectory(super.root);
  bool failWrites = false, mismatch = false;
  @override
  Future<void> write(String path, Uint8List bytes) async {
    if (failWrites) throw StateError('Simulated write failure');
    await super.write(path, bytes);
  }

  @override
  Future<Uint8List?> read(String path) async {
    final value = await super.read(path);
    return mismatch && path == 'state.json' && value != null
        ? Uint8List.fromList(utf8.encode('mismatch'))
        : value;
  }
}
