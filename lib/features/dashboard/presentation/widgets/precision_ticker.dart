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

  @override
  Widget build(BuildContext context) {
    final TickerState tickerState = ref.watch(precisionTickerNotifierProvider(widget.startDate));
    _checkSecondTick(tickerState.seconds);

    final ThemeData theme = Theme.of(context);
    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
    final Color adaptiveTextColor = dayCycleTheme.textPrimary;
    
    final DateTime now = DateTime.now();
    final Duration duration = now.difference(widget.startDate);
    Color primaryColor;
    if (duration.inDays >= 30) {
      primaryColor = Colors.cyanAccent;
    } else if (duration.inDays >= 7) {
      primaryColor = const Color(0xFFFFD700); // Gold
    } else {
      primaryColor = theme.colorScheme.primary; // Default Lime
    }

    // Days string (e.g. "01 GÜN")
    final String daysText = "${tickerState.daysStr} GÜN";
    
    // Time string in compact format "14s 37d 42sn"
    final String timeText = "${tickerState.hoursStr}s ${tickerState.minutesStr}d ${tickerState.secondsStr}sn";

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
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // 1. Baskın ve Büyük Puntolu Gün Sayısı ("01 GÜN")
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    daysText,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: primaryColor,
                      letterSpacing: -0.5,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      shadows: <Shadow>[
                        Shadow(
                          color: primaryColor.withValues(alpha: 0.65),
                          blurRadius: 14,
                        ),
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          offset: Offset(1 + _gyroX * 0.1, 1 + _gyroY * 0.1),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 1),

                // 2. Kompakt "14s 37d 42sn" Formatında Sabit Genişlikli Metin
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    timeText,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: adaptiveTextColor,
                      letterSpacing: 0.5,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      shadows: <Shadow>[
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          offset: Offset(1 + _gyroX * 0.1, 1 + _gyroY * 0.1),
                          blurRadius: 4,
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
