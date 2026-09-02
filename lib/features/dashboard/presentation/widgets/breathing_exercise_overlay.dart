import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/breathing_provider.dart';

/// Glassmorphic breathing exercise overlay screen
class BreathingExerciseOverlay extends ConsumerWidget {
  const BreathingExerciseOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final breathingState = ref.watch(breathingProvider);
    if (breathingState.phase == BreathingPhase.idle) return const SizedBox.shrink();

    final bool isInhale = breathingState.phase == BreathingPhase.inhale;
    final Color phaseColor = isInhale ? Colors.lightBlueAccent : Colors.redAccent;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Glassmorphism Overlay Filter
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: Container(
                color: Colors.black.withOpacity(0.30),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Top spacing to clear Z-Index 1 dynamic slogan
                    const SizedBox(height: 52),

                    Text(
                      isInhale ? "NEFES AL" : "NEFES VER",
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4,
                        shadows: [
                          Shadow(
                            color: phaseColor.withOpacity(0.6),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    
                    // Pulsing Breathing Circle
                    RepaintBoundary(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                          begin: isInhale ? 0.6 : 1.0,
                          end: isInhale ? 1.0 : 0.6,
                        ),
                        duration: const Duration(seconds: 5),
                        builder: (context, scale, child) {
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              CustomPaint(
                                size: Size(220 * scale, 220 * scale),
                                painter: BreathingCirclePainter(
                                  color: phaseColor,
                                ),
                              ),
                              Text(
                                "${breathingState.remainingSeconds}",
                                style: GoogleFonts.jetBrainsMono(
                                  color: Colors.white,
                                  fontSize: 52,
                                  fontWeight: FontWeight.w900,
                                  shadows: [
                                    Shadow(
                                      color: phaseColor.withOpacity(0.8),
                                      blurRadius: 16,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    
                    const SizedBox(height: 48),

                    // Cycle Indicator Pill
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.20),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            "Döngü: ${breathingState.currentCycle} / ${breathingState.totalCycles}",
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 48),

                    // Exit Action Button
                    TextButton.icon(
                      onPressed: () => ref.read(breathingProvider.notifier).stopExercise(),
                      icon: const Icon(Icons.close_rounded, color: Colors.redAccent, size: 20),
                      label: Text(
                        "Egzersizi Bitir",
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.redAccent,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        backgroundColor: Colors.redAccent.withOpacity(0.12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(color: Colors.redAccent.withOpacity(0.3), width: 0.8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BreathingCirclePainter extends CustomPainter {
  final Color color;
  BreathingCirclePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..shader = RadialGradient(
        colors: [color.withOpacity(0.85), color.withOpacity(0.25), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);

    canvas.drawCircle(Offset(size.width / 2, size.height / 2), size.width / 2, paint);
    
    // Glass effect border
    final Paint borderPaint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), size.width / 2, borderPaint);
  }

  @override
  bool shouldRepaint(covariant BreathingCirclePainter oldDelegate) => oldDelegate.color != color;
}
