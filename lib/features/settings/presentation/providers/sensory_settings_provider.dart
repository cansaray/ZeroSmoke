import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../../core/services/sensory_manager.dart';

class SensorySettingsState {
  final bool hapticsEnabled;
  final bool uiSoundsEnabled;
  final bool liveWidgetsEnabled;

  const SensorySettingsState({
    required this.hapticsEnabled,
    required this.uiSoundsEnabled,
    required this.liveWidgetsEnabled,
  });

  SensorySettingsState copyWith({
    bool? hapticsEnabled,
    bool? uiSoundsEnabled,
    bool? liveWidgetsEnabled,
  }) {
    return SensorySettingsState(
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      uiSoundsEnabled: uiSoundsEnabled ?? this.uiSoundsEnabled,
      liveWidgetsEnabled: liveWidgetsEnabled ?? this.liveWidgetsEnabled,
    );
  }
}

class SensorySettingsNotifier extends StateNotifier<SensorySettingsState> {
  final PreferencesService _prefService;

  SensorySettingsNotifier(this._prefService)
      : super(SensorySettingsState(
          hapticsEnabled: _prefService.hapticsEnabled,
          uiSoundsEnabled: _prefService.uiSoundsEnabled,
          liveWidgetsEnabled: _prefService.liveWidgetsEnabled,
        )) {
    SensoryManager.instance.initialize(_prefService);
  }

  Future<void> toggleHaptics(bool value) async {
    await _prefService.setHapticsEnabled(value);
    state = state.copyWith(hapticsEnabled: value);
    if (value) {
      await SensoryManager.instance.triggerHaptic(SensoryHapticType.medium);
    }
  }

  Future<void> toggleUiSounds(bool value) async {
    await _prefService.setUiSoundsEnabled(value);
    state = state.copyWith(uiSoundsEnabled: value);
    if (value) {
      await SensoryManager.instance.playClickSound();
    }
  }

  Future<void> toggleLiveWidgets(bool value) async {
    await _prefService.setLiveWidgetsEnabled(value);
    state = state.copyWith(liveWidgetsEnabled: value);
    if (value) {
      await SensoryManager.instance.triggerHaptic(SensoryHapticType.light);
    }
  }
}

final StateNotifierProvider<SensorySettingsNotifier, SensorySettingsState> sensorySettingsProvider =
    StateNotifierProvider<SensorySettingsNotifier, SensorySettingsState>((Ref ref) {
  final PreferencesService prefService = ref.watch(preferencesServiceProvider);
  return SensorySettingsNotifier(prefService);
});
