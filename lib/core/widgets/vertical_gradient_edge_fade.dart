import 'package:flutter/material.dart';

/// A performance-conscious [ShaderMask] wrapper that applies soft, transparent
/// vertical gradient edge-fades to top and bottom scroll boundaries,
/// enhancing dark glassmorphic visual depth.
class VerticalGradientEdgeFade extends StatelessWidget {
  final Widget child;
  final double topFadeExtent;
  final double bottomFadeExtent;

  const VerticalGradientEdgeFade({
    super.key,
    required this.child,
    this.topFadeExtent = 0.05,
    this.bottomFadeExtent = 0.08,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (Rect bounds) {
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const <Color>[
            Colors.transparent,
            Colors.black,
            Colors.black,
            Colors.transparent,
          ],
          stops: <double>[
            0.0,
            topFadeExtent,
            1.0 - bottomFadeExtent,
            1.0,
          ],
        ).createShader(bounds);
      },
      blendMode: BlendMode.dstIn,
      child: child,
    );
  }
}
