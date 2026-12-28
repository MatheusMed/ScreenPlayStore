import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/settings_store.dart';

class SecureSecretStore implements SecretStore {
  const SecureSecretStore({this.key = 'copywriter_apikey'});

  final String key;

  // O chaveiro comum do macOS dispensa o entitlement de Keychain Sharing.
  static const _storage = FlutterSecureStorage(
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );

  @override
  Future<String?> read() => _storage.read(key: key);

  @override
  Future<void> write(String? value) => value == null || value.isEmpty
      ? _storage.delete(key: key)
      : _storage.write(key: key, value: value);
}
