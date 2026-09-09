import 'dart:ui';
import 'package:flutter/material.dart';
import 'day_cycle_theme.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double blur;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Color? borderColor;

  const GlassCard({
    super.key,
    required this.child,
    this.blur = 16.0,
    this.borderRadius = 24.0,
    this.padding,
    this.margin,
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final dayCycleTheme = DayCycleTheme.of(context) ?? DayCycleTheme.night;

    final Color effectiveFillColor = color ?? dayCycleTheme.glassCardColor;
    final Color effectiveBorderColor = borderColor ?? dayCycleTheme.glassBorderColor;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: dayCycleTheme.isLightPhase ? 0.06 : 0.18),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: blur,
            sigmaY: blur,
          ),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: effectiveFillColor,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: effectiveBorderColor,
              ),
            ),
            child: DefaultTextStyle(
              style: TextStyle(color: dayCycleTheme.textPrimary),
              child: IconTheme(
                data: IconThemeData(color: dayCycleTheme.accentText),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
