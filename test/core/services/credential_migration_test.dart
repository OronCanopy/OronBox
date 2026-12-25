import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/ai/ai_secret_store.dart';
import 'package:oronbox/src/core/asr/cloud_asr_protocol.dart';
import 'package:oronbox/src/core/services/oauth_credential_store.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/core/storage/credential_file.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/memory_secure_storage.dart';
import '../../support/test_credential_files.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    await useTestCredentialFiles();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    await SharedPrefsService.instance.init();
    await SharedPrefsService.instance.reload();
  });

  test('OAuth migrates the associated session and token without modifying the source', () async {
    final old = jsonEncode({
      OAuthCredentialStore.sessionKey: 'session',
      OAuthCredentialStore.readTokenKey: 'token',
    });
    FlutterSecureStorage.setMockInitialValues({
      'oronbox.oauth.credentials': old,
    });
    expect(
      await OAuthCredentialStore.locked(
        () async => (
          await OAuthCredentialStore.read(OAuthCredentialStore.sessionKey),
          await OAuthCredentialStore.read(OAuthCredentialStore.readTokenKey),
        ),
      ),
      ('session', 'token'),
    );
    await OAuthCredentialStore.clear();
    expect(
      await OAuthCredentialStore.read(OAuthCredentialStore.sessionKey),
      isNull,
    );
    expect(
      await const FlutterSecureStorage().read(key: 'oronbox.oauth.credentials'),
      old,
    );
    final directory = await CredentialFile.openDirectory('credentials');
    expect(await directory.read('oauth.json'), isNotNull);
  });

  test(
    'OAuth migrates older individual and preference records as one pair',
    () async {
      FlutterSecureStorage.setMockInitialValues({
        OAuthCredentialStore.sessionKey: 'session',
      });
      await SharedPrefsService.instance.setString(
        OAuthCredentialStore.readTokenKey,
        'read-token',
      );
      expect(
        await OAuthCredentialStore.read(OAuthCredentialStore.readTokenKey),
        'read-token',
      );
      expect(
        await OAuthCredentialStore.read(OAuthCredentialStore.sessionKey),
        'session',
      );
    },
  );

  test(
    'OAuth pair is durable before a locked caller updates account state',
    () async {
      await OAuthCredentialStore.locked(() async {
        await OAuthCredentialStore.writePair('new-session', 'new-token');
        final directory = await CredentialFile.openDirectory('credentials');
        final file = jsonDecode(
          utf8.decode((await directory.read('oauth.json'))!),
        ) as Map;
        final bundle = jsonDecode(
          (file['values'] as Map)['oronbox.oauth.credentials'] as String,
        );
        expect(bundle, {
          OAuthCredentialStore.sessionKey: 'new-session',
          OAuthCredentialStore.readTokenKey: 'new-token',
        });
      });
    },
  );

  test(
    'provider migration and conditional updates keep accounts independent',
    () async {
      const store = ProviderCredentialStore();
      const a = 'oronbox.astrobox-creator.account',
          b = 'oronbox.astrobox-creator.github';
      const original = '{"token":"original"}', github = '{"token":"github"}';
      FlutterSecureStorage.setMockInitialValues({a: original, b: github});
      expect(await store.read(key: a), original);
      expect(await store.read(key: b), github);
      final updates = await Future.wait([
        store.compareAndWrite(
          key: a,
          expected: original,
          value: '{"token":"one"}',
        ),
        store.compareAndWrite(
          key: a,
          expected: original,
          value: '{"token":"two"}',
        ),
      ]);
      expect(updates.where((value) => value).length, 1);
      expect(await store.read(key: b), github);
      await store.delete(key: a);
      expect(await store.read(key: a), isNull);
      expect(await const FlutterSecureStorage().read(key: a), original);
    },
  );

  test('new provider credentials supersede a corrupt legacy record', () async {
    const store = ProviderCredentialStore();
    FlutterSecureStorage.setMockInitialValues({'provider': 'corrupt'});
    await expectLater(store.read(key: 'provider'), throwsFormatException);
    await store.write(key: 'provider', value: '{"token":"new"}');
    expect(await store.read(key: 'provider'), '{"token":"new"}');
  });

  test('AI imports dynamic credential references once and never restores a deleted key', () async {
    final legacy = MemorySecureStorage()
      ..values['oronbox.ai.key.custom-reference'] = 'original-key';
    final store = AiSecretStore(storage: legacy);
    expect(await store.getApiKey('custom-reference'), 'original-key');
    legacy.throwOnRead = true;
    await store.saveApiKey('custom-reference', 'replacement-key');
    expect(await store.getApiKey('custom-reference'), 'replacement-key');
    await store.deleteApiKey('custom-reference');
    expect(await store.getApiKey('custom-reference'), isNull);
    expect(legacy.reads, 1);
    expect(legacy.writes, 0);
    expect(legacy.deletes, 0);
    final directory = await CredentialFile.openDirectory('credentials');
    expect(await directory.read('ai.json'), isNotNull);
  });

  test(
    'AI can save a new key while its legacy keyring is unavailable',
    () async {
      final legacy = MemorySecureStorage()..throwOnRead = true;
      final store = AiSecretStore(storage: legacy);
      await store.saveApiKey('new-reference', 'new-key');
      expect(await store.getApiKey('new-reference'), 'new-key');
      expect(legacy.reads, 0);
    },
  );

  test(
    'ASR migrates identities, resets one provider, and preserves the other',
    () async {
      final legacy = MemorySecureStorage()
        ..values['oronbox.asr.wetype'] = '{"id":"wetype"}'
        ..values['oronbox.asr.doubao'] = '{"id":"doubao"}';
      final store = AsrIdentityStore(storage: legacy);
      expect(await store.read('wetype'), {'id': 'wetype'});
      expect(await store.read('doubao'), {'id': 'doubao'});
      legacy.throwOnRead = true;
      await store.reset('wetype');
      expect(await AsrIdentityStore(storage: legacy).read('wetype'), isNull);
      expect(await store.read('doubao'), {'id': 'doubao'});
      expect(legacy.reads, 2);
      expect(legacy.writes, 0);
      expect(legacy.deletes, 0);
      final directory = await CredentialFile.openDirectory('credentials');
      expect(await directory.read('asr.json'), isNotNull);
    },
  );

  test(
    'ASR reuses a failed local write until another instance resets it',
    () async {
      final opener = CredentialFile.directoryOpenerForTesting!;
      final legacy = MemorySecureStorage();
      final store = AsrIdentityStore(storage: legacy);
      await store.write('wetype', {'id': 'old'});
      CredentialFile.directoryOpenerForTesting = (_) async =>
          throw StateError('Storage unavailable');
      try {
        await store.write('wetype', {'id': 'new'});
      } finally {
        CredentialFile.directoryOpenerForTesting = opener;
      }
      expect(await store.read('wetype'), {'id': 'new'});
      final settings = AsrIdentityStore(storage: legacy);
      expect(await settings.read('wetype'), {'id': 'new'});
      await settings.reset('wetype');
      expect(await store.read('wetype'), isNull);
    },
  );

  test('ASR legacy failures remain retryable and do not block a new local identity', () async {
    final legacy = MemorySecureStorage()..throwOnRead = true;
    final store = AsrIdentityStore(storage: legacy);
    expect(await store.read('wetype'), isNull);
    final directory = await CredentialFile.openDirectory('credentials');
    expect(await directory.read('asr.json'), isNull);
    await store.write('wetype', {'id': 'new'});
    expect(await store.read('wetype'), {'id': 'new'});
  });
}
