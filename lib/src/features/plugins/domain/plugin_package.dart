import 'package:oronbox/src/core/errors/coded_error.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';

import 'plugin_permission.dart';

enum PluginRuntimeType { wasm, javascript, python, js, hybrid }

class PluginPackageInvalid extends FormatException implements CodedError {
  const PluginPackageInvalid(super.message);
  @override
  String get code => 'plugin_invalid';
  @override
  Object? get details => null;
}

class PluginFormatRetired extends FormatException implements CodedError {
  const PluginFormatRetired() : super('This plugin format has been retired');
  @override
  String get code => 'plugin_format_retired';
  @override
  Object? get details => null;
}

extension PluginRuntimeTypeJson on PluginRuntimeType {
  String get manifestValue => name;
}

class PluginManifest {
  const PluginManifest({
    required this.id,
    required this.name,
    required this.version,
    required this.author,
    required this.description,
    required this.apiLevel,
    required this.runtime,
    this.retired = false,
    required this.entry,
    required this.permissions,
    this.website,
    this.iconPath,
    this.webEntry,
    this.storageDirs,
    this.installExtensions = const [],
    this.i18n,
    this.enableSettingsButton,
    this.disableDefaultPadding,
  });

  final String id;
  final String name;
  final String version;
  final String author;
  final String description;
  final int apiLevel;
  final PluginRuntimeType runtime;
  final bool retired;
  final String entry;
  final List<String> permissions;
  final String? website;
  final String? iconPath;
  final String? webEntry;
  final bool? storageDirs;
  final List<String> installExtensions;
  final Map<String, Object?>? i18n;
  final bool? enableSettingsButton;
  final bool? disableDefaultPadding;

  /// Whether this plugin claims local dropped files matching [path].
  bool handlesInstallFile(String path) {
    final name = path.split(RegExp(r'[/\\]')).last;
    final dot = name.lastIndexOf('.');
    if (dot <= 0 || dot == name.length - 1) return false;
    final ext = name.substring(dot + 1).toLowerCase();
    return installExtensions.any(
      (entry) =>
          validInstallExtension(entry) &&
          (entry.startsWith('.') ? entry.substring(1) : entry).toLowerCase() ==
              ext,
    );
  }

  static const _reservedInstallExtensions = <String>{
    'abp',
    'crpack',
    'canopus',
    'rpk',
    'face',
    'bin',
    'zip',
    'pkg',
    'mwz',
    'abtheme',
  };

  static final _installExtensionPattern = RegExp(r'^[A-Za-z0-9_-]{1,32}$');

  static bool validInstallExtension(String value) {
    final ext = value.startsWith('.') ? value.substring(1) : value;
    return _installExtensionPattern.hasMatch(ext) &&
        !_reservedInstallExtensions.contains(ext.toLowerCase());
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'version': version,
    'author': author,
    'description': description,
    'apiLevel': apiLevel,
    'runtime': runtime.manifestValue,
    if (retired) 'retired': true,
    'entry': entry,
    'permissions': permissions,
    if (website != null) 'website': website,
    if (iconPath != null) 'iconPath': iconPath,
    if (webEntry != null) 'webEntry': webEntry,
    if (storageDirs != null) 'storageDirs': storageDirs,
    if (installExtensions.isNotEmpty) 'installExtensions': installExtensions,
    if (i18n != null) 'i18n': i18n,
    if (enableSettingsButton != null)
      'enableSettingsButton': enableSettingsButton,
    if (disableDefaultPadding != null)
      'disableDefaultPadding': disableDefaultPadding,
  };
}

class InstalledPlugin {
  const InstalledPlugin({
    required this.manifest,
    required this.entryBytes,
    required this.config,
    this.iconBase64,
  });

  final PluginManifest manifest;
  final Uint8List entryBytes;
  final Map<String, Object?> config;
  final String? iconBase64;

  InstalledPlugin copyWith({Map<String, Object?>? config}) => InstalledPlugin(
    manifest: manifest,
    entryBytes: entryBytes,
    config: config ?? this.config,
    iconBase64: iconBase64,
  );

  Map<String, Object?> summaryJson({bool includeIcon = true}) => {
    ...manifest.toJson(),
    if (includeIcon && iconBase64 != null) 'icon': iconBase64,
  };
}

class PluginPackage {
  const PluginPackage({required this.manifest, required this.files});

  final PluginManifest manifest;
  final Map<String, Uint8List> files;

  InstalledPlugin installed({Map<String, Object?> config = const {}}) {
    final sourceBytes = files[manifest.entry];
    if (sourceBytes == null) {
      throw PluginPackageInvalid('ABP entry is missing: ${manifest.entry}');
    }
    final iconBytes = manifest.iconPath == null
        ? null
        : files[manifest.iconPath];
    return InstalledPlugin(
      manifest: manifest,
      entryBytes: Uint8List.fromList(sourceBytes),
      config: config,
      iconBase64: iconBytes == null ? null : base64Encode(iconBytes),
    );
  }
}

class PluginPackageReader {
  const PluginPackageReader();

  T _parse<T>(T Function() parse) {
    try {
      return parse();
    } on CodedError {
      rethrow;
    } catch (error) {
      if (error is Exception || error is TypeError || error is RangeError) {
        throw PluginPackageInvalid(error.toString());
      }
      rethrow;
    }
  }

  PluginPackage read(Uint8List bytes) => _parse(() => _read(bytes));

  PluginPackage _read(Uint8List bytes) {
    if (bytes.isEmpty) {
      throw const FormatException('Empty ABP package');
    }

    final archive = ZipDecoder().decodeBytes(bytes, verify: true);
    final entries = <String, Uint8List>{};
    for (final file in archive) {
      if (!file.isFile) continue;
      final name = _normalizePath(file.name);
      if (entries.containsKey(name)) {
        throw FormatException('Duplicate ABP entry: $name');
      }
      entries[name] = Uint8List.fromList(file.content as List<int>);
    }

    final manifestBytes = entries['manifest.json'];
    if (manifestBytes == null) {
      throw const FormatException('ABP manifest.json is missing');
    }
    final manifest = _readManifest(manifestBytes);
    if (!entries.containsKey(manifest.entry)) {
      throw FormatException('ABP entry is missing: ${manifest.entry}');
    }
    final wasm = entries[manifest.entry]!;
    if (manifest.runtime == PluginRuntimeType.wasm &&
        (wasm.length < 4 ||
            wasm[0] != 0x00 ||
            wasm[1] != 0x61 ||
            wasm[2] != 0x73 ||
            wasm[3] != 0x6d)) {
      throw const FormatException(
        'Plugin entry has an invalid WebAssembly header',
      );
    }
    if (manifest.iconPath != null && !entries.containsKey(manifest.iconPath)) {
      throw FormatException('ABP icon is missing: ${manifest.iconPath}');
    }
    if (manifest.webEntry case final webEntry?) {
      final html = entries[webEntry];
      if (html == null || html.isEmpty || html.length > 8 * 1024 * 1024) {
        throw const FormatException('Plugin web entry is missing or invalid');
      }
      utf8.decode(html);
    }
    return PluginPackage(manifest: manifest, files: Map.unmodifiable(entries));
  }

  PluginManifest readManifest(
    Uint8List manifestBytes, {
    bool allowRetired = false,
  }) => _parse(() => _readManifest(manifestBytes, allowRetired: allowRetired));

  PluginManifest _readManifest(
    Uint8List manifestBytes, {
    bool allowRetired = false,
  }) {
    final raw = jsonDecode(utf8.decode(manifestBytes));
    if (raw is! Map) throw const FormatException('Invalid ABP manifest');
    final json = raw.cast<String, Object?>();
    final apiLevel = (json['api_level'] as num?)?.toInt() ?? 1;
    final name = _requiredString(json, 'name');
    final rawRuntime = json['runtime']?.toString().trim();
    // API 5 adds script runtimes; explicit runtime fields in older formats remain retired.
    final wasiVersion = json['wasi_version'];
    final officialV5 =
        apiLevel == 5 &&
        {null, '', 'component', 'javascript', 'python'}.contains(rawRuntime);
    if (apiLevel == 5 &&
        (!officialV5 || wasiVersion is! int || wasiVersion < 0)) {
      throw const FormatException('Invalid API 5 runtime or WASI version');
    }
    final retired =
        !officialV5 &&
        (rawRuntime?.isNotEmpty == true ||
            wasiVersion is! int ||
            wasiVersion < 1);
    if (retired && !allowRetired) {
      throw const PluginFormatRetired();
    }
    final runtime = switch (rawRuntime) {
      'component' when officialV5 => PluginRuntimeType.wasm,
      'javascript' when officialV5 => PluginRuntimeType.javascript,
      'python' when officialV5 => PluginRuntimeType.python,
      null || '' || 'wasm' => PluginRuntimeType.wasm,
      'js' when allowRetired => PluginRuntimeType.js,
      'hybrid' when allowRetired => PluginRuntimeType.hybrid,
      _ => throw FormatException('Unsupported plugin runtime: $rawRuntime'),
    };
    final entry = _normalizePath(
      json['entry']?.toString().trim().isNotEmpty == true
          ? json['entry']!.toString()
          : runtime == PluginRuntimeType.wasm
          ? 'plugin.wasm'
          : 'main.js',
    );
    final iconPath = json['icon']?.toString().trim();
    final normalizedIcon = iconPath == null || iconPath.isEmpty
        ? null
        : _normalizePath(iconPath);
    final id = _extractPluginId(json, name);
    final suffix = entry.split('.').last.toLowerCase();
    final validSuffix = switch (runtime) {
      PluginRuntimeType.wasm => suffix == 'wasm',
      PluginRuntimeType.python => suffix == 'py',
      PluginRuntimeType.javascript => {'js', 'mjs'}.contains(suffix),
      _ => {'js', 'mjs', 'cjs'}.contains(suffix),
    };
    if (!validSuffix) {
      throw FormatException(
        'Invalid entry extension for ${runtime.name}: $entry',
      );
    }
    final web = json['web_entry'];
    if (apiLevel == 5 &&
        web != null &&
        (web is! String ||
            !web.endsWith('.html') ||
            web == entry ||
            web == normalizedIcon)) {
      throw const FormatException('Invalid plugin web entry');
    }
    final rawI18n = json['i18n'];
    final i18n = rawI18n is Map ? rawI18n.cast<String, Object?>() : null;
    final storageDirs = json['storage_dirs'] as bool?;
    final rawInstallExtensions = json['install_extensions'];
    final installExtensions = rawInstallExtensions is List
        ? rawInstallExtensions
              .map((value) => value.toString())
              .toList(growable: false)
        : const <String>[];
    if (installExtensions.isNotEmpty) {
      if (apiLevel < 4 || storageDirs == false) {
        throw const FormatException(
          'install_extensions requires API Level 4+ and cache access',
        );
      }
      if (!installExtensions.every(PluginManifest.validInstallExtension)) {
        throw const FormatException(
          'Invalid or reserved install_extensions entry',
        );
      }
    }
    final permissions =
        (json['permissions'] as List?)
            ?.map((value) => value.toString())
            .where((value) => !isRetiredPluginPermission(value))
            .toSet()
            .toList(growable: false) ??
        const <String>[];

    return PluginManifest(
      id: id,
      name: name,
      version: json['version']?.toString().trim().isNotEmpty == true
          ? json['version']!.toString().trim()
          : '1.0.0',
      author: json['author']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      apiLevel: apiLevel,
      runtime: runtime,
      retired: retired,
      entry: entry,
      permissions: permissions,
      website: json['website']?.toString(),
      iconPath: normalizedIcon,
      webEntry: apiLevel == 5 && json['web_entry'] != null
          ? _normalizePath(json['web_entry'] as String)
          : null,
      storageDirs: storageDirs,
      installExtensions: installExtensions,
      i18n: i18n,
      enableSettingsButton:
          json['enableSettingsButton'] as bool? ??
          json['enable_settings_button'] as bool?,
      disableDefaultPadding: json['disable_default_padding'] as bool?,
    );
  }

  String _extractPluginId(Map<String, Object?> json, String name) {
    final rawId = json['id']?.toString().trim();
    if (rawId != null &&
        rawId.isNotEmpty &&
        RegExp(r'^[a-z0-9_.-]+$', caseSensitive: false).hasMatch(rawId)) {
      return rawId.toLowerCase();
    }
    return pluginIdFromName(name);
  }

  static String pluginIdFromName(String name) {
    final hash = sha256.convert(utf8.encode(name)).toString().substring(0, 8);
    final slug = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return '${slug.isEmpty ? 'plugin' : slug}-$hash';
  }

  String _normalizePath(String value) {
    final path = value.replaceAll('\\', '/');
    final parts = path.split('/');
    if (path.startsWith('/') ||
        path.contains('\x00') ||
        parts.any(
          (part) => part == '..' || part.isEmpty || part.contains(':'),
        )) {
      throw FormatException('Unsafe ABP path: $value');
    }
    return parts.where((part) => part != '.').join('/');
  }

  String _requiredString(Map<String, Object?> json, String key) {
    final value = json[key]?.toString().trim() ?? '';
    if (value.isEmpty) throw FormatException('ABP $key is missing');
    return value;
  }
}
