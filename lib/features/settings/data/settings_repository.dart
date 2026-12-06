import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_settings.dart';

/// API key disimpan di penyimpanan aman, bukan di preferensi biasa.
abstract class SecureKeyStore {
  Future<String?> read();
  Future<void> write(String key);
  Future<void> delete();
}

class PlatformSecureKeyStore implements SecureKeyStore {
  PlatformSecureKeyStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _name = 'llm_api_key';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _name);

  @override
  Future<void> write(String key) => _storage.write(key: _name, value: key);

  @override
  Future<void> delete() => _storage.delete(key: _name);
}

class MemorySecureKeyStore implements SecureKeyStore {
  String? _value;

  @override
  Future<String?> read() async => _value;

  @override
  Future<void> write(String key) async => _value = key;

  @override
  Future<void> delete() async => _value = null;
}

class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  AppSettings load() {
    final theme = _prefs.getString('themeMode');
    return AppSettings(
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == theme,
        orElse: () => ThemeMode.system,
      ),
      provider: ProviderKind.fromId(_prefs.getString('provider')),
      model: _prefs.getString('model') ?? AppSettings.defaultAnthropicModel,
      baseUrl: _prefs.getString('baseUrl') ?? AppSettings.defaultOpenAiBaseUrl,
      privacyAccepted: _prefs.getBool('privacyAccepted') ?? false,
    );
  }

  Future<void> save(AppSettings s) async {
    await _prefs.setString('themeMode', s.themeMode.name);
    await _prefs.setString('provider', s.provider.id);
    await _prefs.setString('model', s.model);
    await _prefs.setString('baseUrl', s.baseUrl);
    await _prefs.setBool('privacyAccepted', s.privacyAccepted);
  }

  Future<void> clear() => _prefs.clear();
}
