import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:zero_smoke/core/navigation/app_router.dart';
import 'package:zero_smoke/core/providers/haptic_provider.dart';
import 'package:zero_smoke/core/services/auth_cleanup_service.dart';
import 'package:zero_smoke/core/services/home_widget_service.dart';
import 'package:zero_smoke/core/services/preferences_service.dart';
import 'package:zero_smoke/core/ui/animations/breathing_circle.dart';
import 'package:zero_smoke/core/services/notification_service.dart';
import 'package:zero_smoke/features/auth/providers/auth_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/breathing_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/focus_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/milestone_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/mood_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/stats_provider.dart';
import 'package:zero_smoke/core/theme/day_cycle_controller.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/water_intake_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/willpower_streak_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/urge_log_dialog.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/dynamic_hud_particle_background.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zero_smoke/core/utils/currency_formatter.dart';
import 'package:zero_smoke/features/clock_theme/clock_theme.dart';
import '../widgets/drop_down_greeting_banner.dart';
import '../widgets/motivational_poster_widget.dart';
import '../widgets/zen_mode/zen_view_widget.dart';
import '../widgets/water_capsule_widget.dart';
import '../../models/health_milestone.dart';
import '../providers/willpower_score_provider.dart';
import 'health_gains_screen.dart';
import 'analytics_dashboard.dart';
import '../../../../features/achievements/presentation/screens/achievements_screen.dart';
import '../../../../features/achievements/presentation/providers/medal_ceremony_provider.dart';
import '../../../debug/debug_menu_widget.dart';
import '../widgets/medal_ceremony_overlay.dart';
import 'main_navigation_screen.dart';

/// Zero Smoke Hierarchy v2 Gamification Tier Model
class GamificationRank {
  final String title;
  final String phaseName;
  final Color primaryColor;
  final Color secondaryColor;
  final IconData icon;

  const GamificationRank({
    required this.title,
    required this.phaseName,
    required this.primaryColor,
    required this.secondaryColor,
    required this.icon,
  });

  /// Default fallback rank during loading / null states
  static const GamificationRank defaultRank = GamificationRank(
    title: "BAŞLANGIÇ",
    phaseName: "DETOX",
    primaryColor: Color(0xFF38BDF8),
    secondaryColor: Color(0xFF10B981),
    icon: Icons.electric_bolt_rounded,
  );

  static GamificationRank fromDuration(Duration? duration) {
    if (duration == null || duration.isNegative) {
      return defaultRank;
    }
    final int days = duration.inDays;

    if (days >= 730) {
      return const GamificationRank(
        title: "ÖZGÜR RUH",
        phaseName: "FREE SPIRIT",
        primaryColor: Color(0xFF8B5CF6), // Vibrant Purple
        secondaryColor: Color(0xFF6D28D9),
        icon: Icons.all_inclusive_rounded,
      );
    } else if (days >= 365) {
      return const GamificationRank(
        title: "ÇELİK İRADE",
        phaseName: "STEEL WILL",
        primaryColor: Color(0xFFEF4444), // Red
        secondaryColor: Color(0xFFB91C1C),
        icon: Icons.local_fire_department_rounded,
      );
    } else if (days >= 270) {
      return const GamificationRank(
        title: "KORUYUCU",
        phaseName: "PROTECTOR",
        primaryColor: Color(0xFFF59E0B), // Amber/Gold
        secondaryColor: Color(0xFFD97706),
        icon: Icons.shield_moon_rounded,
      );
    } else if (days >= 180) {
      return const GamificationRank(
        title: "SAF NEFES",
        phaseName: "PURE BREATH",
        primaryColor: Color(0xFFE2E8F0), // Platinum/Silver
        secondaryColor: Color(0xFF94A3B8),
        icon: Icons.diamond_rounded,
      );
    } else if (days >= 90) {
      return const GamificationRank(
        title: "EGEMENLİK",
        phaseName: "SOVEREIGNTY",
        primaryColor: Color(0xFF6366F1), // Indigo
        secondaryColor: Color(0xFF4338CA),
        icon: Icons.workspace_premium_rounded,
      );
    } else if (days >= 30) {
      return const GamificationRank(
        title: "YÜKSELİŞ",
        phaseName: "ASCENSION",
        primaryColor: Color(0xFF3B82F6), // Blue
        secondaryColor: Color(0xFF1D4ED8),
        icon: Icons.military_tech_rounded,
      );
    } else if (days >= 14) {
      return const GamificationRank(
        title: "DİRİLİŞ",
        phaseName: "RESURRECTION",
        primaryColor: Color(0xFF10B981), // Emerald
        secondaryColor: Color(0xFF047857),
        icon: Icons.eco_rounded,
      );
    } else if (days >= 7) {
      return const GamificationRank(
        title: "SAVAŞÇI",
        phaseName: "WARRIOR",
        primaryColor: Color(0xFF14B8A6), // Teal
        secondaryColor: Color(0xFF0F766E),
        icon: Icons.shield_rounded,
      );
    } else if (days >= 3) {
      return const GamificationRank(
        title: "ARINMA",
        phaseName: "PURIFICATION",
        primaryColor: Color(0xFF06B6D4), // Cyan
        secondaryColor: Color(0xFF0369A1),
        icon: Icons.water_drop_rounded,
      );
    } else if (days >= 1) {
      return const GamificationRank(
        title: "DİRENİŞ",
        phaseName: "RESISTANCE",
        primaryColor: Color(0xFF38BDF8), // Light Blue
        secondaryColor: Color(0xFF0284C7),
        icon: Icons.bolt_rounded,
      );
    } else {
      return const GamificationRank(
        title: "BAŞLANGIÇ",
        phaseName: "İLK ADIM",
        primaryColor: Color(0xFF38BDF8),
        secondaryColor: Color(0xFF0EA5E9),
        icon: Icons.electric_bolt_rounded,
      );
    }
  }
}

enum TimerViewMode {
  standard,
  detailed,
  regainedLife,
}

class TimeBreakdown {
  final int years;
  final int months;
  final int weeks;
  final int days;
  final int hours;
  final int minutes;
  final int seconds;

  const TimeBreakdown({
    required this.years,
    required this.months,
    required this.weeks,
    required this.days,
    required this.hours,
    required this.minutes,
    required this.seconds,
  });
}

TimeBreakdown calculateTimeBreakdown(DateTime startDate, DateTime endDate) {
  if (endDate.isBefore(startDate)) {
    return const TimeBreakdown(
      years: 0,
      months: 0,
      weeks: 0,
      days: 0,
      hours: 0,
      minutes: 0,
      seconds: 0,
    );
  }

  int years = endDate.year - startDate.year;
  int months = endDate.month - startDate.month;
  int days = endDate.day - startDate.day;
  int hours = endDate.hour - startDate.hour;
  int minutes = endDate.minute - startDate.minute;
  int seconds = endDate.second - startDate.second;

  if (seconds < 0) {
    seconds += 60;
    minutes--;
  }
  if (minutes < 0) {
    minutes += 60;
    hours--;
  }
  if (hours < 0) {
    hours += 24;
    days--;
  }
  if (days < 0) {
    months--;
    final DateTime prevMonth = DateTime(endDate.year, endDate.month - 1, 1);
    final int daysInPrevMonth =
        DateTime(prevMonth.year, prevMonth.month + 1, 0).day;
    days += daysInPrevMonth;
  }
  if (months < 0) {
    months += 12;
    years--;
  }

  final int weeks = days ~/ 7;
  final int remainingDays = days % 7;

  return TimeBreakdown(
    years: years,
    months: months,
    weeks: weeks,
    days: remainingDays,
    hours: hours,
    minutes: minutes,
    seconds: seconds,
  );
}

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver, RouteAware {
  late final AnimationController _appearanceController;
  late final ScrollController _scrollController;
  StreamSubscription? _accelerometerSubscription;
  DateTime _lastAccelTime = DateTime.fromMillisecondsSinceEpoch(0);
  int _tapIndex = 0;

  bool _isZenMode = false;
  bool _isGreetingBannerActive = true;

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

  String _getLargestSignificantUnit(Duration duration) {
    final int totalDays = duration.inDays;
    if (totalDays >= 365) {
      final int years = totalDays ~/ 365;
      return "$years Yıl";
    } else if (totalDays >= 30) {
      final int months = totalDays ~/ 30;
      return "$months Ay";
    } else if (totalDays >= 7) {
      final int weeks = totalDays ~/ 7;
      return "$weeks Hafta";
    } else if (totalDays >= 1) {
      return "$totalDays Gün";
    } else {
      final int hours = duration.inHours;
      if (hours > 0) {
        return "$hours Saat";
      } else {
        return "${duration.inMinutes} Dakika";
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController = ScrollController();
    _appearanceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();

    _initFocusSensor();
    _playMasterWelcomeHaptic();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final QuitStats? stats = ref.read(quitStatsProvider).value;
      if (stats != null) {
        final int days = stats.duration.inDays;
        final PreferencesService prefService =
            ref.read(preferencesServiceProvider);
        HomeWidgetService.updateWidgetIfEnabled(
          ref: ref,
          days: days,
          prefService: prefService,
        );
      }
    });
  }

  String _getGreetingText(WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final String? rawName = user?.displayName;
    String userName;
    if (rawName != null && rawName.trim().isNotEmpty) {
      final first = rawName.trim().split(' ').first;
      userName = first[0].toUpperCase() + first.substring(1).toLowerCase();
    } else {
      userName = "Kadir";
    }

    final now = DateTime.now();
    final int currentHour = now.hour;
    if (currentHour >= 5 && currentHour < 12) {
      return "Günaydın, $userName";
    } else if (currentHour >= 12 && currentHour < 18) {
      return "İyi Günler, $userName";
    } else if (currentHour >= 18 && currentHour < 23) {
      return "İyi Akşamlar, $userName";
    } else {
      return "İyi Geceler, $userName";
    }
  }

  String _getHudTitle(QuitStats metrics) {
    switch (_tapIndex) {
      case 0:
        return "DUMANSIZ ZAMAN";
      case 1:
        return "KAZANILAN ÖMÜR";
      case 2:
        return "İÇİLMEYEN SİGARA";
      case 3:
        return "TASARRUF";
      default:
        return "DUMANSIZ ZAMAN";
    }
  }

  Color _getPathAccentColor(QuitStats metrics) {
    return const Color(0xFF00D4FF); // Cyan
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final modalRoute = ModalRoute.of(context);
    if (modalRoute is PageRoute) {
      routeObserver.subscribe(this, modalRoute);
    }
  }

  @override
  void didPushNext() {
    _stopFocusSensor();
    if (_appearanceController.isAnimating) {
      _appearanceController.stop();
    }
  }

  @override
  void didPopNext() {
    _initFocusSensor();
    if (!_appearanceController.isCompleted) {
      _appearanceController.forward();
    }
  }

  void _playMasterWelcomeHaptic() async {
    final isMaster = ref.read(isMasterThemeEnabledProvider);
    if (isMaster) {
      ref.read(hapticProvider).success();
    }
  }

  void _initFocusSensor() {
    _accelerometerSubscription?.cancel();
    _accelerometerSubscription = accelerometerEvents.listen(
      (AccelerometerEvent event) {
        if (!mounted) return;
        final DateTime now = DateTime.now();
        if (now.difference(_lastAccelTime).inMilliseconds < 200) return;
        _lastAccelTime = now;

        final bool isFaceDown = event.z < -8.5;
        if (ref.read(isFocusModeProvider) != isFaceDown) {
          ref.read(isFocusModeProvider.notifier).state = isFaceDown;
          if (isFaceDown) {
            HapticFeedback.vibrate();
          }
        }
      },
      onError: (Object error) {
        debugPrint("Accelerometer sensor stream error handled: $error");
      },
      cancelOnError: false,
    );
    AuthCleanupService.registerSensorSubscription(_accelerometerSubscription!);
  }

  void _stopFocusSensor() {
    _accelerometerSubscription?.cancel();
    _accelerometerSubscription = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _stopFocusSensor();
    } else if (state == AppLifecycleState.resumed) {
      _initFocusSensor();
    }
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    _stopFocusSensor();
    _appearanceController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool _hasMilestoneCompletedToday(QuitStats metrics) {
    final willpowerData = ref.watch(willpowerScoreProvider);
    final DateTime now = DateTime.now();
    for (final m in milestones) {
      final DateTime reachDate = metrics.startDate.add(m.duration);
      if (reachDate.year == now.year &&
          reachDate.month == now.month &&
          reachDate.day == now.day) {
        if (m.getProgress(metrics.duration,
                packYears: willpowerData.packYears) >=
            1.0) {
          return true;
        }
      }
    }
    return false;
  }

  Future<void> _pickCustomAudio() async {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content:
              Text("Ses seçme özelliği için 'file_picker' paketi gereklidir.")),
    );
  }

  void _showWaterLogBottomSheet(BuildContext context, {bool isAdding = true}) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext modalContext) {
        return _WaterBottomSheetContent(
          isAdding: isAdding,
        );
      },
    );
  }

  void _showMilestoneShareDialog(BuildContext context, QuitStats metrics) {
    final GlobalKey globalKey = GlobalKey();
    final String largestUnit = _getLargestSignificantUnit(metrics.duration);

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: "MilestoneShare",
      barrierColor: Colors.black.withOpacity(0.75),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: RepaintBoundary(
              key: globalKey,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.85,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F1115),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: Colors.purpleAccent.withOpacity(0.5),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purpleAccent.withOpacity(0.25),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.close_rounded,
                              color: Colors.white70),
                          onPressed: () => Navigator.pop(context),
                        ),
                        IconButton(
                          icon: const Icon(Icons.share_outlined,
                              color: Colors.purpleAccent),
                          tooltip: "Paylaş",
                          onPressed: () async {
                            HapticFeedback.heavyImpact();
                            try {
                              final RenderRepaintBoundary boundary =
                                  globalKey.currentContext!.findRenderObject()
                                      as RenderRepaintBoundary;
                              final ui.Image image =
                                  await boundary.toImage(pixelRatio: 3.0);
                              final ByteData? byteData = await image.toByteData(
                                  format: ui.ImageByteFormat.png);
                              final Uint8List pngBytes =
                                  byteData!.buffer.asUint8List();

                              final Directory tempDir =
                                  await getTemporaryDirectory();
                              final File file = File(
                                  '${tempDir.path}/nefesplus_success_${DateTime.now().millisecondsSinceEpoch}.png');
                              await file.writeAsBytes(pngBytes);

                              if (!context.mounted) return;
                              Navigator.pop(context);

                              await Share.shareXFiles(
                                [XFile(file.path)],
                                text: 'Nefes+ ile başardım!',
                              );
                            } catch (e) {
                              debugPrint("Error sharing success card: $e");
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Paylaşım hatası: $e"),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.amberAccent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: Colors.amberAccent.withOpacity(0.4),
                            width: 1),
                      ),
                      child: Text(
                        "🔥 $largestUnit ${metrics.duration.inDays} GÜN REKORUNUZ",
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.amberAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.purpleAccent.withOpacity(0.15),
                        border: Border.all(
                          color: Colors.purpleAccent,
                          width: 1.5,
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          "🏆",
                          style: TextStyle(fontSize: 28),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      "${metrics.duration.inDays} Gün Dumansız!",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Güçlü adımlarla dumansız bir yaşama!",
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.1)),
                      ),
                      child: Column(
                        children: [
                          Text(
                            "KAZANILAN TASARRUF",
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white54,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            CurrencyFormatter.format(metrics.savedMoney),
                            style: GoogleFonts.jetBrainsMono(
                              color: Colors.greenAccent,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures()
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.1)),
                      ),
                      child: Column(
                        children: [
                          Text(
                            "PAS GEÇİLEN SİGARA",
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white54,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            CurrencyFormatter.formatInteger(
                                metrics.notSmokedCount),
                            style: GoogleFonts.jetBrainsMono(
                              color: Colors.lightBlueAccent,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures()
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.shield_outlined,
                            color: Colors.purpleAccent, size: 16),
                        SizedBox(width: 6),
                        Text(
                          "Nefes+",
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
          child: child,
        );
      },
    );
  }

  void _showUrgeDialog(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (BuildContext context, Animation<double> animation,
            Animation<double> secondaryAnimation) {
          return const UrgeLogDialog();
        },
        transitionsBuilder: (BuildContext context, Animation<double> animation,
            Animation<double> secondaryAnimation, Widget child) {
          final CurvedAnimation curvedAnimation = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 1.0),
              end: Offset.zero,
            ).animate(curvedAnimation),
            child: child,
          );
        },
      ),
    );
  }

  void _showGlassmorphicMoodBottomSheet(BuildContext context) {
    HapticFeedback.mediumImpact();
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: "MoodSelector",
      barrierColor: Colors.black.withOpacity(0.65),
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
      transitionBuilder: (context, anim1, anim2, child) {
        final CurvedAnimation curvedAnimation = CurvedAnimation(
          parent: anim1,
          curve: Curves.easeOutBack,
        );
        return ScaleTransition(
          scale: curvedAnimation,
          child: Align(
            alignment: Alignment.center,
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.85,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F1115).withOpacity(0.92),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.12),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purpleAccent.withOpacity(0.20),
                      blurRadius: 30,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "RUH HALİNİ SEÇ",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close_rounded,
                                  color: Colors.white54, size: 20),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...kMoodOptions.map((mood) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: InkWell(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                ref.read(selectedMoodProvider.notifier).state =
                                    mood;
                                ref
                                    .read(willpowerStreakProvider.notifier)
                                    .recordMood(
                                        mood.label, mood.emoji, mood.level);
                                NotificationService
                                    .suppressUpcomingMoodReminderForSlot(
                                        DateTime.now());
                                Navigator.pop(context);
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: mood.color.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: mood.color.withOpacity(0.40),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      mood.emoji,
                                      style: const TextStyle(fontSize: 24),
                                    ),
                                    const SizedBox(width: 14),
                                    Text(
                                      mood.label,
                                      style: TextStyle(
                                        color: mood.color,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const Spacer(),
                                    Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      color: mood.color.withOpacity(0.7),
                                      size: 14,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _checkMilestones(int notSmokedCount) {
    if (notSmokedCount == 10 || notSmokedCount == 20) {
      ref.read(milestonePulseProvider.notifier).state = true;
    }
  }

  Widget _getCentralStageChild({
    required QuitStats metrics,
    required MedalCeremonyState ceremonyState,
    required GamificationRank currentRank,
    required bool hasMilestoneToday,
    required double progressValue,
  }) {
    if (ceremonyState.isCeremonyActive && ceremonyState.ceremonyMedal != null) {
      final user = ref.watch(currentUserProvider);
      return MedalCeremonyOverlay(
        key: ValueKey<String>('ceremony_${ceremonyState.ceremonyMedal!.id}'),
        medal: ceremonyState.ceremonyMedal!,
        quitDate: metrics.startDate,
        userName: user?.displayName,
        onAccept: () {
          ref.read(medalCeremonyNotifierProvider.notifier).acceptCeremony();
        },
      );
    }

    return SizedBox(
      key: const ValueKey<String>('circular_timer_stage'),
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          // 1. Transparent Frosted Glassmorphic Base Container (Matching Water Widget Aesthetic)
          ClipOval(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                width: 276,
                height: 276,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  // 3D Glass Specular Reflection Gradient
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[
                      Colors.white.withOpacity(0.18),
                      Colors.white.withOpacity(0.04),
                      const Color(0xFF0F172A).withOpacity(0.35),
                    ],
                    stops: const <double>[0.0, 0.45, 1.0],
                  ),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.22),
                    width: 1.5,
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withOpacity(0.40),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                    BoxShadow(
                      color: currentRank.primaryColor.withOpacity(0.15),
                      blurRadius: 24,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 2. Dynamic Active Theme Clock Painter (Rings & Active Comet Strokes)
          const DynamicClockWidget(
            width: 276,
            height: 276,
          ),

          // 3. Dynamic Progress Ring Overlay (Active Rank Color on Stroke Only)
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: progressValue),
            duration: const Duration(milliseconds: 1500),
            curve: Curves.easeOutCirc,
            builder: (BuildContext context, double value, Widget? child) {
              return SizedBox(
                width: 276,
                height: 276,
                child: Transform.scale(
                  scale: 1.01,
                  child: CircularProgressIndicator(
                    value: value,
                    strokeWidth: 4,
                    strokeCap: StrokeCap.round,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      hasMilestoneToday
                          ? Colors.amberAccent
                          : currentRank.primaryColor,
                    ),
                    backgroundColor: Colors.transparent,
                  ),
                ),
              );
            },
          ),

          // 4. Central Timer HUD Content (Crisp Pure White Typography)
          Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              switchInCurve: Curves.easeInOutCubic,
              switchOutCurve: Curves.easeInOutCubic,
              transitionBuilder:
                  (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.92, end: 1.0).animate(
                      CurvedAnimation(
                          parent: animation, curve: Curves.easeOutCubic),
                    ),
                    child: child,
                  ),
                );
              },
              child: _buildDiskContent(metrics, ceremonyState, currentRank),
            ),
          ),

          // 5. Sleek Glassmorphic Theme Orb Button
          Positioned(
            top: 6,
            right: 6,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  HapticFeedback.lightImpact();
                  showClockThemeBottomSheet(context, ref);
                },
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF0B0E14).withOpacity(0.75),
                    border: Border.all(
                      color: currentRank.primaryColor.withOpacity(0.5),
                      width: 1.2,
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: currentRank.primaryColor.withOpacity(0.25),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      Icons.palette_outlined,
                      size: 18,
                      color: currentRank.primaryColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiskContent(
    QuitStats metrics,
    MedalCeremonyState ceremonyState,
    GamificationRank currentRank,
  ) {
    final Color pathColor = _getPathAccentColor(metrics);

    return DynamicHudParticleBackground(
      userPath: metrics.userPath,
      primaryColor: pathColor,
      child: GestureDetector(
        key: ValueKey<int>(_tapIndex),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.lightImpact();
          setState(() {
            _tapIndex = (_tapIndex + 1) % 4;
          });
        },
        onLongPress: () {
          HapticFeedback.heavyImpact();
          _showMilestoneShareDialog(context, metrics);
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // Watermark App Logo above "DUMANSIZ ZAMAN" (Below 12 o'clock position)
            Padding(
              padding: const EdgeInsets.only(bottom: 6.0),
              child: Opacity(
                opacity: 0.35,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/images/app_icon.jpg',
                    width: 30,
                    height: 30,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Image.asset(
                      'assets/icon.png',
                      width: 30,
                      height: 30,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.smoke_free_rounded,
                        color: Colors.white54,
                        size: 26,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Text(
              _getHudTitle(metrics),
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFF8E9EB5),
                fontSize: 12,
                letterSpacing: 1.8,
                fontWeight: FontWeight.w700,
                shadows: <Shadow>[
                  Shadow(
                    color: Colors.black.withOpacity(0.8),
                    offset: const Offset(1, 1),
                    blurRadius: 3,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (_tapIndex == 0) ...[
              Text(
                _getLargestSignificantUnit(metrics.duration),
                style: GoogleFonts.rajdhani(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures()
                  ],
                  shadows: <Shadow>[
                    Shadow(
                      color: currentRank.primaryColor.withOpacity(0.8),
                      blurRadius: 15,
                    ),
                    Shadow(
                      color: Colors.black.withOpacity(0.9),
                      offset: const Offset(1, 2),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "${metrics.duration.inDays} GÜN",
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white54,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures()
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Consumer(
                builder: (BuildContext context, WidgetRef ref, Widget? child) {
                  final QuitStats? liveMetrics =
                      ref.watch(quitStatsProvider).value;
                  final int liveHours = liveMetrics != null
                      ? (liveMetrics.duration.inHours % 24)
                      : (metrics.duration.inHours % 24);
                  final int liveMinutes = liveMetrics != null
                      ? (liveMetrics.duration.inMinutes % 60)
                      : (metrics.duration.inMinutes % 60);
                  final int liveSeconds = liveMetrics != null
                      ? (liveMetrics.duration.inSeconds % 60)
                      : (metrics.duration.inSeconds % 60);
                  return Text(
                    "${liveHours.toString().padLeft(2, '0')}:${liveMinutes.toString().padLeft(2, '0')}:${liveSeconds.toString().padLeft(2, '0')}",
                    style: GoogleFonts.jetBrainsMono(
                      color: const Color(0xFFFFFFFF),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures()
                      ],
                      letterSpacing: 1.0,
                      shadows: <Shadow>[
                        Shadow(
                          color: Colors.white.withValues(alpha: 0.4),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ] else if (_tapIndex == 1) ...[
              Text(
                _formatLifeRegained(metrics.lifeRegainedMinutes),
                style: GoogleFonts.rajdhani(
                  color: Colors.lightGreenAccent,
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures()
                  ],
                  shadows: <Shadow>[
                    Shadow(
                      color: Colors.lightGreenAccent.withOpacity(0.6),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "SİGARA İÇİLMEDEN KAZANILAN 🫁",
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white54,
                  fontSize: 10,
                  letterSpacing: 1.5,
                ),
              ),
            ] else if (_tapIndex == 2) ...[
              Text(
                CurrencyFormatter.formatInteger(metrics.notSmokedCount,
                    suffix: 'Adet'),
                style: GoogleFonts.rajdhani(
                  color: const Color(0xFF00E5FF),
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures()
                  ],
                  shadows: <Shadow>[
                    Shadow(
                      color: const Color(0xFF00E5FF).withOpacity(0.6),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "PAS GEÇİLEN SİGARA 🚭",
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white54,
                  fontSize: 10,
                  letterSpacing: 1.5,
                ),
              ),
            ] else ...[
              Text(
                CurrencyFormatter.format(metrics.savedMoney),
                style: GoogleFonts.rajdhani(
                  color: Colors.greenAccent,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures()
                  ],
                  shadows: <Shadow>[
                    Shadow(
                      color: Colors.greenAccent.withOpacity(0.6),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "KAZANILAN BİRİKİM 💰",
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white54,
                  fontSize: 10,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFocusMode = ref.watch(isFocusModeProvider);

    if (isFocusMode) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F1115),
        body: SafeArea(
          child: Stack(
            children: <Widget>[
              const BreathingCircle(),
              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: Center(
                  child: TextButton.icon(
                    onPressed: _pickCustomAudio,
                    icon: const Icon(Icons.music_note_rounded,
                        color: Colors.cyanAccent),
                    label: const Text("Özel Ses Seç",
                        style: TextStyle(color: Colors.cyanAccent)),
                    style:
                        TextButton.styleFrom(backgroundColor: Colors.white10),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    ref.listen(quitStatsProvider, (previous, next) {
      if (next.hasValue) {
        final QuitStats stats = next.value!;
        _checkMilestones(stats.notSmokedCount);
        ref
            .read(medalCeremonyNotifierProvider.notifier)
            .checkUncelebratedMedals(stats.days);
      }
    });

    final QuitStats metrics = ref.read(quitStatsProvider).value ??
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

    final MedalCeremonyState ceremonyState =
        ref.watch(medalCeremonyNotifierProvider);
    if (!ceremonyState.isChecked && metrics.days >= 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(medalCeremonyNotifierProvider.notifier)
            .checkUncelebratedMedals(metrics.days);
      });
    }

    // Gamification Rank Hierarchy Calculation with null-safe fallback
    final GamificationRank currentRank =
        GamificationRank.fromDuration(metrics.duration);
    final currentMood = ref.watch(selectedMoodProvider);

    final bool hasMilestoneToday = _hasMilestoneCompletedToday(metrics);
    final double waterLiters = ref.watch(waterIntakeProvider);
    final int targetWaterMl = ref.watch(waterSettingsProvider).dailyTargetMl;
    final double targetLiters = targetWaterMl / 1000.0;

    final double progressValue =
        ((metrics.duration.inSeconds % 86400) / 86400.0).clamp(0.02, 1.0);

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      body: Stack(
        children: [
          // Layer 1: Base Container
          Container(
            color: const Color(0xFF0F1115),
          ),

          // Layer 2: Top-right ambient blur dynamically colored by Gamification Rank
          Positioned(
            top: -60,
            right: -60,
            child: RepaintBoundary(
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 120, sigmaY: 120),
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: currentRank.primaryColor.withOpacity(0.20),
                  ),
                ),
              ),
            ),
          ),

          // Layer 3: Bottom-left ambient blur
          Positioned(
            bottom: 150,
            left: -80,
            child: RepaintBoundary(
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 100, sigmaY: 100),
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: currentRank.secondaryColor.withOpacity(0.15),
                  ),
                ),
              ),
            ),
          ),

          // Layer 4: Main SafeArea Content
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // 1. Custom Header with Responsive Layout & Clean Rank Title
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Left side: Zen Mode Toggle Button
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints:
                              const BoxConstraints(minWidth: 40, minHeight: 40),
                          icon: Icon(
                            _isZenMode
                                ? Icons.dashboard_rounded
                                : Icons.spa_rounded,
                            color: _isZenMode
                                ? const Color(0xFF00E5FF)
                                : Colors.white70,
                            size: 24,
                          ),
                          tooltip:
                              _isZenMode ? "Dashboard Görünümü" : "Zen Modu",
                          onPressed: () {
                            HapticFeedback.mediumImpact();
                            setState(() {
                              _isZenMode = !_isZenMode;
                            });
                          },
                        ),

                        // Center: Frameless Greeting Banner when active, or Header Mood Emoji Badge when hidden
                        Expanded(
                          child: Center(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 400),
                              child: _isGreetingBannerActive
                                  ? DropDownGreetingBanner(
                                      key: const ValueKey<String>('greeting_banner'),
                                      greetingText: _getGreetingText(ref),
                                      onDismissed: () {
                                        if (mounted) {
                                          setState(() {
                                            _isGreetingBannerActive = false;
                                          });
                                        }
                                      },
                                    )
                                  : GestureDetector(
                                      key: const ValueKey<String>('header_mood_badge'),
                                      onTap: () {
                                        HapticFeedback.lightImpact();
                                        _showGlassmorphicMoodBottomSheet(context);
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            Text(
                                              currentMood.emoji,
                                              style: const TextStyle(
                                                  fontSize: 18),
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              currentMood.label,
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                shadows: <Shadow>[
                                                  Shadow(
                                                    color: Colors.black
                                                        .withOpacity(0.8),
                                                    offset:
                                                        const Offset(0, 1),
                                                    blurRadius: 4,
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

                        // Right side: Drawer Menu Button
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints:
                              const BoxConstraints(minWidth: 40, minHeight: 40),
                          icon: const Icon(
                            Icons.segment,
                            color: Colors.white,
                            size: 28,
                          ),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            showTopDownNavigationMenu(context, ref);
                          },
                        ),
                      ],
                    ),
                  ),

                  // 2. Spacing
                  const SizedBox(height: 18),

                  // 3. Main View Switcher: Dashboard View vs Zen View
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 600),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder:
                        (Widget child, Animation<double> animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.95, end: 1.0).animate(
                            CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutCubic,
                            ),
                          ),
                          child: child,
                        ),
                      );
                    },
                    child: _isZenMode
                        ? ZenViewWidget(
                            key: const ValueKey<String>('zen_recovery_view'),
                            accentColor: currentRank.primaryColor,
                            onReturnToDashboard: () {
                              setState(() {
                                _isZenMode = false;
                              });
                            },
                          )
                        : Column(
                            key: const ValueKey<String>('dashboard_main_view'),
                            children: <Widget>[
                              // Central Stage: Circular Timer
                              _getCentralStageChild(
                                metrics: metrics,
                                ceremonyState: ceremonyState,
                                currentRank: currentRank,
                                hasMilestoneToday: hasMilestoneToday,
                                progressValue: progressValue,
                              ),

                              const SizedBox(height: 20),

                              // Vertical Water Capsule Widget
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                child: WaterCapsuleWidget(
                                  currentLiters: waterLiters,
                                  targetLiters: targetLiters,
                                  height: 220.0,
                                  onAddPressed: () => _showWaterLogBottomSheet(
                                      context,
                                      isAdding: true),
                                  onRemovePressed: () =>
                                      _showWaterLogBottomSheet(context,
                                          isAdding: false),
                                  onLongPress: () => _showWaterLogBottomSheet(
                                      context,
                                      isAdding: true),
                                ),
                              ),
                              const SizedBox(height: 108),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),

          // Layer 5: Floating Bottom Bar
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(35),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    border: Border.all(
                      color: currentRank.primaryColor.withOpacity(0.25),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(35),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.dashboard_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                        },
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.favorite_outline,
                          color: Colors.white54,
                          size: 26,
                        ),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (BuildContext context) =>
                                  const HealthGainsScreen(),
                            ),
                          );
                        },
                      ),
                      // Custom SOS Button
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          ref.read(breathingProvider.notifier).startExercise();
                        },
                        onLongPress: () {
                          HapticFeedback.heavyImpact();
                          _showUrgeDialog(context);
                        },
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.redAccent.withOpacity(0.2),
                            border: Border.all(
                              color: Colors.redAccent,
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.redAccent.withOpacity(0.5),
                                blurRadius: 15,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text(
                              "SOS",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.leaderboard_rounded,
                          color: Colors.white54,
                          size: 26,
                        ),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (BuildContext context) =>
                                  const AnalyticsDashboard(),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.emoji_events_rounded,
                          color: Colors.white54,
                          size: 26,
                        ),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (BuildContext context) =>
                                  const AchievementsScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WaterBottomSheetContent extends ConsumerStatefulWidget {
  final bool isAdding;

  const _WaterBottomSheetContent({
    required this.isAdding,
  });

  @override
  ConsumerState<_WaterBottomSheetContent> createState() =>
      __WaterBottomSheetContentState();
}

class __WaterBottomSheetContentState
    extends ConsumerState<_WaterBottomSheetContent> {
  late final TextEditingController _customAmountController;
  late final FocusNode _focusNode;
  bool _showSettings = false;

  @override
  void initState() {
    super.initState();
    _customAmountController = TextEditingController();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _customAmountController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _handleWaterAction(int amount) async {
    HapticFeedback.lightImpact();
    if (widget.isAdding) {
      await ref.read(waterIntakeProvider.notifier).addWaterMl(amount);
    } else {
      await ref.read(waterIntakeProvider.notifier).subtractWaterMl(amount);
    }

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Widget _buildWaterPresetButton({
    required int amount,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: InkWell(
          onTap: () => _handleWaterAction(amount),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: color.withOpacity(0.3),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(height: 6),
                Text(
                  "$amount ml",
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: const TextStyle(color: Colors.white54, fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color actionColor = widget.isAdding ? Colors.cyanAccent : Colors.redAccent;
    final String actionTitle = widget.isAdding ? "SU EKLE" : "SU AZALT";

    final currentSettings = ref.watch(waterSettingsProvider);
    final String reminderTimeFormatted =
        "${currentSettings.reminderHour.toString().padLeft(2, '0')}:${currentSettings.reminderMinute.toString().padLeft(2, '0')}";

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(35),
          ),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF0F1115).withOpacity(0.92),
                border: Border(
                  top: BorderSide(
                    color: actionColor.withOpacity(0.4),
                    width: 1.5,
                  ),
                ),
              ),
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Drag Handle
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),

                    // Header Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _showSettings ? "SU AYARLARI" : actionTitle,
                          style: TextStyle(
                            color: _showSettings
                                ? Colors.white
                                : actionColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            _showSettings
                                ? Icons.water_drop_rounded
                                : Icons.settings_rounded,
                            color: _showSettings
                                ? Colors.cyanAccent
                                : Colors.white54,
                          ),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            if (mounted) {
                              setState(() {
                                _showSettings = !_showSettings;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    if (!_showSettings) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildWaterPresetButton(
                            amount: 200,
                            label: "Bardak",
                            icon: Icons.local_drink_rounded,
                            color: actionColor,
                          ),
                          _buildWaterPresetButton(
                            amount: 330,
                            label: "Kutu",
                            icon: Icons.local_cafe_rounded,
                            color: actionColor,
                          ),
                          _buildWaterPresetButton(
                            amount: 500,
                            label: "Şişe",
                            icon: Icons.water_drop_rounded,
                            color: actionColor,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Custom input row
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _customAmountController,
                              focusNode: _focusNode,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                              decoration: InputDecoration(
                                hintText: "Özel miktar (ml)",
                                hintStyle: const TextStyle(
                                    color: Colors.white38, fontSize: 14),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.05),
                                prefixIcon: Icon(
                                  widget.isAdding
                                      ? Icons.add_rounded
                                      : Icons.remove_rounded,
                                  color: actionColor.withOpacity(0.7),
                                  size: 20,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide:
                                      const BorderSide(color: Colors.white10),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                      color:
                                          actionColor.withOpacity(0.5)),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          InkWell(
                            onTap: () async {
                              final int? amount = int.tryParse(
                                  _customAmountController.text);
                              if (amount != null && amount > 0) {
                                await _handleWaterAction(amount);
                              }
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 14),
                              decoration: BoxDecoration(
                                color: actionColor.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: actionColor.withOpacity(0.4)),
                              ),
                              child: Text(
                                "ONAYLA",
                                style: GoogleFonts.plusJakartaSans(
                                  color: actionColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ] else ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Günlük Hedef",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                "${currentSettings.dailyTargetMl} ml",
                                style: const TextStyle(
                                  color: Colors.lightBlueAccent,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline,
                                    color: Colors.white70),
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  final newTarget =
                                      (currentSettings.dailyTargetMl - 250)
                                          .clamp(1500, 4000);
                                  ref
                                      .read(waterSettingsProvider.notifier)
                                      .updateTarget(newTarget);
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline,
                                    color: Colors.white70),
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  final newTarget =
                                      (currentSettings.dailyTargetMl + 250)
                                          .clamp(1500, 4000);
                                  ref
                                      .read(waterSettingsProvider.notifier)
                                      .updateTarget(newTarget);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(color: Colors.white10, height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Eksik Bildirimi",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Switch(
                            value: currentSettings.isReminderEnabled,
                            activeColor: Colors.lightBlueAccent,
                            onChanged: (bool value) {
                              HapticFeedback.lightImpact();
                              ref
                                  .read(waterSettingsProvider.notifier)
                                  .toggleReminder(value);
                            },
                          ),
                        ],
                      ),
                      const Divider(color: Colors.white10, height: 12),
                      InkWell(
                        onTap: currentSettings.isReminderEnabled
                            ? () async {
                                HapticFeedback.lightImpact();
                                final TimeOfDay? picked =
                                    await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay(
                                    hour: currentSettings.reminderHour,
                                    minute: currentSettings.reminderMinute,
                                  ),
                                  builder:
                                      (BuildContext context, Widget? child) {
                                    return Theme(
                                      data: ThemeData.dark().copyWith(
                                        colorScheme: const ColorScheme.dark(
                                          primary: Colors.purpleAccent,
                                          onPrimary: Colors.white,
                                          surface: Color(0xFF1E1E2C),
                                          onSurface: Colors.white,
                                        ),
                                        textButtonTheme: TextButtonThemeData(
                                          style: TextButton.styleFrom(
                                              foregroundColor:
                                                  Colors.purpleAccent),
                                        ),
                                      ),
                                      child: child!,
                                    );
                                  },
                                );
                                if (picked != null) {
                                  ref
                                      .read(waterSettingsProvider.notifier)
                                      .updateReminderTime(
                                          picked.hour, picked.minute);
                                }
                              }
                            : null,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Hatırlatma Saati",
                                style: TextStyle(
                                  color: currentSettings.isReminderEnabled
                                      ? Colors.white
                                      : Colors.white38,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                reminderTimeFormatted,
                                style: TextStyle(
                                  color: currentSettings.isReminderEnabled
                                      ? Colors.lightBlueAccent
                                      : Colors.white38,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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
