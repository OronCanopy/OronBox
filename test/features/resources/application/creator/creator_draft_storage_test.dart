import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/storage/app_data_directory.dart';
import 'package:oronbox/src/features/resources/application/creator/creator_draft_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('oron-draft-storage-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => root.path,
        );
  });
  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
    await root.delete(recursive: true);
  });

  test(
    'independent hosts preserve each other and recover orphaned payloads',
    () async {
      final first = await createCreatorDraftStorage();
      final second = await createCreatorDraftStorage();
      addTearDown(first.close);
      addTearDown(second.close);
      await Future.wait([
        first.write(
          'workspace/author/one',
          Uint8List.fromList(utf8.encode('one')),
        ),
        second.write(
          'workspace/author/two',
          Uint8List.fromList(utf8.encode('two')),
        ),
      ]);
      expect(
        await second.keys(),
        containsAll(['workspace/author/one', 'workspace/author/two']),
      );
      final directory = await openAppDataDirectory('creator');
      await directory.write('files/orphan', Uint8List.fromList([9]));
      await first.keys();
      expect(await directory.read('files/orphan'), isNull);
      expect(utf8.decode((await first.read('workspace/author/two'))!), 'two');
      await second.remove('workspace/author/one');
      expect(await first.read('workspace/author/one'), isNull);
      expect(await first.keys(), ['workspace/author/two']);
    },
  );
}
