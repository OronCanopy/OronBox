import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:oronbox/src/core/storage/credential_file.dart';

class AiSecretStore {
  static const instance = AiSecretStore();
  const AiSecretStore({FlutterSecureStorage? storage})
    : _legacy =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(resetOnError: false),
            mOptions: MacOsOptions(usesDataProtectionKeychain: false),
          );
  final FlutterSecureStorage _legacy;
  static const _file = CredentialFile('credentials', 'ai.json');
  static const _prefix = 'oronbox.ai.key.';

  Future<void> saveApiKey(String credentialRef, String apiKey) async {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) return deleteApiKey(credentialRef);
    await _file.transaction(
      (transaction) async =>
          transaction.write('$_prefix$credentialRef', trimmed),
    );
  }

  Future<String?> getApiKey(String credentialRef) async {
    if (credentialRef.isEmpty) return null;
    final key = '$_prefix$credentialRef';
    return _file.transaction(
      (transaction) =>
          transaction.readMigrating(key, () => _legacy.read(key: key)),
    );
  }

  Future<void> deleteApiKey(String credentialRef) async {
    if (credentialRef.isEmpty) return;
    await _file.transaction(
      (transaction) async => transaction.write('$_prefix$credentialRef', null),
    );
  }
}
