import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/features/plugins/domain/plugin_package.dart';

void main() {
  group('PluginPackageReader', () {
    test('reads valid WebAssembly plugins', () {
      final package = const PluginPackageReader().read(
        _package(entry: 'plugin.wasm'),
      );

      expect(package.manifest.id, 'org.example.plugin');
      expect(package.manifest.runtime, PluginRuntimeType.wasm);
      expect(package.files['plugin.wasm'], isNotNull);
      expect(
        package.files['plugin.wasm']!.sublist(0, 4),
        equals([0, 97, 115, 109]),
      );
    });

    test(
      'rejects legacy WASM manifests but reads their installed metadata',
      () {
        const reader = PluginPackageReader();
        expect(
          () => reader.read(_package(runtime: 'wasm', entry: 'plugin.wasm')),
          throwsFormatException,
        );
        expect(
          () => reader.read(_package(entry: 'plugin.wasm', wasiVersion: null)),
          throwsFormatException,
        );
        final metadata = Uint8List.fromList(
          utf8.encode(
            jsonEncode({
              'name': 'Old',
              'runtime': 'wasm',
              'entry': 'plugin.wasm',
            }),
          ),
        );
        expect(
          reader.readManifest(metadata, allowRetired: true).retired,
          isTrue,
        );
      },
    );

    for (final runtime in ['js', 'hybrid']) {
      test(
        'rejects new $runtime packages but retains retired metadata for removal',
        () {
          final reader = const PluginPackageReader();
          expect(
            () => reader.read(
              _package(
                runtime: runtime,
                entry: 'main.js',
                entryBytes: utf8.encode('script'),
              ),
            ),
            throwsFormatException,
          );
          final manifest = reader.readManifest(
            Uint8List.fromList(
              utf8.encode(
                jsonEncode({
                  'name': 'Old',
                  'id': 'old',
                  'runtime': runtime,
                  'entry': 'main.js',
                }),
              ),
            ),
            allowRetired: true,
          );
          expect(manifest.toJson()['retired'], true);
        },
      );
    }

    test('rejects non-wasm runtime in manifest', () {
      expect(
        () => const PluginPackageReader().read(
          _package(runtime: 'js', entry: 'plugin.wasm'),
        ),
        throwsFormatException,
      );
    });

    test('rejects non-wasm entry file extensions', () {
      expect(
        () => const PluginPackageReader().read(_package(entry: 'main.js')),
        throwsFormatException,
      );
    });

    test('preserves forward-compatible permissions without throwing', () {
      final package = const PluginPackageReader().read(
        _package(
          entry: 'plugin.wasm',
          permissions: const ['os.device-id', 'request'],
        ),
      );
      expect(
        package.manifest.permissions,
        containsAll(['os.device-id', 'request']),
      );
    });

    test('rejects a WASM entry without the WebAssembly magic header', () {
      expect(
        () => const PluginPackageReader().read(
          _package(entry: 'plugin.wasm', entryBytes: const [1, 2, 3, 4]),
        ),
        throwsFormatException,
      );
    });

    test('rejects archive entries that escape the package root', () {
      expect(
        () => const PluginPackageReader().read(
          _package(entry: 'plugin.wasm', archiveEntryName: '../plugin.wasm'),
        ),
        throwsFormatException,
      );
    });

    test('rejects a manifest whose runtime entry is missing', () {
      expect(
        () => const PluginPackageReader().read(
          _package(entry: 'plugin.wasm', includeEntry: false),
        ),
        throwsFormatException,
      );
    });

    test('validates and matches install_extensions without claiming builtin types', () {
      final package = const PluginPackageReader().read(
        _package(
          apiLevel: 4,
          entry: 'plugin.wasm',
          installExtensions: const ['.Demo', 'abc'],
        ),
      );
      expect(package.manifest.handlesInstallFile('my.file.DEMO'), isTrue);
      expect(package.manifest.handlesInstallFile('my.abc'), isTrue);
      expect(package.manifest.handlesInstallFile('.demo'), isFalse);
      expect(package.manifest.handlesInstallFile('x.demo.zip'), isFalse);
      expect(package.manifest.toJson()['installExtensions'], ['.Demo', 'abc']);

      expect(
        () => const PluginPackageReader().read(
          _package(
            apiLevel: 3,
            entry: 'plugin.wasm',
            installExtensions: const ['demo'],
          ),
        ),
        throwsFormatException,
      );
      expect(
        () => const PluginPackageReader().read(
          _package(
            apiLevel: 4,
            storageDirs: false,
            entry: 'plugin.wasm',
            installExtensions: const ['demo'],
          ),
        ),
        throwsFormatException,
      );
      for (final bad in const ['*', '', '.', 'a/b', '.ABP', 'ZIP', 'face']) {
        expect(
          () => const PluginPackageReader().read(
            _package(
              apiLevel: 4,
              entry: 'plugin.wasm',
              installExtensions: [bad],
            ),
          ),
          throwsFormatException,
        );
      }
    });
  });
}

Uint8List _package({
  int apiLevel = 1,
  String? runtime,
  int? wasiVersion = 3,
  required String entry,
  List<String> permissions = const [],
  List<String> installExtensions = const [],
  bool? storageDirs,
  List<int>? entryBytes,
  String? archiveEntryName,
  bool includeEntry = true,
}) {
  final manifest = <String, Object?>{
    'id': 'org.example.plugin',
    'name': 'Example Plugin',
    'version': '1.0.0',
    'author': 'OronBox',
    'description': 'Test plugin',
    'api_level': apiLevel,
    if (runtime != null) 'runtime': runtime,
    if (wasiVersion != null) 'wasi_version': wasiVersion,
    'entry': entry,
    'permissions': permissions,
    if (installExtensions.isNotEmpty) 'install_extensions': installExtensions,
    if (storageDirs != null) 'storage_dirs': storageDirs,
  };
  final content =
      entryBytes ??
      (entry.endsWith('.wasm')
          ? const <int>[0, 97, 115, 109, 1, 0, 0, 0]
          : utf8.encode('export {}'));
  final manifestBytes = utf8.encode(jsonEncode(manifest));
  final archive = Archive()
    ..addFile(
      ArchiveFile('manifest.json', manifestBytes.length, manifestBytes),
    );
  if (includeEntry) {
    archive.addFile(
      ArchiveFile(archiveEntryName ?? entry, content.length, content),
    );
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}
