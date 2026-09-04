import 'dart:ui';
import 'package:flutter/material.dart';

/// Dynamic radial shadow/smoke gradient mask to guarantee 100% text readability
/// regardless of background wallpaper brightness, contrast, or complexity.
class QuoteReadabilityMask extends StatelessWidget {
  final Widget child;
  final List<Color> gradientColors;
  final AlignmentGeometry center;
  final double radius;
  final double blurSigma;
  final EdgeInsetsGeometry padding;
  final BoxDecoration? overlayDecoration;

  const QuoteReadabilityMask({
    super.key,
    required this.child,
    required this.gradientColors,
    this.center = Alignment.center,
    this.radius = 1.1,
    this.blurSigma = 12.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
    this.overlayDecoration,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: overlayDecoration,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.passthrough,
          children: <Widget>[
            // Backdrop blur layer for high-contrast background wallpaper softening
            if (blurSigma > 0)
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
                  child: const SizedBox.expand(),
                ),
              ),

            // Radial gradient smoke mask behind the quote content
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: center,
                    radius: radius,
                    colors: gradientColors.length >= 2
                        ? gradientColors
                        : <Color>[
                            Colors.black.withValues(alpha: 0.85),
                            Colors.black.withValues(alpha: 0.40),
                            Colors.transparent,
                          ],
                    stops: gradientColors.length == 3
                        ? const <double>[0.0, 0.65, 1.0]
                        : null,
                  ),
                ),
              ),
            ),

            // Foreground content (Quote Text, Author, Category Badge)
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}
