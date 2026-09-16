import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PreferencesService {
  final SharedPreferences _prefs;
  final FlutterSecureStorage _secureStorage;

  PreferencesService(this._prefs, this._secureStorage);

  static const String _isFirstLaunchKey = 'is_first_launch';
  static const String _isLanguageSelectedKey = 'is_language_selected';
  static const String _rememberEmailKey = 'remember_email';
  static const String _rememberPasswordKey = 'remember_password';
  static const String _savedEmailKey = 'saved_email';
  static const String _savedPasswordKey = 'saved_password';
  static const String _hapticsEnabledKey = 'haptics_enabled';
  static const String _uiSoundsEnabledKey = 'ui_sounds_enabled';
  static const String _liveWidgetsEnabledKey = 'live_widgets_enabled';

  bool get isFirstLaunch => _prefs.getBool(_isFirstLaunchKey) ?? true;
  bool get isLanguageSelected => _prefs.getBool(_isLanguageSelectedKey) ?? false;
  bool get rememberEmail => _prefs.getBool(_rememberEmailKey) ?? false;
  bool get rememberPassword => _prefs.getBool(_rememberPasswordKey) ?? false;
  bool get hapticsEnabled => _prefs.getBool(_hapticsEnabledKey) ?? true;
  bool get uiSoundsEnabled => _prefs.getBool(_uiSoundsEnabledKey) ?? true;
  bool get liveWidgetsEnabled => _prefs.getBool(_liveWidgetsEnabledKey) ?? true;

  // Secure storage for sensitive data
  Future<String?> get savedEmail => _secureStorage.read(key: _savedEmailKey);
  Future<String?> get savedPassword => _secureStorage.read(key: _savedPasswordKey);

  Future<void> setFirstLaunchComplete() async {
    await _prefs.setBool(_isFirstLaunchKey, false);
  }

  Future<void> setLanguageSelected() async {
    await _prefs.setBool(_isLanguageSelectedKey, true);
  }

  Future<void> setRememberEmail(bool value) async {
    await _prefs.setBool(_rememberEmailKey, value);
    if (!value) await _secureStorage.delete(key: _savedEmailKey);
  }

  Future<void> setRememberPassword(bool value) async {
    await _prefs.setBool(_rememberPasswordKey, value);
    if (!value) await _secureStorage.delete(key: _savedPasswordKey);
  }

  Future<void> saveEmail(String email) async {
    if (rememberEmail) {
      await _secureStorage.write(key: _savedEmailKey, value: email);
    }
  }

  Future<void> savePassword(String password) async {
    if (rememberPassword) {
      await _secureStorage.write(key: _savedPasswordKey, value: password);
    }
  }

  Future<void> setHapticsEnabled(bool value) async {
    await _prefs.setBool(_hapticsEnabledKey, value);
  }

  Future<void> setUiSoundsEnabled(bool value) async {
    await _prefs.setBool(_uiSoundsEnabledKey, value);
  }

  Future<void> setLiveWidgetsEnabled(bool value) async {
    await _prefs.setBool(_liveWidgetsEnabledKey, value);
  }

  // Generic methods for other preferences if needed
  Future<void> setBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  bool getBool(String key, {bool defaultValue = false}) {
    return _prefs.getBool(key) ?? defaultValue;
  }
}

final Provider<PreferencesService> preferencesServiceProvider = Provider<PreferencesService>((ProviderRef<PreferencesService> ref) {
  throw UnimplementedError('preferencesServiceProvider must be overridden in ProviderScope');
});
