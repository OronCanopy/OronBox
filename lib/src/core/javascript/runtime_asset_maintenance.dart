import '../storage/app_data_directory.dart';

/// Runtime families own their revisions independently of user plugin data.
final class RuntimeAssetMaintenance {
  static const quickJsRoot = 'runtimes/quickjs-ng/0.18.0-wasi-p1';
  static const pythonRoot = 'runtimes/cpython/3.15.2-wasi-sdk-33';

  static Future<void> cleanupObsolete() async {
    final root = await openAppDataDirectory('runtimes');
    await root.exclusive(() async {
      final revisions = <String>{};
      final files = await root.files(includeTemporary: true);
      for (final file in files) {
        final parts = file.path.split('/');
        if (parts.length > 2 &&
            {'quickjs-ng', 'cpython'}.contains(parts.first)) {
          revisions.add('${parts[0]}/${parts[1]}');
        }
      }
      // Current revisions remain available even when no plugin is running.
      for (final revision in revisions) {
        if ('runtimes/$revision' == quickJsRoot ||
            'runtimes/$revision' == pythonRoot) {
          if ('runtimes/$revision' == pythonRoot) {
            final expiry = DateTime.now().subtract(const Duration(days: 7));
            final expired = files
                .where(
                  (file) =>
                      file.path.startsWith('$revision/.staging/') &&
                      file.modifiedAt?.isBefore(expiry) == true,
                )
                .toList();
            if (expired.isNotEmpty) {
              final directory = await openAppDataDirectory(pythonRoot);
              await directory.tryExclusive(() async {
                for (final file in expired) {
                  await directory.remove(
                    file.path.substring(revision.length + 1),
                  );
                }
              });
            }
          }
          continue;
        }
        final lease = await openAppDataDirectory('runtimes/$revision/.usage');
        await lease.tryExclusive(() async {
          final directory = await openAppDataDirectory('runtimes/$revision');
          await directory.tryExclusive(() async {
            for (final file in await directory.files(includeTemporary: true)) {
              await directory.remove(file.path);
            }
          });
        });
      }
    });
  }
}
