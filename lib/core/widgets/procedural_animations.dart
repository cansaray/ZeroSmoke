import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

class ParticleBurst extends StatefulWidget {
  final Widget child;
  final bool trigger;
  final Color? color;

  const ParticleBurst({
    super.key,
    required this.child,
    this.trigger = false,
    this.color,
  });

  @override
  State<ParticleBurst> createState() => _ParticleBurstState();
}

class _ParticleBurstState extends State<ParticleBurst> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Particle> _particles = <Particle>[];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _controller.addListener(() {
      if (mounted) setState(() {});
    });

    _controller.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        _particles.clear();
      }
    });
  }

  @override
  void didUpdateWidget(ParticleBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger && !oldWidget.trigger) {
      _burst();
    }
  }

  void _burst() {
    _particles.clear();
    final Color color = widget.color ?? Colors.greenAccent;
    for (int i = 0; i < 20; i++) {
      _particles.add(Particle(
        angle: _random.nextDouble() * 2 * math.pi,
        distance: _random.nextDouble() * 100 + 50,
        size: _random.nextDouble() * 4 + 2,
        color: color.withValues(alpha: _random.nextDouble() * 0.5 + 0.5),
      ));
    }
    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ParticlePainter(
        particles: _particles,
        progress: _controller.value,
      ),
      child: widget.child,
    );
  }
}

class Particle {
  final double angle;
  final double distance;
  final double size;
  final Color color;

  Particle({
    required this.angle,
    required this.distance,
    required this.size,
    required this.color,
  });
}

class _ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double progress;
  final Paint _paint = Paint();

  _ParticlePainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0 || progress == 1) return;

    final Offset center = Offset(size.width / 2, size.height / 2);

    for (final Particle particle in particles) {
      final double currentDistance = particle.distance * progress;
      final double opacity = (1.0 - progress).clamp(0.0, 1.0);
      
      final double x = center.dx + math.cos(particle.angle) * currentDistance;
      final double y = center.dy + math.sin(particle.angle) * currentDistance;

      _paint.color = particle.color.withValues(alpha: opacity);
      _paint.maskFilter = MaskFilter.blur(BlurStyle.normal, 2.0 * progress);
      
      canvas.drawCircle(Offset(x, y), particle.size * (1 - progress * 0.5), _paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter oldDelegate) => oldDelegate.progress != progress;
}

class SuccessCheckmark extends StatefulWidget {
  final Color color;
  final double size;

  const SuccessCheckmark({
    super.key,
    this.color = Colors.greenAccent,
    this.size = 24,
  });

  @override
  State<SuccessCheckmark> createState() => _SuccessCheckmarkState();
}

class _SuccessCheckmarkState extends State<SuccessCheckmark> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (BuildContext context, Widget? child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _CheckmarkPainter(
            progress: _animation.value,
            color: widget.color,
          ),
        );
      },
    );
  }
}

class _CheckmarkPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Paint _paint = Paint();

  _CheckmarkPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    _paint
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Path path = Path();
    path.moveTo(size.width * 0.2, size.height * 0.5);
    path.lineTo(size.width * 0.45, size.height * 0.75);
    path.lineTo(size.width * 0.8, size.height * 0.3);

    final PathMetric pathMetrics = path.computeMetrics().first;
    final Path extractPath = pathMetrics.extractPath(0, pathMetrics.length * progress);

    canvas.drawPath(extractPath, _paint);
  }

  @override
  bool shouldRepaint(_CheckmarkPainter oldDelegate) => oldDelegate.progress != progress;
}
