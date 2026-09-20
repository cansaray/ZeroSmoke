import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../clock_theme/presentation/widgets/dynamic_clock_widget.dart';
import '../providers/stats_provider.dart';
import '../widgets/smoke_free_timer_widget.dart';
import '../widgets/zen_mode/zen_view_widget.dart';

/// Always-On Display (AOD) / Desk Clock Mode & Automatic Zen Recovery Screen.
/// Features:
/// 1. Pure black OLED optimization (`Colors.black`) & `wakelock_plus` wake lock.
/// 2. Automatic 5-step cycle rotation (Time -> Life -> Cigarettes -> Money -> Zen Mode).
/// 3. OLED Burn-in Protection via slow kinetic drift (`AnimatedAlign`).
/// 4. Battery-optimized periodic light sweep (Shimmer Effect via `ShaderMask` + `AnimationController` running only 1.5s per cycle).
/// 5. Hourly Recovery Zen Mode & clean memory management.
class AODScreen extends ConsumerStatefulWidget {
  const AODScreen({super.key});

  @override
  ConsumerState<AODScreen> createState() => _AODScreenState();
}

class _AODScreenState extends ConsumerState<AODScreen>
    with TickerProviderStateMixin {
  int _tapIndex = 0; // 0: Time, 1: Life, 2: Cigarettes, 3: Money, 4: Zen Mode
  bool _isHourlyZen = false;

  Timer? _cycleTimer;
  Timer? _driftTimer;
  Timer? _timeCheckTimer;
  Timer? _hintTimer;

  Alignment _currentAlignment = Alignment.center;
  final Random _random = Random();

  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  // Battery-optimized Shimmer Sweep Controller (runs for 1.5s periodically, then rests)
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    // 1. Enable wake lock to keep screen on in desk clock mode
    WakelockPlus.enable();

    // 2. Initial time check for Hourly Zen Mode
    _checkHourlyZenStatus();

    // 3. Shimmer Sweep Controller (1.5s duration)
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // 4. Auto-cycle timer: rotates metrics every 12 seconds & triggers shimmer
    _cycleTimer = Timer.periodic(const Duration(seconds: 12), (_) {
      if (mounted && !_isHourlyZen) {
        setState(() {
          _tapIndex = (_tapIndex + 1) % 5; // 5 steps including Zen Mode
        });
        _triggerDrift();
        _shimmerController.forward(from: 0.0);
      }
    });

    // 5. Drift timer for burn-in protection (every 15 seconds)
    _driftTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) {
        _triggerDrift();
      }
    });

    // 6. Time check timer: checks every 10 seconds to enter/exit Hourly Zen Mode (minutes 0-4)
    _timeCheckTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _checkHourlyZenStatus();
    });

    // 7. Setup fade-out animation for exit hint text
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );

    // After 3 seconds, start fading out the hint text
    _hintTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        _fadeController.forward();
      }
    });

    // Trigger initial shimmer sweep on load
    _shimmerController.forward(from: 0.0);
  }

  void _triggerDrift() {
    // Generate safe random coordinates within [-0.5, 0.5] for X and [-0.35, 0.35] for Y
    final double newX = (_random.nextDouble() * 1.0) - 0.5;
    final double newY = (_random.nextDouble() * 0.7) - 0.35;
    setState(() {
      _currentAlignment = Alignment(newX, newY);
    });
  }

  void _checkHourlyZenStatus() {
    final int minute = DateTime.now().minute;
    final bool shouldBeZen = minute >= 0 && minute <= 4;
    if (shouldBeZen != _isHourlyZen) {
      if (mounted) {
        setState(() {
          _isHourlyZen = shouldBeZen;
        });
      }
    }
  }

  @override
  void dispose() {
    // Clean Dispose: cancel all timers & controllers to prevent memory leaks
    _cycleTimer?.cancel();
    _driftTimer?.cancel();
    _timeCheckTimer?.cancel();
    _hintTimer?.cancel();

    WakelockPlus.disable();
    _fadeController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  void _cycleMetric() {
    if (_isHourlyZen) return;
    HapticFeedback.lightImpact();
    setState(() {
      _tapIndex = (_tapIndex + 1) % 5;
    });
    _triggerDrift();
    _shimmerController.forward(from: 0.0);
  }

  String _getHudTitle() {
    switch (_tapIndex) {
      case 0:
        return "DUMANSIZ ZAMAN";
      case 1:
        return "KAZANILAN ÖMÜR";
      case 2:
        return "İÇİLMEYEN SİGARA";
      case 3:
        return "TOPLAM TASARRUF";
      case 4:
        return "ZİHİNSEL RECOVERY";
      default:
        return "DUMANSIZ ZAMAN";
    }
  }

  String _formatLifeRegained(double minutes) {
    if (minutes >= 1440) {
      final double days = minutes / 1440.0;
      return "+${days.toStringAsFixed(1)} Gün";
    } else if (minutes >= 60) {
      final double hours = minutes / 60.0;
      return "+${hours.toStringAsFixed(1)} Saat";
    } else {
      return "+${minutes.toInt()} Dk";
    }
  }

  @override
  Widget build(BuildContext context) {
    final QuitStats metrics = ref.watch(quitStatsProvider).value ??
        QuitStats(
          startDate: DateTime.now(),
          duration: Duration.zero,
          totalVolumeDuration: Duration.zero,
          savedMoney: 0,
          historicalLoss: 0,
          notSmokedCount: 0,
          lifeRegainedMinutes: 0,
          targetProgress: 0,
        );

    final double progressValue =
        ((metrics.duration.inSeconds % 86400) / 86400.0).clamp(0.02, 1.0);

    return PopScope(
      canPop: true,
      child: Scaffold(
        backgroundColor: Colors.black, // Pure black for OLED battery saving
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _cycleMetric,
          onVerticalDragEnd: (DragEndDetails details) {
            // Swipe down to exit
            if (details.primaryVelocity != null &&
                details.primaryVelocity! > 200) {
              HapticFeedback.mediumImpact();
              Navigator.of(context).pop();
            }
          },
          child: SafeArea(
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                // OLED Burn-in Protection via slow kinetic drifting AnimatedAlign
                AnimatedAlign(
                  alignment: _currentAlignment,
                  duration: const Duration(seconds: 4),
                  curve: Curves.easeInOut,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 800),
                    switchInCurve: Curves.easeInOutCubic,
                    switchOutCurve: Curves.easeInOutCubic,
                    transitionBuilder:
                        (Widget child, Animation<double> animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.95, end: 1.0).animate(
                            CurvedAnimation(
                                parent: animation, curve: Curves.easeOutCubic),
                          ),
                          child: child,
                        ),
                      );
                    },
                    child: (_isHourlyZen || _tapIndex == 4)
                        ? ZenViewWidget(
                            key: ValueKey<String>(
                                _isHourlyZen ? 'hourly_zen' : 'cycle_zen_mode'),
                            accentColor: const Color(0xFF00E5FF),
                            onReturnToDashboard: () {
                              setState(() {
                                _isHourlyZen = false;
                                _tapIndex = 0;
                              });
                            },
                          )
                        : Center(
                            key: const ValueKey<String>('aod_clock_view'),
                            child: SizedBox(
                              width: 300,
                              height: 300,
                              child: Stack(
                                alignment: Alignment.center,
                                children: <Widget>[
                                  // Dynamic Clock Theme Painter (Rings & Comet)
                                  const DynamicClockWidget(
                                    width: 290,
                                    height: 290,
                                    isAODMode: true,
                                  ),

                                  // Progress Ring
                                  SizedBox(
                                    width: 290,
                                    height: 290,
                                    child: CircularProgressIndicator(
                                      value: progressValue,
                                      strokeWidth: 4,
                                      strokeCap: StrokeCap.round,
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                        Color(0xFF00D4FF),
                                      ),
                                      backgroundColor: Colors.white10,
                                    ),
                                  ),

                                  // Center Content with ShaderMask Shimmer Sweep & AnimatedSwitcher
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Text(
                                        _getHudTitle(),
                                        style: GoogleFonts.plusJakartaSans(
                                          color: const Color(0xFF8E9EB5),
                                          fontSize: 11,
                                          letterSpacing: 1.6,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      AnimatedBuilder(
                                        animation: _shimmerController,
                                        builder: (BuildContext context,
                                            Widget? child) {
                                          return ShaderMask(
                                            shaderCallback: (Rect bounds) {
                                              final double val =
                                                  _shimmerController.value;
                                              return LinearGradient(
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                                colors: const <Color>[
                                                  Colors.white,
                                                  Color(0xFF00E5FF),
                                                  Colors.white,
                                                ],
                                                stops: <double>[
                                                  (val - 0.3)
                                                      .clamp(0.0, 1.0),
                                                  val.clamp(0.0, 1.0),
                                                  (val + 0.3)
                                                      .clamp(0.0, 1.0),
                                                ],
                                              ).createShader(bounds);
                                            },
                                            blendMode: BlendMode.srcIn,
                                            child: child,
                                          );
                                        },
                                        child: AnimatedSwitcher(
                                          duration:
                                              const Duration(milliseconds: 400),
                                          switchInCurve: Curves.easeInOutCubic,
                                          switchOutCurve: Curves.easeInOutCubic,
                                          transitionBuilder: (Widget child,
                                              Animation<double> animation) {
                                            return FadeTransition(
                                              opacity: animation,
                                              child: SlideTransition(
                                                position: Tween<Offset>(
                                                  begin: const Offset(
                                                      0.0, 0.15),
                                                  end: Offset.zero,
                                                ).animate(animation),
                                                child: child,
                                              ),
                                            );
                                          },
                                          child: _buildMetricContent(metrics),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ),

                // Bottom Exit Hint Text (Fades out after 3 seconds)
                Positioned(
                  bottom: 32,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Text(
                      "Çıkmak için aşağı kaydırın",
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white.withOpacity(0.3),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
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

  Widget _buildMetricContent(QuitStats metrics) {
    switch (_tapIndex) {
      case 0:
        return Consumer(
          key: const ValueKey<int>(0),
          builder: (BuildContext context, WidgetRef ref, Widget? child) {
            final QuitStats? liveMetrics = ref.watch(quitStatsProvider).value;
            final DateTime startDate =
                liveMetrics?.startDate ?? metrics.startDate;
            final Duration liveDuration =
                liveMetrics?.duration ?? metrics.duration;

            return SmokeFreeTimerWidget(
              startDate: startDate,
              liveDuration: liveDuration,
              primaryColor: const Color(0xFF00D4FF),
            );
          },
        );
      case 1:
        return Text(
          _formatLifeRegained(metrics.lifeRegainedMinutes),
          key: const ValueKey<int>(1),
          style: GoogleFonts.rajdhani(
            color: Colors.lightGreenAccent,
            fontSize: 32,
            fontWeight: FontWeight.bold,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        );
      case 2:
        return Text(
          CurrencyFormatter.formatInteger(metrics.notSmokedCount,
              suffix: 'Adet'),
          key: const ValueKey<int>(2),
          style: GoogleFonts.rajdhani(
            color: const Color(0xFF00E5FF),
            fontSize: 32,
            fontWeight: FontWeight.bold,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        );
      case 3:
      default:
        return Text(
          CurrencyFormatter.format(metrics.savedMoney),
          key: const ValueKey<int>(3),
          style: GoogleFonts.rajdhani(
            color: Colors.greenAccent,
            fontSize: 30,
            fontWeight: FontWeight.bold,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        );
    }
  }
}
