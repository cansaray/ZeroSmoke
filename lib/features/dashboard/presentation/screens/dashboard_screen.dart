import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zero_smoke/core/navigation/app_router.dart';
import 'package:zero_smoke/core/navigation/navigation_provider.dart';
import 'package:zero_smoke/core/services/auth_cleanup_service.dart';
import 'package:zero_smoke/core/services/home_widget_service.dart';
import 'package:zero_smoke/core/services/preferences_service.dart';
import 'package:zero_smoke/core/ui/animations/breathing_circle.dart';
import 'package:zero_smoke/core/services/notification_service.dart';
import 'package:zero_smoke/core/utils/currency_formatter.dart';
import 'package:zero_smoke/features/achievements/presentation/providers/medal_ceremony_provider.dart';
import 'package:zero_smoke/features/achievements/presentation/screens/achievements_screen.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/focus_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/milestone_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/mood_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/stats_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/water_intake_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/willpower_streak_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/urge_log_dialog.dart';
import '../widgets/zen_mode/zen_view_widget.dart';
import 'package:zero_smoke/core/services/audio_service.dart';
import '../providers/hero_timer_style_provider.dart';
import '../widgets/water_capsule_widget.dart';
import '../widgets/glass_sphere_sos_button.dart';
import 'health_gains_screen.dart';
import 'analytics_dashboard.dart';
import '../widgets/medal_ceremony_overlay.dart';
import 'main_navigation_screen.dart';

/// Zero Smoke Gamification Rank Tier Model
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
        primaryColor: Color(0xFF8B5CF6),
        secondaryColor: Color(0xFF6D28D9),
        icon: Icons.all_inclusive_rounded,
      );
    } else if (days >= 365) {
      return const GamificationRank(
        title: "ÇELİK İRADE",
        phaseName: "STEEL WILL",
        primaryColor: Color(0xFFEF4444),
        secondaryColor: Color(0xFFB91C1C),
        icon: Icons.local_fire_department_rounded,
      );
    } else if (days >= 270) {
      return const GamificationRank(
        title: "KORUYUCU",
        phaseName: "PROTECTOR",
        primaryColor: Color(0xFFF59E0B),
        secondaryColor: Color(0xFFD97706),
        icon: Icons.shield_moon_rounded,
      );
    } else if (days >= 180) {
      return const GamificationRank(
        title: "SAF NEFES",
        phaseName: "PURE BREATH",
        primaryColor: Color(0xFFE2E8F0),
        secondaryColor: Color(0xFF94A3B8),
        icon: Icons.diamond_rounded,
      );
    } else if (days >= 90) {
      return const GamificationRank(
        title: "EGEMENLİK",
        phaseName: "SOVEREIGNTY",
        primaryColor: Color(0xFF6366F1),
        secondaryColor: Color(0xFF4338CA),
        icon: Icons.workspace_premium_rounded,
      );
    } else if (days >= 30) {
      return const GamificationRank(
        title: "YÜKSELİŞ",
        phaseName: "ASCENSION",
        primaryColor: Color(0xFF3B82F6),
        secondaryColor: Color(0xFF1D4ED8),
        icon: Icons.military_tech_rounded,
      );
    } else if (days >= 14) {
      return const GamificationRank(
        title: "DİRİLİŞ",
        phaseName: "RESURRECTION",
        primaryColor: Color(0xFF10B981),
        secondaryColor: Color(0xFF047857),
        icon: Icons.eco_rounded,
      );
    } else if (days >= 7) {
      return const GamificationRank(
        title: "SAVAŞÇI",
        phaseName: "WARRIOR",
        primaryColor: Color(0xFF14B8A6),
        secondaryColor: Color(0xFF0F766E),
        icon: Icons.shield_rounded,
      );
    } else if (days >= 3) {
      return const GamificationRank(
        title: "ARINMA",
        phaseName: "PURIFICATION",
        primaryColor: Color(0xFF06B6D4),
        secondaryColor: Color(0xFF0369A1),
        icon: Icons.water_drop_rounded,
      );
    } else if (days >= 1) {
      return const GamificationRank(
        title: "DİRENİŞ",
        phaseName: "RESISTANCE",
        primaryColor: Color(0xFF38BDF8),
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

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver, RouteAware {
  late final AnimationController _appearanceController;
  late final ScrollController _scrollController;
  late final PageController _heroTimerPageController;
  int _heroTimerPageIndex = 0;
  StreamSubscription? _accelerometerSubscription;
  DateTime _lastAccelTime = DateTime.fromMillisecondsSinceEpoch(0);
  int _tapIndex = 0; // 0: Dumansız Zaman, 1: Kazanılan Ömür, 2: İçilmeyen Sigara, 3: Toplam Tasarruf

  bool _isZenMode = false;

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
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController = ScrollController();
    _heroTimerPageController = PageController();
    _appearanceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();

    _initFocusSensor();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndPromptDailyMoodLog();
      final QuitStats? stats = ref.read(quitStatsProvider).value;
      if (stats != null) {
        final int days = stats.duration.inDays;
        final int hours = stats.duration.inHours % 24;
        final double waterLiters = ref.read(waterIntakeProvider);
        final int targetWaterMl = ref.read(waterSettingsProvider).dailyTargetMl;
        final double targetLiters = targetWaterMl / 1000.0;
        final PreferencesService prefService =
            ref.read(preferencesServiceProvider);
        HomeWidgetService.updateWidgetIfEnabled(
          ref: ref,
          days: days,
          hours: hours,
          waterLiters: waterLiters,
          targetLiters: targetLiters,
          prefService: prefService,
        );
      }
    });
  }

  String _getGreetingText(WidgetRef ref) {
    const String userName = "Kadir";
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
        return "TOPLAM TASARRUF";
      default:
        return "DUMANSIZ ZAMAN";
    }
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
    _heroTimerPageController.dispose();
    super.dispose();
  }

  Future<void> _pickCustomAudio() async {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content:
              Text("Ses seçme özelliği için 'file_picker' paketi gereklidir.")),
    );
  }

  void _handleQuickAddWater(int amount) async {
    HapticFeedback.mediumImpact();
    ref.read(audioServiceProvider).playWaterDropSound();
    await ref.read(waterIntakeProvider.notifier).addWaterMl(amount);

    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: <Widget>[
            const Icon(Icons.water_drop_rounded, color: Colors.cyanAccent, size: 20),
            const SizedBox(width: 10),
            Text(
              "💧 $amount ml su eklendi",
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Colors.white,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0F172A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.cyanAccent, width: 0.5),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleQuickSubtractWater(int amount) async {
    HapticFeedback.mediumImpact();
    ref.read(audioServiceProvider).playWaterDropSound();
    await ref.read(waterIntakeProvider.notifier).subtractWaterMl(amount);

    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: <Widget>[
            const Icon(Icons.undo_rounded, color: Colors.amberAccent, size: 20),
            const SizedBox(width: 10),
            Text(
              "↩ $amount ml geri alındı",
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Colors.white,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0F172A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.amberAccent, width: 0.5),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: const Duration(seconds: 2),
      ),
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

  static const String _prefDailyMoodKey = 'last_daily_mood_log_date';

  Future<void> _checkAndPromptDailyMoodLog() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final DateTime now = DateTime.now();
      final String todayStr =
          "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

      final String? lastLoggedDate = prefs.getString(_prefDailyMoodKey);

      if (lastLoggedDate != todayStr && mounted) {
        await prefs.setString(_prefDailyMoodKey, todayStr);

        if (!mounted) return;

        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: <Widget>[
                const Icon(Icons.psychology_rounded,
                    color: Colors.cyanAccent, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Günün Ruh Hali Kaydı: Bugün kendinizi nasıl hissediyorsunuz?",
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF0F172A),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            duration: const Duration(seconds: 4),
          ),
        );

        _showGlassmorphicMoodBottomSheet(context);
      }
    } catch (e) {
      debugPrint("DashboardScreen: Error checking daily mood prompt: $e");
    }
  }

  Future<void> _markDailyMoodLogged() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final DateTime now = DateTime.now();
      final String todayStr =
          "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
      await prefs.setString(_prefDailyMoodKey, todayStr);
    } catch (e) {
      debugPrint("DashboardScreen: Error marking daily mood logged: $e");
    }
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
                                _markDailyMoodLogged();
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

  /// Returns theme color for current Hero Timer page (0: Cyan, 1: Emerald, 2: Amber, 3: Gold)
  Color _getPageThemeColor(int index, Color fallback) {
    switch (index) {
      case 0:
        return const Color(0xFF00E5FF); // Neon Cyan
      case 1:
        return const Color(0xFF10B981); // Emerald Green
      case 2:
        return const Color(0xFFFF9100); // Amber / Orange
      case 3:
        return const Color(0xFFFFD700); // Gold / Yellow
      default:
        return fallback;
    }
  }

  /// Returns page title for Hero Timer
  String _getPageTitle(int index) {
    switch (index) {
      case 0:
        return "DUMANSIZ ZAMAN";
      case 1:
        return "KAZANILAN ÖMÜR";
      case 2:
        return "İÇİLMEYEN SİGARA";
      case 3:
        return "TOPLAM TASARRUF";
      default:
        return "DUMANSIZ ZAMAN";
    }
  }

  /// Returns page icon for Hero Timer
  IconData _getPageIcon(int index) {
    switch (index) {
      case 0:
        return Icons.timer_rounded;
      case 1:
        return Icons.favorite_rounded;
      case 2:
        return Icons.smoke_free_rounded;
      case 3:
        return Icons.account_balance_wallet_rounded;
      default:
        return Icons.timer_rounded;
    }
  }

  /// Opens the Hero Timer Style Selection Bottom Sheet
  /// Opens the Hero Timer Style Selection Bottom Sheet using a Bento Grid Layout
  void _showTimerStyleMenu(BuildContext context, WidgetRef ref) {
    HapticFeedback.mediumImpact();
    final currentStyle = ref.watch(heroTimerStyleProvider);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          decoration: BoxDecoration(
            color: const Color(0xFF131B26),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border.all(
              color: Colors.white.withOpacity(0.12),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Drag Indicator Handle
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Title & Header Row
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00E5FF).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF00E5FF).withOpacity(0.30),
                        width: 1,
                      ),
                    ),
                    child: const Icon(
                      Icons.palette_rounded,
                      color: Color(0xFF00E5FF),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "TEMALAR",
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Dashboard ve sayaç görünümünü kişiselleştir.",
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // Bento Grid Theme Options
              _buildFullWidthBentoThemeCard(
                context: context,
                ref: ref,
                style: HeroTimerStyle.eclipse,
                currentStyle: currentStyle,
                title: "Eclipse (Bento)",
                subtitle: "Güneş Tutulması",
                icon: Icons.brightness_5_rounded,
                accentColor: const Color(0xFF00E5FF),
              ),

              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }


  Widget _buildFullWidthBentoThemeCard({
    required BuildContext context,
    required WidgetRef ref,
    required HeroTimerStyle style,
    required HeroTimerStyle currentStyle,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
  }) {
    final bool isSelected = style == currentStyle;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        ref.read(heroTimerStyleProvider.notifier).setStyle(style);
        Navigator.pop(context);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? accentColor.withOpacity(0.12)
              : const Color(0xFF1E293B).withOpacity(0.50),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? accentColor : Colors.white.withOpacity(0.10),
            width: isSelected ? 1.8 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: accentColor.withOpacity(0.25),
                    blurRadius: 16,
                    spreadRadius: 1,
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: accentColor.withOpacity(0.30),
                  width: 1,
                ),
              ),
              child: Icon(icon, size: 20, color: accentColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white38,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, size: 12, color: Colors.black),
              )
            else
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white24, width: 1.5),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Master Hero Timer Widget Builder with Full-Width Split Layout & Theme Support
  Widget _buildHeroTimerCard({
    required QuitStats metrics,
    required GamificationRank currentRank,
    required double progressValue,
  }) {
    final Color pageColor = currentRank.primaryColor;

    final BoxDecoration decoration = BoxDecoration(
      color: const Color(0xFF0F172A).withOpacity(0.88),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(
        color: pageColor.withOpacity(0.40),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: pageColor.withOpacity(0.18),
          blurRadius: 20,
          spreadRadius: 1,
        ),
      ],
    );

    return GestureDetector(
      onLongPress: () {
        HapticFeedback.mediumImpact();
        _showTimerStyleMenu(context, ref);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: decoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
                // Header Bar: Dumansız Zaman Title + Mode Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: pageColor.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.timer_rounded,
                            size: 13,
                            color: pageColor,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "DUMANSIZ ZAMAN",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Colors.white70,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      _heroTimerPageIndex == 0 ? "ODAK" : "DETAY",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: pageColor.withOpacity(0.9),
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Swipeable PageView: Page 1 Focus Mode vs Page 2 Detail Mode
                Expanded(
                  child: Consumer(
                    builder: (context, ref, child) {
                      final QuitStats? liveMetrics = ref.watch(quitStatsProvider).value;
                      final Duration liveDuration = liveMetrics?.duration ?? metrics.duration;
                      final int seconds = liveDuration.inSeconds % 60;

                      final int totalDays = liveDuration.inDays;
                      final int years = totalDays ~/ 365;
                      final int remDaysAfterYears = totalDays % 365;
                      final int months = remDaysAfterYears ~/ 30;
                      final int remDaysAfterMonths = remDaysAfterYears % 30;
                      final int weeks = remDaysAfterMonths ~/ 7;
                      final int days = remDaysAfterMonths % 7;
                      final int hours = liveDuration.inHours % 24;
                      final int minutes = liveDuration.inMinutes % 60;

                      return Column(
                        children: [
                          Expanded(
                            child: PageView(
                              controller: _heroTimerPageController,
                              onPageChanged: (index) {
                                setState(() {
                                  _heroTimerPageIndex = index;
                                });
                              },
                              children: [
                                // Page 1: Focus Mode (Minimalist & Apex)
                                _buildFocusModePage(
                                  years: years,
                                  months: months,
                                  weeks: weeks,
                                  days: days,
                                  hours: hours,
                                  minutes: minutes,
                                  seconds: seconds,
                                  primaryColor: pageColor,
                                ),
                                // Page 2: Detail Mode (The Full Breakdown)
                                _buildDetailModePage(
                                  years: years,
                                  months: months,
                                  weeks: weeks,
                                  days: days,
                                  hours: hours,
                                  minutes: minutes,
                                  seconds: seconds,
                                  primaryColor: pageColor,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Minimalist Page Indicator
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(2, (index) {
                              final bool isActive = _heroTimerPageIndex == index;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                width: isActive ? 16 : 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(3),
                                  color: isActive ? pageColor : Colors.white24,
                                ),
                              );
                            }),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
      ),
    );
  }

  /// Page 1: Focus Mode (Minimalist & Apex + 3D Seconds Counter)
  Widget _buildFocusModePage({
    required int years,
    required int months,
    required int weeks,
    required int days,
    required int hours,
    required int minutes,
    required int seconds,
    required Color primaryColor,
  }) {
    final List<int> rawValues = [years, months, weeks, days, hours, minutes];
    final List<String> unitLabels = ['YIL', 'AY', 'HAFTA', 'GÜN', 'SAAT', 'DAKİKA'];

    int apexIndex = 5;
    for (int i = 0; i < rawValues.length; i++) {
      if (rawValues[i] > 0) {
        apexIndex = i;
        break;
      }
    }
    final String apexUnit = unitLabels[apexIndex];

    return Stack(
      children: [
        // 1. Circle & Orbiting Comet (Belongs to Page 1 so it swipes seamlessly without lag)
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _EclipseRingPainter(
                ringColor: primaryColor,
                backgroundColor: const Color(0xFF0F172A),
              ),
            ),
          ),
        ),
        _OrbitalCometWidget(primaryColor: primaryColor),

        // 2. Vertical Watermark (Strictly constrained between Top Sub-HUD Y=68 and Bottom Sub-HUD Y=Height-68)
        Positioned(
          top: 68.0,
          bottom: 68.0,
          left: 0,
          right: 0,
          child: Align(
            alignment: const Alignment(-0.15, 0.0),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: RotatedBox(
                quarterTurns: 3,
                child: Text(
                  apexUnit.toUpperCase(),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: Colors.white.withOpacity(0.15),
                    letterSpacing: 4.0,
                  ),
                ),
              ),
            ),
          ),
        ),

        // 3. Main Content (Apex Number + Seconds Counter)
        Center(
          child: Row(
            children: [
              Expanded(
                flex: 11,
                child: _buildFocusModeLeft(
                  years: years,
                  months: months,
                  weeks: weeks,
                  days: days,
                  hours: hours,
                  minutes: minutes,
                  primaryColor: primaryColor,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                flex: 9,
                child: _buildMassive3DSecondsCounter(seconds, primaryColor),
              ),
            ],
          ),
        ),

        // 4. Top Anchor: Hour Sub-HUD (top: 38.0)
        Positioned(
          top: 38.0,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                hours.toString().padLeft(2, '0'),
                style: GoogleFonts.rajdhani(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Text(
                "SAAT",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: Colors.white.withOpacity(0.3),
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),

        // 5. Bottom Anchor: Minute Sub-HUD (bottom: 38.0)
        Positioned(
          bottom: 38.0,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                minutes.toString().padLeft(2, '0'),
                style: GoogleFonts.rajdhani(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Text(
                "DAKİKA",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: Colors.white.withOpacity(0.3),
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Left Side Helper for Focus Mode: Apex Number
  Widget _buildFocusModeLeft({
    required int years,
    required int months,
    required int weeks,
    required int days,
    required int hours,
    required int minutes,
    required Color primaryColor,
  }) {
    final List<int> rawValues = [years, months, weeks, days, hours, minutes];

    // 1. Apex Value Calculation
    int apexIndex = 5;
    for (int i = 0; i < rawValues.length; i++) {
      if (rawValues[i] > 0) {
        apexIndex = i;
        break;
      }
    }

    final int apexValue = rawValues[apexIndex];

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.center,
      child: Text(
        '$apexValue',
        textAlign: TextAlign.center,
        style: GoogleFonts.rajdhani(
          fontSize: 84,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          letterSpacing: -1.0,
          fontFeatures: const <FontFeature>[
            FontFeature.tabularFigures(),
          ],
          shadows: <Shadow>[
            Shadow(
              color: primaryColor.withOpacity(0.95),
              blurRadius: 28,
            ),
            Shadow(
              color: primaryColor.withOpacity(0.60),
              offset: const Offset(0, 0),
              blurRadius: 12,
            ),
            Shadow(
              color: Colors.black.withOpacity(0.90),
              offset: const Offset(2, 3),
              blurRadius: 6,
            ),
          ],
        ),
      ),
    );
  }

  /// Page 2: Detail Mode (Master-Bento Grid)
  Widget _buildDetailModePage({
    required int years,
    required int months,
    required int weeks,
    required int days,
    required int hours,
    required int minutes,
    required int seconds,
    required Color primaryColor,
  }) {
    final List<Map<String, dynamic>> units = [
      {'unit': 'YIL', 'val': '$years', 'active': years > 0},
      {'unit': 'AY', 'val': '$months', 'active': months > 0},
      {'unit': 'HAFTA', 'val': '$weeks', 'active': weeks > 0},
      {'unit': 'GÜN', 'val': '$days', 'active': days > 0},
      {'unit': 'SAAT', 'val': hours.toString().padLeft(2, '0'), 'active': hours > 0 || days > 0 || months > 0 || years > 0},
      {'unit': 'DAKİKA', 'val': minutes.toString().padLeft(2, '0'), 'active': minutes > 0 || hours > 0 || days > 0 || months > 0 || years > 0},
      {'unit': 'SANİYE', 'val': seconds.toString().padLeft(2, '0'), 'active': true},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Row 1: YIL (Master Row)
          Expanded(
            flex: 1,
            child: Row(
              children: [
                Expanded(child: _buildMasterUnitTile(val: units[0]['val'], unit: units[0]['unit'], isActive: units[0]['active'], primaryColor: primaryColor)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Row 2: AY, HAFTA, GÜN (Mid Macros)
          Expanded(
            flex: 1,
            child: Row(
              children: [
                Expanded(child: _buildDetailUnitTile(val: units[1]['val'], unit: units[1]['unit'], isActive: units[1]['active'], primaryColor: primaryColor)),
                const SizedBox(width: 8),
                Expanded(child: _buildDetailUnitTile(val: units[2]['val'], unit: units[2]['unit'], isActive: units[2]['active'], primaryColor: primaryColor)),
                const SizedBox(width: 8),
                Expanded(child: _buildDetailUnitTile(val: units[3]['val'], unit: units[3]['unit'], isActive: units[3]['active'], primaryColor: primaryColor)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Row 3: SAAT, DAKİKA, SANİYE (Micro Macros)
          Expanded(
            flex: 1,
            child: Row(
              children: [
                Expanded(child: _buildDetailUnitTile(val: units[4]['val'], unit: units[4]['unit'], isActive: units[4]['active'], primaryColor: primaryColor)),
                const SizedBox(width: 8),
                Expanded(child: _buildDetailUnitTile(val: units[5]['val'], unit: units[5]['unit'], isActive: units[5]['active'], primaryColor: primaryColor)),
                const SizedBox(width: 8),
                Expanded(child: _buildDetailUnitTile(val: units[6]['val'], unit: units[6]['unit'], isActive: units[6]['active'], primaryColor: primaryColor, isLive: true)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailUnitTile({
    required String val,
    required String unit,
    required bool isActive,
    required Color primaryColor,
    bool isLive = false,
  }) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: isActive ? 1.0 : 0.3,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        decoration: BoxDecoration(
          color: const Color(0xFF131B26).withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white12,
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              val,
              style: GoogleFonts.rajdhani(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFeatures: const <FontFeature>[
                  FontFeature.tabularFigures(),
                ],
                shadows: isLive
                    ? <Shadow>[
                        Shadow(
                          color: primaryColor.withOpacity(0.8),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              unit.toUpperCase(),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: Colors.white54,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMasterUnitTile({
    required String val,
    required String unit,
    required bool isActive,
    required Color primaryColor,
  }) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: isActive ? 1.0 : 0.3,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: const Color(0xFF131B26).withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white12,
            width: 1,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.contain,
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                val,
                style: GoogleFonts.rajdhani(
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                unit.toUpperCase(),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white54,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Right Side Helper: Massive Dynamic 3D Seconds Counter (Reduced 10% to 126pt)
  Widget _buildMassive3DSecondsCounter(int seconds, Color primaryColor) {
    return Center(
      child: FittedBox(
        fit: BoxFit.contain,
        child: Text(
          seconds.toString().padLeft(2, '0'),
          style: GoogleFonts.rajdhani(
            fontSize: 126,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: -3,
            shadows: [
              Shadow(
                color: primaryColor.withOpacity(0.85),
                blurRadius: 36,
              ),
              Shadow(
                color: primaryColor.withOpacity(0.50),
                offset: const Offset(3, 5),
                blurRadius: 14,
              ),
              Shadow(
                color: Colors.black.withOpacity(0.90),
                offset: const Offset(4, 7),
                blurRadius: 8,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 3. Right Column: Pure Data Compact Bento Card (No Icons, Pure Typography)
  Widget _buildCompactBentoCard({
    required String title,
    required String value,
    required Color accentColor,
    required Color pageColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF131B26).withOpacity(0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: accentColor.withOpacity(0.30),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.10),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 9.0,
                fontWeight: FontWeight.w700,
                color: Colors.white54,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 2),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: GoogleFonts.rajdhani(
                    fontSize: 24, // Significantly increased (from 16)
                    fontWeight: FontWeight.w900, // Dominant weight
                    color: Colors.white,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Bottom Navigation Item with Interactive Glowing Selection Pill
  Widget _buildBottomNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: isSelected ? 1.08 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF00E5FF).withOpacity(0.18)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF00E5FF).withOpacity(0.40)
                  : Colors.transparent,
              width: 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFF00E5FF).withOpacity(0.25),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ]
                : [],
          ),
          child: Icon(
            isSelected ? activeIcon : icon,
            color: isSelected ? const Color(0xFF00E5FF) : Colors.white54,
            size: 22,
          ),
        ),
      ),
    );
  }

  // Shared Dot Indicator
  Widget _buildDotIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        final bool isActive = index == _tapIndex;
        return GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            setState(() {
              _tapIndex = index;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: isActive ? 16 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: isActive ? Colors.white : Colors.white24,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFocusMode = ref.watch(isFocusModeProvider);
    const Color backgroundColor = Color(0xFF0B1019);

    if (isFocusMode) {
      return Scaffold(
        backgroundColor: backgroundColor,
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

    final GamificationRank currentRank =
        GamificationRank.fromDuration(metrics.duration);
    final double waterLiters = ref.watch(waterIntakeProvider);
    final int targetWaterMl = ref.watch(waterSettingsProvider).dailyTargetMl;
    final double targetLiters = targetWaterMl / 1000.0;

    final double progressValue =
        ((metrics.duration.inSeconds % 86400) / 86400.0).clamp(0.02, 1.0);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          // Background Gradients
          Positioned(
            top: -60,
            right: -60,
            child: RepaintBoundary(
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 120, sigmaY: 120),
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: currentRank.primaryColor.withOpacity(0.18),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 120,
            left: -80,
            child: RepaintBoundary(
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 120, sigmaY: 120),
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF00E5FF).withOpacity(0.12),
                  ),
                ),
              ),
            ),
          ),

          // Main Single-Screen Non-Scrollable Viewport
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  // 1. Top Header Bar (Greeting & Menu)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Left: Leaf Badge + Greeting
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F2B2B),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF00E5FF).withOpacity(0.4),
                                width: 1,
                              ),
                            ),
                            child: const Icon(
                              Icons.air_rounded,
                              color: Color(0xFF00E5FF),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _getGreetingText(ref),
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),

                      // Right: Hamburger Menu
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.12),
                            width: 1,
                          ),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(
                            Icons.segment_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            showTopDownNavigationMenu(context, ref);
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // 2. Main Single-Screen Viewport Content
                  Expanded(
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
                            children: [
                              // Top Medal Ceremony Overlay (if active)
                              if (ceremonyState.isCeremonyActive &&
                                  ceremonyState.ceremonyMedal != null) ...[
                                MedalCeremonyOverlay(
                                  medal: ceremonyState.ceremonyMedal!,
                                  quitDate: metrics.startDate,
                                  userName: "Kadir",
                                  onAccept: () {
                                    ref
                                        .read(medalCeremonyNotifierProvider.notifier)
                                        .acceptCeremony();
                                  },
                                ),
                                const SizedBox(height: 10),
                              ],

                              // 2. Top Section: The Time Focal Point (Full Width)
                              Expanded(
                                flex: 5,
                                child: _buildHeroTimerCard(
                                  metrics: metrics,
                                  currentRank: currentRank,
                                  progressValue: progressValue,
                                ),
                              ),

                              const SizedBox(height: 10),

                              // 3. Middle Section: Water Tracker + 3 Stacked Metric Cards
                              Expanded(
                                flex: 4,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    // Left Column: Water Capsule + Vertical Quick Water Strip
                                    Expanded(
                                      flex: 1,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 10),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF131B26).withOpacity(0.85),
                                          borderRadius: BorderRadius.circular(22),
                                          border: Border.all(
                                            color: const Color(0xFF10B981).withOpacity(0.4),
                                            width: 1.2,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            // Water Capsule Tube
                                            Expanded(
                                              flex: 5,
                                              child: WaterCapsuleWidget(
                                                currentLiters: waterLiters,
                                                targetLiters: targetLiters,
                                                onTap: () => _showWaterLogBottomSheet(
                                                    context,
                                                    isAdding: true),
                                                onLongPress: () => _showWaterLogBottomSheet(
                                                    context,
                                                    isAdding: true),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            // Vertical Water Quick Action Strip
                                            Expanded(
                                              flex: 4,
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.spaceBetween,
                                                children: [
                                                  _buildQuickWaterItem(
                                                      "200ml", 200, Icons.local_drink_rounded),
                                                  _buildQuickWaterItem(
                                                      "330ml", 330, Icons.local_cafe_rounded),
                                                  _buildQuickWaterItem(
                                                      "500ml", 500, Icons.water_drop_rounded),
                                                  _buildQuickWaterItem(
                                                      "1000ml", 1000, Icons.water_rounded),
                                                  _buildUndoWaterItem(),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                                    const SizedBox(width: 10),

                                    // Right Column: 3 Metric Cards Stacked Neatly
                                    Expanded(
                                      flex: 1,
                                      child: Column(
                                        children: [
                                          // 1. TOPLAM TASARRUF
                                          Expanded(
                                            child: _buildCompactBentoCard(
                                              title: "TOPLAM TASARRUF",
                                              value: CurrencyFormatter.format(metrics.savedMoney),
                                              accentColor: const Color(0xFF10B981),
                                              pageColor: currentRank.primaryColor,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          // 2. KAZANILAN ÖMÜR
                                          Expanded(
                                            child: _buildCompactBentoCard(
                                              title: "KAZANILAN ÖMÜR",
                                              value: _formatLifeRegained(metrics.lifeRegainedMinutes),
                                              accentColor: const Color(0xFFFF2A6D),
                                              pageColor: currentRank.primaryColor,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          // 3. İÇİLMEYEN SİGARA
                                          Expanded(
                                            child: _buildCompactBentoCard(
                                              title: "İÇİLMEYEN SİGARA",
                                              value: CurrencyFormatter.formatInteger(metrics.notSmokedCount, suffix: 'Adet'),
                                              accentColor: const Color(0xFF00E5FF),
                                              pageColor: currentRank.primaryColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 72), // Space for floating bottom nav bar
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),

          // Integrated Bottom Navigation Bar with Interactive Selection & Center Glowing SOS FAB
          Positioned(
            bottom: 12,
            left: 16,
            right: 16,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF131B26).withOpacity(0.85),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.12),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Consumer(
                    builder: (context, ref, child) {
                      final navIndex = ref.watch(navigationIndexProvider);

                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // 1. Dashboard (Home)
                          _buildBottomNavItem(
                            index: 0,
                            icon: Icons.space_dashboard_outlined,
                            activeIcon: Icons.space_dashboard_rounded,
                            isSelected: navIndex == 0,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              ref.read(navigationIndexProvider.notifier).state = 0;
                            },
                          ),

                          // 2. Health Gains (Heart)
                          _buildBottomNavItem(
                            index: 1,
                            icon: Icons.favorite_outline_rounded,
                            activeIcon: Icons.favorite_rounded,
                            isSelected: navIndex == 1,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              ref.read(navigationIndexProvider.notifier).state = 1;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const HealthGainsScreen(),
                                ),
                              );
                            },
                          ),

                          // 3. Center Glowing SOS FAB
                          const GlassSphereSOSButton(),

                          // 4. Analytics
                          _buildBottomNavItem(
                            index: 2,
                            icon: Icons.bar_chart_outlined,
                            activeIcon: Icons.bar_chart_rounded,
                            isSelected: navIndex == 2,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              ref.read(navigationIndexProvider.notifier).state = 2;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AnalyticsDashboard(),
                                ),
                              );
                            },
                          ),

                          // 5. Achievements
                          _buildBottomNavItem(
                            index: 3,
                            icon: Icons.emoji_events_outlined,
                            activeIcon: Icons.emoji_events_rounded,
                            isSelected: navIndex == 3,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              ref.read(navigationIndexProvider.notifier).state = 3;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AchievementsScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickWaterItem(String label, int amountMl, IconData bottleIcon) {
    return GestureDetector(
      onTap: () => _handleQuickAddWater(amountMl),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withOpacity(0.08),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              bottleIcon,
              color: const Color(0xFF00E5FF),
              size: 16,
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUndoWaterItem() {
    return GestureDetector(
      onTap: () => _handleQuickSubtractWater(200),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.amberAccent.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.amberAccent.withOpacity(0.25),
            width: 1,
          ),
        ),
        child: const Center(
          child: Icon(
            Icons.undo_rounded,
            color: Colors.amberAccent,
            size: 18,
          ),
        ),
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
      _WaterBottomSheetContentState();
}

class _WaterBottomSheetContentState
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
    HapticFeedback.mediumImpact();
    ref.read(audioServiceProvider).playWaterDropSound();

    if (widget.isAdding) {
      await ref.read(waterIntakeProvider.notifier).addWaterMl(amount);
    } else {
      await ref.read(waterIntakeProvider.notifier).subtractWaterMl(amount);
    }

    if (!mounted) return;

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();

    final Color accentColor = widget.isAdding ? Colors.cyanAccent : Colors.redAccent;
    final String message = widget.isAdding
        ? "💧 $amount ml su eklendi"
        : "💧 $amount ml su azaltıldı";

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: <Widget>[
            Icon(
              widget.isAdding
                  ? Icons.water_drop_rounded
                  : Icons.remove_circle_outline_rounded,
              color: accentColor,
              size: 20,
            ),
            const SizedBox(width: 10),
            Text(
              message,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Colors.white,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0F172A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: accentColor.withOpacity(0.35),
          ),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color actionColor = widget.isAdding ? Colors.cyanAccent : Colors.redAccent;
    final String actionTitle = widget.isAdding ? "SU EKLE" : "SU AZALT";

    final currentSettings = ref.watch(waterSettingsProvider);

    return SafeArea(
      top: false,
      child: GestureDetector(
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
                  color: const Color(0xFF0F1115).withOpacity(0.95),
                  border: Border(
                    top: BorderSide(
                      color: actionColor.withOpacity(0.4),
                      width: 1.5,
                    ),
                  ),
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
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
                      if (!_showSettings) ...<Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: TextButton(
                                onPressed: () => _handleWaterAction(200),
                                style: TextButton.styleFrom(
                                  backgroundColor: Colors.white.withOpacity(0.08),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                child: const Text("200 ml", style: TextStyle(color: Colors.white)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextButton(
                                onPressed: () => _handleWaterAction(330),
                                style: TextButton.styleFrom(
                                  backgroundColor: Colors.white.withOpacity(0.08),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                child: const Text("330 ml", style: TextStyle(color: Colors.white)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextButton(
                                onPressed: () => _handleWaterAction(500),
                                style: TextButton.styleFrom(
                                  backgroundColor: Colors.white.withOpacity(0.08),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                child: const Text("500 ml", style: TextStyle(color: Colors.white)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: TextField(
                                controller: _customAmountController,
                                focusNode: _focusNode,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                decoration: InputDecoration(
                                  hintText: "Özel miktar (ml)",
                                  hintStyle: const TextStyle(
                                      color: Colors.white38, fontSize: 14),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.05),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 14),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: actionColor,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              onPressed: () async {
                                final int? amount =
                                    int.tryParse(_customAmountController.text);
                                if (amount != null && amount > 0) {
                                  await _handleWaterAction(amount);
                                }
                              },
                              child: const Text("ONAYLA", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ] else ...[
                        // 1. Günlük Hedef Miktar (Daily Target)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Günlük Su Hedefi",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  "${currentSettings.dailyTargetMl} ml (${(currentSettings.dailyTargetMl / 1000).toStringAsFixed(1)} L)",
                                  style: const TextStyle(
                                    color: Color(0xFF00E5FF),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline_rounded,
                                      color: Colors.white70),
                                  onPressed: () {
                                    HapticFeedback.lightImpact();
                                    final newTarget =
                                        (currentSettings.dailyTargetMl - 250)
                                            .clamp(1500, 5000);
                                    ref
                                        .read(waterSettingsProvider.notifier)
                                        .updateTarget(newTarget);
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline_rounded,
                                      color: Colors.white70),
                                  onPressed: () {
                                    HapticFeedback.lightImpact();
                                    final newTarget =
                                        (currentSettings.dailyTargetMl + 250)
                                            .clamp(1500, 5000);
                                    ref
                                        .read(waterSettingsProvider.notifier)
                                        .updateTarget(newTarget);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),

                        const Divider(color: Colors.white12, height: 24),

                        // 2. Periyodik Su Hatırlatıcı (Interval Reminder)
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            "Periyodik Su Hatırlatıcı",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: const Text(
                            "Gün içinde belirli aralıklarla su içme bildirimi gönderir",
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                          ),
                          activeColor: const Color(0xFF00E5FF),
                          value: currentSettings.isIntervalReminderEnabled,
                          onChanged: (bool value) {
                            HapticFeedback.lightImpact();
                            ref
                                .read(waterSettingsProvider.notifier)
                                .toggleIntervalReminder(value);
                          },
                        ),

                        if (currentSettings.isIntervalReminderEnabled) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [1, 2, 3, 4].map((int hours) {
                              final bool isSelected =
                                  currentSettings.intervalHours == hours;
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 3),
                                  child: GestureDetector(
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      ref
                                          .read(waterSettingsProvider.notifier)
                                          .updateIntervalHours(hours);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? const Color(0xFF00E5FF).withOpacity(0.2)
                                            : Colors.white.withOpacity(0.06),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: isSelected
                                              ? const Color(0xFF00E5FF)
                                              : Colors.white10,
                                          width: isSelected ? 1.5 : 1,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          "$hours Saatte 1",
                                          style: TextStyle(
                                            color: isSelected
                                                ? const Color(0xFF00E5FF)
                                                : Colors.white70,
                                            fontSize: 10,
                                            fontWeight: isSelected
                                                ? FontWeight.bold
                                                : FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],

                        const Divider(color: Colors.white12, height: 24),

                        // 3. Hedef Kontrol Bildirimi (Goal Check Reminder)
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            "Günün Sonunda Hedef Kontrolü",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: const Text(
                            "Belirlenen saatte hedef miktar içilmediyse uyarı gönderir",
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                          ),
                          activeColor: const Color(0xFF00E5FF),
                          value: currentSettings.isGoalCheckReminderEnabled,
                          onChanged: (bool value) {
                            HapticFeedback.lightImpact();
                            ref
                                .read(waterSettingsProvider.notifier)
                                .toggleGoalCheckReminder(value);
                          },
                        ),

                        if (currentSettings.isGoalCheckReminderEnabled) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Kontrol Saati",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              GestureDetector(
                                onTap: () async {
                                  HapticFeedback.lightImpact();
                                  final TimeOfDay? picked = await showTimePicker(
                                    context: context,
                                    initialTime: TimeOfDay(
                                      hour: currentSettings.goalCheckHour,
                                      minute: currentSettings.goalCheckMinute,
                                    ),
                                  );
                                  if (picked != null) {
                                    ref
                                        .read(waterSettingsProvider.notifier)
                                        .updateGoalCheckTime(
                                            picked.hour, picked.minute);
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00E5FF).withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFF00E5FF).withOpacity(0.4),
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    "${currentSettings.goalCheckHour.toString().padLeft(2, '0')}:${currentSettings.goalCheckMinute.toString().padLeft(2, '0')}",
                                    style: const TextStyle(
                                      color: Color(0xFF00E5FF),
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ],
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

class _EclipseRingPainter extends CustomPainter {
  final Color ringColor;
  final Color backgroundColor;

  const _EclipseRingPainter({
    required this.ringColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.38;

    if (radius <= 0) return;

    // 1. Deep Outer Diffused Halo Glow (35px Blur Radius expanding outwards)
    final deepGlowPaint = Paint()
      ..color = ringColor.withOpacity(0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18;
    canvas.drawCircle(center, radius + 4, deepGlowPaint);

    // 2. Focused Outer Neon Halo Aura (18px Blur Radius)
    final auraGlowPaint = Paint()
      ..color = ringColor.withOpacity(0.50)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    canvas.drawCircle(center, radius + 2, auraGlowPaint);

    // 3. Sharp, Crisp, Bright Inner Eclipse Border Line
    final innerEdgePaint = Paint()
      ..color = Colors.white.withOpacity(0.90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius, innerEdgePaint);

    // 4. Secondary Neon Accent Outline right against the sharp inner edge
    final accentLinePaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, radius + 0.8, accentLinePaint);
  }

  @override
  bool shouldRepaint(covariant _EclipseRingPainter oldDelegate) {
    return oldDelegate.ringColor != ringColor ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}

class _OrbitalCometWidget extends StatefulWidget {
  final Color primaryColor;
  const _OrbitalCometWidget({required this.primaryColor});

  @override
  State<_OrbitalCometWidget> createState() => _OrbitalCometWidgetState();
}

class _OrbitalCometWidgetState extends State<_OrbitalCometWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    );
    _syncComet();
    _controller.repeat();
  }

  void _syncComet() {
    final now = DateTime.now();
    final ms = (now.second * 1000) + now.millisecond;
    final value = ms / 60000.0;
    _controller.value = value;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final double angle = _controller.value * 2 * math.pi - math.pi / 2;
            return CustomPaint(
              painter: _CometPainter(
                progressAngle: angle,
                color: widget.primaryColor,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CometPainter extends CustomPainter {
  final double progressAngle;
  final Color color;

  _CometPainter({required this.progressAngle, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.38;

    final double x = center.dx + radius * math.cos(progressAngle);
    final double y = center.dy + radius * math.sin(progressAngle);

    final Paint glowPaint = Paint()
      ..color = color
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(x, y), 6.0, glowPaint);
    
    final Paint deepGlowPaint = Paint()
      ..color = color.withOpacity(0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12.0)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(x, y), 12.0, deepGlowPaint);

    final Paint cometPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(x, y), 3.5, cometPaint);
  }

  @override
  bool shouldRepaint(covariant _CometPainter oldDelegate) {
    return oldDelegate.progressAngle != progressAngle || oldDelegate.color != color;
  }
}
