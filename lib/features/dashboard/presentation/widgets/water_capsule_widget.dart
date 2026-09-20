import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// A premium 3D Glassmorphism vertical Stadium Capsule water tracking widget
/// with continuous 3D liquid filling and animated wave surface visualization.
class WaterCapsuleWidget extends StatefulWidget {
  final double currentLiters;
  final double targetLiters;
  final VoidCallback onAddPressed;
  final VoidCallback onRemovePressed;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double? width;
  final double? height;

  const WaterCapsuleWidget({
    super.key,
    required this.currentLiters,
    this.targetLiters = 3.0,
    required this.onAddPressed,
    required this.onRemovePressed,
    this.onTap,
    this.onLongPress,
    this.width,
    this.height = 220.0,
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
    // Continuous liquid wave surface animation loop (3.2s per wave cycle)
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
        constraints: const BoxConstraints(minHeight: 190, minWidth: 125),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(60), // Stadium Capsule Shape
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(60),
                // 3D Glass Specular Reflection Gradient
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    Colors.white.withOpacity(0.18),
                    Colors.white.withOpacity(0.04),
                    const Color(0xFF0F172A).withOpacity(0.35),
                  ],
                  stops: const <double>[0.0, 0.45, 1.0],
                ),
                border: Border.all(
                  color: Colors.white.withOpacity(0.25),
                  width: 1.5,
                ),
                boxShadow: <BoxShadow>[
                  // Deep 3D Drop Shadow
                  BoxShadow(
                    color: Colors.black.withOpacity(0.45),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                  // Outer Ambient Neon Glow
                  BoxShadow(
                    color: cyanAccent.withOpacity(0.18),
                    blurRadius: 28,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Stack(
                children: <Widget>[
                  // 1. Animated 3D Liquid Wave Filling Surface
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

                  // 2. Top Specular Glass Shine Arc Overlay
                  Positioned(
                    top: 0,
                    left: 20,
                    right: 20,
                    child: Container(
                      height: 18,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            Colors.white.withOpacity(0.35),
                            Colors.white.withOpacity(0.0),
                          ],
                        ),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(50),
                        ),
                      ),
                    ),
                  ),

                  // 3. Capsule Controls & Data Display
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        // TOP CONTROL: 3D '+' Add Glass Button
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              widget.onAddPressed();
                            },
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: <Color>[
                                    cyanAccent.withOpacity(0.32),
                                    Colors.cyan.withOpacity(0.12),
                                  ],
                                ),
                                border: Border.all(
                                  color: cyanAccent.withOpacity(0.6),
                                  width: 1.2,
                                ),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: cyanAccent.withOpacity(0.25),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.add_rounded,
                                color: cyanAccent,
                                size: 22,
                              ),
                            ),
                          ),
                        ),

                        // CENTER DISPLAY: Water Drop + Label + Value + % Badge
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.water_drop_rounded,
                              color: cyanAccent,
                              size: 22,
                              shadows: <Shadow>[
                                Shadow(
                                  color: cyanAccent,
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "SU TAKİBİ",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white70,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                "${widget.currentLiters.toStringAsFixed(1)} / ${safeTarget.toStringAsFixed(1)} L",
                                style: GoogleFonts.jetBrainsMono(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  fontFeatures: const <ui.FontFeature>[
                                    ui.FontFeature.tabularFigures()
                                  ],
                                  shadows: <Shadow>[
                                    Shadow(
                                      color: Colors.black.withOpacity(0.6),
                                      offset: const Offset(1, 1),
                                      blurRadius: 3,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: cyanAccent.withOpacity(0.3),
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                "%$percentage",
                                style: GoogleFonts.plusJakartaSans(
                                  color: cyanAccent,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),

                        // BOTTOM CONTROL: 3D '-' Remove Glass Button
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              widget.onRemovePressed();
                            },
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: <Color>[
                                    Colors.redAccent.withOpacity(0.28),
                                    Colors.red.withOpacity(0.08),
                                  ],
                                ),
                                border: Border.all(
                                  color: Colors.redAccent.withOpacity(0.5),
                                  width: 1.2,
                                ),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: Colors.redAccent.withOpacity(0.20),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.remove_rounded,
                                color: Colors.redAccent,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// CustomPainter that renders organic animated liquid wave filling at the liquid surface.
class _WaveLiquidPainter extends CustomPainter {
  final double waveValue; // 0.0 to 1.0 from AnimationController
  final double fillRatio; // 0.0 to 1.0

  _WaveLiquidPainter({
    required this.waveValue,
    required this.fillRatio,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (fillRatio <= 0) return;

    final double width = size.width;
    final double height = size.height;
    final double fillHeight = height * fillRatio;
    final double topY = height - fillHeight;

    // Amplitude adjusts smoothly based on fill ratio
    final double amplitude = (fillRatio >= 0.98 || fillRatio <= 0.02) ? 1.0 : 4.5;
    final double phase = waveValue * 2 * math.pi;

    // Wave Path 1 (Primary Oceanic Liquid Gradient)
    final Path wavePath1 = Path();
    wavePath1.moveTo(0, height);
    wavePath1.lineTo(0, topY);

    for (double x = 0; x <= width; x += 3) {
      final double y = topY + amplitude * math.sin(phase + (x / width) * 2 * math.pi);
      wavePath1.lineTo(x, y);
    }

    wavePath1.lineTo(width, height);
    wavePath1.close();

    final Paint wavePaint1 = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, height),
        Offset(0, topY),
        <Color>[
          const Color(0xFF0369A1), // Deep oceanic blue
          const Color(0xFF0284C7), // Vibrant water cyan
          const Color(0xFF38BDF8).withOpacity(0.9), // Surface liquid glow
        ],
        <double>[0.0, 0.7, 1.0],
      );

    canvas.drawPath(wavePath1, wavePaint1);

    // Wave Path 2 (Translucent Secondary Ripple Crest)
    if (fillRatio < 0.98) {
      final Path wavePath2 = Path();
      wavePath2.moveTo(0, height);
      wavePath2.lineTo(0, topY);

      final double phase2 = phase + (math.pi / 2);
      for (double x = 0; x <= width; x += 3) {
        final double y = topY + (amplitude * 0.75) * math.cos(phase2 + (x / width) * 2 * math.pi);
        wavePath2.lineTo(x, y);
      }

      wavePath2.lineTo(width, height);
      wavePath2.close();

      final Paint wavePaint2 = Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, height),
          Offset(0, topY),
          <Color>[
            const Color(0xFF0284C7).withOpacity(0.25),
            const Color(0xFF7DD3FC).withOpacity(0.55),
          ],
        );

      canvas.drawPath(wavePath2, wavePaint2);
    }
  }

  @override
  bool shouldRepaint(covariant _WaveLiquidPainter oldDelegate) {
    return oldDelegate.waveValue != waveValue || oldDelegate.fillRatio != fillRatio;
  }
}
