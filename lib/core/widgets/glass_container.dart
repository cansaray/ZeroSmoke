import 'dart:ui';
import 'package:flutter/material.dart';
import 'dynamic_background_wrapper.dart';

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
    this.blur = 15.0,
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
    final backgroundScope = DynamicBackgroundScope.of(context);
    final bool isLight = backgroundScope?.isLight ?? (DateTime.now().hour >= 6 && DateTime.now().hour < 18);

    final Color baseColor = color ?? (isLight ? Colors.black : Colors.white);
    final double effectiveOpacity = color != null ? opacity : (isLight ? 0.20 : 0.10);
    final Border effectiveBorder = border ?? Border.all(
      color: isLight ? Colors.black.withOpacity(0.15) : Colors.white.withOpacity(0.15),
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
              color: baseColor.withOpacity(effectiveOpacity),
              borderRadius: BorderRadius.circular(borderRadius),
              border: effectiveBorder,
              gradient: gradientColors != null
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: gradientColors!.map((Color c) => c.withOpacity(effectiveOpacity)).toList(),
                    )
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        baseColor.withOpacity(effectiveOpacity),
                        baseColor.withOpacity(effectiveOpacity * 0.3),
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
