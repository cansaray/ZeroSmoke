import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/isar_service.dart';
import '../settings/domain/models/settings_model.dart';
import '../../features/dashboard/presentation/providers/stats_provider.dart';
import 'app_theme.dart';
import 'font_provider.dart';
import 'day_cycle_theme.dart';
import 'day_cycle_controller.dart';
import '../services/asset_service.dart';

final StateNotifierProvider<ThemeNotifier, ThemeState> themeProvider =
    StateNotifierProvider<ThemeNotifier, ThemeState>((StateNotifierProviderRef<ThemeNotifier, ThemeState> ref) {
  return ThemeNotifier(ref);
});

final Provider<ThemeData> themeDataProvider = Provider<ThemeData>((ProviderRef<ThemeData> ref) {
  final ThemeState themeState = ref.watch(themeProvider);
  final String fontFamily = ref.watch(fontProvider);
  final bool isCrisis = ref.watch(isCrisisDayProvider);
  final DayCycleTheme dayCycleTheme = ref.watch(dayCycleThemeProvider);

  final ThemeData baseTheme = isCrisis
      ? AppTheme.getThemeData(AppTheme.themes['crisis']!, fontFamily)
      : AppTheme.getThemeData(themeState.currentTheme, fontFamily);

  final ColorScheme dayCycleColorScheme = baseTheme.colorScheme.copyWith(
    primary: dayCycleTheme.topSkyColor,
    secondary: dayCycleTheme.accentColor,
    surface: dayCycleTheme.ambientColor,
  );

  return baseTheme.copyWith(
    colorScheme: dayCycleColorScheme,
    scaffoldBackgroundColor: Colors.transparent,
    extensions: [
      ...baseTheme.extensions.values,
      dayCycleTheme,
    ],
  );
});

class ThemeState {
  final AppThemeModel currentTheme;
  final bool isDynamic;
  final bool isLoading;
  final List<AppThemeModel> customThemes;

  ThemeState({
    required this.currentTheme,
    required this.isDynamic,
    this.isLoading = false,
    this.customThemes = const <AppThemeModel>[],
  });

  ThemeState copyWith({
    AppThemeModel? currentTheme,
    bool? isDynamic,
    bool? isLoading,
    List<AppThemeModel>? customThemes,
  }) {
    return ThemeState(
      currentTheme: currentTheme ?? this.currentTheme,
      isDynamic: isDynamic ?? this.isDynamic,
      isLoading: isLoading ?? this.isLoading,
      customThemes: customThemes ?? this.customThemes,
    );
  }
}

class ThemeNotifier extends StateNotifier<ThemeState> {
  final Ref ref;
  static const String _customThemesKey = 'user_custom_themes_v1';

  ThemeNotifier(this.ref)
      : super(ThemeState(
          currentTheme: AppTheme.themes['night']!,
          isDynamic: false,
        )) {
    _init();
  }

  Future<void> _init() async {
    try {
      // 1. Restore Custom Themes
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final List<String>? rawCustomThemes = prefs.getStringList(_customThemesKey);
      final List<AppThemeModel> loadedCustomThemes = <AppThemeModel>[];

      if (rawCustomThemes != null) {
        for (final String jsonStr in rawCustomThemes) {
          try {
            final Map<String, dynamic> map = json.decode(jsonStr) as Map<String, dynamic>;
            final AppThemeModel customModel = AppThemeModel.fromJson(map);
            AppTheme.themes[customModel.id] = customModel;
            loadedCustomThemes.add(customModel);
          } catch (e) {
            debugPrint("Failed decoding custom theme: $e");
          }
        }
      }

      // 2. Restore Active Selected Theme
      final IsarService isarService = ref.read(isarServiceProvider);
      final SettingsModel? settings = await isarService.getSettings();

      if (settings != null) {
        final AppThemeModel theme = AppTheme.themes[settings.themeId] ?? AppTheme.themes['night']!;
        state = state.copyWith(
          currentTheme: theme,
          isDynamic: false,
          customThemes: loadedCustomThemes,
        );
      } else {
        state = state.copyWith(customThemes: loadedCustomThemes);
      }
    } catch (e) {
      debugPrint("Theme init error: $e");
    }
  }

  Future<void> setTheme(String themeId) async {
    final AppThemeModel? theme = AppTheme.themes[themeId];
    if (theme == null) return;

    state = state.copyWith(currentTheme: theme, isDynamic: false, isLoading: true);

    final IsarService isarService = ref.read(isarServiceProvider);
    final SettingsModel settings = await isarService.getSettings() ?? SettingsModel();
    settings.themeId = themeId;
    settings.isDynamicTheme = false;
    settings.lastModified = DateTime.now();
    await isarService.saveSettings(settings);

    if (theme.assetUrl != null) {
      await ref.read(assetServiceProvider).downloadAndExtractTheme(themeId, theme.assetUrl!);
    }

    state = state.copyWith(isLoading: false);
  }

  Future<void> addCustomTheme(AppThemeModel customTheme) async {
    AppTheme.themes[customTheme.id] = customTheme;
    final List<AppThemeModel> updatedCustoms = <AppThemeModel>[...state.customThemes, customTheme];

    // Save to SharedPreferences
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> rawJsonList = updatedCustoms.map((AppThemeModel t) => json.encode(t.toJson())).toList();
    await prefs.setStringList(_customThemesKey, rawJsonList);

    state = state.copyWith(customThemes: updatedCustoms);
    await setTheme(customTheme.id);
  }

  Future<void> toggleMasterTheme() async {
    if (state.currentTheme.id == 'master') {
      await setTheme('night');
    } else {
      await setTheme('master');
    }
  }
}
