import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'adaptive_color_cache_manager.dart';

/// Provider exposing the thread-safe LRU AdaptiveColorCacheManager singleton.
final Provider<AdaptiveColorCacheManager> adaptiveCacheManagerProvider =
    Provider<AdaptiveColorCacheManager>((ProviderRef<AdaptiveColorCacheManager> ref) {
  return AdaptiveColorCacheManager.instance;
});

/// Family provider yielding O(1) cached AdaptiveColorPalette for any background color.
final ProviderFamily<AdaptiveColorPalette, Color> adaptivePaletteProvider =
    Provider.family<AdaptiveColorPalette, Color>((ProviderRef<AdaptiveColorPalette> ref, Color bgColor) {
  final AdaptiveColorCacheManager cacheManager = ref.watch(adaptiveCacheManagerProvider);
  return cacheManager.getOrCreate(bgColor);
});

/// StateNotifier managing diurnal background color transitions with 800ms smooth lerp.
class DiurnalColorState {
  final Color currentBgColor;
  final AdaptiveColorPalette palette;
  final bool isTransitioning;

  const DiurnalColorState({
    required this.currentBgColor,
    required this.palette,
    this.isTransitioning = false,
  });

  DiurnalColorState copyWith({
    Color? currentBgColor,
    AdaptiveColorPalette? palette,
    bool? isTransitioning,
  }) {
    return DiurnalColorState(
      currentBgColor: currentBgColor ?? this.currentBgColor,
      palette: palette ?? this.palette,
      isTransitioning: isTransitioning ?? this.isTransitioning,
    );
  }
}

class DiurnalColorNotifier extends StateNotifier<DiurnalColorState> {
  final AdaptiveColorCacheManager _cacheManager;

  DiurnalColorNotifier(this._cacheManager, Color initialColor)
      : super(DiurnalColorState(
          currentBgColor: initialColor,
          palette: _cacheManager.getOrCreate(initialColor),
        ));

  /// Updates current background color with O(1) LRU cached palette retrieval.
  void updateColor(Color newColor) {
    if (state.currentBgColor.toARGB32() == newColor.toARGB32()) return;

    final AdaptiveColorPalette nextPalette = _cacheManager.getOrCreate(newColor);
    state = state.copyWith(
      currentBgColor: newColor,
      palette: nextPalette,
    );
  }
}

/// Diurnal color state notifier provider.
final StateNotifierProviderFamily<DiurnalColorNotifier, DiurnalColorState, Color>
    diurnalColorNotifierProvider = StateNotifierProvider.family<DiurnalColorNotifier, DiurnalColorState, Color>(
  (StateNotifierProviderRef<DiurnalColorNotifier, DiurnalColorState> ref, Color initialColor) {
    final AdaptiveColorCacheManager cache = ref.watch(adaptiveCacheManagerProvider);
    return DiurnalColorNotifier(cache, initialColor);
  },
);
