import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/day_cycle_theme.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final List<Color>? gradientColors;
  final Border? border;
  final double? width;
  final double? height;

  const GlassContainer({
    super.key,
    required this.child,
    this.blur = 12.0,
    this.opacity = 0.1,
    this.borderRadius = 24.0,
    this.padding = const EdgeInsets.all(20.0),
    this.color,
    this.gradientColors,
    this.border,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final dayCycleTheme = DayCycleTheme.of(context) ?? DayCycleTheme.night;
    final bool isLight = dayCycleTheme.isLightPhase;

    final Color adaptiveFill = color ??
        (isLight ? Colors.white.withValues(alpha: 0.35) : Colors.black.withValues(alpha: 0.3));
    final Border effectiveBorder = border ??
        Border.all(
          color: isLight ? Colors.white.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.15),
        );

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isLight ? 0.20 : 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: adaptiveFill,
              borderRadius: BorderRadius.circular(borderRadius),
              border: effectiveBorder,
              gradient: gradientColors != null
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: gradientColors!.map((Color c) => c.withOpacity(adaptiveFill.opacity)).toList(),
                    )
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        adaptiveFill,
                        adaptiveFill.withOpacity(adaptiveFill.opacity * 0.3),
                      ],
                    ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
