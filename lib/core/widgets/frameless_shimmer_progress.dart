import 'package:flutter/material.dart';

/// A custom, frameless linear progress bar with a continuous light sweep/sheen
/// shimmer animation along the filled path, isolated with [RepaintBoundary].
/// The shimmer duration accelerates dynamically as completion progress increases (2000ms -> 900ms).
class FramelessShimmerProgress extends StatefulWidget {
  final double value;
  final double minHeight;
  final Color progressColor;
  final Color backgroundColor;
  final BorderRadius? borderRadius;

  const FramelessShimmerProgress({
    super.key,
    required this.value,
    this.minHeight = 5.0,
    this.progressColor = const Color(0xFF00E5FF),
    this.backgroundColor = Colors.white24,
    this.borderRadius,
  });

  @override
  State<FramelessShimmerProgress> createState() => _FramelessShimmerProgressState();
}

class _FramelessShimmerProgressState extends State<FramelessShimmerProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerController;

  Duration _calculateShimmerDuration(double progress) {
    final double clamped = progress.clamp(0.0, 1.0);
    final int millis = (2000 - (clamped * 1100)).toInt();
    return Duration(milliseconds: millis);
  }

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: _calculateShimmerDuration(widget.value),
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant FramelessShimmerProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.value - widget.value).abs() > 0.05) {
      final Duration newDuration = _calculateShimmerDuration(widget.value);
      if (_shimmerController.duration != newDuration) {
        _shimmerController.duration = newDuration;
        if (!_shimmerController.isAnimating) {
          _shimmerController.repeat();
        }
      }
    }
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double clampedValue = widget.value.clamp(0.0, 1.0);
    final BorderRadius radius = widget.borderRadius ?? BorderRadius.circular(4);

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: radius,
        child: Container(
          height: widget.minHeight,
          width: double.infinity,
          color: widget.backgroundColor,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: clampedValue,
              child: AnimatedBuilder(
                animation: _shimmerController,
                builder: (BuildContext context, Widget? child) {
                  return ShaderMask(
                    shaderCallback: (Rect bounds) {
                      return LinearGradient(
                        colors: <Color>[
                          widget.progressColor,
                          Colors.white.withValues(alpha: 0.9),
                          widget.progressColor,
                        ],
                        stops: <double>[
                          (_shimmerController.value - 0.3).clamp(0.0, 1.0),
                          _shimmerController.value,
                          (_shimmerController.value + 0.3).clamp(0.0, 1.0),
                        ],
                      ).createShader(bounds);
                    },
                    blendMode: BlendMode.srcATop,
                    child: Container(
                      decoration: BoxDecoration(
                        color: widget.progressColor,
                        borderRadius: radius,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
