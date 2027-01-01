import 'package:oronbox/src/core/network/github_cdn.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:dio/dio.dart';
import 'package:oronbox/src/core/network/app_http_transport.dart';
import 'package:oronbox/src/features/plugins/application/plugin_repository.dart';
import 'package:oronbox/src/features/plugins/domain/plugin_package.dart';

class AstroBoxNgPluginRepository implements PluginRepository {
  AstroBoxNgPluginRepository({Dio? dio})
    : _dio = dio ?? createAppHttpTransport(githubCdn: () => GitHubCdn.auto);

  static const primaryIndexUrl =
      'https://raw.githubusercontent.com/AstralSightStudios/AstroBox-NG-Plugin-Repo/main/index.json';
  static const fallbackIndexUrl =
      'https://fastly.jsdelivr.net/gh/AstralSightStudios/AstroBox-NG-Plugin-Repo@main/index.json';

  final Dio _dio;
  List<PluginCatalogEntry>? _cachedEntries;
  final Map<String, _AbNgPluginSourceMetadata> _metadataMap = {};

  @override
  String get id => 'astrobox_ng';

  @override
  String get displayName => 'AstroBox-NG';

  @override
  Future<List<PluginCatalogEntry>> load({bool force = false}) async {
    if (!force && _cachedEntries != null) {
      return _cachedEntries!;
    }

    Map<String, dynamic>? responseData;
    Object? failure;
    for (final endpoint in [primaryIndexUrl, fallbackIndexUrl]) {
      try {
        final response = await _dio.get<String>(
          endpoint,
          options: Options(responseType: ResponseType.plain),
        );
        final value = jsonDecode(response.data!);
        if (value is! Map<String, dynamic> || value['plugins'] is! List) {
          throw const FormatException('Invalid AstroBox-NG plugin index');
        }
        responseData = value;
        break;
      } on DioException catch (error) {
        if (error.type == DioExceptionType.cancel) rethrow;
        failure = error;
      } on FormatException catch (error) {
        failure = error;
      }
    }
    if (responseData == null) throw failure!;

    final rawPlugins = responseData['plugins'] as List;
    final entries = <PluginCatalogEntry>[];
    _metadataMap.clear();

    for (var i = 0; i < rawPlugins.length; i++) {
      final item = rawPlugins[i];
      if (item is! Map<String, dynamic>) continue;
      final rawRepo = (item['repo'] ?? '').toString();
      final folder = (item['folder'] ?? '').toString();
      final manifest = item['manifest'];
      if (manifest is! Map<String, dynamic>) continue;

      final PluginManifest identity;
      try {
        identity = const PluginPackageReader().readManifest(
          Uint8List.fromList(utf8.encode(jsonEncode(manifest))),
        );
      } on FormatException {
        continue;
      }
      final name = identity.name;
      final version = identity.version;
      final description = (manifest['description'] ?? '').toString().trim();
      final author = (manifest['author'] ?? '').toString().trim();
      final iconName = (manifest['icon'] ?? '').toString().trim();
      final permissions = (manifest['permissions'] as List? ?? [])
          .map((e) => e.toString())
          .toList(growable: false);
      final normalizedBase = _buildFolderBase(rawRepo, folder);
      final iconUrl = iconName.isNotEmpty ? '$normalizedBase$iconName' : null;
      final pluginId = 'abng_${name.hashCode.toRadixString(16)}';

      final meta = _AbNgPluginSourceMetadata(
        baseUrl: normalizedBase,
        manifestRaw: manifest,
        identity: identity,
      );
      _metadataMap[pluginId] = meta;

      entries.add(
        PluginCatalogEntry(
          source: id,
          id: pluginId,
          installedId: identity.id,
          runtime: identity.runtime.name,
          name: name,
          version: version,
          author: author,
          description: description,
          permissions: permissions,
          iconUrl: iconUrl,
        ),
      );
    }

    _cachedEntries = entries;
    return entries;
  }

  @override
  Future<Uint8List> download(PluginCatalogEntry entry) async {
    final meta = _metadataMap[entry.id];
    if (meta == null) {
      throw StateError('Plugin metadata not found for entry ${entry.id}');
    }

    var manifest = meta.manifestRaw;
    final indexed = meta.identity;
    if (indexed.apiLevel == 5) {
      final bytes = await _downloadFile('${meta.baseUrl}manifest.json');
      final published = const PluginPackageReader().readManifest(bytes);
      if (published.name != entry.name ||
          published.version != entry.version ||
          published.apiLevel != indexed.apiLevel ||
          published.runtime != indexed.runtime ||
          published.entry != indexed.entry ||
          !indexed.permissions.toSet().containsAll(published.permissions) ||
          (manifest['id'] != null && published.id != indexed.id)) {
        throw const PluginPackageInvalid(
          'Plugin manifest does not match the catalog',
        );
      }
      // The index omits V5 fields. Keep the market installation ID across upgrades.
      manifest = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      manifest['id'] = entry.installedId;
    }
    final archive = Archive();
    final manifestBytes = utf8.encode(jsonEncode(manifest));
    archive.addFile(
      ArchiveFile('manifest.json', manifestBytes.length, manifestBytes),
    );
    final files = <String>{
      indexed.entry,
      if (manifest['icon'] case final String icon) icon,
      ...?(manifest['additional_files'] as List?)?.cast<String>(),
      if (manifest['web_entry'] case final String web) web,
    };
    for (final file in files) {
      if (file.isEmpty) continue;
      final base = Uri.parse(meta.baseUrl);
      final uri = base.resolveUri(Uri(path: file));
      if (!uri.toString().startsWith(base.toString()) ||
          file == 'manifest.json') {
        throw const PluginPackageInvalid('Invalid plugin file path');
      }
      final bytes = await _downloadFile(uri.toString());
      archive.addFile(ArchiveFile(file, bytes.length, bytes));
    }

    final encodedZip = ZipEncoder().encode(archive);
    return Uint8List.fromList(encodedZip);
  }

  Future<Uint8List> _downloadFile(String url) async {
    final res = await _dio.get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(res.data!);
  }

  static String _buildFolderBase(String repoRaw, String folder) {
    var repo = repoRaw.trim();
    if (repo.startsWith('https://github.com/')) {
      repo = repo.replaceFirst(
        'https://github.com/',
        'https://raw.githubusercontent.com/',
      );
      if (!repo.contains('/refs/heads/') && !repo.contains('/raw/')) {
        repo = '$repo/refs/heads/main/';
      }
    }
    if (!repo.endsWith('/')) repo = '$repo/';
    final cleanFolder = folder.trim().replaceAll(RegExp(r'^/+|/+$'), '');
    return cleanFolder.isNotEmpty ? '$repo$cleanFolder/' : repo;
  }
}

class _AbNgPluginSourceMetadata {
  const _AbNgPluginSourceMetadata({
    required this.baseUrl,
    required this.manifestRaw,
    required this.identity,
  });

  final String baseUrl;
  final Map<String, dynamic> manifestRaw;
  final PluginManifest identity;
}
