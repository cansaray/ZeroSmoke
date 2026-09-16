import 'dart:math' as math;
import 'package:flutter/material.dart';

class DynamicHudParticleBackground extends StatefulWidget {
  final String userPath; // 'active_fighter', 'veteran', 'pure_blood'
  final Color primaryColor;
  final Widget child;

  const DynamicHudParticleBackground({
    super.key,
    required this.userPath,
    required this.primaryColor,
    required this.child,
  });

  @override
  State<DynamicHudParticleBackground> createState() => _DynamicHudParticleBackgroundState();
}

class _DynamicHudParticleBackgroundState extends State<DynamicHudParticleBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    if (widget.userPath != 'pure_blood') {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant DynamicHudParticleBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.userPath == 'pure_blood') {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        // 1. Base Radial Background Glow
        Container(
          width: 260,
          height: 260,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: <Color>[
                widget.primaryColor.withValues(alpha: widget.userPath == 'pure_blood' ? 0.25 : 0.18),
                widget.primaryColor.withValues(alpha: 0.05),
                Colors.transparent,
              ],
              radius: 0.85,
            ),
          ),
        ),

        // 2. Dynamic Particle Layer (Active Fighter vs Veteran vs Pure Blood)
        if (widget.userPath == 'active_fighter')
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (BuildContext context, Widget? child) {
                return CustomPaint(
                  painter: _UpwardEmbersPainter(
                    animationValue: _controller.value,
                    color: widget.primaryColor,
                  ),
                );
              },
            ),
          )
        else if (widget.userPath == 'veteran')
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (BuildContext context, Widget? child) {
                return CustomPaint(
                  painter: _AmbientFloatingDustPainter(
                    animationValue: _controller.value,
                    color: widget.primaryColor,
                  ),
                );
              },
            ),
          ),

        // 3. Child HUD Counter
        widget.child,
      ],
    );
  }
}

/// Upward-moving ember/spark particles for 'active_fighter'
class _UpwardEmbersPainter extends CustomPainter {
  final double animationValue;
  final Color color;

  _UpwardEmbersPainter({required this.animationValue, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..style = PaintingStyle.fill;
    final math.Random random = math.Random(42);

    final double width = size.width;
    final double height = size.height;

    for (int i = 0; i < 20; i++) {
      final double xRatio = random.nextDouble();
      final double speed = 0.5 + random.nextDouble() * 0.8;
      final double initialY = random.nextDouble();

      final double progress = (initialY + animationValue * speed) % 1.0;
      final double y = height * (1.0 - progress);

      final double sway = math.sin(progress * math.pi * 3 + i) * 12.0;
      final double x = width * xRatio + sway;

      final double opacity = math.sin(progress * math.pi).clamp(0.0, 1.0) * 0.7;
      final double radius = 1.2 + random.nextDouble() * 1.8;

      paint.color = color.withValues(alpha: opacity);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _UpwardEmbersPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue || oldDelegate.color != color;
  }
}

/// Ambient floating dust particles for 'veteran'
class _AmbientFloatingDustPainter extends CustomPainter {
  final double animationValue;
  final Color color;

  _AmbientFloatingDustPainter({required this.animationValue, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..style = PaintingStyle.fill;
    final math.Random random = math.Random(1337);

    final double centerX = size.width / 2;
    final double centerY = size.height / 2;

    for (int i = 0; i < 16; i++) {
      final double angleOffset = (i * 22.5) * math.pi / 180;
      final double currentAngle = angleOffset + (animationValue * math.pi * 2 * (i % 2 == 0 ? 0.3 : -0.3));
      final double baseRadius = 30.0 + random.nextDouble() * 60.0;

      final double x = centerX + math.cos(currentAngle) * baseRadius;
      final double y = centerY + math.sin(currentAngle) * baseRadius;

      final double opacity = (0.3 + 0.4 * math.sin(animationValue * math.pi * 2 + i)).clamp(0.0, 1.0);
      final double particleRadius = 1.8 + random.nextDouble() * 2.2;

      paint.color = color.withValues(alpha: opacity);
      canvas.drawCircle(Offset(x, y), particleRadius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AmbientFloatingDustPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue || oldDelegate.color != color;
  }
}
