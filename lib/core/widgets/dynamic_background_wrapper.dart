import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/debug_time_provider.dart';
import '../providers/wallpaper_blend_provider.dart';
import '../../features/settings/presentation/providers/watermark_settings_provider.dart';

/// Helper providing AAA contrast text shadows based on non-blocking background luminance.
class WallpaperContrastHelper {
  static List<Shadow> getAdaptiveTextShadows(Color backgroundColor) {
    final double luminance = backgroundColor.computeLuminance();
    if (luminance > 0.5) {
      return <Shadow>[
        const Shadow(
          blurRadius: 16.0,
          offset: Offset(0, 2),
        ),
        Shadow(
          color: Colors.black.withValues(alpha: 0.90),
          blurRadius: 24.0,
          offset: const Offset(0, 1),
        ),
      ];
    } else {
      return <Shadow>[
        Shadow(
          color: Colors.black.withValues(alpha: 0.75),
          blurRadius: 10.0,
          offset: const Offset(0, 1),
        ),
      ];
    }
  }
}

/// Calculates dynamic text color based on background luminance.
/// Logic: if (backgroundColor.computeLuminance() > 0.5) return Colors.grey[900]!; else return Colors.white;
Color getAdaptiveTextColor(Color backgroundColor) {
  if (backgroundColor.computeLuminance() > 0.5) {
    return Colors.grey[900]!;
  } else {
    return Colors.white;
  }
}

/// Calculates dynamic glass fill color based on background luminance and HSL pastel blending.
Color getAdaptiveGlassColor(Color backgroundColor) {
  if (backgroundColor.computeLuminance() > 0.5) {
    final HSLColor hsl = HSLColor.fromColor(backgroundColor);
    return hsl.withLightness(0.85).withSaturation(0.22).toColor().withValues(alpha: 0.35);
  } else {
    return Colors.white.withValues(alpha: 0.10);
  }
}

/// Scope providing dynamic HSL background luminance and colors to descendant UI components.
class DynamicBackgroundScope extends InheritedWidget {
  final bool isLight;
  final Color primaryColor;
  final List<Color> gradientColors;

  Color get adaptiveTextColor => getAdaptiveTextColor(primaryColor);
  Color get adaptiveGlassColor => getAdaptiveGlassColor(primaryColor);

  const DynamicBackgroundScope({
    super.key,
    required this.isLight,
    required this.primaryColor,
    required this.gradientColors,
    required super.child,
  });

  static DynamicBackgroundScope? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<DynamicBackgroundScope>();
  }

  @override
  bool updateShouldNotify(DynamicBackgroundScope oldWidget) {
    return oldWidget.isLight != isLight || oldWidget.primaryColor != primaryColor;
  }
}

/// A global wrapper widget that provides a dynamic time-based HSL gradient background,
/// a vignette overlay, and a Z-Index Stack layout.
class DynamicBackgroundWrapper extends ConsumerStatefulWidget {
  final Widget child;

  const DynamicBackgroundWrapper({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<DynamicBackgroundWrapper> createState() => _DynamicBackgroundWrapperState();
}

class _DynamicBackgroundWrapperState extends ConsumerState<DynamicBackgroundWrapper> {
  late double _hueShift;
  late List<Color> _gradientColors;
  late Color _primaryColor;

  @override
  void initState() {
    super.initState();
    final random = Random();
    _hueShift = (random.nextDouble() * 30.0) - 15.0; // [-15.0, +15.0]
    _gradientColors = const <Color>[Colors.black, Colors.black];
    _primaryColor = Colors.black;
  }

  void _updateGradientColors(DebugTimeTheme debugTimeTheme) {
    int hour;
    switch (debugTimeTheme) {
      case DebugTimeTheme.realTime:
        hour = DateTime.now().hour;
        break;
      case DebugTimeTheme.morning:
        hour = 9;
        break;
      case DebugTimeTheme.afternoon:
        hour = 14;
        break;
      case DebugTimeTheme.evening:
        hour = 19;
        break;
      case DebugTimeTheme.night:
        hour = 23;
        break;
    }

    List<HSLColor> baseHslColors;

    if (hour >= 6 && hour < 12) {
      // Morning (Light - luminance > 0.5)
      baseHslColors = [
        const HSLColor.fromAHSL(1.0, 198.0, 0.85, 0.62), // Bright Light Sky Blue
        const HSLColor.fromAHSL(1.0, 48.0, 0.95, 0.65),  // Bright Sunshine Yellow
        const HSLColor.fromAHSL(1.0, 24.0, 0.90, 0.60),  // Light Soft Orange
      ];
    } else if (hour >= 12 && hour < 18) {
      // Afternoon (Light/Daylight - luminance > 0.5)
      baseHslColors = [
        const HSLColor.fromAHSL(1.0, 160.0, 0.80, 0.58), // Bright Fresh Mint Green
        const HSLColor.fromAHSL(1.0, 175.0, 0.85, 0.60), // Vibrant Cyan Turquoise
        const HSLColor.fromAHSL(1.0, 140.0, 0.75, 0.55), // Bright Jade Green
      ];
    } else if (hour >= 18 && hour < 22) {
      // Evening (Dark - Sunset Orange/Crimson/Purple)
      baseHslColors = [
        const HSLColor.fromAHSL(1.0, 20.0, 0.85, 0.35),  // Warm Sunset Orange
        const HSLColor.fromAHSL(1.0, 340.0, 0.70, 0.28), // Crimson Sunset
        const HSLColor.fromAHSL(1.0, 260.0, 0.60, 0.20), // Deep Dusk Purple
      ];
    } else {
      // Night (Dark - Navy/Purple/Slate)
      baseHslColors = [
        const HSLColor.fromAHSL(1.0, 228.0, 0.65, 0.16), // Dark Navy
        const HSLColor.fromAHSL(1.0, 272.0, 0.58, 0.18), // Deep Midnight Purple
        const HSLColor.fromAHSL(1.0, 220.0, 0.22, 0.12), // Dark Slate
      ];
    }

    _gradientColors = baseHslColors.map((hsl) {
      final shiftedHue = (hsl.hue + _hueShift + 360.0) % 360.0;
      return hsl.withHue(shiftedHue).toColor();
    }).toList();

    _primaryColor = _gradientColors.first;
  }

  @override
  Widget build(BuildContext context) {
    final debugTimeTheme = ref.watch(debugTimeProvider);
    final WallpaperBlendOption blendOption = ref.watch(wallpaperBlendModeProvider);
    _updateGradientColors(debugTimeTheme);

    final double luminance = _primaryColor.computeLuminance();
    final bool isLight = luminance > 0.5;

    return DynamicBackgroundScope(
      isLight: isLight,
      primaryColor: _primaryColor,
      gradientColors: _gradientColors,
      child: Stack(
        children: [
          // Z-Index 0: The dynamic gradient background with blend mode engine
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 1500),
              curve: Curves.easeInOut,
              decoration: BoxDecoration(
                backgroundBlendMode: blendOption.blendMode,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _gradientColors,
                ),
              ),
            ),
          ),

          // Filigran (Watermark) Semboller Katmanı (Rüzgar/Logo, Sabır, Disiplin, Nefes, Doğa, Çevre)
          Positioned.fill(
            child: WatermarkPatternOverlay(isLight: isLight),
          ),

          // Vignette Gradient Overlay (Pointer-ignoring)
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 1.15,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(isLight ? 0.30 : 0.45),
                    ],
                    stops: const [0.4, 1.0],
                  ),
                ),
              ),
            ),
          ),

          // Z-Index 1: The main content
          Positioned.fill(
            child: widget.child,
          ),
        ],
      ),
    );
  }
}

/// Watermark pattern overlay featuring concept symbols:
/// Air/Logo (Rüzgar), Patience (Sabır), Discipline (Disiplin), Breath (Nefes), Nature (Doğa), Environment (Çevre)
class WatermarkPatternOverlay extends ConsumerWidget {
  final bool isLight;

  const WatermarkPatternOverlay({
    super.key,
    this.isLight = false,
  });

  static const List<IconData> _watermarkIcons = [
    Icons.air_rounded,               // Rüzgar (Uygulama Logosu)
    Icons.self_improvement_rounded,  // Sabır
    Icons.track_changes_rounded,     // Disiplin
    Icons.spa_outlined,              // Nefes
    Icons.eco_outlined,              // Doğa
    Icons.public_outlined,           // Çevre
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watermarkSettings = ref.watch(watermarkSettingsProvider);
    final double targetOpacity = watermarkSettings.opacity;

    if (targetOpacity <= 0) {
      return const SizedBox.shrink();
    }

    return IgnorePointer(
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: targetOpacity > 0 ? 1.0 : 0.0,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final double height = constraints.maxHeight;

            const double itemSize = 80.0;
            final int cols = (width / itemSize).ceil() + 1;
            final int rows = (height / itemSize).ceil() + 1;

            final widgets = <Widget>[];

            for (int r = 0; r < rows; r++) {
              for (int c = 0; c < cols; c++) {
                final iconIndex = (r * 7 + c * 3) % _watermarkIcons.length;
                final icon = _watermarkIcons[iconIndex];

                final double dx = c * itemSize + (r % 2 == 1 ? itemSize / 2 : 0) - 20;
                final double dy = r * itemSize - 20;
                final double angle = ((r * 3 + c * 5) % 8 - 4) * 0.08;

                widgets.add(
                  Positioned(
                    left: dx,
                    top: dy,
                    child: Transform.rotate(
                      angle: angle,
                      child: Icon(
                        icon,
                        size: watermarkSettings.size, // Dinamik filigran boyutu
                        color: (isLight ? Colors.black : Colors.white).withOpacity(
                          isLight ? (targetOpacity * 1.2).clamp(0.0, 1.0) : targetOpacity,
                        ),
                      ),
                    ),
                  ),
                );
              }
            }

            return Stack(
              children: widgets,
            );
          },
        ),
      ),
    );
  }
}
