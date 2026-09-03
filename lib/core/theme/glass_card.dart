import 'dart:ui';
import 'package:flutter/material.dart';
import '../widgets/dynamic_background_wrapper.dart';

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
    final backgroundScope = DynamicBackgroundScope.of(context);
    final bool isLight = backgroundScope?.isLight ?? (DateTime.now().hour >= 6 && DateTime.now().hour < 18);

    // Adaptive Glassmorphism Fill & Borders:
    // Bright background -> Dark translucent fill & dark translucent border.
    // Dark background -> Light translucent fill & light translucent border.
    final Color effectiveFillColor = color ?? (isLight ? Colors.black.withOpacity(0.20) : Colors.white.withOpacity(0.08));
    final Color effectiveBorderColor = isLight ? Colors.black.withOpacity(0.15) : Colors.white.withOpacity(0.20);

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(isLight ? 0.22 : 0.15),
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
              color: effectiveFillColor,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: effectiveBorderColor,
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  (isLight ? Colors.black : Colors.white).withOpacity(isLight ? 0.16 : 0.12),
                  (isLight ? Colors.black : Colors.white).withOpacity(isLight ? 0.03 : 0.02),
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
