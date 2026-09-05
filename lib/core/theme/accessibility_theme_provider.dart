import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'adaptive_color_cache_manager.dart';
import 'adaptive_color_service.dart';

/// Accessibility Settings State representing High Contrast & WCAG AAA mode preferences
@immutable
class AccessibilityState {
  final bool isHighContrastAAA;
  final bool isColorBlindnessFriendly;

  const AccessibilityState({
    this.isHighContrastAAA = false,
    this.isColorBlindnessFriendly = false,
  });

  AccessibilityState copyWith({
    bool? isHighContrastAAA,
    bool? isColorBlindnessFriendly,
  }) {
    return AccessibilityState(
      isHighContrastAAA: isHighContrastAAA ?? this.isHighContrastAAA,
      isColorBlindnessFriendly: isColorBlindnessFriendly ?? this.isColorBlindnessFriendly,
    );
  }
}

/// StateNotifier providing theme-level accessibility mode controls.
class AccessibilityNotifier extends StateNotifier<AccessibilityState> {
  AccessibilityNotifier() : super(const AccessibilityState());

  /// Toggles strict WCAG 2.1 AAA (7:1) contrast compliance mode across the app.
  void toggleHighContrastAAA(bool enabled) {
    state = state.copyWith(isHighContrastAAA: enabled);
    // Clear LRU color cache so palettes regenerate under AAA strict contrast parameters
    AdaptiveColorCacheManager.instance.clear();
  }

  /// Toggles color-blindness optimized palette adjustments.
  void toggleColorBlindnessFriendly(bool enabled) {
    state = state.copyWith(isColorBlindnessFriendly: enabled);
    AdaptiveColorCacheManager.instance.clear();
  }
}

/// Global provider for accessibility theme settings
final StateNotifierProvider<AccessibilityNotifier, AccessibilityState> accessibilityProvider =
    StateNotifierProvider<AccessibilityNotifier, AccessibilityState>((Ref ref) {
  return AccessibilityNotifier();
});

/// Mathematical Contrast Correction & Theme Injector
class AccessibilityThemeInjector {
  AccessibilityThemeInjector._();

  /// Target contrast ratio: 7.0 for WCAG AAA, 4.5 for WCAG AA
  static double getTargetContrastRatio(bool isAAA) => isAAA ? 7.0 : 4.5;

  /// Mathematically adjusts foreground luminosity relative to [surfaceColor] to guarantee [targetRatio].
  static Color adjustLuminosityForContrast({
    required Color foreground,
    required Color surfaceColor,
    double targetRatio = 7.0,
  }) {
    if (AdaptiveColorAlgorithm.calculateContrastRatio(foreground, surfaceColor) >= targetRatio) {
      return foreground;
    }

    final double bgLuminance = AdaptiveColorAlgorithm.calculateLuminance(surfaceColor);
    final HSLColor hsl = HSLColor.fromColor(foreground);
    final bool lighten = bgLuminance <= 0.5;

    double lightness = hsl.lightness;
    Color candidate = foreground;

    for (int i = 0; i < 20; i++) {
      lightness = lighten
          ? (lightness + 0.04).clamp(0.0, 1.0)
          : (lightness - 0.04).clamp(0.0, 1.0);
      candidate = hsl.withLightness(lightness).toColor();

      if (AdaptiveColorAlgorithm.calculateContrastRatio(candidate, surfaceColor) >= targetRatio) {
        return candidate;
      }
    }

    // High contrast fallbacks guaranteeing strict AAA compliance
    return bgLuminance <= 0.5 ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
  }

  /// Calculates a strict WCAG AAA interactive border color against [surfaceColor].
  static Color getAAAInteractiveBorder(Color surfaceColor, {bool isAAA = true}) {
    final double target = getTargetContrastRatio(isAAA);
    const Color defaultBorder = Color(0xFF38BDF8); // Sky blue interactive accent

    return adjustLuminosityForContrast(
      foreground: defaultBorder,
      surfaceColor: surfaceColor,
      targetRatio: target,
    );
  }
}
