import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallos_mobile/features/wallos/domain/models.dart';

abstract class ConnectionStore {
  Future<WallosServerConfig?> loadConfig();
  Future<void> saveConfig(WallosServerConfig config);
  Future<void> clearConfig();
  Future<ThemeMode> loadThemeMode();
  Future<void> saveThemeMode(ThemeMode mode);
  Future<String> loadLanguageCode();
  Future<void> saveLanguageCode(String code);
}

class SecureConnectionStore implements ConnectionStore {
  SecureConnectionStore({FlutterSecureStorage? secureStorage})
    : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  static const String _urlKey = 'wallos_server_url';
  static const String _apiKeyName = 'wallos_api_key';
  static const String _themeKey = 'wallos_theme_mode';
  static const String _languageKey = 'wallos_language_code';

  final FlutterSecureStorage _secureStorage;

  @override
  Future<WallosServerConfig?> loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final url = prefs.getString(_urlKey)?.trim() ?? '';
    var apiKey = '';
    try {
      apiKey = (await _secureStorage.read(key: _apiKeyName))?.trim() ?? '';
    } catch (_) {
      apiKey = '';
    }
    if (url.isEmpty || apiKey.isEmpty) return null;
    return WallosServerConfig(baseUrl: url, apiKey: apiKey);
  }

  @override
  Future<void> saveConfig(WallosServerConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_urlKey, config.baseUrl.trim());
    try {
      await _secureStorage.write(key: _apiKeyName, value: config.apiKey.trim());
    } catch (_) {
      // Ignore secure keystore write failures cleanly.
    }
  }

  @override
  Future<void> clearConfig() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_urlKey);
    try {
      await _secureStorage.delete(key: _apiKeyName);
    } catch (_) {
      // Ignore secure delete failures cleanly.
    }
  }

  @override
  Future<ThemeMode> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_themeKey) ?? 'system';
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_themeKey, raw);
  }

  @override
  Future<String> loadLanguageCode() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_languageKey)?.trim().toLowerCase();
    return raw == 'tr' ? 'tr' : 'en';
  }

  @override
  Future<void> saveLanguageCode(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, code == 'tr' ? 'tr' : 'en');
  }
}
