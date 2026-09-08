import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../providers/breathing_provider.dart';

/// Millisecond-precise radial progress painter along the breathing sphere
class RadialProgressPainter extends CustomPainter {
  final double progress;
  final Color progressColor;
  final Color trackColor;
  final double strokeWidth;

  RadialProgressPainter({
    required this.progress,
    required this.progressColor,
    required this.trackColor,
    this.strokeWidth = 3.5,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (size.width - strokeWidth) / 2;

    // Background track ring
    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0.0) {
      // Smooth progress arc filling starting from top (-pi / 2)
      final Paint progressPaint = Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final double sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant RadialProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.trackColor != trackColor;
  }
}

/// Full-screen focus mode breathing exercise overlay screen
class BreathingExerciseOverlay extends ConsumerStatefulWidget {
  const BreathingExerciseOverlay({super.key});

  @override
  ConsumerState<BreathingExerciseOverlay> createState() => _BreathingExerciseOverlayState();
}

class _BreathingExerciseOverlayState extends ConsumerState<BreathingExerciseOverlay>
    with TickerProviderStateMixin {
  late AnimationController _breathController;
  late AnimationController _holdVibrateController;
  Timer? _hapticTimer;
  BreathingPhase? _currentPhase;

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _holdVibrateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void dispose() {
    _hapticTimer?.cancel();
    _breathController.dispose();
    _holdVibrateController.dispose();
    super.dispose();
  }

  void _onPhaseChanged(BreathingPhase phase) {
    if (_currentPhase == phase) return;
    _currentPhase = phase;

    _hapticTimer?.cancel();

    switch (phase) {
      case BreathingPhase.inhale:
        _holdVibrateController.stop();
        _breathController.forward(from: 0.0);
        // Haptic Guidance: Gradual micro-vibrations during inhalation
        _hapticTimer = Timer.periodic(const Duration(milliseconds: 600), (_) {
          HapticFeedback.lightImpact();
        });
        break;

      case BreathingPhase.hold:
        _breathController.value = 1.0;
        _holdVibrateController.repeat(reverse: true);
        // Haptic Guidance: Gentle selection click at hold onset
        HapticFeedback.selectionClick();
        break;

      case BreathingPhase.exhale:
        _holdVibrateController.stop();
        _breathController.reverse(from: 1.0);
        // Haptic Guidance: Single relaxing light pulse during exhalation
        HapticFeedback.lightImpact();
        break;

      case BreathingPhase.idle:
        _holdVibrateController.stop();
        _breathController.reset();
        break;
    }
  }

  String _getPhaseTitle(BreathingPhase phase) {
    switch (phase) {
      case BreathingPhase.inhale:
        return "NEFES AL";
      case BreathingPhase.hold:
        return "NEFESİ TUT";
      case BreathingPhase.exhale:
        return "NEFES VER";
      case BreathingPhase.idle:
        return "";
    }
  }

  @override
  Widget build(BuildContext context) {
    final breathingState = ref.watch(breathingProvider);

    if (breathingState.phase == BreathingPhase.idle) {
      return const SizedBox.shrink();
    }

    // Trigger phase state transitions
    if (_currentPhase != breathingState.phase) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _onPhaseChanged(breathingState.phase);
        }
      });
    }

    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;

    // Circadian Rhythm Breath Aura light color:
    // Daytime -> theme.accentColor
    // Evening / Night -> theme.horizonColor
    final Color auraColor = dayCycleTheme.isLightPhase
        ? dayCycleTheme.accentColor
        : dayCycleTheme.horizonColor;

    final String phaseTitle = _getPhaseTitle(breathingState.phase);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            dayCycleTheme.topSkyColor,
            dayCycleTheme.horizonColor,
          ],
        ),
      ),
      child: Container(
        color: Colors.black.withValues(alpha: 0.45), // 45% black darkening layer
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Stack(
              children: <Widget>[
                // Elegant Top-Right "X" (Close) Icon
                Positioned(
                  top: 12,
                  right: 16,
                  child: IconButton(
                    icon: const Icon(Icons.close_rounded, size: 24),
                    color: dayCycleTheme.textSecondary.withValues(alpha: 0.70),
                    tooltip: "Egzersizi Bitir",
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      ref.read(breathingProvider.notifier).stopExercise();
                    },
                  ),
                ),

                // Main Content Column
                Center(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const SizedBox(height: 24),

                        // Phase Title Header
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Text(
                            phaseTitle,
                            key: ValueKey<String>(phaseTitle),
                            style: GoogleFonts.plusJakartaSans(
                              color: dayCycleTheme.textPrimary,
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 4.0,
                              shadows: <Shadow>[
                                Shadow(
                                  color: auraColor.withValues(alpha: 0.85),
                                  blurRadius: 20,
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 48),

                        // Circadian Rhythm Breath Aura & Dynamic Radial Tracker
                        RepaintBoundary(
                          child: AnimatedBuilder(
                            animation: Listenable.merge(<Listenable>[
                              _breathController,
                              _holdVibrateController,
                            ]),
                            builder: (BuildContext context, Widget? child) {
                              double scaleFactor = 0.65 + (0.35 * _breathController.value);

                              if (breathingState.phase == BreathingPhase.hold) {
                                scaleFactor += 0.02 * math.sin(_holdVibrateController.value * 2 * math.pi);
                              }

                              return Stack(
                                alignment: Alignment.center,
                                children: <Widget>[
                                  // Outer Ambient Aura Glow Layer
                                  Container(
                                    width: 260 * scaleFactor,
                                    height: 260 * scaleFactor,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: <BoxShadow>[
                                        BoxShadow(
                                          color: auraColor.withValues(alpha: 0.35 * scaleFactor),
                                          blurRadius: 60 * scaleFactor,
                                          spreadRadius: 20 * scaleFactor,
                                        ),
                                        BoxShadow(
                                          color: auraColor.withValues(alpha: 0.20 * scaleFactor),
                                          blurRadius: 90 * scaleFactor,
                                          spreadRadius: 40 * scaleFactor,
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Dynamic Radial Tracker Arc
                                  CustomPaint(
                                    size: Size(250 * scaleFactor, 250 * scaleFactor),
                                    painter: RadialProgressPainter(
                                      progress: _breathController.value,
                                      progressColor: dayCycleTheme.accentColor,
                                      trackColor: Colors.white.withValues(alpha: 0.10),
                                    ),
                                  ),

                                  // Inner Organic Gradient Sphere Core
                                  Container(
                                    width: 236 * scaleFactor,
                                    height: 236 * scaleFactor,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.25 + (0.15 * scaleFactor)),
                                        width: 1.5,
                                      ),
                                      gradient: RadialGradient(
                                        colors: <Color>[
                                          auraColor.withValues(alpha: 0.85),
                                          auraColor.withValues(alpha: 0.35),
                                          auraColor.withValues(alpha: 0.08),
                                        ],
                                        stops: const <double>[0.30, 0.70, 1.0],
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        "${breathingState.remainingSeconds}",
                                        style: GoogleFonts.jetBrainsMono(
                                          color: dayCycleTheme.textPrimary,
                                          fontSize: 54,
                                          fontWeight: FontWeight.w900,
                                          shadows: <Shadow>[
                                            Shadow(
                                              color: auraColor.withValues(alpha: 0.90),
                                              blurRadius: 20,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 52),

                        // Minimalist Cycle Dot Indicators
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(breathingState.totalCycles, (int index) {
                            final int cycleNumber = index + 1;
                            final bool isCompleted = cycleNumber < breathingState.currentCycle;
                            final bool isActive = cycleNumber == breathingState.currentCycle;

                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              margin: const EdgeInsets.symmetric(horizontal: 5),
                              width: isActive ? 10 : 8,
                              height: isActive ? 10 : 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isCompleted || isActive
                                    ? dayCycleTheme.accentColor
                                    : dayCycleTheme.textSecondary.withValues(alpha: 0.25),
                                boxShadow: isActive
                                    ? <BoxShadow>[
                                        BoxShadow(
                                          color: dayCycleTheme.accentColor.withValues(alpha: 0.80),
                                          blurRadius: 8,
                                          spreadRadius: 2,
                                        ),
                                      ]
                                    : null,
                              ),
                            );
                          }),
                        ),

                        const SizedBox(height: 48),

                        // Minimalist Bottom Exit Text Button
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            ref.read(breathingProvider.notifier).stopExercise();
                          },
                          child: Text(
                            "Egzersizi Bitir",
                            style: GoogleFonts.plusJakartaSans(
                              color: dayCycleTheme.textSecondary.withValues(alpha: 0.70),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
