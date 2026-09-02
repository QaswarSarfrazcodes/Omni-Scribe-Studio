import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  final SharedPreferences sharedPreferences;
  final FlutterSecureStorage secureStorage;

  StorageService({
    required this.sharedPreferences,
    required this.secureStorage,
  });

  static const String _keySeenOnboarding = 'seen_onboarding';
  static const String _keyThemeMode = 'theme_mode'; // 'light' or 'dark'
  static const String _keyDefaultTone = 'default_tone';
  static const String _keySelectedModel = 'selected_ai_model';
  static const String _keyCoverArtStyle = 'cover_art_style';
  static const String _keyCreativityLevel = 'creativity_level';

  static const String _keyAuthToken = 'auth_session_token';
  static const String _keyUserId = 'auth_user_id';
  static const String _keyUserEmail = 'auth_user_email';
  static const String _keyUserFullName = 'auth_user_full_name';
  static const String _keyGeminiApiKey = 'custom_gemini_api_key';
  static const String _keyGroqApiKey = 'custom_groq_api_key';

  bool get seenOnboarding => sharedPreferences.getBool(_keySeenOnboarding) ?? false;
  Future<bool> setSeenOnboarding(bool val) => sharedPreferences.setBool(_keySeenOnboarding, val);

  String get themeMode => sharedPreferences.getString(_keyThemeMode) ?? 'light';
  Future<bool> setThemeMode(String val) => sharedPreferences.setString(_keyThemeMode, val);

  String get defaultTone => sharedPreferences.getString(_keyDefaultTone) ?? 'Developer';
  Future<bool> setDefaultTone(String val) => sharedPreferences.setString(_keyDefaultTone, val);

  String get selectedModelId =>
      sharedPreferences.getString(_keySelectedModel) ?? 'llama-3.3-70b-versatile';
  Future<bool> setSelectedModelId(String val) => sharedPreferences.setString(_keySelectedModel, val);

  String get coverArtStyle => sharedPreferences.getString(_keyCoverArtStyle) ?? 'cinematic';
  Future<bool> setCoverArtStyle(String val) => sharedPreferences.setString(_keyCoverArtStyle, val);

  double get creativityLevel => sharedPreferences.getDouble(_keyCreativityLevel) ?? 0.3;
  Future<bool> setCreativityLevel(double val) => sharedPreferences.setDouble(_keyCreativityLevel, val);

  Future<void> saveAuthSession({
    required String token,
    required String userId,
    required String email,
    String? fullName,
  }) async {
    await secureStorage.write(key: _keyAuthToken, value: token);
    await secureStorage.write(key: _keyUserId, value: userId);
    await secureStorage.write(key: _keyUserEmail, value: email);
    if (fullName != null) {
      await secureStorage.write(key: _keyUserFullName, value: fullName);
    }
  }

  Future<String?> getAuthToken() => secureStorage.read(key: _keyAuthToken);
  Future<String?> getUserId() => secureStorage.read(key: _keyUserId);
  Future<String?> getUserEmail() => secureStorage.read(key: _keyUserEmail);
  Future<String?> getUserFullName() => secureStorage.read(key: _keyUserFullName);

  Future<String?> getGeminiApiKey() => secureStorage.read(key: _keyGeminiApiKey);
  Future<void> setGeminiApiKey(String? key) async {
    if (key == null || key.isEmpty) {
      await secureStorage.delete(key: _keyGeminiApiKey);
    } else {
      await secureStorage.write(key: _keyGeminiApiKey, value: key);
    }
  }

  Future<String?> getGroqApiKey() => secureStorage.read(key: _keyGroqApiKey);
  Future<void> setGroqApiKey(String? key) async {
    if (key == null || key.isEmpty) {
      await secureStorage.delete(key: _keyGroqApiKey);
    } else {
      await secureStorage.write(key: _keyGroqApiKey, value: key);
    }
  }

  Future<void> clearAuthSession() async {
    await secureStorage.delete(key: _keyAuthToken);
    await secureStorage.delete(key: _keyUserId);
    await secureStorage.delete(key: _keyUserEmail);
    await secureStorage.delete(key: _keyUserFullName);
  }
}
