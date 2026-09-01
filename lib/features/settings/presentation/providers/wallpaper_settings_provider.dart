import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zero_smoke/core/services/background_automation_service.dart';

enum WallpaperFrequency {
  none,
  hourly,
  daily,
  weekly,
}

class WallpaperSettings {
  final bool disciplineEnabled;
  final bool cessationEnabled;
  final bool mindsetEnabled;
  final WallpaperFrequency frequency;
  final bool applyToLockScreen;
  final bool applyToHomeScreen;
  final int selectedTemplateIndex;

  WallpaperSettings({
    this.disciplineEnabled = true,
    this.cessationEnabled = true,
    this.mindsetEnabled = true,
    this.frequency = WallpaperFrequency.daily,
    this.applyToLockScreen = true,
    this.applyToHomeScreen = false,
    this.selectedTemplateIndex = 2,
  });

  WallpaperSettings copyWith({
    bool? disciplineEnabled,
    bool? cessationEnabled,
    bool? mindsetEnabled,
    WallpaperFrequency? frequency,
    bool? applyToLockScreen,
    bool? applyToHomeScreen,
    int? selectedTemplateIndex,
  }) {
    return WallpaperSettings(
      disciplineEnabled: disciplineEnabled ?? this.disciplineEnabled,
      cessationEnabled: cessationEnabled ?? this.cessationEnabled,
      mindsetEnabled: mindsetEnabled ?? this.mindsetEnabled,
      frequency: frequency ?? this.frequency,
      applyToLockScreen: applyToLockScreen ?? this.applyToLockScreen,
      applyToHomeScreen: applyToHomeScreen ?? this.applyToHomeScreen,
      selectedTemplateIndex: selectedTemplateIndex ?? this.selectedTemplateIndex,
    );
  }
}

class WallpaperSettingsNotifier extends StateNotifier<WallpaperSettings> {
  WallpaperSettingsNotifier() : super(WallpaperSettings()) {
    _loadSettings();
  }

  static const String _keyDiscipline = 'wallpaper_discipline';
  static const String _keyCessation = 'wallpaper_cessation';
  static const String _keyMindset = 'wallpaper_mindset';
  static const String _keyFrequency = 'wallpaper_frequency';
  static const String _keyApplyLock = 'wallpaper_apply_lock';
  static const String _keyApplyHome = 'wallpaper_apply_home';
  static const String _keyTemplateIndex = 'wallpaper_template_index';

  Future<void> _loadSettings() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    state = WallpaperSettings(
      disciplineEnabled: prefs.getBool(_keyDiscipline) ?? true,
      cessationEnabled: prefs.getBool(_keyCessation) ?? true,
      mindsetEnabled: prefs.getBool(_keyMindset) ?? true,
      frequency: WallpaperFrequency.values[prefs.getInt(_keyFrequency) ?? 2],
      applyToLockScreen: prefs.getBool(_keyApplyLock) ?? true,
      applyToHomeScreen: prefs.getBool(_keyApplyHome) ?? false,
      selectedTemplateIndex: prefs.getInt(_keyTemplateIndex) ?? 2,
    );
    _schedule();
  }

  Future<void> toggleDiscipline(bool value) async {
    state = state.copyWith(disciplineEnabled: value);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDiscipline, value);
  }

  Future<void> toggleCessation(bool value) async {
    state = state.copyWith(cessationEnabled: value);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyCessation, value);
  }

  Future<void> toggleMindset(bool value) async {
    state = state.copyWith(mindsetEnabled: value);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyMindset, value);
  }
  
  Future<void> setFrequency(WallpaperFrequency value) async {
    state = state.copyWith(frequency: value);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyFrequency, value.index);
    _schedule();
  }

  Future<void> setApplyToLockScreen(bool value) async {
    state = state.copyWith(applyToLockScreen: value);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyApplyLock, value);
  }

  Future<void> setApplyToHomeScreen(bool value) async {
    state = state.copyWith(applyToHomeScreen: value);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyApplyHome, value);
  }

  Future<void> setSelectedTemplateIndex(int index) async {
    state = state.copyWith(selectedTemplateIndex: index);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyTemplateIndex, index);
  }

  void _schedule() {
    BackgroundAutomationService.scheduleWallpaperUpdate(state.frequency);
  }
}

final StateNotifierProvider<WallpaperSettingsNotifier, WallpaperSettings> wallpaperSettingsProvider = StateNotifierProvider<WallpaperSettingsNotifier, WallpaperSettings>((StateNotifierProviderRef<WallpaperSettingsNotifier, WallpaperSettings> ref) {
  return WallpaperSettingsNotifier();
});
