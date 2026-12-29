import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:zero_smoke/features/dashboard/presentation/painters/dashboard_painters.dart';

/// Spinning Comet Orbital Star Widget for dashboard countdown ring
class OrbitalStarWidget extends StatefulWidget {
  final Color primaryColor;
  const OrbitalStarWidget({
    super.key,
    required this.primaryColor,
  });

  @override
  State<OrbitalStarWidget> createState() => _OrbitalStarWidgetState();
}

class _OrbitalStarWidgetState extends State<OrbitalStarWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    );
    _syncStar();
    _controller.repeat();
  }

  void _syncStar() {
    final now = DateTime.now();
    final ms = (now.second * 1000) + now.millisecond;
    final value = ms / 60000.0;
    _controller.value = value;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final double angle = _controller.value * 2 * math.pi - math.pi / 2;
            return CustomPaint(
              painter: CometOrbitalPainter(
                progressAngle: angle,
                color: widget.primaryColor,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Center Watermark Icon Widget with sweeping light animation on minute turns
class CenterWatermarkIconWidget extends StatefulWidget {
  final int seconds;
  final Color primaryColor;

  const CenterWatermarkIconWidget({
    super.key,
    required this.seconds,
    required this.primaryColor,
  });

  @override
  State<CenterWatermarkIconWidget> createState() =>
      _CenterWatermarkIconWidgetState();
}

class _CenterWatermarkIconWidgetState extends State<CenterWatermarkIconWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _sweepController;
  int _lastSeconds = -1;

  @override
  void initState() {
    super.initState();
    _sweepController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _lastSeconds = widget.seconds;
  }

  @override
  void didUpdateWidget(covariant CenterWatermarkIconWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.seconds == 0 && _lastSeconds != 0 && _lastSeconds != -1) {
      _sweepController.forward(from: 0.0);
    }
    _lastSeconds = widget.seconds;
  }

  @override
  void dispose() {
    _sweepController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _sweepController,
      builder: (context, child) {
        final double progress = _sweepController.value;
        final bool isSweeping = _sweepController.isAnimating;

        final double sweepPos = -1.8 + (progress * 3.6);
        final double pulseScale = 1.0 + (math.sin(progress * math.pi) * 0.18);
        final double glowBlur = 15.0 + (math.sin(progress * math.pi) * 25.0);

        return Transform.scale(
          scale: isSweeping ? pulseScale : 1.0,
          child: ShaderMask(
            shaderCallback: (Rect bounds) {
              if (!isSweeping) {
                return const LinearGradient(
                  colors: [Colors.white, Colors.white],
                ).createShader(bounds);
              }
              return LinearGradient(
                begin: Alignment(sweepPos - 0.4, -1.0),
                end: Alignment(sweepPos + 0.4, 1.0),
                colors: [
                  Colors.white.withOpacity(0.12),
                  Colors.white,
                  widget.primaryColor,
                  Colors.white,
                  Colors.white.withOpacity(0.12),
                ],
                stops: const [0.0, 0.4, 0.5, 0.6, 1.0],
              ).createShader(bounds);
            },
            blendMode: BlendMode.srcIn,
            child: Icon(
              Icons.air_rounded,
              color: Colors.white.withOpacity(isSweeping ? 0.95 : 0.12),
              size: 90,
              shadows: [
                Shadow(
                  color:
                      widget.primaryColor.withOpacity(isSweeping ? 0.8 : 0.3),
                  blurRadius: glowBlur,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Breathing Animated Nefes / Oxygen Icon
class BreathingNefesIcon extends StatefulWidget {
  final Color primaryColor;
  final int seconds;
  final double size;

  const BreathingNefesIcon({
    super.key,
    required this.primaryColor,
    this.seconds = 0,
    this.size = 28.0,
  });

  @override
  State<BreathingNefesIcon> createState() => _BreathingNefesIconState();
}

class _BreathingNefesIconState extends State<BreathingNefesIcon>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _shimmerController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _glowAnimation = Tween<double>(begin: 0.30, end: 0.85).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void didUpdateWidget(covariant BreathingNefesIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seconds != widget.seconds) {
      if (widget.seconds == 0 ||
          widget.seconds == 15 ||
          widget.seconds == 30 ||
          widget.seconds == 45) {
        if (!_shimmerController.isAnimating) {
          _shimmerController.forward(from: 0.0);
        }
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_controller, _shimmerController]),
      builder: (context, child) {
        final glow = _glowAnimation.value;
        final double shimmerVal = _shimmerController.value;
        final bool isShimmering =
            _shimmerController.isAnimating || _shimmerController.value > 0;

        return Transform.scale(
          scale: 1.0, // Büyüme/ufalma (scale) efekti kaldırıldı
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: widget.primaryColor.withOpacity(0.35 * glow),
                  blurRadius: 16 * glow,
                  spreadRadius: 2 * glow,
                ),
                BoxShadow(
                  color: const Color(0xFF00E5FF).withOpacity(0.25 * glow),
                  blurRadius: 24 * glow,
                ),
              ],
            ),
            child: ShaderMask(
              shaderCallback: (Rect bounds) {
                if (isShimmering) {
                  return LinearGradient(
                    begin: Alignment(-2.0 + (shimmerVal * 4.0), -0.5),
                    end: Alignment(-1.0 + (shimmerVal * 4.0), 0.5),
                    colors: [
                      widget.primaryColor,
                      Colors.white,
                      const Color(0xFF00E5FF),
                      widget.primaryColor,
                    ],
                    stops: const [0.0, 0.45, 0.55, 1.0],
                  ).createShader(bounds);
                }
                return LinearGradient(
                  colors: [
                    widget.primaryColor,
                    const Color(0xFF00E5FF),
                  ],
                ).createShader(bounds);
              },
              child: Icon(
                Icons.air_rounded,
                color: Colors.white,
                size: widget.size,
              ),
            ),
          ),
        );
      },
    );
  }
}
