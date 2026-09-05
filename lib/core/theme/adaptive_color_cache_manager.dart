import 'dart:collection';
import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'accessibility_theme_provider.dart';
import 'adaptive_color_service.dart';

/// Complete palette representing adaptive text, surface elevation layers, and gradient tones.
@immutable
class AdaptiveColorPalette {
  final Color backgroundColor;
  final double luminance;
  final bool isDark;
  final Color primaryTextColor;
  final Color secondaryTextColor;
  final Color accentColor;
  final Color complementaryAccent;
  final Color secondaryComplement;
  final Color primarySurfaceTint;
  final Color secondarySurfaceTint;
  final Color tertiarySurfaceTint;
  final Color borderColor;
  final List<Color> gradientColors;
  final double cardOpacity;
  final bool useBlur;
  final bool isAAA;

  const AdaptiveColorPalette({
    required this.backgroundColor,
    required this.luminance,
    required this.isDark,
    required this.primaryTextColor,
    required this.secondaryTextColor,
    required this.accentColor,
    required this.complementaryAccent,
    required this.secondaryComplement,
    required this.primarySurfaceTint,
    required this.secondarySurfaceTint,
    required this.tertiarySurfaceTint,
    required this.borderColor,
    required this.gradientColors,
    required this.cardOpacity,
    required this.useBlur,
    this.isAAA = false,
  });

  /// Interpolates linearly between two palettes over [t] using [Color.lerp].
  static AdaptiveColorPalette lerp(AdaptiveColorPalette a, AdaptiveColorPalette b, double t) {
    return AdaptiveColorPalette(
      backgroundColor: Color.lerp(a.backgroundColor, b.backgroundColor, t) ?? b.backgroundColor,
      luminance: a.luminance + (b.luminance - a.luminance) * t,
      isDark: t < 0.5 ? a.isDark : b.isDark,
      primaryTextColor: Color.lerp(a.primaryTextColor, b.primaryTextColor, t) ?? b.primaryTextColor,
      secondaryTextColor: Color.lerp(a.secondaryTextColor, b.secondaryTextColor, t) ?? b.secondaryTextColor,
      accentColor: Color.lerp(a.accentColor, b.accentColor, t) ?? b.accentColor,
      complementaryAccent: Color.lerp(a.complementaryAccent, b.complementaryAccent, t) ?? b.complementaryAccent,
      secondaryComplement: Color.lerp(a.secondaryComplement, b.secondaryComplement, t) ?? b.secondaryComplement,
      primarySurfaceTint: Color.lerp(a.primarySurfaceTint, b.primarySurfaceTint, t) ?? b.primarySurfaceTint,
      secondarySurfaceTint: Color.lerp(a.secondarySurfaceTint, b.secondarySurfaceTint, t) ?? b.secondarySurfaceTint,
      tertiarySurfaceTint: Color.lerp(a.tertiarySurfaceTint, b.tertiarySurfaceTint, t) ?? b.tertiarySurfaceTint,
      borderColor: Color.lerp(a.borderColor, b.borderColor, t) ?? b.borderColor,
      gradientColors: <Color>[
        Color.lerp(a.gradientColors[0], b.gradientColors[0], t) ?? b.gradientColors[0],
        Color.lerp(a.gradientColors[1], b.gradientColors[1], t) ?? b.gradientColors[1],
        Color.lerp(a.gradientColors[2], b.gradientColors[2], t) ?? b.gradientColors[2],
      ],
      cardOpacity: a.cardOpacity + (b.cardOpacity - a.cardOpacity) * t,
      useBlur: t < 0.5 ? a.useBlur : b.useBlur,
      isAAA: t < 0.5 ? a.isAAA : b.isAAA,
    );
  }
}

/// Thread-safe LRU Color Derivation Cache Manager using an 8-bit ARGB bitwise hash key.
class AdaptiveColorCacheManager {
  static final AdaptiveColorCacheManager instance = AdaptiveColorCacheManager._internal();

  AdaptiveColorCacheManager._internal();

  /// Internal LinkedHashMap acting as an LRU cache capped at [maxCapacity].
  final LinkedHashMap<int, AdaptiveColorPalette> _cache = LinkedHashMap<int, AdaptiveColorPalette>();
  static const int maxCapacity = 50;

  /// Computes a fast bitwise hash key integer.
  /// Takes top 2 bits per ARGB channel + 1 bit for AAA high-contrast flag.
  static int computeBitwiseHash(Color color, {bool isAAA = false}) {
    final int a = ((color.a * 255).round() & 0xC0) >> 0; // Bits 7..6
    final int r = ((color.r * 255).round() & 0xC0) >> 2; // Bits 5..4
    final int g = ((color.g * 255).round() & 0xC0) >> 4; // Bits 3..2
    final int b = ((color.b * 255).round() & 0xC0) >> 6; // Bits 1..0
    final int aaaBit = isAAA ? 0x100 : 0x00;
    return a | r | g | b | aaaBit;
  }

  /// Queries the LRU cache using the bitwise key for O(1) retrieval.
  /// If missing, performs color derivation and updates the LRU queue.
  AdaptiveColorPalette getOrCreate(Color backgroundColor, {bool isAAA = false}) {
    final int key = computeBitwiseHash(backgroundColor, isAAA: isAAA);

    if (_cache.containsKey(key)) {
      // LRU refresh: move accessed entry to the end
      final AdaptiveColorPalette palette = _cache.remove(key)!;
      _cache[key] = palette;
      return palette;
    }

    // Cache miss: Derive palette
    final AdaptiveColorPalette palette = _derivePalette(backgroundColor, isAAA: isAAA);
    _cache[key] = palette;

    // Enforce 50-item LRU capacity limit
    if (_cache.length > maxCapacity) {
      _cache.remove(_cache.keys.first);
    }

    return palette;
  }

  /// Clears the LRU cache.
  void clear() {
    _cache.clear();
  }

  /// Derives an adaptive color palette with WCAG AAA/AA support & elevation hierarchy.
  AdaptiveColorPalette _derivePalette(Color bgColor, {bool isAAA = false}) {
    final double luminance = AdaptiveColorAlgorithm.calculateLuminance(bgColor);
    final bool isDark = luminance <= 0.5;
    final bool isVeryLight = luminance > 0.65;
    final double minTextRatio = isAAA ? 7.0 : 4.5;
    final double minAccentRatio = isAAA ? 7.0 : 3.0;

    // 1. Text Colors with WCAG 2.1 AAA (7:1) / AA Compliance
    final Color preferredPrimary = isVeryLight ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final Color primaryTextColor = AccessibilityThemeInjector.adjustLuminosityForContrast(
      foreground: preferredPrimary,
      surfaceColor: bgColor,
      targetRatio: minTextRatio,
    );

    final Color preferredSecondary = isVeryLight ? const Color(0xFF334155) : const Color(0xFFCBD5E1);
    final Color secondaryTextColor = AccessibilityThemeInjector.adjustLuminosityForContrast(
      foreground: preferredSecondary,
      surfaceColor: bgColor,
      targetRatio: minAccentRatio,
    );

    // 2. Complementary & Triadic Accent Derivation
    final HSLColor hsl = HSLColor.fromColor(bgColor);
    final double compHue = (hsl.hue + 180) % 360;
    final double triHue = (hsl.hue + 120) % 360;

    final Color rawAccent = AdaptiveColorAlgorithm.deriveAccentColor(bgColor);
    final Color accentColor = AccessibilityThemeInjector.adjustLuminosityForContrast(
      foreground: rawAccent,
      surfaceColor: bgColor,
      targetRatio: minAccentRatio,
    );

    final Color complementaryAccent = HSLColor.fromAHSL(
      1.0,
      compHue,
      math.max(0.65, hsl.saturation),
      isVeryLight ? 0.40 : 0.65,
    ).toColor();

    final Color secondaryComplement = HSLColor.fromAHSL(
      1.0,
      triHue,
      math.max(0.60, hsl.saturation),
      isVeryLight ? 0.35 : 0.70,
    ).toColor();

    // 3. Hierarchical Surface Elevation Tinting
    final double cardOpacity = isVeryLight ? 0.90 : (luminance >= 0.35 ? 0.80 : 0.45);
    final bool useBlur = !isVeryLight;

    Color primarySurface;
    Color secondarySurface;
    Color tertiarySurface;

    if (isVeryLight) {
      primarySurface = const Color(0xFFF8FAFC).withValues(alpha: cardOpacity);
      secondarySurface = const Color(0xFFF1F5F9).withValues(alpha: 0.95);
      tertiarySurface = const Color(0xFFE2E8F0).withValues(alpha: 0.98);
    } else if (luminance >= 0.35) {
      primarySurface = const Color(0xFF1E293B).withValues(alpha: cardOpacity);
      secondarySurface = const Color(0xFF0F172A).withValues(alpha: 0.88);
      tertiarySurface = const Color(0xFF334155).withValues(alpha: 0.95);
    } else {
      primarySurface = const Color(0xFF0F172A).withValues(alpha: cardOpacity);
      secondarySurface = const Color(0xFF1E293B).withValues(alpha: 0.65);
      tertiarySurface = const Color(0xFF334155).withValues(alpha: 0.82);
    }

    final Color defaultBorder = isVeryLight
        ? const Color(0xFF0F172A).withValues(alpha: 0.12)
        : const Color(0xFFFFFFFF).withValues(alpha: 0.18);

    final Color borderColor = isAAA
        ? AccessibilityThemeInjector.getAAAInteractiveBorder(primarySurface)
        : defaultBorder;

    return AdaptiveColorPalette(
      backgroundColor: bgColor,
      luminance: luminance,
      isDark: isDark,
      primaryTextColor: primaryTextColor,
      secondaryTextColor: secondaryTextColor,
      accentColor: accentColor,
      complementaryAccent: complementaryAccent,
      secondaryComplement: secondaryComplement,
      primarySurfaceTint: primarySurface,
      secondarySurfaceTint: secondarySurface,
      tertiarySurfaceTint: tertiarySurface,
      borderColor: borderColor,
      gradientColors: <Color>[
        complementaryAccent,
        secondaryComplement,
        complementaryAccent,
      ],
      cardOpacity: cardOpacity,
      useBlur: useBlur,
      isAAA: isAAA,
    );
  }
}
