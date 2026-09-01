import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/isar_service.dart';
import '../settings/domain/models/settings_model.dart';
import '../../features/dashboard/presentation/providers/stats_provider.dart';
import 'app_theme.dart';
import 'font_provider.dart';
import '../services/asset_service.dart';

final StateNotifierProvider<ThemeNotifier, ThemeState> themeProvider = StateNotifierProvider<ThemeNotifier, ThemeState>((StateNotifierProviderRef<ThemeNotifier, ThemeState> ref) {
  return ThemeNotifier(ref);
});

final Provider<ThemeData> themeDataProvider = Provider<ThemeData>((ProviderRef<ThemeData> ref) {
  final ThemeState themeState = ref.watch(themeProvider);
  final String fontFamily = ref.watch(fontProvider);
  final bool isCrisis = ref.watch(isCrisisDayProvider);

  if (isCrisis) {
    return AppTheme.getThemeData(AppTheme.themes['crisis']!, fontFamily);
  }

  return AppTheme.getThemeData(themeState.currentTheme, fontFamily);
});

class ThemeState {
  final AppThemeModel currentTheme;
  final bool isDynamic;
  final bool isLoading;

  ThemeState({
    required this.currentTheme,
    required this.isDynamic,
    this.isLoading = false,
  });

  ThemeState copyWith({
    AppThemeModel? currentTheme,
    bool? isDynamic,
    bool? isLoading,
  }) {
    return ThemeState(
      currentTheme: currentTheme ?? this.currentTheme,
      isDynamic: isDynamic ?? this.isDynamic,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class ThemeNotifier extends StateNotifier<ThemeState> {
  final Ref ref;

  ThemeNotifier(this.ref)
      : super(ThemeState(
          currentTheme: AppTheme.themes['freedom']!,
          isDynamic: false,
        )) {
    _init();
  }

  Future<void> _init() async {
    try {
      final IsarService isarService = ref.read(isarServiceProvider);
      final SettingsModel? settings = await isarService.getSettings();

      if (settings != null) {
        final AppThemeModel theme = AppTheme.themes[settings.themeId] ?? AppTheme.themes['freedom']!;
        state = state.copyWith(currentTheme: theme, isDynamic: false);
      }
    } catch (e) {
      debugPrint("Theme init error: $e");
    }
  }

  Future<void> setTheme(String themeId) async {
    final AppThemeModel? theme = AppTheme.themes[themeId];
    if (theme == null) return;

    state = state.copyWith(currentTheme: theme, isDynamic: false, isLoading: true);

    // Save to settings
    final IsarService isarService = ref.read(isarServiceProvider);
    final SettingsModel settings = await isarService.getSettings() ?? SettingsModel();
    settings.themeId = themeId;
    settings.isDynamicTheme = false;
    settings.lastModified = DateTime.now();
    await isarService.saveSettings(settings);

    // If theme has asset URL, download it
    if (theme.assetUrl != null) {
      await ref.read(assetServiceProvider).downloadAndExtractTheme(themeId, theme.assetUrl!);
    }

    state = state.copyWith(isLoading: false);
  }
}
