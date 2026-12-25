import 'dart:async';
import 'dart:convert';
import 'dart:io' show FileSystemException;

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../errors/coded_error.dart';
import '../network/app_http_transport.dart';
import '../network/github_cdn.dart';
import '../network/verified_download.dart';
import '../storage/app_data_directory.dart';
import '../wasm/wasi_command_session.dart';
import 'runtime_asset_maintenance.dart';

class PythonRuntimeFailure implements CodedError {
  const PythonRuntimeFailure(this.code);
  @override
  final String code;
  @override
  String get message => '';
  @override
  Object? get details => null;
  @override
  String toString() => code;
}

final class PythonRuntimeAssets {
  static const root = RuntimeAssetMaintenance.pythonRoot;
  static const bytes = 15528008;
  static const checksum =
      'b8a63559c56760bbdc310dedb74fd69d10bcbafae26b705bea0ad353ad256888';
  static const source =
      'https://github.com/brettcannon/cpython-wasi-build/releases/download/v3.15.2/python-3.15.2-wasi_sdk-33.zip';
  static Future<void>? _installation;
  static CancelToken? _activeCancel;
  static void cancelInstallation() => _activeCancel?.cancel();

  static Future<bool> installed() async {
    final store = await openAppDataDirectory(root);
    final manifest = await store.read('manifest.json');
    if (manifest == null) return false;
    try {
      final files = (jsonDecode(utf8.decode(manifest)) as Map)['files'] as Map;
      final sizes = {
        for (final file in await store.files()) file.path: file.bytes,
      };
      if (files.isEmpty) return false;
      for (final entry in files.entries) {
        final expected = entry.value as Map;
        if (sizes[entry.key] != expected['bytes']) return false;
        if ((await sha256.bind(store.readStream(entry.key as String)).first)
                .toString() !=
            expected['sha256']) {
          return false;
        }
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> clearDownloaded() async {
    cancelInstallation();
    final lease = await openAppDataDirectory('$root/.usage');
    await lease.tryExclusive(() async {
      final store = await openAppDataDirectory(root);
      await store.exclusive(() async {
        for (final file in await store.files(includeTemporary: true)) {
          await store.remove(file.path);
        }
      });
    });
  }

  static Future<void> cleanupUnused({bool clearStaging = false}) async {
    final store = await openAppDataDirectory(root);
    await store.tryExclusive(() async {
      final expiry = DateTime.now().subtract(const Duration(days: 7));
      for (final file in await store.files(includeTemporary: true)) {
        if (file.path.startsWith('.staging/') &&
            (clearStaging || file.modifiedAt?.isBefore(expiry) == true)) {
          await store.remove(file.path);
        }
      }
    });
  }

  static Future<String> require() async {
    if (!await installed()) {
      throw const PythonRuntimeFailure('plugin_python_runtime_missing');
    }
    return '${(await getApplicationSupportDirectory()).path}/$root';
  }

  static Future<void> install({
    required CancelToken cancel,
    required void Function(int received, bool preparing) onProgress,
    Dio? transport,
    GitHubCdn cdn = GitHubCdn.raw,
  }) {
    if (_installation case final pending?) return pending;
    _activeCancel = cancel;
    return _installation = _install(cancel, onProgress, transport, cdn)
        .whenComplete(() {
          _installation = null;
          _activeCancel = null;
        });
  }

  static Future<void> _install(
    CancelToken cancel,
    void Function(int, bool) progress,
    Dio? transport,
    GitHubCdn cdn,
  ) async {
    await RuntimeAssetMaintenance.cleanupObsolete();
    final store = await openAppDataDirectory(root);
    await store.exclusive(() async {
      if (await installed()) return;
      final staging = store.scope('.staging');
      final dio = transport ?? createAppHttpTransport();
      try {
        await downloadVerifiedFile(
          dio: dio,
          directory: staging,
          source: rewriteGithubCdnUri(Uri.parse(source), cdn),
          fallbackSource: cdn == GitHubCdn.raw ? null : Uri.parse(source),
          name: 'runtime.zip',
          bytes: bytes,
          checksum: checksum,
          cancel: cancel,
          onProgress: (n) => progress(n, false),
        );
        if (cancel.isCancelled) throw cancel.cancelError!;
        progress(bytes, true);
        final archive = await staging.read('runtime.zip');
        final files = await compute(_extract, archive!);
        final sizes = <String, Map<String, Object>>{};
        for (final file in files.entries) {
          if (cancel.isCancelled) throw cancel.cancelError!;
          await staging.write(file.key, file.value);
          sizes[file.key] = {
            'bytes': file.value.length,
            'sha256': sha256.convert(file.value).toString(),
          };
        }
        if (cancel.isCancelled) throw cancel.cancelError!;
        await _probe(
          '${(await getApplicationSupportDirectory()).path}/$root/.staging',
          cancel,
        );
        for (final name in sizes.keys) {
          await store.move('.staging/$name', name);
        }
        if (cancel.isCancelled) throw cancel.cancelError!;
        await store.write(
          'manifest.json',
          Uint8List.fromList(
            utf8.encode(
              jsonEncode({
                'version': '3.15.2',
                'archiveSha256': checksum,
                'files': sizes,
              }),
            ),
          ),
        );
        for (final file in await staging.files(includeTemporary: true)) {
          await staging.remove(file.path);
        }
      } on VerifiedDownloadException catch (error) {
        if (error.code == 'download_checksum') {
          throw const PythonRuntimeFailure('plugin_runtime_checksum_failed');
        }
        rethrow;
      } on FileSystemException catch (error) {
        if ({28, 112}.contains(error.osError?.errorCode)) {
          throw const PythonRuntimeFailure('plugin_runtime_storage_full');
        }
        rethrow;
      } finally {
        dio.close();
      }
    });
  }

  static Future<void> _probe(String path, CancelToken cancel) async {
    final command = await WasiCommandSession.start(
      owner: 'python.install',
      module: '$path/python.wasm',
      arguments: ['python', '--version'],
      environment: {'PYTHONHOME': '/python-runtime'},
      preopens: {'/python-runtime': path},
      decodeFrames: false,
    );
    final done = Completer<void>();
    final subscription = command.frames.listen(
      (event) {
        if (event['type'] == 'exit' && !done.isCompleted) done.complete();
      },
      onError: (Object error, StackTrace stack) {
        if (!done.isCompleted) done.completeError(error, stack);
      },
    );
    try {
      await Future.any([
        done.future,
        cancel.whenCancel.then<void>((error) => throw error),
      ]).timeout(const Duration(seconds: 30));
    } finally {
      await subscription.cancel();
      await command.close();
    }
  }

  static Map<String, Uint8List> _extract(Uint8List bytes) {
    if (sha256.convert(bytes).toString() != checksum) {
      throw const FormatException('Python archive checksum mismatch');
    }
    final files = <String, Uint8List>{};
    for (final file in ZipDecoder().decodeBytes(bytes, verify: true)) {
      if (!file.isFile) continue;
      if (file.name != 'python.wasm' &&
          !file.name.startsWith('lib/') &&
          file.name != 'LICENSE') {
        continue;
      }
      validateDataPath(file.name);
      if (file.isSymbolicLink || files.containsKey(file.name)) {
        throw const FormatException('Invalid Python archive member');
      }
      files[file.name] = Uint8List.fromList(file.content as List<int>);
    }
    if (!files.containsKey('python.wasm')) {
      throw const FormatException('Python interpreter is missing');
    }
    return files;
  }
}
