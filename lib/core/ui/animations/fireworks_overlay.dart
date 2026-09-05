import 'dart:math' as math;
import 'package:flutter/material.dart';

class FireworksParticle {
  final double angle;
  final double speed;
  final double size;
  final Color color;
  final double flickerPhase;

  FireworksParticle({
    required this.angle,
    required this.speed,
    required this.size,
    required this.color,
    required this.flickerPhase,
  });
}

class FireworksOverlay extends StatefulWidget {
  final Color primaryColor;
  final Offset origin;
  final VoidCallback? onComplete;

  const FireworksOverlay({
    super.key,
    required this.primaryColor,
    required this.origin,
    this.onComplete,
  });

  @override
  State<FireworksOverlay> createState() => _FireworksOverlayState();
}

class _FireworksOverlayState extends State<FireworksOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<FireworksParticle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    final math.Random random = math.Random();
    final List<Color> colorPalette = <Color>[
      widget.primaryColor,
      widget.primaryColor.withValues(alpha: 0.8),
      Colors.white,
      widget.primaryColor == const Color(0xFF69F0AE)
          ? const Color(0xFFB9F6CA)
          : const Color(0xFF80D8FF),
    ];

    _particles = List<FireworksParticle>.generate(56, (int i) {
      final double angle = random.nextDouble() * 2 * math.pi;
      final double speed = 120.0 + random.nextDouble() * 280.0;
      final double size = 2.5 + random.nextDouble() * 3.5;
      final Color color = colorPalette[random.nextInt(colorPalette.length)];
      final double flickerPhase = random.nextDouble() * math.pi;

      return FireworksParticle(
        angle: angle,
        speed: speed,
        size: size,
        color: color,
        flickerPhase: flickerPhase,
      );
    });

    _controller.forward().then((_) {
      widget.onComplete?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          return CustomPaint(
            size: Size.infinite,
            painter: FireworksPainter(
              progress: _controller.value,
              origin: widget.origin,
              particles: _particles,
            ),
          );
        },
      ),
    );
  }
}

class FireworksPainter extends CustomPainter {
  final double progress;
  final Offset origin;
  final List<FireworksParticle> particles;

  FireworksPainter({
    required this.progress,
    required this.origin,
    required this.particles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..strokeCap = StrokeCap.round;

    // Stage 1: Fast Upward Rocket Ascent (progress 0.0 -> 0.22)
    if (progress <= 0.22) {
      final double rocketProgress = progress / 0.22;
      final double startY = origin.dy;
      final double targetY = origin.dy - 180.0;
      final double currentY = startY + (targetY - startY) * Curves.easeOutCubic.transform(rocketProgress);

      // Rocket head spark
      paint.color = Colors.white;
      canvas.drawCircle(Offset(origin.dx, currentY), 3.5, paint);

      // Ascent tail trail sparks
      for (int i = 1; i <= 6; i++) {
        final double trailY = currentY + (i * 8.0);
        paint.color = Colors.white.withValues(alpha: (1.0 - (i / 6.0)) * 0.7);
        canvas.drawCircle(Offset(origin.dx, trailY), 2.0 - (i * 0.25), paint);
      }
      return;
    }

    // Stage 2: Radial Burst Explosion at Apex (progress 0.22 -> 1.0)
    final double burstProgress = (progress - 0.22) / 0.78;
    final Offset apexOrigin = Offset(origin.dx, origin.dy - 180.0);

    // Gravity & Air Resistance Physics Simulation
    final double timeSec = burstProgress * 0.9;
    const double gravity = 220.0; // g = 9.8 scaled for screen canvas
    final double friction = math.pow(0.92, timeSec * 30).toDouble();

    final double alpha = (1.0 - burstProgress).clamp(0.0, 1.0);

    for (final FireworksParticle particle in particles) {
      final double currentSpeed = particle.speed * friction;
      final double dist = currentSpeed * timeSec;

      final double dx = apexOrigin.dx + math.cos(particle.angle) * dist;
      final double dy = apexOrigin.dy + math.sin(particle.angle) * dist + (0.5 * gravity * timeSec * timeSec);

      // Flickering spark effect
      final double flicker = (math.sin(burstProgress * 20.0 + particle.flickerPhase) + 1.0) / 2.0;
      final double sparkAlpha = (alpha * (0.6 + 0.4 * flicker)).clamp(0.0, 1.0);

      paint.color = particle.color.withValues(alpha: sparkAlpha);

      final double currentSize = math.max(0.8, particle.size * (1.0 - burstProgress * 0.5));
      canvas.drawCircle(Offset(dx, dy), currentSize, paint);

      // Sparkling particle tail
      if (burstProgress < 0.6) {
        final double tailDx = dx - math.cos(particle.angle) * 4.0;
        final double tailDy = dy - math.sin(particle.angle) * 4.0;
        paint.color = particle.color.withValues(alpha: sparkAlpha * 0.4);
        canvas.drawCircle(Offset(tailDx, tailDy), currentSize * 0.6, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant FireworksPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
