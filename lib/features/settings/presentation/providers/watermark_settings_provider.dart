import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum WatermarkIntensity { off, light, distinct, custom }

class WatermarkSettingsState {
  final bool isWatermarkEnabled;
  final WatermarkIntensity intensity;
  final double size;
  final double customOpacity;

  const WatermarkSettingsState({
    this.isWatermarkEnabled = true,
    this.intensity = WatermarkIntensity.light,
    this.size = 26.0,
    this.customOpacity = 0.045,
  });

  double get opacity {
    if (!isWatermarkEnabled || intensity == WatermarkIntensity.off) return 0.0;
    switch (intensity) {
      case WatermarkIntensity.off:
        return 0.0;
      case WatermarkIntensity.light:
        return 0.045;
      case WatermarkIntensity.distinct:
        return 0.095;
      case WatermarkIntensity.custom:
        return customOpacity;
    }
  }

  WatermarkSettingsState copyWith({
    bool? isWatermarkEnabled,
    WatermarkIntensity? intensity,
    double? size,
    double? customOpacity,
  }) {
    return WatermarkSettingsState(
      isWatermarkEnabled: isWatermarkEnabled ?? this.isWatermarkEnabled,
      intensity: intensity ?? this.intensity,
      size: size ?? this.size,
      customOpacity: customOpacity ?? this.customOpacity,
    );
  }
}

class WatermarkSettingsNotifier extends StateNotifier<WatermarkSettingsState> {
  WatermarkSettingsNotifier() : super(const WatermarkSettingsState()) {
    _loadSettings();
  }

  static const String _keyWatermarkEnabled = 'is_watermark_enabled';
  static const String _keyWatermarkIntensity = 'watermark_intensity';
  static const String _keyWatermarkSize = 'watermark_size';
  static const String _keyWatermarkOpacity = 'watermark_opacity';

  Future<void> _loadSettings() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool enabled = prefs.getBool(_keyWatermarkEnabled) ?? true;
    final int intensityIdx = prefs.getInt(_keyWatermarkIntensity) ?? WatermarkIntensity.light.index;
    final double size = prefs.getDouble(_keyWatermarkSize) ?? 26.0;
    final double opacity = prefs.getDouble(_keyWatermarkOpacity) ?? 0.045;

    state = state.copyWith(
      isWatermarkEnabled: enabled,
      intensity: WatermarkIntensity.values[intensityIdx.clamp(0, WatermarkIntensity.values.length - 1)],
      size: size,
      customOpacity: opacity,
    );
  }

  Future<void> toggleWatermark(bool value) async {
    state = state.copyWith(isWatermarkEnabled: value);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyWatermarkEnabled, value);
  }

  Future<void> setIntensity(WatermarkIntensity intensity) async {
    double newOpacity = state.customOpacity;
    if (intensity == WatermarkIntensity.light) newOpacity = 0.045;
    if (intensity == WatermarkIntensity.distinct) newOpacity = 0.095;

    state = state.copyWith(
      intensity: intensity,
      customOpacity: newOpacity,
      isWatermarkEnabled: intensity != WatermarkIntensity.off,
    );
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyWatermarkIntensity, intensity.index);
    await prefs.setBool(_keyWatermarkEnabled, intensity != WatermarkIntensity.off);
    await prefs.setDouble(_keyWatermarkOpacity, newOpacity);
  }

  Future<void> setSize(double size) async {
    state = state.copyWith(size: size);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyWatermarkSize, size);
  }

  Future<void> setCustomOpacity(double opacity) async {
    state = state.copyWith(
      customOpacity: opacity,
      intensity: WatermarkIntensity.custom,
      isWatermarkEnabled: true,
    );
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyWatermarkOpacity, opacity);
    await prefs.setInt(_keyWatermarkIntensity, WatermarkIntensity.custom.index);
    await prefs.setBool(_keyWatermarkEnabled, true);
  }
}

final watermarkSettingsProvider =
    StateNotifierProvider<WatermarkSettingsNotifier, WatermarkSettingsState>((ref) {
  return WatermarkSettingsNotifier();
});
