import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:webview_all/webview_all.dart';
import 'package:oronbox/src/core/errors/platform_capability_error.dart';
import 'package:oronbox/src/core/storage/app_data_directory.dart';

class WebViewStorage {
  @visibleForTesting
  static AppDataDirectory? directoryForTesting;
  static Future<T> _update<T>(
    Future<T> Function(Map<String, dynamic> state) action,
  ) async {
    final directory =
        directoryForTesting ?? await openAppDataDirectory('webview');
    return directory.exclusive(() async {
      final bytes = await directory.read('profiles.json');
      final state = bytes == null
          ? <String, dynamic>{'generation': '0', 'profiles': [], 'pending': []}
          : jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      try {
        return await action(state);
      } finally {
        await directory.write(
          'profiles.json',
          Uint8List.fromList(utf8.encode(jsonEncode(state))),
        );
      }
    });
  }

  static Future<WebViewProfile> open(
    String owner, {
    List<String> customSchemes = const [],
  }) async {
    final capabilities = await WebViewSession.getCapabilities();
    if (!capabilities.namedProfiles || !capabilities.relatedControllers) {
      throw const PlatformCapabilityError(
        'Isolated WebView storage unavailable',
      );
    }
    return _update((state) async {
      await _retry(state);
      final hash = sha256
          .convert(utf8.encode(owner))
          .toString()
          .substring(0, 32);
      final name = 'obwv_${state['generation']}_$hash';
      final profiles = (state['profiles'] as List).cast<String>();
      if (!profiles.contains(name)) state['profiles'] = [...profiles, name];
      final profile = await WebViewProfile.create(
        name: name,
        customSchemes: customSchemes,
      );
      if (profile == null) {
        throw const PlatformCapabilityError(
          'Isolated WebView storage unavailable',
        );
      }
      return profile;
    });
  }

  static Future<void> retryCleanup() => _update((state) => _retry(state));

  static Future<void> _retry(
    Map<String, dynamic> state, {
    bool strict = false,
  }) async {
    final manager = WebViewProfileManager();
    final remaining = <String>[];
    for (final name in (state['pending'] as List).cast<String>()) {
      final result = await manager.requestDeletion(name);
      switch (result.status) {
        case WebViewProfileDeletionStatus.deleted:
        case WebViewProfileDeletionStatus.notFound:
          break;
        case WebViewProfileDeletionStatus.failed:
        case WebViewProfileDeletionStatus.unsupported:
          if (strict) {
            throw const PlatformCapabilityError(
              'WebView cache cleanup unavailable',
            );
          }
          remaining.add(name);
        default:
          remaining.add(name);
      }
    }
    state['pending'] = remaining;
  }

  /// Retire old names so deferred deletion cannot restore an old login session.
  static Future<bool> clear() => _update((state) async {
    final manager = WebViewProfileManager();
    if (((state['profiles'] as List).isNotEmpty ||
            (state['pending'] as List).isNotEmpty) &&
        !(await manager.getCapabilities()).deletion) {
      throw const PlatformCapabilityError('WebView cache cleanup unavailable');
    }
    state['pending'] = {
      ...(state['pending'] as List).cast<String>(),
      ...(state['profiles'] as List).cast<String>(),
    }.toList();
    state['profiles'] = <String>[];
    state['generation'] = const Uuid()
        .v4()
        .replaceAll('-', '')
        .substring(0, 16);
    await _retry(state, strict: true);
    final legacy = await WebViewDataManager().clearAllWebsiteData();
    if (!legacy.isComplete) {
      throw const PlatformCapabilityError('WebView cache cleanup incomplete');
    }
    return (state['pending'] as List).isNotEmpty;
  });
}
