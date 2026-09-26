import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zero_smoke/core/navigation/app_router.dart';
import 'package:zero_smoke/core/services/auth_cleanup_service.dart';
import 'package:zero_smoke/core/services/home_widget_service.dart';
import 'package:zero_smoke/core/services/preferences_service.dart';
import 'package:zero_smoke/core/ui/animations/breathing_circle.dart';
import 'package:zero_smoke/core/services/notification_service.dart';
import 'package:zero_smoke/core/utils/currency_formatter.dart';
import 'package:zero_smoke/features/auth/providers/auth_provider.dart';
import 'package:zero_smoke/features/achievements/presentation/providers/medal_ceremony_provider.dart';
import 'package:zero_smoke/features/achievements/presentation/screens/achievements_screen.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/breathing_provider.dart';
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
import '../widgets/smoke_free_timer_widget.dart';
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
  void _showTimerStyleMenu(BuildContext context, WidgetRef ref) {
    HapticFeedback.mediumImpact();
    final currentStyle = ref.watch(heroTimerStyleProvider);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          decoration: BoxDecoration(
            color: const Color(0xFF131B26),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border.all(
              color: Colors.white.withOpacity(0.08),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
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
              const Text(
                "Sayaç Teması",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Sana en uygun sayaç görünümünü seç.",
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),
              ...HeroTimerStyle.values.map((style) {
                final bool isSelected = style == currentStyle;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    ref.read(heroTimerStyleProvider.notifier).setStyle(style);
                    Navigator.pop(context);
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF00E5FF).withOpacity(0.1) : Colors.white.withOpacity(0.03),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? const Color(0xFF00E5FF).withOpacity(0.5) : Colors.white10,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                          color: isSelected ? const Color(0xFF00E5FF) : Colors.white38,
                          size: 20,
                        ),
                        const SizedBox(width: 16),
                        Text(
                          style.displayName,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white70,
                            fontSize: 14,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  /// Master Hero Timer Widget Builder
  Widget _buildHeroTimerCard({
    required QuitStats metrics,
    required GamificationRank currentRank,
    required double progressValue,
  }) {
    final style = ref.watch(heroTimerStyleProvider);
    final Color pageColor = currentRank.primaryColor;

    return GestureDetector(
      onLongPress: () => _showTimerStyleMenu(context, ref),
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() {
          _tapIndex = (_tapIndex + 1) % 4;
        });
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (child, animation) {
          return FadeTransition(opacity: animation, child: child);
        },
        child: KeyedSubtree(
          key: ValueKey(style),
          child: _buildTimerContentByStyle(style, metrics, pageColor, progressValue),
        ),
      ),
    );
  }

  /// Data Element Switcher (Reused across all themes)
  Widget _buildMetricDataContent(QuitStats metrics, Color pageColor, {double fontSizeScale = 1.0}) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.0).animate(animation),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<int>(_tapIndex),
        child: Column(
          key: ValueKey<int>(_tapIndex),
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_tapIndex == 0) ...[
              Consumer(
                builder: (context, ref, child) {
                  final QuitStats? liveMetrics = ref.watch(quitStatsProvider).value;
                  final DateTime startDate = liveMetrics?.startDate ?? metrics.startDate;
                  final Duration liveDuration = liveMetrics?.duration ?? metrics.duration;

                  return SmokeFreeTimerWidget(
                    startDate: startDate,
                    liveDuration: liveDuration,
                    primaryColor: pageColor,
                  );
                },
              ),
            ] else if (_tapIndex == 1) ...[
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _formatLifeRegained(metrics.lifeRegainedMinutes),
                  style: GoogleFonts.rajdhani(
                    color: Colors.lightGreenAccent,
                    fontSize: 34 * fontSizeScale,
                    fontWeight: FontWeight.bold,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ] else if (_tapIndex == 2) ...[
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  CurrencyFormatter.formatInteger(metrics.notSmokedCount, suffix: 'Adet'),
                  style: GoogleFonts.rajdhani(
                    color: const Color(0xFF00E5FF),
                    fontSize: 34 * fontSizeScale,
                    fontWeight: FontWeight.bold,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ] else ...[
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  CurrencyFormatter.format(metrics.savedMoney),
                  style: GoogleFonts.rajdhani(
                    color: Colors.greenAccent,
                    fontSize: 32 * fontSizeScale,
                    fontWeight: FontWeight.bold,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Switcher for different timer styles
  Widget _buildTimerContentByStyle(HeroTimerStyle style, QuitStats metrics, Color pageColor, double progressValue) {
    switch (style) {
      case HeroTimerStyle.circular:
        return _buildStyleCircular(metrics, pageColor, progressValue);
      case HeroTimerStyle.futuristicHud:
        return _buildStyleFuturisticHud(metrics, pageColor);
      case HeroTimerStyle.glassCapsule:
        return _buildStyleGlassCapsule(metrics, pageColor);
      case HeroTimerStyle.linearProgress:
        return _buildStyleLinearProgress(metrics, pageColor, progressValue);
      case HeroTimerStyle.splitFlap:
        return _buildStyleSplitFlap(metrics, pageColor);
      case HeroTimerStyle.minimalistTypographic:
        return _buildStyleMinimalist(metrics, pageColor);
    }
  }

  // 1. Original Circular Theme
  Widget _buildStyleCircular(QuitStats metrics, Color pageColor, double progressValue) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF131B26).withOpacity(0.85),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Colors.white.withOpacity(0.12),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.45), blurRadius: 24, offset: const Offset(0, 10)),
          BoxShadow(color: pageColor.withOpacity(0.12), blurRadius: 30, spreadRadius: 1),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _getPageTitle(_tapIndex),
            style: GoogleFonts.plusJakartaSans(
              color: const Color(0xFF8E9EB5),
              fontSize: 11,
              letterSpacing: 1.8,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: 250,
            height: 145,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(250, 145),
                  painter: _HeroArcPainter(progress: progressValue, primaryColor: pageColor),
                ),
                Positioned(
                  top: 20,
                  child: _buildMetricDataContent(metrics, pageColor),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          _buildDotIndicators(),
        ],
      ),
    );
  }

  // 2. Futuristic HUD
  Widget _buildStyleFuturisticHud(QuitStats metrics, Color pageColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(24),
        border: Border(
          left: BorderSide(color: pageColor, width: 4),
          top: BorderSide(color: Colors.white.withOpacity(0.05), width: 1),
          right: BorderSide(color: Colors.white.withOpacity(0.05), width: 1),
          bottom: BorderSide(color: Colors.white.withOpacity(0.05), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(_getPageIcon(_tapIndex), color: pageColor, size: 14),
                    const SizedBox(width: 8),
                    Text(
                      _getPageTitle(_tapIndex),
                      style: GoogleFonts.spaceGrotesk(
                        color: pageColor,
                        fontSize: 12,
                        letterSpacing: 2.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildMetricDataContent(metrics, pageColor, fontSizeScale: 1.1),
              ],
            ),
          ),
          SizedBox(
            width: 40,
            height: 80,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: List.generate(4, (index) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 4,
                  height: index == _tapIndex ? 60 : 20 + (index * 10).toDouble(),
                  decoration: BoxDecoration(
                    color: index == _tapIndex ? pageColor : pageColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: index == _tapIndex ? [BoxShadow(color: pageColor, blurRadius: 8)] : null,
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // 3. Glass Capsule
  Widget _buildStyleGlassCapsule(QuitStats metrics, Color pageColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white.withOpacity(0.1), Colors.white.withOpacity(0.02)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: Colors.white.withOpacity(0.15), width: 1.5),
        boxShadow: [
          BoxShadow(color: pageColor.withOpacity(0.1), blurRadius: 40, spreadRadius: 5),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _getPageTitle(_tapIndex),
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white70,
              fontSize: 10,
              letterSpacing: 2.0,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          _buildMetricDataContent(metrics, pageColor, fontSizeScale: 1.15),
          const SizedBox(height: 16),
          _buildDotIndicators(),
        ],
      ),
    );
  }

  // 4. Linear Progress
  Widget _buildStyleLinearProgress(QuitStats metrics, Color pageColor, double progressValue) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF131B26),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _getPageTitle(_tapIndex),
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white54,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          _buildMetricDataContent(metrics, pageColor, fontSizeScale: 1.3),
          const SizedBox(height: 24),
          Stack(
            children: [
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                height: 6,
                width: MediaQuery.of(context).size.width * progressValue,
                decoration: BoxDecoration(
                  color: pageColor,
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: [BoxShadow(color: pageColor, blurRadius: 8)],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 5. Split Flap 3D
  Widget _buildStyleSplitFlap(QuitStats metrics, Color pageColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1019),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(_getPageIcon(_tapIndex), color: pageColor, size: 16),
              const SizedBox(width: 8),
              Text(
                _getPageTitle(_tapIndex),
                style: GoogleFonts.ibmPlexMono(
                  color: pageColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white12, width: 2),
              boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 10, offset: Offset(0, 5) , blurStyle: BlurStyle.inner)],
            ),
            child: _buildMetricDataContent(metrics, pageColor, fontSizeScale: 1.1),
          ),
        ],
      ),
    );
  }

  // 6. Minimalist Ambient
  Widget _buildStyleMinimalist(QuitStats metrics, Color pageColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(color: pageColor.withOpacity(0.08), blurRadius: 60, spreadRadius: 10),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildMetricDataContent(metrics, pageColor, fontSizeScale: 1.4),
          const SizedBox(height: 16),
          Text(
            _getPageTitle(_tapIndex),
            style: GoogleFonts.plusJakartaSans(
              color: pageColor.withOpacity(0.8),
              fontSize: 12,
              letterSpacing: 3.0,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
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

          // Main SafeArea Scrollable View
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  // 1. Top Header Bar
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

                  const SizedBox(height: 16),

                  // 2. Main View Switcher
                  _isZenMode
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
                            // Top Hero Bento Timer
                            if (ceremonyState.isCeremonyActive &&
                                ceremonyState.ceremonyMedal != null) ...[
                              MedalCeremonyOverlay(
                                medal: ceremonyState.ceremonyMedal!,
                                quitDate: metrics.startDate,
                                userName: ref.watch(currentUserProvider)?.displayName,
                                onAccept: () {
                                  ref
                                      .read(medalCeremonyNotifierProvider.notifier)
                                      .acceptCeremony();
                                },
                              ),
                              const SizedBox(height: 16),
                            ] else ...[
                              _buildHeroTimerCard(
                                metrics: metrics,
                                currentRank: currentRank,
                                progressValue: progressValue,
                              ),
                              const SizedBox(height: 14),
                            ],

                            // 3. Responsive Middle Bento Grid Section (2 Columns)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Left Column: Water Capsule + Vertical Quick Water Action Strip Card
                                Expanded(
                                  flex: 1,
                                  child: Container(
                                    height: 290,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF131B26).withOpacity(0.85),
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(
                                        color: const Color(0xFF10B981).withOpacity(0.4),
                                        width: 1.2,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        // Left Side: Narrowed Stadium Water Capsule Tube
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

                                        // Right Side: Vertical Action Strip (200ml, 330ml, 500ml, 1000ml, and Undo)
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

                                const SizedBox(width: 12),

                                // Right Column: Crisis Card + Dual Gauges
                                Expanded(
                                  flex: 1,
                                  child: SizedBox(
                                    height: 290,
                                    child: Column(
                                      children: [
                                        // Item 1: Prominent Crisis / SOS Card
                                        Expanded(
                                          flex: 3,
                                          child: Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.symmetric(vertical: 10),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF131B26).withOpacity(0.85),
                                              borderRadius: BorderRadius.circular(20),
                                              border: Border.all(
                                                color: Colors.white.withOpacity(0.12),
                                                width: 1,
                                              ),
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                GestureDetector(
                                                  onTap: () {
                                                    HapticFeedback.mediumImpact();
                                                    ref
                                                        .read(breathingProvider.notifier)
                                                        .startExercise();
                                                  },
                                                  onLongPress: () {
                                                    HapticFeedback.heavyImpact();
                                                    _showUrgeDialog(context);
                                                  },
                                                  child: Container(
                                                    width: 62,
                                                    height: 62,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      gradient: const RadialGradient(
                                                        colors: [
                                                          Color(0xFFFF5252),
                                                          Color(0xFFD32F2F),
                                                        ],
                                                      ),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: Colors.redAccent.withOpacity(0.6),
                                                          blurRadius: 20,
                                                          spreadRadius: 3,
                                                        ),
                                                      ],
                                                    ),
                                                    child: const Center(
                                                      child: Text(
                                                        "SOS",
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontWeight: FontWeight.w900,
                                                          fontSize: 15,
                                                          letterSpacing: 1.1,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Text(
                                                    "Nefes & Destek Egzersizi",
                                                    style: GoogleFonts.plusJakartaSans(
                                                      color: Colors.redAccent.withOpacity(0.85),
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),

                                        const SizedBox(height: 10),

                                        // Item 2: Dual Mini Gauges Row
                                        Expanded(
                                          flex: 2,
                                          child: Row(
                                            children: [
                                              // Lungs Card
                                              Expanded(
                                                child: GestureDetector(
                                                  onTap: () {
                                                    HapticFeedback.lightImpact();
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (context) =>
                                                            const HealthGainsScreen(),
                                                      ),
                                                    );
                                                  },
                                                  child: Container(
                                                    padding: const EdgeInsets.symmetric(
                                                        vertical: 8, horizontal: 4),
                                                    decoration: BoxDecoration(
                                                      color: const Color(0xFF131B26).withOpacity(0.85),
                                                      borderRadius: BorderRadius.circular(20),
                                                      border: Border.all(
                                                        color: Colors.white.withOpacity(0.12),
                                                        width: 1,
                                                      ),
                                                    ),
                                                    child: Column(
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: [
                                                        SizedBox(
                                                          width: 28,
                                                          height: 28,
                                                          child: CircularProgressIndicator(
                                                            value: 0.84,
                                                            strokeWidth: 3,
                                                            valueColor:
                                                                const AlwaysStoppedAnimation<Color>(
                                                              Color(0xFF00E5FF),
                                                            ),
                                                            backgroundColor: Colors.white10,
                                                          ),
                                                        ),
                                                        const SizedBox(height: 4),
                                                        FittedBox(
                                                          fit: BoxFit.scaleDown,
                                                          child: Text(
                                                            "Lungs",
                                                            style: GoogleFonts.plusJakartaSans(
                                                              color: Colors.white70,
                                                              fontSize: 10,
                                                              fontWeight: FontWeight.w600,
                                                            ),
                                                          ),
                                                        ),
                                                        FittedBox(
                                                          fit: BoxFit.scaleDown,
                                                          child: Text(
                                                            "%84",
                                                            style: GoogleFonts.plusJakartaSans(
                                                              color: const Color(0xFF00E5FF),
                                                              fontSize: 11,
                                                              fontWeight: FontWeight.bold,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),

                                              const SizedBox(width: 8),

                                              // Daily Goal Card
                                              Expanded(
                                                child: GestureDetector(
                                                  onTap: () {
                                                    HapticFeedback.lightImpact();
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (context) =>
                                                            const AnalyticsDashboard(),
                                                      ),
                                                    );
                                                  },
                                                  child: Container(
                                                    padding: const EdgeInsets.symmetric(
                                                        vertical: 8, horizontal: 4),
                                                    decoration: BoxDecoration(
                                                      color: const Color(0xFF131B26).withOpacity(0.85),
                                                      borderRadius: BorderRadius.circular(20),
                                                      border: Border.all(
                                                        color: Colors.white.withOpacity(0.12),
                                                        width: 1,
                                                      ),
                                                    ),
                                                    child: Column(
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: [
                                                        SizedBox(
                                                          width: 28,
                                                          height: 28,
                                                          child: CircularProgressIndicator(
                                                            value: 0.60,
                                                            strokeWidth: 3,
                                                            valueColor:
                                                                const AlwaysStoppedAnimation<Color>(
                                                              Color(0xFF10B981),
                                                            ),
                                                            backgroundColor: Colors.white10,
                                                          ),
                                                        ),
                                                        const SizedBox(height: 4),
                                                        FittedBox(
                                                          fit: BoxFit.scaleDown,
                                                          child: Text(
                                                            "Daily Goal",
                                                            style: GoogleFonts.plusJakartaSans(
                                                              color: Colors.white70,
                                                              fontSize: 10,
                                                              fontWeight: FontWeight.w600,
                                                            ),
                                                          ),
                                                        ),
                                                        FittedBox(
                                                          fit: BoxFit.scaleDown,
                                                          child: Text(
                                                            "%60",
                                                            style: GoogleFonts.plusJakartaSans(
                                                              color: const Color(0xFF10B981),
                                                              fontSize: 11,
                                                              fontWeight: FontWeight.bold,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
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
                              ],
                            ),

                            const SizedBox(height: 100),
                          ],
                        ),
                ],
              ),
            ),
          ),

          // Floating Navigation Bar
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(35),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  height: 68,
                  decoration: BoxDecoration(
                    color: const Color(0xFF131B26).withOpacity(0.75),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.12),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(35),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Active Home Tile
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.home_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),

                      // Heart / Health Gains Icon
                      IconButton(
                        icon: const Icon(
                          Icons.favorite_outline_rounded,
                          color: Colors.white54,
                          size: 24,
                        ),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HealthGainsScreen(),
                            ),
                          );
                        },
                      ),

                      // Stats Icon
                      IconButton(
                        icon: const Icon(
                          Icons.bar_chart_rounded,
                          color: Colors.white54,
                          size: 24,
                        ),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AnalyticsDashboard(),
                            ),
                          );
                        },
                      ),

                      // Achievements Icon
                      IconButton(
                        icon: const Icon(
                          Icons.emoji_events_outlined,
                          color: Colors.white54,
                          size: 24,
                        ),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AchievementsScreen(),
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

/// Custom Painter for the Top Hero Arc in yeni.jpeg
class _HeroArcPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;

  _HeroArcPainter({required this.progress, required this.primaryColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 12;
    if (radius <= 0) return;

    final rect = Rect.fromCircle(center: center, radius: radius);

    // Track Arc
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..color = Colors.white.withOpacity(0.06)
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0.75 * math.pi, 1.5 * math.pi, false, trackPaint);

    // Active Arc with Glow
    final sweepAngle = (1.5 * math.pi) * progress.clamp(0.02, 1.0);

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10.0
      ..color = primaryColor.withOpacity(0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0)
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..shader = SweepGradient(
        colors: [
          primaryColor.withOpacity(0.3),
          primaryColor,
          Colors.white,
        ],
        stops: const [0.0, 0.85, 1.0],
        transform: GradientRotation(0.75 * math.pi),
      ).createShader(rect)
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0.75 * math.pi, sweepAngle, false, glowPaint);
    canvas.drawArc(rect, 0.75 * math.pi, sweepAngle, false, activePaint);
  }

  @override
  bool shouldRepaint(covariant _HeroArcPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.primaryColor != primaryColor;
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
