import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../storage/app_data_directory.dart';
import 'runtime_asset_maintenance.dart';

/// Shared readonly files are installed once per artifact revision, never once
/// per plugin. Compiled code remains in the existing compilation cache.
final class ScriptRuntimeAssets {
  static const quickJsHash =
      '2c218412cb8b17e46ee91bea7556ec38f5b9b6bd6312fddd3ceeed14aa71eaaa';
  static const quickJsRoot = RuntimeAssetMaintenance.quickJsRoot;

  static Future<String> quickJs() async {
    await RuntimeAssetMaintenance.cleanupObsolete();
    final store = await openAppDataDirectory(quickJsRoot);
    await store.exclusive(() async {
      final current = await store.read('qjs.wasm');
      if (current == null ||
          sha256.convert(current).toString() != quickJsHash) {
        final asset = await rootBundle.load('assets/wasm/quickjs.wasm');
        final bytes = asset.buffer.asUint8List(
          asset.offsetInBytes,
          asset.lengthInBytes,
        );
        if (sha256.convert(bytes).toString() != quickJsHash) {
          throw const FormatException('Bundled QuickJS checksum mismatch');
        }
        await store.write('qjs.wasm', bytes);
      }
      for (final name in [
        'zeppos.mjs',
        'astrobox.mjs',
        'astrobox.py',
        'host-catalog.json',
      ]) {
        final bytes = await rootBundle.load('assets/scripts/runtimes/$name');
        final content = bytes.buffer.asUint8List(
          bytes.offsetInBytes,
          bytes.lengthInBytes,
        );
        final previous = await store.read(name);
        if (previous == null ||
            sha256.convert(previous) != sha256.convert(content)) {
          await store.write(name, content);
        }
      }
      await store.write(
        'manifest.json',
        Uint8List.fromList(
          utf8.encode(jsonEncode({'version': '0.18.0', 'sha256': quickJsHash})),
        ),
      );
    });
    return '${(await getApplicationSupportDirectory()).path}/$quickJsRoot';
  }
}
