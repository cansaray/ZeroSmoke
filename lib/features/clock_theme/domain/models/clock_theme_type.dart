import 'package:flutter/material.dart';

/// Enum representing the available clock theme visualizer styles.
enum ClockThemeType {
  neonComet,
  tacticalDash,
  sciFiMinimal,
  breathingPulse,
}

/// Extension providing metadata, display attributes, and helper getters
/// for each [ClockThemeType].
extension ClockThemeTypeExtension on ClockThemeType {
  /// Unique string key used for local persistence (SharedPreferences).
  String get key {
    switch (this) {
      case ClockThemeType.neonComet:
        return 'neonComet';
      case ClockThemeType.tacticalDash:
        return 'tacticalDash';
      case ClockThemeType.sciFiMinimal:
        return 'sciFiMinimal';
      case ClockThemeType.breathingPulse:
        return 'breathingPulse';
    }
  }

  /// User-friendly display title for UI components and selectors.
  String get displayName {
    switch (this) {
      case ClockThemeType.neonComet:
        return 'Neon Comet';
      case ClockThemeType.tacticalDash:
        return 'Tactical Dash';
      case ClockThemeType.sciFiMinimal:
        return 'Sci-Fi Minimal';
      case ClockThemeType.breathingPulse:
        return 'Breathing Pulse';
    }
  }

  /// Descriptive subtitle explaining the theme's visual aesthetic.
  String get description {
    switch (this) {
      case ClockThemeType.neonComet:
        return 'Concentric comet tails with high-intensity glowing heads';
      case ClockThemeType.tacticalDash:
        return '60 radial HUD segments lighting up sequentially';
      case ClockThemeType.sciFiMinimal:
        return 'Orbiting laser pointers with sleek fading trails';
      case ClockThemeType.breathingPulse:
        return 'Pulsing outer scale with fluid liquid gradient rings';
    }
  }

  /// Icon symbol associated with the theme style.
  IconData get iconData {
    switch (this) {
      case ClockThemeType.neonComet:
        return Icons.blur_circular;
      case ClockThemeType.tacticalDash:
        return Icons.timelapse;
      case ClockThemeType.sciFiMinimal:
        return Icons.adjust;
      case ClockThemeType.breathingPulse:
        return Icons.graphic_eq;
    }
  }

  /// Primary color signature for theme preview cards and UI badges.
  Color get primaryColor {
    switch (this) {
      case ClockThemeType.neonComet:
        return const Color(0xFF00E5FF); // Electric Cyan
      case ClockThemeType.tacticalDash:
        return const Color(0xFF00FF66); // Neon Green / Tactical Cyber
      case ClockThemeType.sciFiMinimal:
        return const Color(0xFFFF2A6D); // Laser Magenta/Neon Red
      case ClockThemeType.breathingPulse:
        return const Color(0xFF9D4EDD); // Quantum Purple / Neon Violet
    }
  }

  /// Secondary accent color signature.
  Color get accentColor {
    switch (this) {
      case ClockThemeType.neonComet:
        return const Color(0xFFFF007F); // Hot Pink
      case ClockThemeType.tacticalDash:
        return const Color(0xFF05D9E8); // Cyber Blue
      case ClockThemeType.sciFiMinimal:
        return const Color(0xFF05D9E8); // Sci-Fi Cyan
      case ClockThemeType.breathingPulse:
        return const Color(0xFF00F5D4); // Soft Aqua
    }
  }

  /// Converts a key string back to [ClockThemeType] with fallback to default.
  static ClockThemeType fromKey(String? key) {
    if (key == null) return ClockThemeType.neonComet;
    return ClockThemeType.values.firstWhere(
      (type) => type.key == key,
      orElse: () => ClockThemeType.neonComet,
    );
  }
}
