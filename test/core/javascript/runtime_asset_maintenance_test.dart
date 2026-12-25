import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/javascript/runtime_asset_maintenance.dart';
import 'package:oronbox/src/core/javascript/python_runtime_assets.dart';
import 'package:oronbox/src/core/storage/app_data_lock_io.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'shared runtime leases permit parallel users and defer obsolete cleanup',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'oronbox-runtime-leases-',
      );
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => root.path,
      );
      final obsolete = Directory('${root.path}/runtimes/cpython/old');
      await obsolete.create(recursive: true);
      final oldFile = File('${obsolete.path}/python.wasm');
      await oldFile.writeAsBytes([1]);
      final current = File(
        '${root.path}/${RuntimeAssetMaintenance.pythonRoot}/python.wasm',
      );
      await current.parent.create(recursive: true);
      await current.writeAsBytes([2]);
      final expired = File('${current.parent.path}/.staging/expired.part');
      await expired.parent.create(recursive: true);
      await expired.writeAsBytes([3]);
      await expired.setLastModified(
        DateTime.now().subtract(const Duration(days: 8)),
      );
      final recent = File('${current.parent.path}/.staging/recent.part');
      await recent.writeAsBytes([4]);
      final first = (await acquireAppDataLock(
        '${obsolete.path}/.usage',
        wait: true,
        shared: true,
      ))!;
      final second = (await acquireAppDataLock(
        '${obsolete.path}/.usage',
        wait: true,
        shared: true,
      ))!;
      addTearDown(() async {
        await first();
        await second();
        messenger.setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
        await root.delete(recursive: true);
      });
      await RuntimeAssetMaintenance.cleanupObsolete();
      expect(await oldFile.exists(), isTrue);
      await first();
      await RuntimeAssetMaintenance.cleanupObsolete();
      expect(await oldFile.exists(), isTrue);
      await second();
      await RuntimeAssetMaintenance.cleanupObsolete();
      expect(await oldFile.exists(), isFalse);
      expect(await current.readAsBytes(), [2]);
      expect(await expired.exists(), isFalse);
      expect(await recent.exists(), isTrue);
      final currentLease = (await acquireAppDataLock(
        '${current.parent.path}/.usage',
        wait: true,
        shared: true,
      ))!;
      try {
        await PythonRuntimeAssets.clearDownloaded();
        expect(await current.exists(), isTrue);
      } finally {
        await currentLease();
      }
      await PythonRuntimeAssets.clearDownloaded();
      expect(await current.exists(), isFalse);
    },
  );
}
