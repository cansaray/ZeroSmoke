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
import 'package:zero_smoke/core/widgets/dynamic_background_wrapper.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';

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
  final List<_MillisecondBurstParticle> _msParticles = <_MillisecondBurstParticle>[];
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

    if (_msParticles.length < 12) {
      _msParticles.add(_MillisecondBurstParticle());
    }
    _msParticles.removeWhere((p) => !p.update());
  }

  void _checkSecondTick(int currentSecond) {
    if (currentSecond != _prevSeconds) {
      _prevSeconds = currentSecond;
      HapticFeedback.selectionClick();
      if (_particles.length < 20) {
        for (int i = 0; i < 4; i++) {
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
    _msParticles.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TickerState tickerState = ref.watch(precisionTickerNotifierProvider(widget.startDate));
    _checkSecondTick(tickerState.seconds);

    final ThemeData theme = Theme.of(context);
    final bgScope = DynamicBackgroundScope.of(context);
    final Color bgColor = bgScope?.primaryColor ?? Colors.black;
    final Color adaptiveTextColor = getAdaptiveTextColor(bgColor);
    final Color secondaryTextColor = adaptiveTextColor.withValues(alpha: 0.6);
    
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

    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final int seconds = tickerState.seconds;

    final List<Widget> topRowUnits = <Widget>[];
    final List<Widget> bottomRowUnits = <Widget>[];

    void addUnit(List<Widget> row, Widget unit, Widget separator) {
      if (row.isNotEmpty) {
        row.add(separator);
      }
      row.add(unit);
    }

    if (tickerState.showYears) {
      addUnit(topRowUnits,
        _buildLargeUnit(context, tickerState.yearsStr, l10n.yearUnit, adaptiveTextColor, secondaryTextColor, isHighlighted: tickerState.yearsHighlighted),
        _buildSeparator(context, adaptiveTextColor),
      );
    }
    if (tickerState.showMonths) {
      addUnit(topRowUnits,
        _buildLargeUnit(context, tickerState.monthsStr, l10n.monthUnit, adaptiveTextColor, secondaryTextColor, isHighlighted: tickerState.monthsHighlighted),
        _buildSeparator(context, adaptiveTextColor),
      );
    }
    if (tickerState.showWeeks) {
      addUnit(topRowUnits,
        _buildLargeUnit(context, tickerState.weeksStr, l10n.weekUnit, adaptiveTextColor, secondaryTextColor, isHighlighted: tickerState.weeksHighlighted),
        _buildSeparator(context, adaptiveTextColor),
      );
    }
    if (tickerState.showDays) {
      addUnit(topRowUnits,
        _buildLargeUnit(context, tickerState.daysStr, l10n.dayUnit, adaptiveTextColor, secondaryTextColor, isHighlighted: tickerState.daysHighlighted),
        _buildSeparator(context, adaptiveTextColor),
      );
    }

    if (tickerState.showHours) {
      addUnit(bottomRowUnits,
        _buildTimeUnit(context, tickerState.hoursStr, l10n.hourShort, adaptiveTextColor, secondaryTextColor, isHighlighted: tickerState.hoursHighlighted),
        _buildSeparator(context, adaptiveTextColor),
      );
    }
    if (tickerState.showMinutes) {
      addUnit(bottomRowUnits,
        _buildTimeUnit(context, tickerState.minutesStr, l10n.minuteShort, adaptiveTextColor, secondaryTextColor, isHighlighted: tickerState.minutesHighlighted),
        _buildSeparator(context, adaptiveTextColor),
      );
    }

    if (bottomRowUnits.isNotEmpty) {
      bottomRowUnits.add(_buildSeparator(context, adaptiveTextColor));
    }
    bottomRowUnits.add(_buildTimeUnit(context, tickerState.secondsStr, l10n.secondShort, adaptiveTextColor, secondaryTextColor, isHighlighted: tickerState.secondsHighlighted, primaryColor: primaryColor));
    
    bottomRowUnits.add(
      Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned.fill(
            child: CustomPaint(
              painter: _MillisecondParticlePainter(
                particles: _msParticles,
                particleColor: primaryColor,
              ),
            ),
          ),
          ShaderMask(
            shaderCallback: (Rect bounds) => LinearGradient(
              colors: <Color>[primaryColor, primaryColor.withValues(alpha: 0.5)],
              stops: const <double>[0.0, 1.0],
            ).createShader(bounds),
            child: TweenAnimationBuilder<int>(
              key: ValueKey<int>(seconds),
              tween: IntTween(begin: 0, end: 99),
              duration: const Duration(seconds: 1),
              builder: (BuildContext context, int value, Widget? child) {
                return Text(
                  ".${value.toString().padLeft(2, '0')}",
                  style: GoogleFonts.jetBrainsMono(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    shadows: <Shadow>[
                      Shadow(color: primaryColor.withValues(alpha: 0.8), blurRadius: 12),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );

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
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (topRowUnits.isNotEmpty) ...<Widget>[
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      transitionBuilder: (Widget child, Animation<double> animation) {
                        return FadeTransition(opacity: animation, child: ScaleTransition(scale: animation, child: child));
                      },
                      child: Row(
                        key: ValueKey<String>('top_${topRowUnits.length}'),
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: topRowUnits,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    transitionBuilder: (Widget child, Animation<double> animation) {
                      return FadeTransition(opacity: animation, child: ScaleTransition(scale: animation, child: child));
                    },
                    child: Row(
                      key: ValueKey<String>('bottom_${bottomRowUnits.length}'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: bottomRowUnits,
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

  Widget _buildLargeUnit(BuildContext context, String value, String label, Color textColor, Color subColor, {bool isHighlighted = false, Color? primaryColor}) {
    final Color activePrimary = primaryColor ?? Theme.of(context).colorScheme.primary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          value,
          style: GoogleFonts.jetBrainsMono(
            color: isHighlighted ? activePrimary : textColor,
            fontSize: isHighlighted ? 36 : 32,
            fontWeight: FontWeight.w700,
            shadows: <Shadow>[
              Shadow(
                color: Colors.black.withValues(alpha: 0.4), 
                offset: Offset(1 + _gyroX * 0.1, 1 + _gyroY * 0.1), 
                blurRadius: 4,
              ),
              Shadow(
                color: activePrimary.withValues(alpha: 0.6),
                blurRadius: 12,
              ),
            ],
          ),
        ),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans( 
            color: isHighlighted ? activePrimary.withValues(alpha: 0.9) : subColor,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }

  Widget _buildTimeUnit(BuildContext context, String value, String label, Color textColor, Color subColor, {bool isHighlighted = false, Color? primaryColor}) {
    final Color activePrimary = primaryColor ?? Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: <Widget>[
        Text(
          value,
          style: GoogleFonts.jetBrainsMono(
            color: isHighlighted ? activePrimary : textColor,
            fontSize: isHighlighted ? 42 : 38,
            fontWeight: FontWeight.w900,
            shadows: <Shadow>[
              Shadow(
                color: Colors.black.withValues(alpha: 0.4), 
                offset: Offset(1 + _gyroX * 0.1, 1 + _gyroY * 0.1), 
                blurRadius: 4,
              ),
              Shadow(
                color: activePrimary.withValues(alpha: 0.6),
                blurRadius: 12,
              ),
            ],
          ),
        ),
        const SizedBox(width: 3),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            color: isHighlighted ? activePrimary.withValues(alpha: 0.8) : subColor,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildSeparator(BuildContext context, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Text(
        ":",
        style: GoogleFonts.jetBrainsMono(
          color: color.withValues(alpha: 0.25),
          fontSize: 22,
          fontWeight: FontWeight.w300,
        ),
      ),
    );
  }
}

class _MillisecondBurstParticle {
  double x = (math.Random().nextDouble() - 0.5) * 20;
  double y = (math.Random().nextDouble() - 0.5) * 10;
  double vx = (math.Random().nextDouble() - 0.5) * 1.5;
  double vy = -(math.Random().nextDouble() * 1.8 + 0.5);
  double radius = math.Random().nextDouble() * 2.2 + 1.2;
  double opacity = 1.0;
  double speed = math.Random().nextDouble() * 0.04 + 0.025;

  bool update() {
    x += vx;
    y += vy;
    opacity -= speed;
    return opacity > 0;
  }
}

class _MillisecondParticlePainter extends CustomPainter {
  final List<_MillisecondBurstParticle> particles;
  final Color particleColor;
  final Paint _particlePaint = Paint();

  _MillisecondParticlePainter({
    required this.particles,
    required this.particleColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double centerX = size.width / 2;
    final double centerY = size.height / 2;

    for (final _MillisecondBurstParticle p in particles) {
      _particlePaint
        ..color = particleColor.withValues(alpha: p.opacity.clamp(0.0, 1.0))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

      canvas.drawCircle(
        Offset(centerX + p.x, centerY + p.y),
        p.radius,
        _particlePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MillisecondParticlePainter oldDelegate) {
    return particles.isNotEmpty || oldDelegate.particles.isNotEmpty;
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
