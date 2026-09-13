import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../providers/water_intake_provider.dart';
import 'quick_log_water_modal.dart';

/// Dashboard Liquid Bento Card (HydrationMacroCard) - Modern pill "+ SU EKLE" button & wave progress ring
class HydrationMacroCard extends ConsumerStatefulWidget {
  const HydrationMacroCard({super.key});

  @override
  ConsumerState<HydrationMacroCard> createState() => _HydrationMacroCardState();
}

class _HydrationMacroCardState extends ConsumerState<HydrationMacroCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final waterAmount = ref.watch(waterIntakeProvider);
    final int? addedMl = ref.watch(lastAddedWaterMlProvider);
    const double targetWater = 3.0; // 3.0 L as shown in image_4.png
    final double progress = (waterAmount / targetWater).clamp(0.0, 1.0);

    final dayCycleTheme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.night;

    final Color titleColor = dayCycleTheme.textPrimary;

    final Color liquidWaveColor = dayCycleTheme.isLightPhase
        ? const Color(0xFF0284C7).withValues(alpha: 0.30)
        : const Color(0xFF00E5FF).withValues(alpha: 0.35);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 95,
          height: 95,
          child: Semantics(
            label: "Su Takibi Kartı, Mevcut: ${waterAmount.toStringAsFixed(2)} litre, Hedef: ${targetWater.toStringAsFixed(1)} litre",
            button: true,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  QuickLogWaterModal.show(context, ref);
                },
                borderRadius: BorderRadius.circular(60),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Wave filling animation background in circular gauge
                    Positioned.fill(
                      child: ClipOval(
                        child: AnimatedBuilder(
                          animation: _waveController,
                          builder: (context, child) {
                            return CustomPaint(
                              painter: _LiquidWavePainter(
                                progress: progress,
                                wavePhase: _waveController.value * 2 * math.pi,
                                liquidColor: liquidWaveColor,
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    // Circular Border Ring
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _WaterRingPainter(
                          progress: progress,
                          accentColor: const Color(0xFF00E5FF),
                        ),
                      ),
                    ),

                    // Content: Percentage & Amount
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "%${(progress * 100).toInt()}",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "${waterAmount.toStringAsFixed(2)} / ${targetWater.toStringAsFixed(1)} L",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.white70,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // Floating rising animation for water addition
                    if (addedMl != null)
                      Positioned(
                        top: 8,
                        child: TweenAnimationBuilder<double>(
                          key: ValueKey<int>(addedMl + DateTime.now().millisecond),
                          tween: Tween<double>(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 1200),
                          builder: (context, animValue, child) {
                            return Transform.translate(
                              offset: Offset(0, -28 * animValue),
                              child: Opacity(
                                opacity: (1.0 - animValue).clamp(0.0, 1.0),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: Colors.cyanAccent.withValues(alpha: 0.25),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.6), width: 0.8),
                                  ),
                                  child: Text(
                                    "+$addedMl ml",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.cyanAccent,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WaterRingPainter extends CustomPainter {
  final double progress;
  final Color accentColor;

  _WaterRingPainter({required this.progress, required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 4;

    final trackPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    final progressPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress.clamp(0.01, 1.0);

    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), startAngle, sweepAngle, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant _WaterRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.accentColor != accentColor;
  }
}

/// Custom painter rendering a smooth undulating wave filling up from bottom to top based on progress
class _LiquidWavePainter extends CustomPainter {
  final double progress;
  final double wavePhase;
  final Color liquidColor;

  _LiquidWavePainter({
    required this.progress,
    required this.wavePhase,
    required this.liquidColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || size.height <= 0 || size.width <= 0) return;

    final paint = Paint()
      ..color = liquidColor
      ..style = PaintingStyle.fill;

    final fillHeight = size.height * progress.clamp(0.0, 1.0);
    final baseHeight = size.height - fillHeight;

    final path = Path();
    path.moveTo(0, size.height);
    path.lineTo(0, baseHeight);

    const waveAmplitude = 3.0;
    for (double x = 0; x <= size.width; x += 2.0) {
      final y = baseHeight + waveAmplitude * math.sin((x / size.width * 2 * math.pi) + wavePhase);
      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _LiquidWavePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.wavePhase != wavePhase ||
        oldDelegate.liquidColor != liquidColor;
  }
}
