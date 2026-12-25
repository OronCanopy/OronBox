import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'app_data_directory.dart';

/// Atomic credential transactions. Each file owns an independent directory lock.
class CredentialFile {
  const CredentialFile(this.namespace, this.name);
  final String namespace;
  final String name;

  @visibleForTesting
  static Future<AppDataDirectory> Function(String)? directoryOpenerForTesting;

  static Future<AppDataDirectory> openDirectory(String namespace) =>
      directoryOpenerForTesting?.call(namespace) ??
      openAppDataDirectory(namespace);

  Future<T> transaction<T>(
    Future<T> Function(CredentialTransaction transaction) action,
  ) async {
    final lock = await openDirectory(
      '$namespace/.locks/${name.split('.').first}',
    );
    return lock.exclusive(() async {
      final directory = await openDirectory(namespace);
      final bytes = await directory.read(name);
      final values = <String, String?>{};
      if (bytes != null) {
        Map<String, dynamic> root;
        try {
          root = decodeCredentialObject(utf8.decode(bytes));
        } on FormatException {
          throw const FormatException('Invalid credential file');
        }
        if (root['version'] != 1 || root['values'] is! Map) {
          throw const FormatException('Invalid credential file');
        }
        for (final entry in (root['values'] as Map).entries) {
          if (entry.key is! String ||
              entry.value != null && entry.value is! String) {
            throw const FormatException('Invalid credential value');
          }
          values[entry.key as String] = entry.value as String?;
        }
      }
      final transaction = CredentialTransaction._(values, () async {
        final encoded = utf8.encode(
          jsonEncode({'version': 1, 'values': values}),
        );
        await directory.write(name, Uint8List.fromList(encoded));
        final persisted = await directory.read(name);
        if (persisted == null || !listEquals(encoded, persisted)) {
          throw StateError('Credential file verification failed');
        }
      });
      try {
        final result = await action(transaction);
        await transaction.flush();
        return result;
      } finally {
        transaction._active = false;
      }
    });
  }
}

class CredentialTransaction {
  CredentialTransaction._(this._values, this._persist);
  final Future<void> Function() _persist;
  final Map<String, String?> _values;
  bool _dirty = false;
  bool _active = true;
  bool get isActive => _active;

  String? read(String key) {
    _checkActive();
    return _values[key];
  }

  Future<String?> readMigrating(
    String key,
    Future<String?> Function() readLegacy,
  ) async {
    _checkActive();
    if (_values.containsKey(key)) return _values[key];
    final value = await readLegacy();
    write(key, value);
    return value;
  }

  // Null is durable: deleted or absent records must not be imported again.
  void write(String key, String? value) {
    _checkActive();
    _values[key] = value;
    _dirty = true;
  }

  /// Existing account flows must persist a write before updating visible state.
  Future<void> flush() async {
    _checkActive();
    if (!_dirty) return;
    await _persist();
    _dirty = false;
  }

  void _checkActive() {
    if (!_active) throw StateError('Credential transaction has ended');
  }
}

Map<String, dynamic> decodeCredentialObject(String raw) {
  Object? value;
  try {
    value = jsonDecode(raw);
  } on FormatException {
    throw const FormatException('Invalid stored credentials');
  }
  if (value is! Map || value.keys.any((key) => key is! String)) {
    throw const FormatException('Invalid stored credentials');
  }
  return value.cast<String, dynamic>();
}
