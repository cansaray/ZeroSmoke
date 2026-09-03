import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Scope providing dynamic HSL background luminance and colors to descendant UI components.
class DynamicBackgroundScope extends InheritedWidget {
  final bool isLight;
  final Color primaryColor;
  final List<Color> gradientColors;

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
    _updateGradientColors();
  }

  void _updateGradientColors() {
    final int hour = DateTime.now().hour;
    List<HSLColor> baseHslColors;

    if (hour >= 6 && hour < 12) {
      baseHslColors = [
        const HSLColor.fromAHSL(1.0, 198.0, 0.82, 0.45), // Light blue
        const HSLColor.fromAHSL(1.0, 48.0, 0.92, 0.48),  // Yellow
        const HSLColor.fromAHSL(1.0, 24.0, 0.92, 0.42),  // Orange
      ];
    } else if (hour >= 12 && hour < 18) {
      baseHslColors = [
        const HSLColor.fromAHSL(1.0, 142.0, 0.75, 0.35), // Green
        const HSLColor.fromAHSL(1.0, 175.0, 0.80, 0.38), // Turquoise
        const HSLColor.fromAHSL(1.0, 162.0, 0.70, 0.28), // Deep Green-Turquoise
      ];
    } else {
      baseHslColors = [
        const HSLColor.fromAHSL(1.0, 228.0, 0.65, 0.16), // Dark navy
        const HSLColor.fromAHSL(1.0, 272.0, 0.58, 0.18), // Purple
        const HSLColor.fromAHSL(1.0, 220.0, 0.22, 0.12), // Dark grey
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
    final double luminance = _primaryColor.computeLuminance();
    final bool isLight = luminance > 0.5;

    return DynamicBackgroundScope(
      isLight: isLight,
      primaryColor: _primaryColor,
      gradientColors: _gradientColors,
      child: Stack(
        children: [
          // Z-Index 0: The dynamic gradient background
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 1500),
              curve: Curves.easeInOut,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _gradientColors,
                ),
              ),
            ),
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
