import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

const appStorageChannel = MethodChannel('org.oroncanopy.oronbox/app_storage');

class AppStoragePaths {
  AppStoragePaths({
    required this.support,
    required this.cache,
    required this.temporary,
    required this.pluginSupport,
    required this.pluginCache,
    this.additional = const [],
    this.webviews = const [],
    this.runtimeCaches = const [],
    this.webviewsComplete = false,
    this.temporaryShared = false,
  });
  final String support, cache, temporary, pluginSupport, pluginCache;
  final List<String> additional, webviews, runtimeCaches;
  final bool webviewsComplete;
  final bool temporaryShared;

  static Future<({String support, String cache, String temporary})>
  pluginRoots() async {
    final support = (await getApplicationSupportDirectory()).path;
    final cache = (await getApplicationCacheDirectory()).path;
    final plugin = _pluginPaths(support, cache);
    return (
      support: plugin.support,
      cache: plugin.cache,
      temporary: (await getTemporaryDirectory()).path,
    );
  }

  static Future<AppStoragePaths> current() async {
    final support = (await getApplicationSupportDirectory()).path;
    final cache = (await getApplicationCacheDirectory()).path;
    final temporary = (await getTemporaryDirectory()).path;
    final local = Platform.environment['LOCALAPPDATA'];
    final plugin = _pluginPaths(support, cache);
    final webviews = <String>[], additional = <String>[];
    final runtimeCaches = <String>[];
    var complete = false;
    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        final layout = await appStorageChannel.invokeMapMethod<String, Object?>(
          'paths',
        );
        webviews.addAll((layout?['webviews'] as List? ?? []).cast<String>());
        additional.addAll((layout?['roots'] as List? ?? []).cast<String>());
        runtimeCaches.addAll(
          (layout?['runtimeCaches'] as List? ?? []).cast<String>(),
        );
        complete = layout != null;
      } on MissingPluginException {
        // Older packages have no native layout.
      } on PlatformException {
        // Keep partial statistics when native paths are unavailable.
      }
    } else if (Platform.isWindows && local != null) {
      final executable = File(Platform.resolvedExecutable)
          .uri
          .pathSegments
          .last;
      final stem = executable.replaceFirst(
        RegExp(r'\.exe$', caseSensitive: false),
        '',
      );
      webviews.add('$local/webview_all_windows/$stem');
      complete = true;
    } else if (Platform.isLinux) {
      final name = File(Platform.resolvedExecutable).uri.pathSegments.last;
      final home = Platform.environment['HOME'];
      if (home != null) {
        webviews.add(
          '${Platform.environment['XDG_DATA_HOME'] ?? '$home/.local/share'}/$name/webview_all_profiles',
        );
        webviews.add(
          '${Platform.environment['XDG_CACHE_HOME'] ?? '$home/.cache'}/$name/webview_all_profiles',
        );
      }
    } else if (Platform.isIOS || Platform.isMacOS) {
      final library = (await getLibraryDirectory()).path;
      // Only app-owned locations; named WebKit stores need not live here.
      if (Platform.isIOS) {
        additional.add(library);
        webviews.add('$library/WebKit');
        webviews.add('$library/Cookies');
        webviews.add('$cache/WebKit');
      } else {
        final bundle = Directory(support).uri.pathSegments
            .where((s) => s.isNotEmpty)
            .last;
        webviews.add('$library/WebKit/$bundle');
        webviews.add('$library/HTTPStorages/$bundle');
        webviews.add('$cache/WebKit');
        additional.add('$library/Preferences/$bundle.plist');
      }
    }
    return AppStoragePaths(
      support: support,
      cache: cache,
      temporary: temporary,
      pluginSupport: plugin.support,
      pluginCache: plugin.cache,
      additional: additional,
      webviews: webviews,
      runtimeCaches: runtimeCaches,
      webviewsComplete: complete,
      // Must agree with the layout chosen above, not with the test host.
      temporaryShared:
          defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux,
    );
  }
}

({String support, String cache}) _pluginPaths(String support, String cache) {
  final local = Platform.environment['LOCALAPPDATA'];
  return (
    support: Platform.isWindows ? '${local ?? support}/OronBox' : support,
    cache: Platform.isWindows ? '${local ?? cache}/OronBox/cache' : cache,
  );
}
