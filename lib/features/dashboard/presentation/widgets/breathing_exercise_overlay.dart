import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/localization/dynamic_translations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/smoke_free_color_engine.dart';
import '../providers/breathing_provider.dart';
import '../providers/stats_provider.dart';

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
  List<String> _userMotivations = <String>[];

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

    unawaited(_loadUserMotivations());
  }

  Future<void> _loadUserMotivations() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? saved = prefs.getString('user_main_motivation');
    if (saved != null && saved.trim().isNotEmpty && mounted) {
      setState(() {
        _userMotivations = saved
            .split(',')
            .map((String e) => e.trim())
            .where((String e) => e.isNotEmpty)
            .toList();
      });
    }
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
        _hapticTimer = Timer.periodic(const Duration(milliseconds: 600), (_) {
          HapticFeedback.lightImpact();
        });
        break;

      case BreathingPhase.hold:
        _breathController.value = 1.0;
        _holdVibrateController.repeat(reverse: true);
        HapticFeedback.selectionClick();
        break;

      case BreathingPhase.exhale:
        _holdVibrateController.stop();
        _breathController.reverse(from: 1.0);
        HapticFeedback.lightImpact();
        break;

      case BreathingPhase.idle:
        _holdVibrateController.stop();
        _breathController.reset();
        break;
    }
  }

  String _getPhaseTitle(BreathingPhase phase, String langCode) {
    switch (phase) {
      case BreathingPhase.inhale:
        return DynamicTranslations.get(langCode, 'breath_inhale');
      case BreathingPhase.hold:
        return DynamicTranslations.get(langCode, 'breath_hold');
      case BreathingPhase.exhale:
        return DynamicTranslations.get(langCode, 'breath_exhale');
      case BreathingPhase.idle:
        return "";
    }
  }



  @override
  Widget build(BuildContext context) {
    final breathingState = ref.watch(breathingProvider);
    final statsAsync = ref.watch(quitStatsProvider);
    
    final Color dynamicTimerColor = statsAsync.value != null
        ? SmokeFreeColorEngine.getColorForDuration(statsAsync.value!.duration)
        : const Color(0xFF00E5FF);

    if (breathingState.phase == BreathingPhase.idle) {
      return const SizedBox.shrink();
    }

    if (_currentPhase != breathingState.phase) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _onPhaseChanged(breathingState.phase);
        }
      });
    }

    final String langCode = ref.watch(localeProvider).languageCode;
    final String phaseTitle = _getPhaseTitle(breathingState.phase, langCode);
    final Color phaseColor = dynamicTimerColor;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            // Ambient Calming Glow (Top Right) isolated in RepaintBoundary
            Positioned(
              top: -60,
              right: -60,
              child: RepaintBoundary(
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
                  child: Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: dynamicTimerColor.withValues(alpha: 0.18),
                    ),
                  ),
                ),
              ),
            ),

            // Ambient Calming Glow (Bottom Left) isolated in RepaintBoundary
            Positioned(
              bottom: -60,
              left: -60,
              child: RepaintBoundary(
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
                  child: Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: dynamicTimerColor.withValues(alpha: 0.15),
                    ),
                  ),
                ),
              ),
            ),

            // Top-Right Close Button
            Positioned(
              top: 12,
              right: 16,
              child: IconButton(
                icon: const Icon(Icons.close_rounded, size: 24),
                color: Colors.white70,
                tooltip: DynamicTranslations.get(langCode, 'breath_end_exercise'),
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

                    // Phase Title Header ("NEFES AL", "TUT", "VER")
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        phaseTitle,
                        key: ValueKey<String>(phaseTitle),
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 4.0,
                          shadows: <Shadow>[
                            Shadow(
                              color: phaseColor.withValues(alpha: 0.85),
                              blurRadius: 22,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 48),

                    // Breathing Circle Core & Dynamic Radial Tracker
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
                                      color: phaseColor.withValues(alpha: 0.35 * scaleFactor),
                                      blurRadius: 60 * scaleFactor,
                                      spreadRadius: 20 * scaleFactor,
                                    ),
                                    BoxShadow(
                                      color: dynamicTimerColor.withValues(alpha: 0.18 * scaleFactor),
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
                                  progressColor: phaseColor,
                                  trackColor: Colors.white.withValues(alpha: 0.10),
                                ),
                              ),

                              // Inner Circle Core
                              Container(
                                width: 236 * scaleFactor,
                                height: 236 * scaleFactor,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF0F1115),
                                  border: Border.all(
                                    color: phaseColor.withValues(alpha: 0.40 + (0.15 * scaleFactor)),
                                    width: 1.5,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    "${breathingState.remainingSeconds}",
                                    style: GoogleFonts.jetBrainsMono(
                                      color: Colors.white,
                                      fontSize: 54,
                                      fontWeight: FontWeight.bold,
                                      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                                      shadows: <Shadow>[
                                        Shadow(
                                          color: phaseColor.withValues(alpha: 0.90),
                                          blurRadius: 22,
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

                    // Cycle Dot Indicators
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
                                ? phaseColor
                                : Colors.white24,
                            boxShadow: isActive
                                ? <BoxShadow>[
                                    BoxShadow(
                                      color: phaseColor.withValues(alpha: 0.80),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    ),
                                  ]
                                : null,
                          ),
                        );
                      }),
                    ),

                    const SizedBox(height: 28),

                    // Personal Motivation Reminder Card (from Onboarding / Settings)
                    if (_userMotivations.isNotEmpty) ...<Widget>[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: phaseColor.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: phaseColor.withValues(alpha: 0.32),
                          ),
                        ),
                        child: Column(
                          children: <Widget>[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Icon(Icons.local_fire_department_rounded, size: 15, color: phaseColor),
                                const SizedBox(width: 6),
                                Text(
                                  langCode == 'tr'
                                      ? 'UNUTMA, BUNUN İÇİN BAŞLADIN'
                                      : 'REMEMBER WHY YOU STARTED',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: phaseColor,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: _userMotivations.map((String reason) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.16),
                                    ),
                                  ),
                                  child: Text(
                                    reason,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                    ] else
                      const SizedBox(height: 20),

                    // Glassmorphism Pill "Egzersizi Bitir" Button
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        ref.read(breathingProvider.notifier).stopExercise();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: phaseColor.withValues(alpha: 0.35),
                            width: 1.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: phaseColor.withValues(alpha: 0.12),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Text(
                          DynamicTranslations.get(langCode, 'breath_end_exercise'),
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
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
    );
  }
}
