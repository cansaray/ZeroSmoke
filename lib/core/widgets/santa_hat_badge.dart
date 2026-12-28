import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Crisp vector Santa hat badge designed to perch neatly on circular avatars
/// and floating buttons during the New Year 2027 Midnight Gold theme.
class SantaHatBadge extends StatelessWidget {
  final double size;
  final double rotationRadians;

  const SantaHatBadge({
    super.key,
    this.size = 28,
    this.rotationRadians = 0.28,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Transform.rotate(
        angle: rotationRadians,
        child: CustomPaint(
          size: Size(size, size * 0.85),
          painter: _SantaHatPainter(),
        ),
      ),
    );
  }
}

class _SantaHatPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Subtle drop shadow under the hat for depth on dark glass surfaces
    final Paint shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.42)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);

    // Main curved crimson hat body
    final Path bodyPath = Path()
      ..moveTo(w * 0.14, h * 0.72)
      ..quadraticBezierTo(w * 0.36, h * 0.05, w * 0.78, h * 0.22)
      ..quadraticBezierTo(w * 0.90, h * 0.30, w * 0.86, h * 0.48)
      ..quadraticBezierTo(w * 0.74, h * 0.34, w * 0.64, h * 0.44)
      ..quadraticBezierTo(w * 0.72, h * 0.58, w * 0.78, h * 0.72)
      ..close();

    canvas.drawPath(bodyPath.shift(const Offset(0, 1.5)), shadowPaint);

    final Paint bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Color(0xFFFF4D5E),
          Color(0xFFD92638),
          Color(0xFF991522),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawPath(bodyPath, bodyPaint);

    // Subtle champagne-gold highlight along the upper curve
    final Path highlightPath = Path()
      ..moveTo(w * 0.24, h * 0.56)
      ..quadraticBezierTo(w * 0.42, h * 0.18, w * 0.74, h * 0.26);

    final Paint highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, w * 0.05)
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(highlightPath, highlightPaint);

    // Plush snowy white brim (pill shape with soft off-white shading)
    final RRect brimRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.06, h * 0.65, w * 0.78, h * 0.28),
      Radius.circular(h * 0.16),
    );
    canvas.drawRRect(brimRect.shift(const Offset(0, 1.2)), shadowPaint);

    final Paint brimPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Color(0xFFFFFFFF),
          Color(0xFFE8EDF5),
        ],
      ).createShader(brimRect.outerRect);
    canvas.drawRRect(brimRect, brimPaint);

    // Fluffy white pom-pom at the tip
    final Offset pomCenter = Offset(w * 0.87, h * 0.49);
    final double pomRadius = w * 0.145;
    canvas.drawCircle(pomCenter + const Offset(0, 1.2), pomRadius, shadowPaint);

    final Paint pomPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.3, -0.3),
        colors: <Color>[
          Color(0xFFFFFFFF),
          Color(0xFFDDE5F0),
        ],
      ).createShader(Rect.fromCircle(center: pomCenter, radius: pomRadius));
    canvas.drawCircle(pomCenter, pomRadius, pomPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
