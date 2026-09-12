import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:zero_smoke/core/services/auth_cleanup_service.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/celebration_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/ticker_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/celebration_overlay.dart';
import 'package:zero_smoke/core/theme/day_cycle_theme.dart';
import 'package:zero_smoke/core/theme/day_cycle_controller.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';

import 'package:zero_smoke/features/dashboard/presentation/widgets/full_precision_ticker_dialog.dart';

class PrecisionTicker extends ConsumerStatefulWidget {
  final DateTime startDate;
  final int totalVolumeSeconds;

  const PrecisionTicker({
    super.key, 
    required this.startDate,
    this.totalVolumeSeconds = 0,
  });

  @override
  ConsumerState<PrecisionTicker> createState() => _PrecisionTickerState();
}

class _PrecisionTickerState extends ConsumerState<PrecisionTicker>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  int _prevSeconds = -1;
  bool _isVisible = true;

  StreamSubscription? _gyroscopeSubscription;
  double _gyroX = 0.0;
  double _gyroY = 0.0;

  final List<_TickerParticle> _particles = <_TickerParticle>[];
  late final AnimationController _particleController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..addListener(_onParticleTick);

    if (_isVisible) {
      _particleController.repeat();
      _startGyroscope();
    }
  }

  DateTime _lastGyroTime = DateTime.fromMillisecondsSinceEpoch(0);

  void _startGyroscope() {
    _gyroscopeSubscription?.cancel();
    _gyroscopeSubscription = gyroscopeEventStream(samplingPeriod: SensorInterval.uiInterval).listen(
      (GyroscopeEvent event) {
        if (!mounted || !_isVisible) return;
        final DateTime now = DateTime.now();
        if (now.difference(_lastGyroTime).inMilliseconds < 33) return; // Throttled to ~30 FPS
        _lastGyroTime = now;
        _gyroX = (_gyroX + event.y * 1.5).clamp(-8.0, 8.0);
        _gyroY = (_gyroY + event.x * 1.5).clamp(-8.0, 8.0);
      },
      onError: (Object error) {
        debugPrint("Gyroscope sensor stream error handled: $error");
      },
      cancelOnError: false,
    );
    AuthCleanupService.registerSensorSubscription(_gyroscopeSubscription!);
  }

  void _stopGyroscope() {
    _gyroscopeSubscription?.cancel();
    _gyroscopeSubscription = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _stopGyroscope();
      if (_particleController.isAnimating) {
        _particleController.stop();
      }
    } else if (state == AppLifecycleState.resumed && _isVisible) {
      _startGyroscope();
      if (!_particleController.isAnimating) {
        _particleController.repeat();
      }
    }
  }

  void _onParticleTick() {
    if (!mounted || !_isVisible) return;
    setState(() {
      for (final particle in _particles) {
        particle.update();
      }
      _particles.removeWhere((p) => p.life <= 0);
      if (_particles.length < 15 && math.Random().nextDouble() < 0.3) {
        _particles.add(_TickerParticle());
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopGyroscope();
    _particleController.dispose();
    super.dispose();
  }

  void _checkSecondTick(int currentSeconds) {
    if (_prevSeconds != -1 && currentSeconds != _prevSeconds) {
      _triggerTickVibration();
    }
    _prevSeconds = currentSeconds;
  }

  void _triggerTickVibration() {
    if (!_isVisible) return;
    try {
      HapticFeedback.selectionClick();
    } catch (_) {}
  }

  ({String mainHeader, String subLine}) _calculateCounterText(DateTime start) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final Duration diff = DateTime.now().difference(start);
    final int totalSeconds = diff.inSeconds;
    final int totalDays = diff.inDays;
    final int h = diff.inHours % 24;
    final int m = diff.inMinutes % 60;
    final int s = diff.inSeconds % 60;

    if (totalSeconds < 60) {
      return (
        mainHeader: "$totalSeconds SN",
        subLine: "${totalSeconds}sn",
      );
    } else if (totalSeconds < 3600) {
      return (
        mainHeader: "$m DK",
        subLine: "${m}d ${s}sn",
      );
    } else if (totalDays < 7) {
      return (
        mainHeader: "$totalDays ${l10n.days.toUpperCase()}",
        subLine: "${h}s ${m}d ${s}sn",
      );
    } else if (totalDays < 30) {
      final int weeks = totalDays ~/ 7;
      final int days = totalDays % 7;
      return (
        mainHeader: "$weeks ${l10n.weeks.toUpperCase()}",
        subLine: "$days ${l10n.days} • ${h}s ${m}d",
      );
    } else if (totalDays < 365) {
      final int months = totalDays ~/ 30;
      final int remainingDays = totalDays % 30;
      final int weeks = remainingDays ~/ 7;
      final int days = remainingDays % 7;
      return (
        mainHeader: "$months ${l10n.months.toUpperCase()}",
        subLine: "$weeks ${l10n.weeks} • $days ${l10n.days} • ${h}s",
      );
    } else {
      final int years = totalDays ~/ 365;
      final int remainingDays = totalDays % 365;
      final int months = remainingDays ~/ 30;
      final int days = remainingDays % 30;
      return (
        mainHeader: "$years ${l10n.years.toUpperCase()}",
        subLine: "$months ${l10n.months} • $days ${l10n.days}",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final TickerState tickerState = ref.watch(precisionTickerNotifierProvider(widget.startDate));
    _checkSecondTick(tickerState.seconds);

    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
    final bool isLight = dayCycleTheme.isLightPhase;

    final counterText = _calculateCounterText(widget.startDate);

    return VisibilityDetector(
      key: const ValueKey<String>('precision_ticker_visibility'),
      onVisibilityChanged: (VisibilityInfo info) {
        final bool visible = info.visibleFraction > 0;
        if (_isVisible != visible) {
          setState(() => _isVisible = visible);
          if (_isVisible) {
            _particleController.repeat();
            _startGyroscope();
          } else {
            _particleController.stop();
            _stopGyroscope();
          }
        }
      },
      child: CelebrationOverlay(
        controller: ref.watch(celebrationProvider).controller,
        child: RepaintBoundary(
          child: SizedBox(
            width: 120,
            height: 120,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  FullPrecisionTickerDialog.show(context, widget.startDate);
                },
                borderRadius: BorderRadius.circular(60),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Circular glowing neon progress ring in background
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _TickerRingPainter(
                          accentColor: const Color(0xFFFF007F), // Neon pink ring for smoke-free time
                          progress: 0.88,
                        ),
                      ),
                    ),
                    // Center Content: Main Header & Subline
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              counterText.mainHeader,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: isLight ? const Color(0xFF0F172A) : Colors.white,
                                letterSpacing: -0.5,
                                fontFeatures: const [FontFeature.tabularFigures()],
                                shadows: <Shadow>[
                                  Shadow(
                                    color: const Color(0xFFFF007F).withValues(alpha: 0.5),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              counterText.subLine,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.white70,
                                fontFeatures: const [FontFeature.tabularFigures()],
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

class _TickerRingPainter extends CustomPainter {
  final Color accentColor;
  final double progress;

  _TickerRingPainter({required this.accentColor, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 12;

    final trackPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    final glowPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 8.0);

    final progressPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress.clamp(0.05, 1.0);

    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), startAngle, sweepAngle, false, glowPaint);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), startAngle, sweepAngle, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant _TickerRingPainter oldDelegate) {
    return oldDelegate.accentColor != accentColor || oldDelegate.progress != progress;
  }
}

class _TickerParticle {
  double x = 0, y = 0;
  double vx = (math.Random().nextDouble() - 0.5) * 2;
  double vy = (math.Random().nextDouble() - 0.5) * 2;
  double life = 1.0;
  
  void update() {
    x += vx;
    y += vy;
    life -= 0.04;
  }
}
