import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/settings_repository.dart';
import 'domain/app_settings.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) =>
      throw UnimplementedError('settingsRepositoryProvider belum di-override'),
);

final secureKeyStoreProvider = Provider<SecureKeyStore>(
  (ref) => PlatformSecureKeyStore(),
);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).load();

  Future<void> update(AppSettings Function(AppSettings s) change) async {
    state = change(state);
    await ref.read(settingsRepositoryProvider).save(state);
  }

  /// Hapus semua preferensi dan kembali ke bawaan.
  Future<void> reset() async {
    await ref.read(settingsRepositoryProvider).clear();
    state = const AppSettings();
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

/// Status ada/tidaknya API key (tanpa mengekspos nilainya).
class ApiKeyNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final k = await ref.read(secureKeyStoreProvider).read();
    return k != null && k.trim().isNotEmpty;
  }

  Future<void> save(String key) async {
    final trimmed = key.trim();
    final store = ref.read(secureKeyStoreProvider);
    if (trimmed.isEmpty) {
      await store.delete();
      state = const AsyncData(false);
    } else {
      await store.write(trimmed);
      state = const AsyncData(true);
    }
  }
}

final apiKeyProvider = AsyncNotifierProvider<ApiKeyNotifier, bool>(
  ApiKeyNotifier.new,
);
