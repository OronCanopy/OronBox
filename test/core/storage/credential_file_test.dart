import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/storage/credential_file.dart';

import '../../support/test_credential_files.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(useTestCredentialFiles);
  const file = CredentialFile('credentials', 'providers.json');

  test('migrates each value once and keeps deletion authoritative', () async {
    var reads = 0;
    Future<String?> legacy() async {
      reads++;
      return 'original';
    }

    expect(
      await file.transaction((tx) => tx.readMigrating('a', legacy)),
      'original',
    );
    await file.transaction((tx) async {
      tx.write('a', 'replacement');
      tx.write('b', 'other');
    });
    expect(
      await file.transaction((tx) => tx.readMigrating('a', legacy)),
      'replacement',
    );
    await file.transaction((tx) async => tx.write('a', null));
    expect(
      await file.transaction((tx) => tx.readMigrating('a', legacy)),
      isNull,
    );
    expect(await file.transaction((tx) async => tx.read('b')), 'other');
    expect(reads, 1);
    final directory = await CredentialFile.openDirectory('credentials');
    expect(await directory.read('providers.json'), isNotNull);
  });

  test('failed legacy reads do not persist an empty migrated value', () async {
    await expectLater(
      file.transaction(
        (tx) => tx.readMigrating('a', () async {
          throw StateError('Old keyring unavailable');
        }),
      ),
      throwsStateError,
    );
    final directory = await CredentialFile.openDirectory('credentials');
    expect(await directory.read('providers.json'), isNull);
    expect(
      await file.transaction(
        (tx) => tx.readMigrating('a', () async => 'recovered'),
      ),
      'recovered',
    );
  });

  test('throwing transactions do not publish partial changes', () async {
    await file.transaction((tx) async => tx.write('a', 'before'));
    CredentialTransaction? expired;
    await expectLater(
      file.transaction((tx) async {
        expired = tx;
        tx.write('a', 'after');
        throw StateError('Abort');
      }),
      throwsStateError,
    );
    expect(await file.transaction((tx) async => tx.read('a')), 'before');
    expect(() => expired!.write('a', 'late'), throwsStateError);
  });

  test('different credential files do not share a transaction lock', () async {
    const oauth = CredentialFile('credentials', 'oauth.json');
    const ai = CredentialFile('credentials', 'ai.json');
    final entered = Completer<void>(), release = Completer<void>();
    final pending = oauth.transaction((tx) async {
      entered.complete();
      await release.future;
      tx.write('session', 'session');
    });
    await entered.future;
    try {
      await ai
          .transaction((tx) async => tx.write('key', 'api-key'))
          .timeout(const Duration(seconds: 2));
      expect(await ai.transaction((tx) async => tx.read('key')), 'api-key');
    } finally {
      release.complete();
      await pending;
    }
  });

  test(
    'concurrent file instances merge updates instead of losing another key',
    () async {
      await Future.wait([
        file.transaction((tx) async {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          tx.write('a', 'one');
        }),
        const CredentialFile(
          'credentials',
          'providers.json',
        ).transaction((tx) async => tx.write('b', 'two')),
      ]);
      expect(
        await file.transaction((tx) async => [tx.read('a'), tx.read('b')]),
        ['one', 'two'],
      );
    },
  );

  test(
    'corrupt or unsupported documents fail without echoing credentials',
    () async {
      final directory = await CredentialFile.openDirectory('credentials');
      const secret = 'private-test-token';
      await directory.write(
        'providers.json',
        utf8.encode('{"token":"$secret"'),
      );
      try {
        await file.transaction((tx) async => tx.read('a'));
        fail('Corrupt file must not load');
      } on FormatException catch (error) {
        expect(error.toString(), isNot(contains(secret)));
      }
      final futureVersion = utf8.encode(
        jsonEncode({
          'version': 2,
          'values': {'a': secret},
        }),
      );
      await directory.write('providers.json', futureVersion);
      await expectLater(
        file.transaction((tx) async => tx.write('a', 'replacement')),
        throwsFormatException,
      );
      expect(await directory.read('providers.json'), futureVersion);
    },
  );
}
