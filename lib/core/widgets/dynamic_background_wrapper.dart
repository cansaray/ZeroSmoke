import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/adaptive_color_service.dart';
export '../theme/adaptive_color_service.dart';
import '../theme/theme_provider.dart';
import '../providers/wallpaper_blend_provider.dart';

/// Scope providing HSL background luminance and static theme colors to descendant UI components.
class DynamicBackgroundScope extends InheritedWidget {
  final bool isLight;
  final Color primaryColor;
  final List<Color> gradientColors;
  final DynamicThemeData themeData;

  Color get adaptiveTextColor => themeData.primaryTextColor;
  Color get adaptiveGlassColor => themeData.surfaceColor;
  Color get adaptiveAccentColor => themeData.accentColor;

  DynamicBackgroundScope({
    super.key,
    required this.isLight,
    required this.primaryColor,
    required this.gradientColors,
    required super.child,
  }) : themeData = CardColorProvider.deriveTheme(primaryColor);

  static DynamicBackgroundScope? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<DynamicBackgroundScope>();
  }

  @override
  bool updateShouldNotify(DynamicBackgroundScope oldWidget) {
    return oldWidget.isLight != isLight || oldWidget.primaryColor != primaryColor;
  }
}

/// A global wrapper widget providing a static theme-based gradient background,
/// a vignette overlay, and a Z-Index Stack layout with zero continuous lerp CPU overhead.
class DynamicBackgroundWrapper extends ConsumerWidget {
  final Widget child;

  const DynamicBackgroundWrapper({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    final WallpaperBlendOption blendOption = ref.watch(wallpaperBlendModeProvider);

    final currentTheme = themeState.currentTheme;
    final List<Color> gradientColors = currentTheme.gradientColors.isNotEmpty
        ? currentTheme.gradientColors
        : <Color>[currentTheme.backgroundColor, currentTheme.primaryColor];

    final Color primaryColor = currentTheme.primaryColor;
    final double luminance = primaryColor.computeLuminance();
    final bool isLight = luminance > 0.5;

    return DynamicBackgroundScope(
      isLight: isLight,
      primaryColor: primaryColor,
      gradientColors: gradientColors,
      child: Stack(
        children: <Widget>[
          // Z-Index 0: Static theme-driven gradient background
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
              decoration: BoxDecoration(
                backgroundBlendMode: blendOption.blendMode,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gradientColors,
                ),
              ),
            ),
          ),

          // Vignette Gradient Overlay
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 1.15,
                    colors: <Color>[
                      Colors.transparent,
                      Colors.black.withValues(alpha: isLight ? 0.30 : 0.45),
                    ],
                    stops: const <double>[0.4, 1.0],
                  ),
                ),
              ),
            ),
          ),

          // Z-Index 1: Main content
          Positioned.fill(
            child: child,
          ),
        ],
      ),
    );
  }
}
