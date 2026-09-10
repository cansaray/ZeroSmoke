import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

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

    _particles.removeWhere((_TickerParticle p) => p.life <= 0);
    for (final _TickerParticle p in _particles) {
      p.update();
    }
  }

  void _checkSecondTick(int currentSecond) {
    if (currentSecond != _prevSeconds) {
      _prevSeconds = currentSecond;
      HapticFeedback.selectionClick();
      if (_particles.length < 12) {
        for (int i = 0; i < 2; i++) {
          _particles.add(_TickerParticle());
        }
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopGyroscope();
    _particleController.removeListener(_onParticleTick);
    _particleController.dispose();
    _particles.clear();
    super.dispose();
  }

  ({String mainHeader, String subLine}) _calculateCounterText(DateTime startDate) {
    final DateTime now = DateTime.now();
    final l10n = AppLocalizations.of(context)!;
    
    if (startDate.isAfter(now)) {
      return (mainHeader: "0 ${l10n.days}", subLine: "0s 0d 0sn");
    }

    final Duration duration = now.difference(startDate);
    final int totalDays = duration.inDays;
    final int h = duration.inHours % 24;
    final int m = duration.inMinutes % 60;
    final int s = duration.inSeconds % 60;

    if (totalDays < 7) {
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
    final Color mainHeaderColor = isLight ? dayCycleTheme.displayAccent : dayCycleTheme.accentColor;
    final Color subLineColor = isLight ? dayCycleTheme.textSecondary : Colors.white70;
    final Color cardBgColor = dayCycleTheme.glassCardColor;
    final Color cardBorderColor = dayCycleTheme.glassBorderColor;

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
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    FullPrecisionTickerDialog.show(context, widget.startDate);
                  },
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    decoration: BoxDecoration(
                      color: cardBgColor,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: cardBorderColor,
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withValues(alpha: isLight ? 0.08 : 0.25),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                    // 1. Kademeli Ana Başlık (34 sp, w800 thickness)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        counterText.mainHeader,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: mainHeaderColor,
                          letterSpacing: -0.5,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          shadows: <Shadow>[
                            Shadow(
                              color: isLight
                                  ? const Color(0xFF0F172A).withValues(alpha: 0.15)
                                  : dayCycleTheme.accentColor.withValues(alpha: 0.5),
                              blurRadius: isLight ? 4 : 12,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 3),

                    // 2. Kademeli Alt Satır (16 sp, w600 font, Tabular Figures)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        counterText.subLine,
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: subLineColor,
                          letterSpacing: 0.3,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          shadows: <Shadow>[
                            Shadow(
                              color: Colors.black.withValues(alpha: isLight ? 0.1 : 0.4),
                              offset: const Offset(0, 1),
                              blurRadius: 3,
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
        ),
      ),
    ),
  ),
);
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
