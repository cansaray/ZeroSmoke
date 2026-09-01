import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/breathing_provider.dart';

class BreathingExerciseOverlay extends ConsumerWidget {
  const BreathingExerciseOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final breathingState = ref.watch(breathingProvider);
    if (breathingState.phase == BreathingPhase.idle) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.85),
      body: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                breathingState.phase == BreathingPhase.inhale ? "NEFES AL" : "NEFES VER",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 40),
              
              // Gelişim Önerisi 2: Performans Optimizasyonu (RepaintBoundary)
              RepaintBoundary(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(
                    begin: breathingState.phase == BreathingPhase.inhale ? 0.6 : 1.0,
                    end: breathingState.phase == BreathingPhase.inhale ? 1.0 : 0.6,
                  ),
                  duration: const Duration(seconds: 5),
                  builder: (context, scale, child) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // Gelişim Önerisi 3: Tasarım Tutarlılığı (CustomPainter)
                        CustomPaint(
                          size: Size(200 * scale, 200 * scale),
                          painter: BreathingCirclePainter(
                            color: breathingState.phase == BreathingPhase.inhale 
                              ? Colors.lightBlueAccent 
                              : Colors.redAccent,
                          ),
                        ),
                        Text(
                          "${breathingState.remainingSeconds}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              
              const SizedBox(height: 40),
              Text(
                "Döngü: ${breathingState.currentCycle} / ${breathingState.totalCycles}",
                style: const TextStyle(color: Colors.white70, fontSize: 18),
              ),
              const SizedBox(height: 60),
              TextButton(
                onPressed: () => ref.read(breathingProvider.notifier).stopExercise(),
                child: const Text("Egzersizi Bitir", style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ),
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
        colors: [color.withOpacity(0.8), color.withOpacity(0.2), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);

    canvas.drawCircle(Offset(size.width / 2, size.height / 2), size.width / 2, paint);
    
    // Cam efekti konturu
    final Paint borderPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), size.width / 2, borderPaint);
  }

  @override
  bool shouldRepaint(covariant BreathingCirclePainter oldDelegate) => oldDelegate.color != color;
}
