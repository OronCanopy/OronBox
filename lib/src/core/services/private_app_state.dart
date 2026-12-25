import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:oronbox/src/core/errors/coded_error.dart';
import 'package:oronbox/src/core/logging/logging_service.dart';
import 'package:oronbox/src/core/storage/app_data_directory.dart';
import 'package:oronbox/src/core/storage/credential_file.dart';

import 'shared_prefs_service.dart';

class PrivateStateException implements CodedError {
  const PrivateStateException(this.code);
  @override
  final String code;
  @override
  String get message => '';
  @override
  Object? get details => null;
  @override
  String toString() => code;
}

/// Small account and pairing records; bulk data belongs in application files.
class PrivateAppState {
  PrivateAppState({FlutterSecureStorage? secureStorage, AppDataDirectory? lock})
    : _legacyStorage =
          secureStorage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(resetOnError: false),
            mOptions: MacOsOptions(usesDataProtectionKeychain: false),
          ),
      _lock = lock == null ? null : Future.value(lock);

  static final _log = getLogger('PrivateAppState');

  static PrivateAppState _instance = PrivateAppState();
  static PrivateAppState get instance => _instance;
  @visibleForTesting
  static set instanceForTesting(PrivateAppState? value) =>
      _instance = value ?? PrivateAppState();

  static const miToken = 'mi.account.token';
  static const huamiToken = 'huami.account.token';
  static const huamiUsername = 'huami.account.username';
  static const oplusToken = 'oplus.account.token';
  static const oplusBusinessToken = 'oplus.account.business';
  static const oplusInstallationId = 'oplus.account.installation_id';
  static const pairedDevices = 'paired_devices';
  static const _retiredNotificationKey = 'oplus.notification.records';
  static const oplusDeviceRecords = 'oplus.device.records';
  static const _groups = {
    'xiaomi': [miToken],
    'huami': [huamiToken, huamiUsername],
    'oplus': [oplusToken, oplusBusinessToken, oplusInstallationId],
    'devices': [pairedDevices, oplusDeviceRecords],
  };
  static const _miLegacy = 'mi_account.session';

  static const _stateFile = 'state.json';

  // Read-only sources retained for upgrades from system-backed storage.
  static const _vaultKey = 'oronbox.private.vault.v1';
  static const _vaultPresent = 'vault.present';
  static const _backupRecoveryKey = 'oronbox.private.backup-recovery.v1';

  final FlutterSecureStorage _legacyStorage;
  Future<AppDataDirectory>? _lock;
  Future<AppDataDirectory> get _directory =>
      _lock ??= CredentialFile.openDirectory('private');
  final _prefs = SharedPrefsService.instance;

  Map<String, Map<String, Object?>> _vaultGroups = {};
  String? _backupRecoveryValue;
  Map<String, Object?> _values = {};

  Future<void>? _initializing;
  bool _ready = false;
  bool get isReady => _ready;

  Future<void> initialize() {
    if (_ready) return Future.value();
    return _initializing ??= _reload().whenComplete(() => _initializing = null);
  }

  Future<void> reload({String? key}) async {
    await initialize();
    await _reload(key: key);
  }

  Future<void> _reload({String? key}) async {
    try {
      await _prefs.init();
      await (await _directory).exclusive(() async {
        await _prefs.reload();
        await _loadVaultInsideLock();
        _syncValues();
        _ready = true;
      });
    } on PrivateStateException {
      rethrow;
    } catch (_) {
      throw const PrivateStateException('private_state_read_failed');
    }
  }

  Future<void> _loadVaultInsideLock() async {
    final bytes = await (await _directory).read(_stateFile);
    if (bytes != null) {
      if (_unpackVault(utf8.decode(bytes))) await _commitVault();
      return;
    }
    String? rawVault;
    try {
      rawVault = await _legacyStorage.read(key: _vaultKey);
    } catch (error, stackTrace) {
      _log.warning('Legacy secure storage is unavailable', error, stackTrace);
      if (_groups.keys.any((group) => _loadLegacyGroup(group).isNotEmpty)) {
        throw const PrivateStateException('private_state_read_failed');
      }
    }
    if (rawVault != null) {
      _unpackVault(rawVault);
      await _commitVault();
      return;
    }
    (Map<String, Map<String, Object?>>, String?)? recovered;
    var migrationFailed = false;
    try {
      recovered = await _recoverOrMigrateData();
    } catch (error, stackTrace) {
      _log.warning(
        'Legacy private state migration is unavailable',
        error,
        stackTrace,
      );
      migrationFailed = true;
    }
    if (migrationFailed &&
        _groups.keys.any((group) => _loadLegacyGroup(group).isNotEmpty)) {
      throw const PrivateStateException('private_state_read_failed');
    }
    if (recovered != null) {
      _vaultGroups = recovered.$1;
      _backupRecoveryValue = recovered.$2;
      await _commitVault();
      for (final group in _groups.keys) {
        await _removeLegacy(group);
      }
      return;
    }
    if (await _isAnyPresent()) {
      throw const PrivateStateException('private_state_read_failed');
    }
    _vaultGroups = {for (final group in _groups.keys) group: {}};
    _backupRecoveryValue = null;
    await _commitVault();
  }

  Future<(Map<String, Map<String, Object?>>, String?)?>
  _recoverOrMigrateData() async {
    final groups = <String, Map<String, Object?>>{};
    var hasAnyData = false;
    for (final group in _groups.keys) {
      final raw = await _legacyStorage.read(key: 'oronbox.private.$group.v1');
      final values = raw == null
          ? _loadLegacyGroup(group)
          : _decodeLegacyGroup(group, raw);
      if (raw != null || values.isNotEmpty) hasAnyData = true;
      groups[group] = values;
    }
    final recovery = await _legacyStorage.read(key: _backupRecoveryKey);
    if (!hasAnyData && recovery == null) return null;
    return (groups, recovery);
  }

  bool _unpackVault(String raw) {
    var removed = false;
    final decoded = jsonDecode(raw);
    if (decoded is! Map ||
        decoded['version'] != 1 ||
        decoded['groups'] is! Map) {
      throw const PrivateStateException('private_state_read_failed');
    }
    final groupsMap = (decoded['groups'] as Map).cast<String, Object?>();
    final groups = <String, Map<String, Object?>>{};
    for (final groupKey in _groups.keys) {
      final rawGroup = groupsMap[groupKey];
      if (rawGroup != null) {
        if (rawGroup is! Map) {
          throw const PrivateStateException('private_state_read_failed');
        }
        final groupValues = rawGroup.cast<String, Object?>();
        if (groupKey == 'devices') {
          removed = groupValues.remove(_retiredNotificationKey) != null;
        }
        _validate(groupKey, groupValues);
        groups[groupKey] = {
          for (final entry in groupValues.entries)
            entry.key: entry.key == pairedDevices
                ? List<String>.from(entry.value! as List)
                : entry.value,
        };
      } else {
        groups[groupKey] = {};
      }
    }
    _vaultGroups = groups;
    final recovery = decoded['backup_recovery'];
    _backupRecoveryValue = recovery is String ? recovery : null;
    return removed;
  }

  void _syncValues() {
    final flat = <String, Object?>{};
    for (final group in _vaultGroups.values) {
      flat.addAll(group);
    }
    _values = flat;
  }

  String? readString(String key) {
    _checkReady();
    _group(key);
    return _values[key] as String?;
  }

  List<String>? readStringList(String key) {
    _checkReady();
    _group(key);
    final value = _values[key] as List<String>?;
    return value == null ? null : List.of(value);
  }

  void _checkReady() {
    if (!_ready) throw const PrivateStateException('private_state_read_failed');
  }

  String _group(String key) => _groups.entries
      .firstWhere(
        (group) => group.value.contains(key),
        orElse: () => throw ArgumentError('Unknown private state key'),
      )
      .key;

  Map<String, Object?> _loadLegacyGroup(String group) => {
    for (final key in _groups[group]!)
      if (_legacy(key) case final value?) key: value,
  };

  Object? _legacy(String key) => key == pairedDevices
      ? _prefs.getStringList(key)
      : _prefs.getString(key) ??
            (key == miToken ? _prefs.getString(_miLegacy) : null);

  Map<String, Object?> _decodeLegacyGroup(String group, String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map ||
        decoded['version'] != 1 ||
        decoded['values'] is! Map) {
      throw const PrivateStateException('private_state_read_failed');
    }
    final values = (decoded['values'] as Map).cast<String, Object?>();
    if (group == 'devices') values.remove(_retiredNotificationKey);
    _validate(group, values);
    return {
      for (final entry in values.entries)
        entry.key: entry.key == pairedDevices
            ? List<String>.from(entry.value! as List)
            : entry.value,
    };
  }

  void _validate(String group, Map<String, Object?> values) {
    for (final entry in values.entries) {
      final value = entry.value;
      if (!_groups[group]!.contains(entry.key) ||
          (entry.key == pairedDevices
              ? value is! List || value.any((row) => row is! String)
              : value is! String)) {
        throw const PrivateStateException('private_state_read_failed');
      }
    }
  }

  Future<void> _commitVault() async {
    for (final entry in _vaultGroups.entries) {
      _validate(entry.key, entry.value);
    }
    final payload = jsonEncode({
      'version': 1,
      'groups': _vaultGroups,
      'backup_recovery': _backupRecoveryValue,
    });
    final directory = await _directory;
    await directory.write(_stateFile, Uint8List.fromList(utf8.encode(payload)));
    final persisted = await directory.read(_stateFile);
    if (persisted == null || utf8.decode(persisted) != payload) {
      throw const PrivateStateException('private_state_write_failed');
    }
  }

  Future<bool> _isAnyPresent() async {
    final directory = await _directory;
    if (await directory.read(_vaultPresent) != null) return true;
    for (final group in _groups.keys) {
      if (await directory.read('$group.present') != null) return true;
    }
    return false;
  }

  Future<void> _removeLegacy(String group) async {
    for (final key in [..._groups[group]!, if (group == 'xiaomi') _miLegacy]) {
      if (_prefs.value(key) != null && !await _prefs.remove(key)) {
        throw const PrivateStateException('private_state_write_failed');
      }
    }
  }

  Future<String?> readBackupRecovery() async {
    await initialize();
    return _backupRecoveryValue;
  }

  Future<void> writeBackupRecovery(String? value) async {
    await initialize();
    final previous = _backupRecoveryValue;
    try {
      await (await _directory).exclusive(() async {
        await _loadVaultInsideLock();
        _backupRecoveryValue = value;
        await _commitVault();
      });
    } on PrivateStateException {
      _backupRecoveryValue = previous;
      rethrow;
    } catch (_) {
      _backupRecoveryValue = previous;
      throw const PrivateStateException('private_state_write_failed');
    }
  }

  Future<bool> update(
    Map<String, Object?> changes, {
    bool Function(Map<String, Object?> current)? when,
  }) async {
    if (changes.isEmpty) return true;
    final group = _group(changes.keys.first);
    if (changes.keys.any((key) => _group(key) != group)) {
      throw ArgumentError('Private state updates must belong to one account');
    }
    await initialize();
    try {
      return await (await _directory).exclusive(() async {
        await _prefs.reload();
        await _loadVaultInsideLock();
        final currentGroup = Map<String, Object?>.from(
          _vaultGroups[group] ?? {},
        );
        if (when != null && !when(Map.unmodifiable(currentGroup))) {
          _syncValues();
          return false;
        }
        for (final entry in changes.entries) {
          if (entry.value == null) {
            currentGroup.remove(entry.key);
          } else {
            currentGroup[entry.key] = entry.value is List<String>
                ? List<String>.from(entry.value! as List<String>)
                : entry.value;
          }
        }
        _validate(group, currentGroup);
        _vaultGroups[group] = currentGroup;
        await _commitVault();
        await _removeLegacy(group);
        _syncValues();
        return true;
      });
    } on PrivateStateException {
      rethrow;
    } catch (_) {
      throw const PrivateStateException('private_state_write_failed');
    }
  }

  Future<void> resetCorruptedState() async {
    final previousGroups = _vaultGroups;
    final previousRecovery = _backupRecoveryValue;
    try {
      await (await _directory).exclusive(() async {
        _vaultGroups = {for (final group in _groups.keys) group: {}};
        _backupRecoveryValue = null;
        await _commitVault();
        _values = {};
        _ready = true;
      });
    } catch (error, stack) {
      _vaultGroups = previousGroups;
      _backupRecoveryValue = previousRecovery;
      _log.severe('Failed to reset private state', error, stack);
      throw const PrivateStateException('private_state_write_failed');
    }
  }
}
