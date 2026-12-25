import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/features/devices/services/miwear_engineering_transfer_files.dart';
import 'package:oronbox/src/device/xiaomi/engineering/miwear_engineering_system.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('oronbox-engineering-test-');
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
    'host files survive chunk boundaries and are removed on release',
    () async {
      final files = MiWearEngineeringTransferFiles();
      addTearDown(files.dispose);
      final id = (await files.create())['id'] as String;
      final payload = List.generate(100000, (index) => index % 256);
      await files.append(id, base64Encode(payload.take(60000).toList()));
      await files.append(id, base64Encode(payload.sublist(60000)));
      final output = <int>[];
      while (true) {
        final chunk = await files.read(id, output.length);
        output.addAll(base64Decode(chunk['bytes'] as String));
        if (chunk['end'] == true) break;
      }
      expect(output, payload);
      final file = files.file(id);
      await files.release(id);
      expect(await file.exists(), isFalse);
      expect(() => files.file(id), throwsA(isA<MiWearEngineeringException>()));
    },
  );

  test('concurrent staging keeps independent leases and disposal removes all files', () async {
    final files = MiWearEngineeringTransferFiles();
    addTearDown(files.dispose);
    final created = await Future.wait([files.create(), files.create()]);
    final a = files.file(created[0]['id'] as String);
    final b = files.file(created[1]['id'] as String);
    expect(a.parent.path, isNot(b.parent.path));
    await files.dispose();
    expect(await a.exists(), isFalse);
    expect(await b.exists(), isFalse);
    expect(await a.parent.exists(), isFalse);
  });
}
