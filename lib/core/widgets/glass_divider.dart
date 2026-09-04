import 'package:flutter/material.dart';

/// A reusable glassmorphic divider widget with a subtle horizontal linear gradient,
/// delicate shadow, and semi-transparent opacity matching the ZeroSmoke dark/smoke aesthetic.
class GlassDivider extends StatelessWidget {
  final double height;
  final double thickness;
  final EdgeInsetsGeometry margin;
  final Color? color;

  const GlassDivider({
    super.key,
    this.height = 24.0,
    this.thickness = 1.0,
    this.margin = const EdgeInsets.symmetric(horizontal: 8.0),
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final Color baseColor = color ?? Colors.white.withValues(alpha: 0.15);

    return Container(
      height: height,
      margin: margin,
      child: Center(
        child: Container(
          height: thickness,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(1),
            gradient: LinearGradient(
              colors: <Color>[
                baseColor.withValues(alpha: 0.0),
                baseColor.withValues(alpha: 0.35),
                baseColor.withValues(alpha: 0.70),
                baseColor.withValues(alpha: 0.35),
                baseColor.withValues(alpha: 0.0),
              ],
              stops: const <double>[0.0, 0.25, 0.50, 0.75, 1.0],
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: baseColor.withValues(alpha: 0.2),
                blurRadius: 4,
                spreadRadius: 0.5,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
