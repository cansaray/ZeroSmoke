import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SloganSettingsState {
  final bool isSloganEnabled;

  const SloganSettingsState({
    this.isSloganEnabled = true,
  });

  SloganSettingsState copyWith({
    bool? isSloganEnabled,
  }) {
    return SloganSettingsState(
      isSloganEnabled: isSloganEnabled ?? this.isSloganEnabled,
    );
  }
}

class SloganSettingsNotifier extends StateNotifier<SloganSettingsState> {
  SloganSettingsNotifier() : super(const SloganSettingsState()) {
    _loadSettings();
  }

  static const String _keySloganEnabled = 'is_slogan_enabled';

  Future<void> _loadSettings() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool enabled = prefs.getBool(_keySloganEnabled) ?? true;
    state = state.copyWith(isSloganEnabled: enabled);
  }

  Future<void> toggleSlogan(bool value) async {
    state = state.copyWith(isSloganEnabled: value);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySloganEnabled, value);
  }
}

final sloganSettingsProvider =
    StateNotifierProvider<SloganSettingsNotifier, SloganSettingsState>((ref) {
  return SloganSettingsNotifier();
});
