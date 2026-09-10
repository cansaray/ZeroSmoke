import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../providers/water_intake_provider.dart';
import 'quick_log_water_modal.dart';

/// Dashboard Liquid Bento Card (HydrationMacroCard)
/// Displays liquid wave animation filling from bottom to top based on current water progress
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
    const double targetWater = kTargetWaterLiters;
    final double progress = (waterAmount / targetWater).clamp(0.0, 1.0);

    final dayCycleTheme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.night;

    final Color cardBg = dayCycleTheme.glassCardColor;
    final Color borderColor = dayCycleTheme.glassBorderColor;
    final Color titleColor = dayCycleTheme.textPrimary;
    final Color accentBlue = dayCycleTheme.accentText;

    final Color liquidWaveColor = dayCycleTheme.isLightPhase
        ? const Color(0xFF0284C7).withValues(alpha: 0.18)
        : const Color(0xFF00E5FF).withValues(alpha: 0.22);

    return Semantics(
      label: "Su Takibi Macro Kartı, Mevcut: ${waterAmount.toStringAsFixed(2)} litredir, Hedef: ${targetWater.toStringAsFixed(1)} litre",
      button: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                QuickLogWaterModal.show(context, ref);
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderColor, width: 0.8),
                ),
                child: Stack(
                  children: [
                    // Liquid Wave Filling Animation Background
                    Positioned.fill(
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

                    // Card Foreground Content
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      child: Row(
                        children: [
                          // Left Icon Container
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: accentBlue.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.water_drop_rounded,
                              color: accentBlue,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Center Values: "1.25 / 3.0 L" in large tabular font
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "SU TAKİBİ",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                    color: accentBlue,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    "${waterAmount.toStringAsFixed(2)} / ${targetWater.toStringAsFixed(1)} L",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: titleColor,
                                      fontFeatures: const <FontFeature>[
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),

                          // Right Percentage Badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: accentBlue.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: accentBlue.withValues(alpha: 0.35),
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              "%${(progress * 100).toInt()}",
                              style: GoogleFonts.jetBrainsMono(
                                color: accentBlue,
                                fontWeight: FontWeight.w900,
                                fontSize: 10,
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
      ),
    );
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
