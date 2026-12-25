import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/features/plugins/storage/plugin_storage.dart';

void main() {
  group('PluginStoragePath', () {
    test('maps each virtual root to an isolated storage area', () {
      expect(
        PluginStoragePath.parse('/plugin/main.js').area,
        PluginStorageArea.package,
      );
      expect(
        PluginStoragePath.parse('/data/settings.json').area,
        PluginStorageArea.data,
      );
      expect(
        PluginStoragePath.parse('/cache/image.png').area,
        PluginStorageArea.cache,
      );
      expect(
        PluginStoragePath.parse('/temp/download.bin').area,
        PluginStorageArea.temporary,
      );
    });

    test(
      'NG file selection and queue aliases follow the effective mount policy',
      () {
        for (final prefix in ['data', 'cache']) {
          for (final path in [
            '$prefix/file',
            './$prefix/file',
            '/$prefix/file',
          ]) {
            expect(
              PluginStoragePath.resolveNg(path, mountStorage: true).virtualPath,
              '/$prefix/file',
            );
          }
          expect(
            PluginStoragePath.resolveNg(
              '$prefix/file',
              mountStorage: false,
            ).virtualPath,
            '/plugin/$prefix/file',
          );
          expect(
            () => PluginStoragePath.resolveNg(
              '/$prefix/file',
              mountStorage: false,
            ),
            throwsFormatException,
          );
        }
        expect(
          () =>
              PluginStoragePath.resolveNg('data/../secret', mountStorage: true),
          throwsFormatException,
        );
      },
    );

    test('rejects paths that can escape or hide inside storage metadata', () {
      for (final path in [
        'data/file',
        '/data/../secret',
        '/data/./secret',
        '/data//secret',
        r'/data\secret',
        '/data/secret\u0000suffix',
        '/unknown/file',
        '/data/.meta/host.json',
        '/data/.meta/permissions.json',
        '/data/.oronbox/permissions.json',
      ]) {
        expect(
          () => PluginStoragePath.parse(path),
          throwsFormatException,
          reason: path,
        );
      }
    });

    test('round-trips storage roots and nested paths', () {
      for (final path in [
        '/plugin',
        '/data',
        '/cache/nested/image.png',
        '/temp/session/output.bin',
      ]) {
        expect(PluginStoragePath.parse(path).virtualPath, path);
      }
    });
  });
}
