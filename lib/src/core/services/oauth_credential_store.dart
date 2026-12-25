import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:oronbox/src/core/storage/credential_file.dart';

import 'shared_prefs_service.dart';

/// The paired OronBox session and BandBBS token are committed together.
class OAuthCredentialStore {
  static const _file = CredentialFile('credentials', 'oauth.json');
  static final _transactionKey = Object();
  static const _legacy = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );
  static const _bundleKey = 'oronbox.oauth.credentials';
  static const sessionKey = 'oronbox.session.token';
  static const readTokenKey = 'bandbbs.oauth.token';

  // Existing callers group operations with locked(). Reuse only the transaction
  // belonging to that async context, never another concurrent login operation.
  static Future<T> locked<T>(Future<T> Function() action) {
    final transaction = Zone.current[_transactionKey] as CredentialTransaction?;
    if (transaction?.isActive == true) return action();
    return _file.transaction(
      (transaction) =>
          runZoned(action, zoneValues: {_transactionKey: transaction}),
    );
  }

  static CredentialTransaction get _transaction =>
      Zone.current[_transactionKey] as CredentialTransaction;

  static Future<String?> _readLegacyBundle() async {
    final raw = await _legacy.read(key: _bundleKey);
    if (raw != null) {
      _decodeBundle(raw);
      return raw;
    }
    final prefs = SharedPrefsService.instance;
    if (prefs.isInitialized) await prefs.reload();
    final values = <String, String>{};
    for (final key in [sessionKey, readTokenKey]) {
      final value =
          await _legacy.read(key: key) ??
          (prefs.isInitialized ? prefs.getString(key) : null);
      if (value != null) values[key] = value;
    }
    return jsonEncode(values);
  }

  static Map<String, dynamic> _decodeBundle(String raw) {
    final decoded = decodeCredentialObject(raw);
    if (decoded.values.any((value) => value is! String)) {
      throw const FormatException('Invalid OAuth credentials');
    }
    return decoded;
  }

  static Future<Map<String, dynamic>> _bundle() async {
    final raw = await _transaction.readMigrating(_bundleKey, _readLegacyBundle);
    return raw == null ? {} : _decodeBundle(raw);
  }

  static Future<String?> read(String key) =>
      locked(() async => (await _bundle())[key] as String?);

  static Future<void> write(String key, String value) => locked(() async {
    final values = await _bundle();
    values[key] = value;
    _transaction.write(_bundleKey, jsonEncode(values));
    await _transaction.flush();
  });

  static Future<void> writePair(String session, String? readToken) =>
      locked(() async {
        _transaction.write(
          _bundleKey,
          jsonEncode({
            sessionKey: session,
            if (readToken != null) readTokenKey: readToken,
          }),
        );
        await _transaction.flush();
      });

  static Future<void> remove(String key) => locked(() async {
    final values = await _bundle();
    values.remove(key);
    _transaction.write(_bundleKey, jsonEncode(values));
    await _transaction.flush();
  });

  static Future<void> clear() => locked(() async {
    _transaction.write(_bundleKey, '{}');
    await _transaction.flush();
  });
}

class ProviderCredentialStore {
  const ProviderCredentialStore();
  static const _file = CredentialFile('credentials', 'providers.json');
  static const _legacy = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );

  Future<String?> _readLegacy(String key) async {
    final raw = await _legacy.read(key: key);
    if (raw != null) decodeCredentialObject(raw);
    return raw;
  }

  Future<String?> read({required String key}) => _file.transaction(
    (transaction) => transaction.readMigrating(key, () => _readLegacy(key)),
  );
  Future<void> write({required String key, required String value}) =>
      _file.transaction((transaction) async => transaction.write(key, value));

  Future<bool> compareAndWrite({
    required String key,
    required String? expected,
    required String? value,
  }) => _file.transaction((transaction) async {
    final current = await transaction.readMigrating(
      key,
      () => _readLegacy(key),
    );
    if (current != expected) return false;
    transaction.write(key, value);
    return true;
  });

  Future<void> delete({required String key}) =>
      _file.transaction((transaction) async => transaction.write(key, null));
}
