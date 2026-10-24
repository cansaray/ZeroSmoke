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
import 'package:zero_smoke/features/dashboard/models/health_milestone.dart';
import 'package:zero_smoke/features/sharing/presentation/widgets/share_story_widget.dart';
import '../widgets/zen_mode/zen_view_widget.dart';
import 'package:zero_smoke/core/services/audio_service.dart';
import '../providers/hero_timer_style_provider.dart';
import '../widgets/water_capsule_widget.dart';
import '../widgets/glass_sphere_sos_button.dart';
import '../widgets/full_precision_ticker_dialog.dart';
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
  final int level;

  const GamificationRank({
    required this.title,
    required this.phaseName,
    required this.primaryColor,
    required this.secondaryColor,
    required this.icon,
    required this.level,
  });

  static const GamificationRank defaultRank = GamificationRank(
    title: "BAŞLANGIÇ",
    phaseName: "DETOX",
    primaryColor: Color(0xFF38BDF8),
    secondaryColor: Color(0xFF10B981),
    icon: Icons.electric_bolt_rounded,
    level: 1,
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
        level: 11,
      );
    } else if (days >= 365) {
      return const GamificationRank(
        title: "ÇELİK İRADE",
        phaseName: "STEEL WILL",
        primaryColor: Color(0xFFEF4444),
        secondaryColor: Color(0xFFB91C1C),
        icon: Icons.local_fire_department_rounded,
        level: 10,
      );
    } else if (days >= 270) {
      return const GamificationRank(
        title: "KORUYUCU",
        phaseName: "PROTECTOR",
        primaryColor: Color(0xFFF59E0B),
        secondaryColor: Color(0xFFD97706),
        icon: Icons.shield_moon_rounded,
        level: 9,
      );
    } else if (days >= 180) {
      return const GamificationRank(
        title: "SAF NEFES",
        phaseName: "PURE BREATH",
        primaryColor: Color(0xFFE2E8F0),
        secondaryColor: Color(0xFF94A3B8),
        icon: Icons.diamond_rounded,
        level: 8,
      );
    } else if (days >= 90) {
      return const GamificationRank(
        title: "EGEMENLİK",
        phaseName: "SOVEREIGNTY",
        primaryColor: Color(0xFF6366F1),
        secondaryColor: Color(0xFF4338CA),
        icon: Icons.workspace_premium_rounded,
        level: 7,
      );
    } else if (days >= 30) {
      return const GamificationRank(
        title: "YÜKSELİŞ",
        phaseName: "ASCENSION",
        primaryColor: Color(0xFF3B82F6),
        secondaryColor: Color(0xFF1D4ED8),
        icon: Icons.military_tech_rounded,
        level: 6,
      );
    } else if (days >= 14) {
      return const GamificationRank(
        title: "DİRİLİŞ",
        phaseName: "RESURRECTION",
        primaryColor: Color(0xFF10B981),
        secondaryColor: Color(0xFF047857),
        icon: Icons.eco_rounded,
        level: 5,
      );
    } else if (days >= 7) {
      return const GamificationRank(
        title: "SAVAŞÇI",
        phaseName: "WARRIOR",
        primaryColor: Color(0xFF14B8A6),
        secondaryColor: Color(0xFF0F766E),
        icon: Icons.shield_rounded,
        level: 4,
      );
    } else if (days >= 3) {
      return const GamificationRank(
        title: "ARINMA",
        phaseName: "PURIFICATION",
        primaryColor: Color(0xFF06B6D4),
        secondaryColor: Color(0xFF0369A1),
        icon: Icons.water_drop_rounded,
        level: 3,
      );
    } else if (days >= 1) {
      return const GamificationRank(
        title: "DİRENİŞ",
        phaseName: "RESISTANCE",
        primaryColor: Color(0xFF38BDF8),
        secondaryColor: Color(0xFF0284C7),
        icon: Icons.bolt_rounded,
        level: 2,
      );
    } else {
      return const GamificationRank(
        title: "BAŞLANGIÇ",
        phaseName: "İLK ADIM",
        primaryColor: Color(0xFF38BDF8),
        secondaryColor: Color(0xFF0EA5E9),
        icon: Icons.electric_bolt_rounded,
        level: 1,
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
  late final PageController _bentoPageController;
  int _currentBentoPage = 0;
  StreamSubscription? _accelerometerSubscription;
  DateTime _lastAccelTime = DateTime.fromMillisecondsSinceEpoch(0);
  int _tapIndex = 0; // 0: Dumansız Zaman, 1: Kazanılan Ömür, 2: İçilmeyen Sigara, 3: Toplam Tasarruf
  Timer? _greetingTimer;
  bool _showAppName = false;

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
    _bentoPageController = PageController();
    _appearanceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();

    _greetingTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) {
        setState(() {
          _showAppName = !_showAppName;
        });
      }
    });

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
    _greetingTimer?.cancel();
    routeObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    _stopFocusSensor();
    _appearanceController.dispose();
    _scrollController.dispose();
    _bentoPageController.dispose();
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

    return GestureDetector(
      onLongPress: () {
        HapticFeedback.mediumImpact();
        _showTimerStyleMenu(context, ref);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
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

            return _buildFocusModePage(
              years: years,
              months: months,
              weeks: weeks,
              days: days,
              hours: hours,
              minutes: minutes,
              seconds: seconds,
              primaryColor: pageColor,
              progressValue: progressValue,
              liveDuration: liveDuration,
            );
          },
        ),
      ),
    );
  }

  void _showDetailedTimerSheet(BuildContext context, WidgetRef ref, Color primaryColor) {
    final stats = ref.read(quitStatsProvider).value;
    final DateTime startDate = stats?.startDate ?? DateTime.now();
    FullPrecisionTickerDialog.show(context, startDate);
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
    required double progressValue,
    required Duration liveDuration,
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

    bool showTopHour = apexIndex < 4; // SAAT apex değilse yukarıda SAAT'i göster
    bool showBottomMinute = apexIndex < 5; // DAKİKA apex değilse aşağıda DAKİKA'yı göster

    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        _showDetailedTimerSheet(context, ref, primaryColor);
      },
      behavior: HitTestBehavior.opaque,
      child: Stack(
        children: [
          // 1. Circle & Orbiting Star & Progress Arc
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _EclipseRingPainter(
                  ringColor: primaryColor,
                  backgroundColor: const Color(0xFF131B26),
                  progressValue: progressValue,
                ),
              ),
            ),
          ),
          _OrbitalStarWidget(primaryColor: primaryColor),

          // 2. Center Nefes Icon (Exact Geometric Center) & Left Touch Indicator
          Align(
            alignment: Alignment.center,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Transform.translate(
                  offset: const Offset(-36, 0),
                  child: Icon(
                    Icons.touch_app_rounded,
                    color: primaryColor,
                    size: 20,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.60),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                      Shadow(
                        color: primaryColor.withOpacity(0.70),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
                _BreathingNefesIcon(primaryColor: primaryColor),
              ],
            ),
          ),

          // 3. Main Content (Apex Number + Unit + Seconds Counter)
          Center(
            child: Row(
              children: [
                Expanded(
                  flex: 11,
                  child: Center(
                    child: _buildFocusModeLeft(
                      years: years,
                      months: months,
                      weeks: weeks,
                      days: days,
                      hours: hours,
                      minutes: minutes,
                      primaryColor: primaryColor,
                      apexUnit: apexUnit,
                    ),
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

        // 4. Top Anchor: Hour Sub-HUD (Symmetrically Centered - Fixed Width for Text)
        if (showTopHour)
          Positioned(
            top: 38.0,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      hours.toString().padLeft(2, '0'),
                      style: GoogleFonts.rajdhani(
                        fontSize: 42,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                        shadows: [
                          Shadow(color: primaryColor.withOpacity(0.5), blurRadius: 12),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "SAAT",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: Colors.white.withOpacity(0.5),
                        letterSpacing: 2.0,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

        // 5. Bottom Anchor: Minute Sub-HUD (Symmetrically Centered - Fixed Width for Text)
        if (showBottomMinute)
          Positioned(
            bottom: 38.0,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      minutes.toString().padLeft(2, '0'),
                      style: GoogleFonts.rajdhani(
                        fontSize: 42,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                        shadows: [
                          Shadow(color: primaryColor.withOpacity(0.5), blurRadius: 12),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "DAKİKA",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: Colors.white.withOpacity(0.5),
                        letterSpacing: 2.0,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

        // 4. Dynamic Next-Stage Health Orbit Markers
        Builder(
          builder: (context) {
            final activeMilestones = _getDynamicOrbitMilestones(liveDuration);
            return Stack(
              children: [
                if (activeMilestones.isNotEmpty)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: _HealthOrbitMarker(
                      icon: activeMilestones[0].icon,
                      milestone: activeMilestones[0],
                      primaryColor: primaryColor,
                    ),
                  ),
                if (activeMilestones.length > 1)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _HealthOrbitMarker(
                      icon: activeMilestones[1].icon,
                      milestone: activeMilestones[1],
                      primaryColor: primaryColor,
                    ),
                  ),
                if (activeMilestones.length > 2)
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: _HealthOrbitMarker(
                      icon: activeMilestones[2].icon,
                      milestone: activeMilestones[2],
                      primaryColor: primaryColor,
                    ),
                  ),
                if (activeMilestones.length > 3)
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: _HealthOrbitMarker(
                      icon: activeMilestones[3].icon,
                      milestone: activeMilestones[3],
                      primaryColor: primaryColor,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    ),
  );
}

  /// Helper for clean sub-unit text matching SAAT and DAKİKA style
  Widget _buildSubUnitTile(String val, String unit) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          val,
          style: GoogleFonts.rajdhani(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontFeatures: const <FontFeature>[
              FontFeature.tabularFigures(),
            ],
          ),
        ),
        const SizedBox(width: 3),
        Text(
          unit,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 9,
            fontWeight: FontWeight.w800,
            color: Colors.white.withOpacity(0.35),
            letterSpacing: 1.2,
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
    required String apexUnit,
  }) {
    final List<int> rawValues = [years, months, weeks, days, hours, minutes];

    int apexIndex = 5;
    for (int i = 0; i < rawValues.length; i++) {
      if (rawValues[i] > 0) {
        apexIndex = i;
        break;
      }
    }

    final int apexValue = rawValues[apexIndex];

    double unitFontSize;
    switch (apexUnit.toUpperCase()) {
      case 'YIL':
      case 'AY':
        unitFontSize = 32.0; // Yıl ve Ay ifadeleri daha büyük ve belirgin
        break;
      case 'GÜN':
        unitFontSize = 28.0;
        break;
      case 'HAFTA':
      case 'SAAT':
        unitFontSize = 24.0;
        break;
      default: // 'DAKİKA'
        unitFontSize = 20.0; // Uzun kelimelerde dinamik küçültme ile sıfır taşma
        break;
    }

    return Transform.translate(
      offset: const Offset(-24, 0),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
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
              ),
            ),
            const SizedBox(width: 4),
            RotatedBox(
              quarterTurns: 3,
              child: Text(
                apexUnit.toUpperCase(),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: unitFontSize,
                  fontWeight: FontWeight.w900,
                  color: Colors.white.withOpacity(0.35),
                  letterSpacing: 2.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Right Side Helper: Massive Dynamic 3D Seconds Counter
  Widget _buildMassive3DSecondsCounter(int seconds, Color primaryColor) {
    return Center(
      child: FittedBox(
        fit: BoxFit.contain,
        child: Transform.translate(
          offset: const Offset(18, 0),
          child: Text(
            seconds.toString().padLeft(2, '0'),
            style: GoogleFonts.rajdhani(
              fontSize: 126,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -3,
            ),
          ),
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
                    children: [
                      // Left: Mood Emoji Trigger (Swapped from Center of Circular Counter)
                      Padding(
                        padding: const EdgeInsets.only(left: 4.0),
                        child: Consumer(
                          builder: (context, ref, _) {
                            final mood = ref.watch(selectedMoodProvider);
                            final liveMetrics = ref.watch(quitStatsProvider).value;
                            final int currentSeconds = (liveMetrics?.duration.inSeconds ?? 0) % 60;
                            return GestureDetector(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                _showGlassmorphicMoodBottomSheet(context);
                              },
                              behavior: HitTestBehavior.opaque,
                              child: _AnimatedMoodEmoji(
                                emoji: mood?.emoji ?? "😐",
                                level: mood?.level ?? 2,
                                size: 32,
                                seconds: currentSeconds,
                              ),
                            );
                          },
                        ),
                      ),

                      // Center: Animated Greeting / App Name
                      Expanded(
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 1500),
                            switchInCurve: Curves.easeInOutCubic,
                            switchOutCurve: Curves.easeInOutCubic,
                            child: Text(
                              _showAppName ? "Nefes+" : _getGreetingText(ref),
                              key: ValueKey<bool>(_showAppName),
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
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

                              // 2. Top Section: Büyütülmüş Devasa Kronometre (Focal Time Center)
                              Expanded(
                                flex: 6,
                                child: _buildHeroTimerCard(
                                  metrics: metrics,
                                  currentRank: currentRank,
                                  progressValue: progressValue,
                                ),
                              ),

                              const SizedBox(height: 6),

                              // Dynamic Daily Victory & Motivation Card
                              _DailyVictoryCard(
                                metrics: metrics,
                                primaryColor: currentRank.primaryColor,
                              ),

                              const SizedBox(height: 6),

                              // 3. Middle Section: Bento Cards Carousel (Yatay Kaydırılabilir Bento Kartları)
                              Expanded(
                                flex: 4,
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: PageView(
                                        controller: _bentoPageController,
                                        onPageChanged: (int pageIndex) {
                                          setState(() {
                                            _currentBentoPage = pageIndex;
                                          });
                                        },
                                        children: [
                                          // Sayfa 1: Temel Finans & Sağlık Metrikleri
                                          Column(
                                            children: [
                                              Expanded(
                                                child: Row(
                                                  children: [
                                                    Expanded(
                                                      child: _FlipBentoCard(
                                                        title: "TASARRUF",
                                                        value: CurrencyFormatter.format(metrics.savedMoney),
                                                        accentColor: const Color(0xFF10B981),
                                                        pageColor: currentRank.primaryColor,
                                                        trendLabel: "+%12 İvme",
                                                        backfaceDescription: "Geçen haftaya göre tasarruf hızınız artıyor.",
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Expanded(
                                                      child: _FlipBentoCard(
                                                        title: "ÖMÜR KAZANCI",
                                                        value: _formatLifeRegained(metrics.lifeRegainedMinutes),
                                                        accentColor: const Color(0xFFFF2A6D),
                                                        pageColor: currentRank.primaryColor,
                                                        trendLabel: "Harika Gidişat",
                                                        backfaceDescription: "Hücresel yenilenme hedeflerinize ulaşıyorsunuz.",
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Expanded(
                                                child: Row(
                                                  children: [
                                                    Expanded(
                                                      child: _FlipBentoCard(
                                                        title: "DUMANSIZ SİGARA",
                                                        value: CurrencyFormatter.formatInteger(metrics.notSmokedCount, suffix: 'Adet'),
                                                        accentColor: const Color(0xFF00E5FF),
                                                        pageColor: currentRank.primaryColor,
                                                        trendLabel: "Hedef %80",
                                                        backfaceDescription: "Yıllık içilmeyen sigara hedefine yaklaşıyorsunuz.",
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Expanded(
                                                      child: _FlipBentoCard(
                                                        title: "TEMİZ NEFES",
                                                        value: CurrencyFormatter.formatInteger((metrics.notSmokedCount * 0.5).toInt(), suffix: 'L'),
                                                        accentColor: const Color(0xFF8B5CF6),
                                                        pageColor: currentRank.primaryColor,
                                                        trendLabel: "Temiz Oksijen",
                                                        backfaceDescription: "Akciğerlerinize girmesi engellenen duman hacmi.",
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),

                                          // Sayfa 2: İrade, Unvan & Hedef İlerlemesi
                                          Column(
                                            children: [
                                              Expanded(
                                                child: Row(
                                                  children: [
                                                    Expanded(
                                                      child: _FlipBentoCard(
                                                        title: "GÜNCEL UNVAN",
                                                        value: currentRank.title,
                                                        accentColor: currentRank.primaryColor,
                                                        pageColor: currentRank.primaryColor,
                                                        trendLabel: "Rütbe ${currentRank.level}",
                                                        backfaceDescription: "Kararlılığınızla yeni rütbelere ilerliyorsunuz.",
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Expanded(
                                                      child: _FlipBentoCard(
                                                        title: "İRADE STREAK",
                                                        value: "${metrics.days} Gün",
                                                        accentColor: const Color(0xFFF59E0B),
                                                        pageColor: currentRank.primaryColor,
                                                        trendLabel: "Kesintisiz",
                                                        backfaceDescription: "Sigarasız geçirdiğiniz toplam tam gün sayısı.",
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Expanded(
                                                child: Row(
                                                  children: [
                                                    Expanded(
                                                      child: _FlipBentoCard(
                                                        title: "SAĞLIK ARINMASI",
                                                        value: "%${(metrics.targetProgress * 100).toInt()}",
                                                        accentColor: const Color(0xFFEC4899),
                                                        pageColor: currentRank.primaryColor,
                                                        trendLabel: "Kalp & Akciğer",
                                                        backfaceDescription: "Vücudunuzun nikotinden arınma oranı.",
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Expanded(
                                                      child: _FlipBentoCard(
                                                        title: "KAZANÇ GÜCÜ",
                                                        value: "₺${(metrics.savedMoney * 1.2).toInt()}",
                                                        accentColor: const Color(0xFF06B6D4),
                                                        pageColor: currentRank.primaryColor,
                                                        trendLabel: "Yatırım Gücü",
                                                        backfaceDescription: "Bıraktığınız paranın 1 yıllık tahmini yatırım değeri.",
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    // Bento Carousel Nokta Göstergesi (Dots)
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: List.generate(2, (int index) {
                                        final bool isActive = _currentBentoPage == index;
                                        return AnimatedContainer(
                                          duration: const Duration(milliseconds: 300),
                                          curve: Curves.easeInOut,
                                          margin: const EdgeInsets.symmetric(horizontal: 3),
                                          width: isActive ? 18 : 6,
                                          height: 5,
                                          decoration: BoxDecoration(
                                            color: isActive
                                                ? currentRank.primaryColor
                                                : Colors.white.withOpacity(0.20),
                                            borderRadius: BorderRadius.circular(3),
                                            boxShadow: isActive
                                                ? [
                                                    BoxShadow(
                                                      color: currentRank.primaryColor.withOpacity(0.5),
                                                      blurRadius: 6,
                                                    ),
                                                  ]
                                                : [],
                                          ),
                                        );
                                      }),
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
  final double progressValue;

  const _EclipseRingPainter({
    required this.ringColor,
    required this.backgroundColor,
    required this.progressValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.46;

    if (radius <= 0) return;

    // 1. Sharp, Crisp, Bright Inner Eclipse Border Line (Arka plan halkanın tamamı)
    final innerEdgePaint = Paint()
      ..color = Colors.white.withOpacity(0.15) // Sabit halkayı biraz soluk yapalım ki progress belli olsun
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius, innerEdgePaint);

    // 2. Progress Arc (İlerleme Yayı - Yumuşak Neon)
    if (progressValue > 0) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final startAngle = -math.pi / 2; // Yukarıdan başla
      final sweepAngle = 2 * math.pi * progressValue.clamp(0.0, 1.0);

      final progressPaint = Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 4.0); // Neon glow efekti

      canvas.drawArc(rect, startAngle, sweepAngle, false, progressPaint);

      // Üstüne keskin bir çizgi (glow'un ortasındaki parlak çizgi)
      final sharpProgressPaint = Paint()
        ..color = Colors.white.withOpacity(0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, startAngle, sweepAngle, false, sharpProgressPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _EclipseRingPainter oldDelegate) {
    return oldDelegate.ringColor != ringColor ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.progressValue != progressValue;
  }
}

class _OrbitalStarWidget extends StatefulWidget {
  final Color primaryColor;
  const _OrbitalStarWidget({required this.primaryColor});

  @override
  State<_OrbitalStarWidget> createState() => _OrbitalStarWidgetState();
}

class _OrbitalStarWidgetState extends State<_OrbitalStarWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    );
    _syncStar();
    _controller.repeat();
  }

  void _syncStar() {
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
              painter: _CometOrbitalPainter(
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

class _CenterWatermarkIconWidget extends StatefulWidget {
  final int seconds;
  final Color primaryColor;

  const _CenterWatermarkIconWidget({
    required this.seconds,
    required this.primaryColor,
  });

  @override
  State<_CenterWatermarkIconWidget> createState() => _CenterWatermarkIconWidgetState();
}

class _CenterWatermarkIconWidgetState extends State<_CenterWatermarkIconWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _sweepController;
  int _lastSeconds = -1;

  @override
  void initState() {
    super.initState();
    _sweepController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _lastSeconds = widget.seconds;
  }

  @override
  void didUpdateWidget(covariant _CenterWatermarkIconWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.seconds == 0 && _lastSeconds != 0 && _lastSeconds != -1) {
      _sweepController.forward(from: 0.0);
    }
    _lastSeconds = widget.seconds;
  }

  @override
  void dispose() {
    _sweepController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _sweepController,
      builder: (context, child) {
        final double progress = _sweepController.value;
        final bool isSweeping = _sweepController.isAnimating;

        final double sweepPos = -1.8 + (progress * 3.6);
        final double pulseScale = 1.0 + (math.sin(progress * math.pi) * 0.18);
        final double glowBlur = 15.0 + (math.sin(progress * math.pi) * 25.0);

        return Transform.scale(
          scale: isSweeping ? pulseScale : 1.0,
          child: ShaderMask(
            shaderCallback: (Rect bounds) {
              if (!isSweeping) {
                return const LinearGradient(
                  colors: [Colors.white, Colors.white],
                ).createShader(bounds);
              }
              return LinearGradient(
                begin: Alignment(sweepPos - 0.4, -1.0),
                end: Alignment(sweepPos + 0.4, 1.0),
                colors: [
                  Colors.white.withOpacity(0.12),
                  Colors.white,
                  widget.primaryColor,
                  Colors.white,
                  Colors.white.withOpacity(0.12),
                ],
                stops: const [0.0, 0.4, 0.5, 0.6, 1.0],
              ).createShader(bounds);
            },
            blendMode: BlendMode.srcIn,
            child: Icon(
              Icons.air_rounded,
              color: Colors.white.withOpacity(isSweeping ? 0.95 : 0.12),
              size: 90,
              shadows: [
                Shadow(
                  color: widget.primaryColor.withOpacity(isSweeping ? 0.8 : 0.3),
                  blurRadius: glowBlur,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FlipBentoCard extends StatefulWidget {
  final String title;
  final String value;
  final Color accentColor;
  final Color pageColor;
  final String trendLabel;
  final String backfaceDescription;

  const _FlipBentoCard({
    required this.title,
    required this.value,
    required this.accentColor,
    required this.pageColor,
    required this.trendLabel,
    required this.backfaceDescription,
  });

  @override
  State<_FlipBentoCard> createState() => _FlipBentoCardState();
}

class _FlipBentoCardState extends State<_FlipBentoCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isFront = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutBack),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleCard() {
    HapticFeedback.lightImpact();
    if (_isFront) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    _isFront = !_isFront;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleCard,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final angle = _animation.value * math.pi;
          final transform = Matrix4.identity()
            ..setEntry(3, 2, 0.001) // perspective
            ..rotateX(angle); // Yatay 3D Flip (rotateX veya rotateY seçilebilir, X genelde bento'larda şıktır)

          return Transform(
            transform: transform,
            alignment: Alignment.center,
            child: angle >= (math.pi / 2)
                ? Transform(
                    transform: Matrix4.identity()..rotateX(math.pi), // Arka yüzü düzelt
                    alignment: Alignment.center,
                    child: _buildBack(),
                  )
                : _buildFront(),
          );
        },
      ),
    );
  }

  Widget _buildFront() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF131B26).withOpacity(0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.accentColor.withOpacity(0.30),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: widget.accentColor.withOpacity(0.10),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                widget.title,
                maxLines: 1,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 9.0,
                  fontWeight: FontWeight.w700,
                  color: Colors.white54,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  widget.value,
                  style: GoogleFonts.rajdhani(
                    fontSize: 24, // Dominant weight
                    fontWeight: FontWeight.w900,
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

  Widget _buildBack() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: widget.accentColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.accentColor.withOpacity(0.50),
          width: 1.0,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: widget.accentColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.trending_up_rounded, size: 10, color: widget.accentColor),
                    const SizedBox(width: 3),
                    Text(
                      widget.trendLabel,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: widget.accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                widget.backfaceDescription,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.85),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BreathingNefesIcon extends StatefulWidget {
  final Color primaryColor;
  const _BreathingNefesIcon({required this.primaryColor});

  @override
  State<_BreathingNefesIcon> createState() => _BreathingNefesIconState();
}

class _BreathingNefesIconState extends State<_BreathingNefesIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.90, end: 1.15).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );

    _glowAnimation = Tween<double>(begin: 0.30, end: 0.85).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = _scaleAnimation.value;
        final glow = _glowAnimation.value;

        return Transform.scale(
          scale: scale,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: widget.primaryColor.withOpacity(0.35 * glow),
                  blurRadius: 16 * glow,
                  spreadRadius: 2 * glow,
                ),
                BoxShadow(
                  color: const Color(0xFF00E5FF).withOpacity(0.25 * glow),
                  blurRadius: 24 * glow,
                ),
              ],
            ),
            child: ShaderMask(
              shaderCallback: (Rect bounds) {
                return LinearGradient(
                  colors: [
                    widget.primaryColor,
                    const Color(0xFF00E5FF),
                  ],
                ).createShader(bounds);
              },
              child: const Icon(
                Icons.air_rounded,
                color: Colors.white,
                size: 42,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AnimatedMoodEmoji extends StatefulWidget {
  final String emoji;
  final int level;
  final double size;
  final int seconds;

  const _AnimatedMoodEmoji({
    required this.emoji,
    required this.level,
    required this.seconds,
    this.size = 26,
  });

  @override
  State<_AnimatedMoodEmoji> createState() => _AnimatedMoodEmojiState();
}

class _AnimatedMoodEmojiState extends State<_AnimatedMoodEmoji> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
  }

  @override
  void didUpdateWidget(covariant _AnimatedMoodEmoji oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Anında animasyon oynat (emoji değiştiğinde)
    if (oldWidget.emoji != widget.emoji) {
      _controller.forward(from: 0.0);
    }
    // Saniye 0, 15, 30 veya 45 olduğunda ve değer gerçekten değiştiğinde animasyonu tetikle
    if (oldWidget.seconds != widget.seconds) {
      if (widget.seconds == 0 || widget.seconds == 15 || widget.seconds == 30 || widget.seconds == 45) {
        if (!_controller.isAnimating) {
          _controller.forward(from: 0.0);
        }
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        double dx = 0.0;
        double dy = 0.0;
        double scale = 1.0;

        // Seviyeye (mood.level) göre animasyon davranışı belirleme
        if (widget.level == 4) { // Güçlü / 😎 -> Yukarı zıplama (Bounce)
          dy = -8.0 * math.sin(_controller.value * math.pi);
          scale = 1.0 + 0.1 * math.sin(_controller.value * math.pi);
        } else if (widget.level == 3) { // Kararlı / 😤 -> Hafifçe İleri Atılma / Büyüme (Pulse/Scale)
          scale = 1.0 + 0.25 * math.sin(_controller.value * math.pi);
        } else if (widget.level == 2) { // Zor / 😰 -> Titreme / Sağa sola sallanma (Shake)
          dx = 3.0 * math.sin(_controller.value * 4 * math.pi);
        } else { // Zayıf / 😔 -> Aşağı süzülme / Yumuşak sallanma (Sway)
          dy = 4.0 * math.sin(_controller.value * math.pi);
        }

        return Transform.translate(
          offset: Offset(dx, dy),
          child: Transform.scale(
            scale: scale,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                widget.emoji,
                style: TextStyle(
                  fontSize: widget.size,
                  shadows: const [
                    Shadow(color: Colors.white24, blurRadius: 10)
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CometOrbitalPainter extends CustomPainter {
  final double progressAngle;
  final Color color;

  _CometOrbitalPainter({required this.progressAngle, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.46;

    if (radius <= 0) return;

    final double headX = center.dx + radius * math.cos(progressAngle);
    final double headY = center.dy + radius * math.sin(progressAngle);
    final headCenter = Offset(headX, headY);

    // 1. Trailing Comet Arc (Trailing 45 degrees behind the particle head)
    final double trailSweepAngle = math.pi / 4; // 45 degrees
    final double trailStartAngle = progressAngle - trailSweepAngle;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final Paint trailPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        center: Alignment.center,
        startAngle: trailStartAngle,
        endAngle: progressAngle,
        colors: [
          color.withOpacity(0.0),
          color.withOpacity(0.35),
          color.withOpacity(0.85),
          Colors.white,
        ],
        stops: const [0.0, 0.4, 0.85, 1.0],
        transform: GradientRotation(trailStartAngle),
      ).createShader(rect);

    canvas.drawArc(rect, trailStartAngle, trailSweepAngle, false, trailPaint);

    // 2. Head Particle - Outer Deep Neon Blur Glow
    final Paint deepGlowPaint = Paint()
      ..color = color.withOpacity(0.60)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12.0)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(headCenter, 11.0, deepGlowPaint);

    // 3. Head Particle - Sharp Accent Ring
    final Paint sharpGlowPaint = Paint()
      ..color = const Color(0xFF00E5FF).withOpacity(0.85)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(headCenter, 6.5, sharpGlowPaint);

    // 4. White-Hot Core Particle
    final Paint corePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(headCenter, 3.5, corePaint);

    // 5. Four-point diamond star flare in center
    final flarePath = Path();
    const double flareSize = 7.0;
    flarePath.moveTo(headCenter.dx, headCenter.dy - flareSize);
    flarePath.quadraticBezierTo(headCenter.dx, headCenter.dy, headCenter.dx + flareSize, headCenter.dy);
    flarePath.quadraticBezierTo(headCenter.dx, headCenter.dy, headCenter.dx, headCenter.dy + flareSize);
    flarePath.quadraticBezierTo(headCenter.dx, headCenter.dy, headCenter.dx - flareSize, headCenter.dy);
    flarePath.quadraticBezierTo(headCenter.dx, headCenter.dy, headCenter.dx, headCenter.dy - flareSize);
    flarePath.close();

    final Paint flarePaint = Paint()
      ..color = Colors.white.withOpacity(0.95)
      ..style = PaintingStyle.fill;
    canvas.drawPath(flarePath, flarePaint);
  }

  @override
  bool shouldRepaint(covariant _CometOrbitalPainter oldDelegate) {
    return oldDelegate.progressAngle != progressAngle ||
        oldDelegate.color != color;
  }
}

class _FlipWaterCard extends StatefulWidget {
  final double currentLiters;
  final double targetLiters;
  final Function(int) onAddWater;
  final Function(int) onSubtractWater;
  final VoidCallback onLongPressFront;

  const _FlipWaterCard({
    required this.currentLiters,
    required this.targetLiters,
    required this.onAddWater,
    required this.onSubtractWater,
    required this.onLongPressFront,
  });

  @override
  State<_FlipWaterCard> createState() => _FlipWaterCardState();
}

class _FlipWaterCardState extends State<_FlipWaterCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isFront = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutBack),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleCard() {
    HapticFeedback.lightImpact();
    if (_isFront) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    _isFront = !_isFront;
  }

  void _onAction(Function action) {
    action();
    _toggleCard(); // İşlem yapıldıktan sonra otomatik öne dön
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final angle = _animation.value * math.pi;
        final transform = Matrix4.identity()
          ..setEntry(3, 2, 0.001) // perspective
          ..rotateY(angle); // Y Ekseni Etrafında (Dikey) Döndürme

        return Transform(
          transform: transform,
          alignment: Alignment.center,
          child: angle >= (math.pi / 2)
              ? Transform(
                  transform: Matrix4.identity()..rotateY(math.pi), // Arka yüzü düzelt
                  alignment: Alignment.center,
                  child: _buildBack(),
                )
              : _buildFront(),
        );
      },
    );
  }

  Widget _buildFront() {
    return GestureDetector(
      onTap: _toggleCard, // Dokunuca döner
      onLongPress: widget.onLongPressFront,
      child: Container(
        color: Colors.transparent, 
        child: Stack(
          children: [
            Positioned.fill(
              child: WaterCapsuleWidget(
                currentLiters: widget.currentLiters,
                targetLiters: widget.targetLiters,
              ),
            ),
            // Çevirme belirteci (flip icon)
            Positioned(
              top: 8,
              right: 8,
              child: Icon(
                Icons.flip_camera_android_rounded, // Kartın arkasının dönebilir olduğunu anlatan ikon
                color: Colors.white.withOpacity(0.4),
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBack() {
    return GestureDetector(
      onTap: _toggleCard, // Arkadaki boşluklara dokunursa öne döner (iptal)
      child: Container(
        // Arka yüz de kutunun (tüpün) orijinal ince boyutunu alsın diye
        decoration: BoxDecoration(
          color: const Color(0xFF00E5FF).withOpacity(0.10), // Su teması arka plan
          borderRadius: BorderRadius.circular(40), // Su kapsülünün dış köşe yuvarlaklığıyla uyumlu
          border: Border.all(
            color: const Color(0xFF00E5FF).withOpacity(0.35),
            width: 1.2,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(flex: 3, child: _buildQuickAction("200ml", 200, Icons.local_drink_rounded)),
              const SizedBox(height: 6),
              Expanded(flex: 3, child: _buildQuickAction("330ml", 330, Icons.local_cafe_rounded)),
              const SizedBox(height: 6),
              Expanded(flex: 3, child: _buildQuickAction("500ml", 500, Icons.water_drop_rounded)),
              const SizedBox(height: 6),
              Expanded(flex: 3, child: _buildQuickAction("1 L", 1000, Icons.water_rounded)),
              const SizedBox(height: 10),
              Expanded(flex: 2, child: _buildUndoAction()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAction(String label, int amount, IconData icon) {
    return GestureDetector(
      onTap: () => _onAction(() => widget.onAddWater(amount)),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF00E5FF), size: 16),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUndoAction() {
    return GestureDetector(
      onTap: () => _onAction(() => widget.onSubtractWater(200)),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.amberAccent.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.amberAccent.withOpacity(0.25), width: 1),
        ),
        child: const Center(
          child: Icon(Icons.undo_rounded, color: Colors.amberAccent, size: 16),
        ),
      ),
    );
  }
}

class _MarqueeText extends StatefulWidget {
  final String text;
  final TextStyle style;

  const _MarqueeText({
    required this.text,
    required this.style,
  });

  @override
  State<_MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<_MarqueeText> with SingleTickerProviderStateMixin {
  late ScrollController _scrollController;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startScrolling());
  }

  void _startScrolling() {
    if (!mounted) return;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (!_scrollController.hasClients) return;
      final maxScroll = _scrollController.position.maxScrollExtent;
      if (maxScroll <= 0) return;

      final current = _scrollController.offset;
      if (current >= maxScroll) {
        _scrollController.jumpTo(0);
      } else {
        _scrollController.jumpTo(current + 1.2);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.only(right: 32.0),
        child: Text(
          widget.text,
          style: widget.style,
        ),
      ),
    );
  }
}

List<HealthMilestone> _getDynamicOrbitMilestones(Duration duration) {
  final all = HealthMilestone.defaultMilestones;
  int upcomingIndex = 0;
  for (int i = 0; i < all.length; i++) {
    if (all[i].getProgress(duration) < 1.0) {
      upcomingIndex = i;
      break;
    }
    upcomingIndex = i;
  }

  int start = math.max(0, upcomingIndex - 1);
  if (start + 4 > all.length) {
    start = math.max(0, all.length - 4);
  }

  return all.sublist(start, math.min(all.length, start + 4));
}

class _DailyVictoryCard extends ConsumerWidget {
  final QuitStats metrics;
  final Color primaryColor;

  const _DailyVictoryCard({
    required this.metrics,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int cleanDays = metrics.duration.inDays;
    final int notSmoked = metrics.notSmokedCount;
    final String savedFormatted = CurrencyFormatter.format(metrics.savedMoney);

    String message;
    IconData cardIcon;
    if (cleanDays == 0) {
      message = "İlk günün harika başlangıcı! $notSmoked sigara pas geçildi. Her geçen saat ciğerlerin yenileniyor.";
      cardIcon = Icons.bolt_rounded;
    } else if (cleanDays < 7) {
      message = "$cleanDays gündür kararlısın! $savedFormatted cebinde kaldı. Vücudun nikotinden arınıyor.";
      cardIcon = Icons.military_tech_rounded;
    } else if (cleanDays < 30) {
      message = "$cleanDays günlük harika seri! $notSmoked sigarayı içmedin. Akciğer kapasiten hızla yükseliyor.";
      cardIcon = Icons.diamond_rounded;
    } else {
      message = "$cleanDays günlük muazzam zafer! $savedFormatted tasarruf sağladın. Sağlık hedeflerine adım adım ulaşıyorsun.";
      cardIcon = Icons.workspace_premium_rounded;
    }

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        final rank = GamificationRank.fromDuration(metrics.duration);
        _showShareStorySheet(context, metrics, rank);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              primaryColor.withOpacity(0.18),
              const Color(0xFF00E5FF).withOpacity(0.08),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: primaryColor.withOpacity(0.35),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.10),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primaryColor.withOpacity(0.20),
              ),
              child: Icon(
                cardIcon,
                color: primaryColor,
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MarqueeText(
                text: message,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withOpacity(0.95),
                  letterSpacing: 0.2,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.share_rounded,
              color: primaryColor.withOpacity(0.85),
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}

class _HealthOrbitMarker extends ConsumerWidget {
  final IconData icon;
  final HealthMilestone milestone;
  final Color primaryColor;

  const _HealthOrbitMarker({
    required this.icon,
    required this.milestone,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liveMetrics = ref.watch(quitStatsProvider).value;
    final Duration duration = liveMetrics?.duration ?? Duration.zero;
    final double pct = milestone.getProgress(duration);
    final int pctInt = (pct * 100).toInt();
    final bool isComplete = pct >= 1.0;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        _showMilestoneDetailSheet(context, milestone, pctInt);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: isComplete
              ? const Color(0xFF10B981).withOpacity(0.22)
              : Colors.black.withOpacity(0.55),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isComplete ? const Color(0xFF10B981) : primaryColor.withOpacity(0.5),
            width: isComplete ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isComplete
                  ? const Color(0xFF10B981).withOpacity(0.35)
                  : primaryColor.withOpacity(0.15),
              blurRadius: isComplete ? 8 : 4,
              spreadRadius: isComplete ? 1 : 0,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isComplete ? Icons.check_circle_rounded : icon,
              size: 11,
              color: isComplete ? const Color(0xFF10B981) : primaryColor,
            ),
            const SizedBox(width: 3),
            Text(
              isComplete ? "%100 ✓" : "%$pctInt",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 9,
                fontWeight: FontWeight.w900,
                color: isComplete ? const Color(0xFF10B981) : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _showShareStorySheet(BuildContext context, QuitStats metrics, GamificationRank rank) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF131B26),
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Başarı Paylaşım Kartı",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            ShareStoryWidget(
              quote: "${metrics.duration.inDays} gündür sigarasız özgür bir yaşam!",
              backgroundUrl: "https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?auto=format&fit=crop&w=400&q=80",
              lifeRegained: "${(metrics.lifeRegainedMinutes / 60).toStringAsFixed(1)} Saat",
              willpowerLevel: rank.title,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: rank.primaryColor,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.share_rounded, color: Colors.black),
              label: Text(
                "Hikayede Paylaş",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                ),
              ),
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Paylaşım kartı hazırlandı!"),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
          ],
        ),
      );
    },
  );
}

void _showMilestoneDetailSheet(BuildContext context, HealthMilestone milestone, int pctInt) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF131B26),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00E5FF).withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    milestone.icon,
                    color: const Color(0xFF00E5FF),
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        milestone.title,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        "Hedef Süre: ${milestone.timeText}",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white54,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: pctInt >= 100
                        ? const Color(0xFF10B981).withOpacity(0.2)
                        : const Color(0xFF00E5FF).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "%$pctInt",
                    style: GoogleFonts.rajdhani(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: pctInt >= 100 ? const Color(0xFF10B981) : const Color(0xFF00E5FF),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (pctInt / 100.0).clamp(0.0, 1.0),
                backgroundColor: Colors.white10,
                valueColor: AlwaysStoppedAnimation<Color>(
                  pctInt >= 100 ? const Color(0xFF10B981) : const Color(0xFF00E5FF),
                ),
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              milestone.description,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white70,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      );
    },
  );
}


