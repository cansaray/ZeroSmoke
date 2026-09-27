import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// A responsive 3D Glassmorphism Stadium Capsule water tracking widget
/// with percentage text above, center droplet icon, and liters text below inside capsule.
class WaterCapsuleWidget extends StatefulWidget {
  final double currentLiters;
  final double targetLiters;
  final VoidCallback? onAddPressed;
  final VoidCallback? onRemovePressed;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double? width;
  final double? height;

  const WaterCapsuleWidget({
    super.key,
    required this.currentLiters,
    this.targetLiters = 3.0,
    this.onAddPressed,
    this.onRemovePressed,
    this.onTap,
    this.onLongPress,
    this.width,
    this.height,
  });

  @override
  State<WaterCapsuleWidget> createState() => _WaterCapsuleWidgetState();
}

class _WaterCapsuleWidgetState extends State<WaterCapsuleWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double safeTarget = widget.targetLiters > 0 ? widget.targetLiters : 3.0;
    final double fillRatio = (widget.currentLiters / safeTarget).clamp(0.0, 1.0);
    final int percentage = (fillRatio * 100).round();

    const Color cyanAccent = Color(0xFF00E5FF);

    return GestureDetector(
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Colors.white.withOpacity(0.12),
              Colors.white.withOpacity(0.02),
              const Color(0xFF0F172A).withOpacity(0.35),
            ],
          ),
          border: Border.all(
            color: Colors.white.withOpacity(0.25),
            width: 1.5,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: cyanAccent.withOpacity(0.12),
              blurRadius: 20,
              spreadRadius: 1,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(40),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              // Animated Liquid Fill
              if (fillRatio > 0)
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _waveController,
                    builder: (BuildContext context, Widget? child) {
                      return CustomPaint(
                        painter: _WaveLiquidPainter(
                          waveValue: _waveController.value,
                          fillRatio: fillRatio,
                        ),
                      );
                    },
                  ),
                ),

              // Glass Shine Arc Overlay
              Positioned(
                top: 0,
                left: 12,
                right: 12,
                child: Container(
                  height: 14,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Colors.white.withOpacity(0.3),
                        Colors.white.withOpacity(0.0),
                      ],
                    ),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(30),
                    ),
                  ),
                ),
              ),

              // Center Display inside Capsule: Percentage Above, Droplet Center, Liters Below
              Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Percentage Text Above Droplet Icon
                        Text(
                          "%$percentage",
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.8),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),

                        // Center Droplet Icon
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: cyanAccent.withOpacity(0.25),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: cyanAccent.withOpacity(0.35),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.water_drop_rounded,
                            color: cyanAccent,
                            size: 20,
                          ),
                        ),
                        const SizedBox(height: 4),

                        // Liters Display Below Droplet Icon
                        Text(
                          "${widget.currentLiters.toStringAsFixed(1)} / ${safeTarget.toStringAsFixed(1)} L",
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.8),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// CustomPainter that renders 3D double sine-wave liquid surface filling
class _WaveLiquidPainter extends CustomPainter {
  final double waveValue;
  final double fillRatio;

  _WaveLiquidPainter({
    required this.waveValue,
    required this.fillRatio,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double width = size.width;
    final double height = size.height;

    final double liquidTopY = height * (1.0 - fillRatio);
    final double waveAmplitude = math.min(6.0, height * 0.03);

    // Front Wave Gradient
    final Paint frontWavePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          const Color(0xFF00E5FF).withOpacity(0.85),
          const Color(0xFF0284C7).withOpacity(0.95),
          const Color(0xFF0F172A),
        ],
        stops: const <double>[0.0, 0.45, 1.0],
      ).createShader(Rect.fromLTWH(0, liquidTopY - waveAmplitude, width, height));

    // Back Wave Path
    final Path backPath = Path();
    backPath.moveTo(0, height);
    backPath.lineTo(0, liquidTopY);

    for (double x = 0; x <= width; x += 2) {
      final double y = liquidTopY +
          math.sin((x / width * 2 * math.pi) + (waveValue * 2 * math.pi) + math.pi) *
              (waveAmplitude * 0.65);
      backPath.lineTo(x, y);
    }

    backPath.lineTo(width, height);
    backPath.close();

    final Paint backWavePaint = Paint()
      ..color = const Color(0xFF38BDF8).withOpacity(0.40);

    canvas.drawPath(backPath, backWavePaint);

    // Front Wave Path
    final Path frontPath = Path();
    frontPath.moveTo(0, height);
    frontPath.lineTo(0, liquidTopY);

    for (double x = 0; x <= width; x += 2) {
      final double y = liquidTopY +
          math.sin((x / width * 2 * math.pi) - (waveValue * 2 * math.pi)) *
              waveAmplitude;
      frontPath.lineTo(x, y);
    }

    frontPath.lineTo(width, height);
    frontPath.close();

    canvas.drawPath(frontPath, frontWavePaint);
  }

  @override
  bool shouldRepaint(covariant _WaveLiquidPainter oldDelegate) {
    return oldDelegate.waveValue != waveValue || oldDelegate.fillRatio != fillRatio;
  }
}
