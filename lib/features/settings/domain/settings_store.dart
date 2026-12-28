abstract interface class SettingsStore {
  Future<Map<String, String>> readAll();
  Future<void> write(String key, String value);
}

/// Armazenamento seguro do sistema. Não existe na web.
abstract interface class SecretStore {
  Future<String?> read();

  /// Nulo apaga a chave.
  Future<void> write(String? value);
}
