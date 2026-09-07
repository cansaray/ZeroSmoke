import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Reusable particle object for Object Pool Manager
class ReusableParticle {
  double angle = 0.0;
  double speed = 0.0;
  double size = 0.0;
  Color color = Colors.white;
  double flickerPhase = 0.0;
  bool active = false;

  void reset({
    required double angle,
    required double speed,
    required double size,
    required Color color,
    required double flickerPhase,
  }) {
    this.angle = angle;
    this.speed = speed;
    this.size = size;
    this.color = color;
    this.flickerPhase = flickerPhase;
    active = true;
  }

  void recycle() {
    active = false;
  }
}

/// Object Pool Manager pre-allocating reusable particles to prevent GC pauses
class ParticlePoolManager {
  final List<ReusableParticle> _pool;
  final math.Random _random = math.Random();

  ParticlePoolManager(int poolSize)
      : _pool = List<ReusableParticle>.generate(
          poolSize,
          (_) => ReusableParticle(),
          growable: false,
        );

  /// Checkout [count] reusable particles from pool
  List<ReusableParticle> checkout(int count, Color primaryColor) {
    final List<Color> palette = <Color>[
      primaryColor,
      primaryColor.withValues(alpha: 0.8),
      Colors.white,
      primaryColor == const Color(0xFF69F0AE)
          ? const Color(0xFFB9F6CA)
          : const Color(0xFF80D8FF),
    ];

    final List<ReusableParticle> acquired = <ReusableParticle>[];

    for (final ReusableParticle particle in _pool) {
      if (!particle.active) {
        particle.reset(
          angle: _random.nextDouble() * 2 * math.pi,
          speed: 120.0 + _random.nextDouble() * 260.0,
          size: 2.5 + _random.nextDouble() * 3.5,
          color: palette[_random.nextInt(palette.length)],
          flickerPhase: _random.nextDouble() * math.pi,
        );
        acquired.add(particle);
        if (acquired.length >= count) break;
      }
    }

    return acquired;
  }

  /// Recycles all particles back into inactive state
  void recycleAll() {
    for (final ReusableParticle particle in _pool) {
      particle.recycle();
    }
  }
}

/// Single Rocket Burst Definition
class RocketBurstSpec {
  final double startProgress;
  final double durationFraction;
  final double relativeX;
  final double targetHeight;
  final List<ReusableParticle> particles;

  RocketBurstSpec({
    required this.startProgress,
    required this.durationFraction,
    required this.relativeX,
    required this.targetHeight,
    required this.particles,
  });
}

/// Multi-Burst Cascade Fireworks Widget for 5+ Day Willpower Streak Celebrations
class CascadeFireworksOverlay extends StatefulWidget {
  final Color primaryColor;
  final VoidCallback? onComplete;

  const CascadeFireworksOverlay({
    super.key,
    required this.primaryColor,
    this.onComplete,
  });

  @override
  State<CascadeFireworksOverlay> createState() => _CascadeFireworksOverlayState();
}

class _CascadeFireworksOverlayState extends State<CascadeFireworksOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final ParticlePoolManager _poolManager;
  late final List<RocketBurstSpec> _bursts;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    // Pre-allocate 150 reusable particles in Object Pool
    _poolManager = ParticlePoolManager(150);

    // 3 Staggered Rocket Bursts (Left ~22%, Center ~50%, Right ~78%)
    _bursts = <RocketBurstSpec>[
      RocketBurstSpec(
        startProgress: 0.0,
        durationFraction: 0.60,
        relativeX: 0.22,
        targetHeight: 190.0,
        particles: _poolManager.checkout(45, widget.primaryColor),
      ),
      RocketBurstSpec(
        startProgress: 0.18,
        durationFraction: 0.60,
        relativeX: 0.50,
        targetHeight: 230.0,
        particles: _poolManager.checkout(45, widget.primaryColor),
      ),
      RocketBurstSpec(
        startProgress: 0.36,
        durationFraction: 0.60,
        relativeX: 0.78,
        targetHeight: 180.0,
        particles: _poolManager.checkout(45, widget.primaryColor),
      ),
    ];

    _controller.forward().then((_) {
      _poolManager.recycleAll();
      widget.onComplete?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _poolManager.recycleAll();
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
            painter: CascadeFireworksPainter(
              progress: _controller.value,
              bursts: _bursts,
            ),
          );
        },
      ),
    );
  }
}

class CascadeFireworksPainter extends CustomPainter {
  final double progress;
  final List<RocketBurstSpec> bursts;
  final Paint _paint = Paint()..strokeCap = StrokeCap.round;

  CascadeFireworksPainter({
    required this.progress,
    required this.bursts,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final RocketBurstSpec burst in bursts) {
      if (progress < burst.startProgress) continue;

      final double localProgress =
          ((progress - burst.startProgress) / burst.durationFraction).clamp(0.0, 1.0);

      if (localProgress <= 0.0 || localProgress >= 1.0) continue;

      final double originX = size.width * burst.relativeX;
      final double startY = size.height * 0.85;

      // Stage 1: Fast Upward Rocket Ascent (localProgress 0.0 -> 0.25)
      if (localProgress <= 0.25) {
        final double rocketNorm = localProgress / 0.25;
        final double targetY = startY - burst.targetHeight;
        final double currentY =
            startY + (targetY - startY) * Curves.easeOutCubic.transform(rocketNorm);

        // Rocket head spark
        _paint.color = Colors.white;
        canvas.drawCircle(Offset(originX, currentY), 3.5, _paint);

        // Ascent tail trail
        for (int i = 1; i <= 5; i++) {
          final double trailY = currentY + (i * 7.0);
          _paint.color = Colors.white.withValues(alpha: (1.0 - (i / 5.0)) * 0.7);
          canvas.drawCircle(Offset(originX, trailY), 2.0 - (i * 0.3), _paint);
        }
        continue;
      }

      // Stage 2: Radial Burst Explosion at Apex (localProgress 0.25 -> 1.0)
      final double burstNorm = (localProgress - 0.25) / 0.75;
      final Offset apexOrigin = Offset(originX, startY - burst.targetHeight);

      // Physics: Gravity & Friction
      final double timeSec = burstNorm * 0.95;
      const double gravity = 220.0;
      final double friction = math.pow(0.92, timeSec * 30).toDouble();
      final double alpha = (1.0 - burstNorm).clamp(0.0, 1.0);

      for (final ReusableParticle particle in burst.particles) {
        if (!particle.active) continue;

        final double currentSpeed = particle.speed * friction;
        final double dist = currentSpeed * timeSec;

        final double dx = apexOrigin.dx + math.cos(particle.angle) * dist;
        final double dy = apexOrigin.dy +
            math.sin(particle.angle) * dist +
            (0.5 * gravity * timeSec * timeSec);

        // Flickering spark
        final double flicker =
            (math.sin(burstNorm * 22.0 + particle.flickerPhase) + 1.0) / 2.0;
        final double sparkAlpha = (alpha * (0.5 + 0.5 * flicker)).clamp(0.0, 1.0);

        _paint.color = particle.color.withValues(alpha: sparkAlpha);
        final double currentSize = math.max(0.8, particle.size * (1.0 - burstNorm * 0.5));
        canvas.drawCircle(Offset(dx, dy), currentSize, _paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CascadeFireworksPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
