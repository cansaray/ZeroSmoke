import 'dart:ui';
import 'package:flutter/material.dart';
import 'day_cycle_theme.dart';
import 'adaptive_color_service.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;

  const GlassCard({
    super.key,
    required this.child,
    this.blur = 15.0,
    this.opacity = 0.1,
    this.borderRadius = 24.0,
    this.padding,
    this.margin,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final dayCycleTheme = DayCycleTheme.of(context) ?? DayCycleTheme.night;
    final Color bgColor = dayCycleTheme.topSkyColor;
    final themeData = CardColorProvider.deriveTheme(bgColor);

    final Color effectiveFillColor = color ?? themeData.surfaceColor;
    final Color effectiveBorderColor = themeData.borderColor;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(themeData.cardOpacity > 0.8 ? 0.08 : 0.18),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: themeData.useBlur ? blur : 0.0,
            sigmaY: themeData.useBlur ? blur : 0.0,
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
              style: TextStyle(color: themeData.primaryTextColor),
              child: IconTheme(
                data: IconThemeData(color: themeData.accentColor),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
