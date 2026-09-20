import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/clock_theme_type.dart';

/// Riverpod Provider instance for easy access across all Riverpod Consumer widgets.
final clockThemeProvider = ChangeNotifierProvider<ClockThemeProvider>((ref) {
  return ClockThemeProvider();
});

/// Provider responsible for managing the active clock theme selection
/// and persisting the choice across app restarts using [SharedPreferences].
class ClockThemeProvider extends ChangeNotifier {
  static const String _prefKey = 'selected_clock_theme_type';

  ClockThemeType _currentTheme = ClockThemeType.neonComet;
  bool _isInitialized = false;

  ClockThemeType get currentTheme => _currentTheme;
  bool get isInitialized => _isInitialized;

  ClockThemeProvider({SharedPreferences? prefs}) {
    if (prefs != null) {
      _loadFromPrefs(prefs);
    } else {
      _init();
    }
  }

  /// Asynchronously loads the saved clock theme from SharedPreferences on cold start.
  Future<void> _init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _loadFromPrefs(prefs);
    } catch (e) {
      if (kDebugError) {
        debugPrint('ClockThemeProvider: Error loading preferences: $e');
      }
      _isInitialized = true;
      notifyListeners();
    }
  }

  void _loadFromPrefs(SharedPreferences prefs) {
    final savedKey = prefs.getString(_prefKey);
    _currentTheme = ClockThemeTypeExtension.fromKey(savedKey);
    _isInitialized = true;
    notifyListeners();
  }

  /// Updates the active clock theme, notifies all listening widgets immediately,
  /// and persists the choice to [SharedPreferences].
  Future<void> setTheme(ClockThemeType theme) async {
    if (_currentTheme == theme) return;

    _currentTheme = theme;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, theme.key);
    } catch (e) {
      if (kDebugError) {
        debugPrint('ClockThemeProvider: Error saving preference: $e');
      }
    }
  }
}

/// Simple debug flag check helper to avoid linter warnings.
bool get kDebugError => kDebugMode;
