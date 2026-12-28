import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';

class AppSettings {
  const AppSettings({
    this.language,
    this.cloudEnabled = false,
    this.backendUrl = '',
    this.apiKey,
  });

  /// `pt` ou `en`; nulo segue o sistema.
  final String? language;

  /// Só fica ativo depois do consentimento explícito.
  final bool cloudEnabled;

  /// Usado na web, onde a chave nunca fica no navegador.
  final String backendUrl;
  final String? apiKey;

  AppSettings copyWith({
    String? Function()? language,
    bool? cloudEnabled,
    String? backendUrl,
    String? Function()? apiKey,
  }) => AppSettings(
    language: language == null ? this.language : language(),
    cloudEnabled: cloudEnabled ?? this.cloudEnabled,
    backendUrl: backendUrl ?? this.backendUrl,
    apiKey: apiKey == null ? this.apiKey : apiKey(),
  );
}

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    unawaited(_load());
    return const AppSettings();
  }

  Future<void> _load() async {
    try {
      final v = await ref.read(settingsStoreProvider).readAll();
      if (!ref.mounted) return;
      final language = v['language'];
      state = AppSettings(
        language: language == null || language.isEmpty ? null : language,
        cloudEnabled: v['cloud'] == '1',
        backendUrl: v['backend'] ?? '',
      );
      final key = await ref.read(secretStoreProvider)?.read();
      if (ref.mounted && key != null) {
        state = state.copyWith(apiKey: () => key);
      }
    } on Object {
      // Sem armazenamento, o app segue com os valores padrão.
    }
  }

  Future<void> _write(String key, String value) =>
      ref.read(settingsStoreProvider).write(key, value);

  Future<void> setLanguage(String? language) {
    state = state.copyWith(language: () => language);
    return _write('language', language ?? '');
  }

  Future<void> setCloud({required bool enabled}) {
    state = state.copyWith(cloudEnabled: enabled);
    return _write('cloud', enabled ? '1' : '0');
  }

  Future<void> setBackend(String url) {
    state = state.copyWith(backendUrl: url.trim());
    return _write('backend', url.trim());
  }

  Future<void> setApiKey(String? key) async {
    final k = key?.trim();
    final value = k == null || k.isEmpty ? null : k;
    await ref.read(secretStoreProvider)?.write(value);
    state = state.copyWith(apiKey: () => value);
  }
}
