import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Available wallpaper background blend options
enum WallpaperBlendOption {
  srcOver('Standart Alpha Blending', BlendMode.srcOver),
  overlay('Overlay (Çakıştırma)', BlendMode.overlay),
  softLight('Soft Light (Yumuşak Işık)', BlendMode.softLight);

  final String label;
  final BlendMode blendMode;

  const WallpaperBlendOption(this.label, this.blendMode);
}

class WallpaperBlendNotifier extends StateNotifier<WallpaperBlendOption> {
  WallpaperBlendNotifier() : super(WallpaperBlendOption.srcOver) {
    _loadBlendMode();
  }

  static const String _keyBlendMode = 'wallpaper_blend_mode_index';

  Future<void> _loadBlendMode() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int? index = prefs.getInt(_keyBlendMode);
    if (index != null && index >= 0 && index < WallpaperBlendOption.values.length) {
      state = WallpaperBlendOption.values[index];
    }
  }

  Future<void> setBlendOption(WallpaperBlendOption option) async {
    state = option;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyBlendMode, option.index);
  }
}

final StateNotifierProvider<WallpaperBlendNotifier, WallpaperBlendOption> wallpaperBlendModeProvider =
    StateNotifierProvider<WallpaperBlendNotifier, WallpaperBlendOption>((Ref ref) {
  return WallpaperBlendNotifier();
});
