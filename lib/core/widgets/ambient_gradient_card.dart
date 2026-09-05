import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

import '../theme/adaptive_color_cache_manager.dart';

/// Elevation level hierarchy for spatial depth across nested layouts
enum SurfaceElevationLevel {
  primary,   // Level 1: Main card container
  secondary, // Level 2: Nested card inside primary
  tertiary,  // Level 3: Inner badge / chip / action surface
}

/// Ultra-performant Card Widget featuring a Dynamic Ambient SweepGradient Border
/// with GPU rasterization isolated via RepaintBoundary and zero parent widget rebuilds.
class AmbientGradientCard extends StatefulWidget {
  final Color backgroundColor;
  final SurfaceElevationLevel elevationLevel;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final double borderWidth;
  final Duration rotationDuration;
  final VoidCallback? onTap;

  const AmbientGradientCard({
    super.key,
    required this.backgroundColor,
    required this.child,
    this.elevationLevel = SurfaceElevationLevel.primary,
    this.padding,
    this.borderRadius = 16.0,
    this.borderWidth = 1.5,
    this.rotationDuration = const Duration(seconds: 12),
    this.onTap,
  });

  @override
  State<AmbientGradientCard> createState() => _AmbientGradientCardState();
}

class _AmbientGradientCardState extends State<AmbientGradientCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: widget.rotationDuration,
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  Color _resolveSurfaceColor(AdaptiveColorPalette palette) {
    switch (widget.elevationLevel) {
      case SurfaceElevationLevel.primary:
        return palette.primarySurfaceTint;
      case SurfaceElevationLevel.secondary:
        return palette.secondarySurfaceTint;
      case SurfaceElevationLevel.tertiary:
        return palette.tertiarySurfaceTint;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Query O(1) LRU Cache Manager
    final AdaptiveColorPalette palette =
        AdaptiveColorCacheManager.instance.getOrCreate(widget.backgroundColor);
    final Color surfaceColor = _resolveSurfaceColor(palette);

    // Static child content preserved across rotation frames
    Widget contentNode = Container(
      padding: widget.padding ?? const EdgeInsets.all(16.0),
      color: surfaceColor,
      child: DefaultTextStyle(
        style: TextStyle(color: palette.primaryTextColor),
        child: IconTheme(
          data: IconThemeData(color: palette.accentColor),
          child: widget.child,
        ),
      ),
    );

    if (palette.useBlur) {
      contentNode = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: contentNode,
      );
    }

    // Outer container with isolated GPU rasterization for SweepGradient border
    Widget cardBody = RepaintBoundary(
      child: AnimatedBuilder(
        animation: _rotationController,
        builder: (BuildContext context, Widget? staticChild) {
          final double angle = _rotationController.value * 2 * math.pi;

          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              gradient: SweepGradient(
                colors: palette.gradientColors,
                stops: const <double>[0.0, 0.5, 1.0],
                transform: GradientRotation(angle),
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: palette.complementaryAccent.withValues(alpha: 0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: EdgeInsets.all(widget.borderWidth),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                math.max(0, widget.borderRadius - widget.borderWidth),
              ),
              child: staticChild,
            ),
          );
        },
        child: contentNode, // Passed as static child to prevent rebuilds during animation
      ),
    );

    if (widget.onTap != null) {
      return GestureDetector(
        onTap: widget.onTap,
        child: cardBody,
      );
    }

    return cardBody;
  }
}
