import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math' as math;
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
import 'package:zero_smoke/core/localization/dynamic_translations.dart';
import 'package:zero_smoke/core/localization/locale_provider.dart';
import 'package:zero_smoke/core/services/preferences_service.dart';
import 'package:zero_smoke/core/ui/animations/breathing_circle.dart';
import 'package:zero_smoke/core/utils/currency_formatter.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import 'package:zero_smoke/features/achievements/presentation/providers/medal_ceremony_provider.dart';
import 'package:zero_smoke/features/dashboard/domain/models/dream_chest_goal.dart';
import 'package:zero_smoke/core/theme/smoke_free_color_engine.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/focus_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/milestone_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/mood_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/stats_provider.dart';
import '../../../auth/providers/auth_provider.dart';
import 'package:zero_smoke/features/dashboard/models/health_milestone.dart';
import 'package:zero_smoke/features/sharing/presentation/widgets/share_story_widget.dart';
import '../widgets/zen_mode/zen_view_widget.dart';
import 'package:zero_smoke/core/services/audio_service.dart';
import '../providers/hero_timer_style_provider.dart';
import '../widgets/glass_sphere_sos_button.dart';
import '../widgets/medal_ceremony_overlay.dart';
import 'main_navigation_screen.dart';
import 'dream_chest_screen.dart';
import 'package:zero_smoke/features/dashboard/domain/models/gamification_rank.dart';
import '../widgets/bento_card.dart';
import '../widgets/metric_info_dialog.dart';
import '../widgets/animated_mood_emoji.dart';
import '../widgets/mood_selection_bottom_sheet.dart';
import '../widgets/hero_timer_card.dart';
import '../widgets/motivational_quote_wall_art_widget.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver, RouteAware {
  late final AnimationController _appearanceController;
  late final AnimationController _moodRollController;
  late final ScrollController _scrollController;
  late final PageController _bentoPageController;
  int _currentBentoPage = 0;
  int _tapIndex = 0; // 0: Dumansız Zaman, 1: Kazanılan Ömür, 2: İçilmeyen Sigara, 3: Toplam Tasarruf
  Timer? _greetingTimer;
  bool _showAppName = false;

  bool _isZenMode = false;
  bool _showQuoteWallArt = false;

  String _formatLifeRegained(double minutes, String langCode) {
    if (minutes >= 1440) {
      final double days = minutes / 1440.0;
      final bool isSingular = (days.toInt() == 0 || days.toInt() == 1 || days == 1.0);
      final String unitKey = isSingular ? 'unit_day' : 'unit_day_plural';
      final String unit = DynamicTranslations.get(langCode, unitKey);
      return "+${days.toStringAsFixed(1)} $unit";
    } else if (minutes >= 60) {
      final double hours = minutes / 60.0;
      final bool isSingular = (hours.toInt() == 0 || hours.toInt() == 1 || hours == 1.0);
      final String unitKey = isSingular ? 'unit_hour' : 'unit_hour_plural';
      final String unit = DynamicTranslations.get(langCode, unitKey);
      return "+${hours.toStringAsFixed(1)} $unit";
    } else {
      final bool isSingular = (minutes.toInt() == 0 || minutes.toInt() == 1 || minutes == 1.0);
      final String unitKey = isSingular ? 'unit_minute' : 'unit_minute_plural';
      final String unit = DynamicTranslations.get(langCode, unitKey);
      return "+${minutes.toInt()} $unit";
    }
  }

  String _getLocalizedGoalName(String originalTitle, String langCode) {
    final Map<String, String> presetKeys = {
      "Kahve & Çikolata": "preset_coffee_dessert",
      "Kitap & Dergi": "preset_daily_pleasure",
      "Sinema Bilet & Mısır": "preset_cinema",
      "Akşam Yemeği": "preset_entertainment",
      "Tiyatro & Konser Bileti": "preset_entertainment",
      "Kablosuz Kulaklık": "preset_headphones",
      "Masaj & Spa Seansı": "preset_health_sports",
      "Spor Ayakkabı": "preset_sneakers",
      "Güneş Gözlüğü": "preset_health_sports",
      "Akıllı Saat / Bileklik": "preset_smartwatch",
      "Şık Mont / Ceket": "preset_lifestyle",
      "Hafta Sonu Doğa Kampı": "preset_getaway",
      "Oyun Konsolu": "preset_entertainment",
      "Yeni Akıllı Telefon": "preset_smartphone",
      "Dizüstü Bilgisayar": "preset_entertainment",
      "Yurt Dışı Tatili": "preset_getaway",
      "Elektrikli Scooter / Motor": "preset_transport",
      "Profesyonel Kamera": "preset_lifestyle",
      "Araç Peşinatı": "preset_car_downpayment",
      "Ev Peşinatı / Yatırım": "preset_big_dream",
    };

    final key = presetKeys[originalTitle];
    if (key != null) {
      return DynamicTranslations.get(langCode, key);
    }
    return originalTitle;
  }

  void _triggerMoodRollEffect() {
    // Sadece "Nefes+" uygulama ismi gösterilirken VE mood "Güçlü" (level == 4) ise çalışır.
    // Karşılama mesajı ve kullanıcı ismi varken ASLA gerçekleşmez.
    if (!_showAppName) {
      if (_moodRollController.isAnimating) {
        _moodRollController.stop();
      }
      _moodRollController.reset();
      return;
    }
    final mood = ref.read(selectedMoodProvider);
    if (mood?.level != 4) {
      if (_moodRollController.isAnimating) {
        _moodRollController.stop();
      }
      _moodRollController.reset();
      return;
    }

    _moodRollController.forward(from: 0.0).then((_) {
      if (mounted && _showAppName && ref.read(selectedMoodProvider)?.level == 4) {
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted && _showAppName && ref.read(selectedMoodProvider)?.level == 4) {
            _moodRollController.reverse();
          } else if (mounted) {
            if (_moodRollController.isAnimating) {
              _moodRollController.stop();
            }
            _moodRollController.reset();
          }
        });
      } else if (mounted) {
        if (_moodRollController.isAnimating) {
          _moodRollController.stop();
        }
        _moodRollController.reset();
      }
    });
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

    _moodRollController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800), // Yavaşlatılmış, akıcı yuvarlanma süresi
    );

    _greetingTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) {
        setState(() {
          _showAppName = !_showAppName;
        });
        if (_showAppName) {
          _triggerMoodRollEffect();
        } else {
          if (_moodRollController.isAnimating) {
            _moodRollController.stop();
          }
          _moodRollController.reset();
        }
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(isFocusModeProvider.notifier).startListening();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndPromptDailyMoodLog();
      final QuitStats? stats = ref.read(quitStatsProvider).value;
      if (stats != null) {
        final int days = stats.duration.inDays;
        final int hours = stats.duration.inHours % 24;
        final PreferencesService prefService =
            ref.read(preferencesServiceProvider);
        HomeWidgetService.updateWidgetIfEnabled(
          ref: ref,
          days: days,
          hours: hours,
          
          
          prefService: prefService,
        );
      }
    });
  }

  String _getGreetingText(WidgetRef ref) {
    final String langCode = ref.watch(localeProvider).languageCode;
    final String userName = ref.watch(currentUserProvider)?.displayName ?? DynamicTranslations.get(langCode, 'user_default_name');
    final now = DateTime.now();
    final int currentHour = now.hour;
    if (currentHour >= 5 && currentHour < 12) {
      return "${DynamicTranslations.get(langCode, 'greeting_morning')}, $userName";
    } else if (currentHour >= 12 && currentHour < 18) {
      return "${DynamicTranslations.get(langCode, 'greeting_afternoon')}, $userName";
    } else if (currentHour >= 18 && currentHour < 23) {
      return "${DynamicTranslations.get(langCode, 'greeting_evening')}, $userName";
    } else {
      return "${DynamicTranslations.get(langCode, 'greeting_night')}, $userName";
    }
  }

  String _getHudTitle(QuitStats metrics, AppLocalizations? l10n) {
    if (l10n == null) return "DUMANSIZ ZAMAN";
    switch (_tapIndex) {
      case 0:
        return l10n.dashboardSmokeFreeTime;
      case 1:
        return l10n.dashboardLifeGained;
      case 2:
        return l10n.dashboardNotSmoked;
      case 3:
        return l10n.dashboardTotalSavings;
      default:
        return l10n.dashboardSmokeFreeTime;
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
    ref.read(isFocusModeProvider.notifier).stopListening();
    if (_appearanceController.isAnimating) {
      _appearanceController.stop();
    }
  }

  @override
  void didPopNext() {
    ref.read(isFocusModeProvider.notifier).startListening();
    if (!_appearanceController.isCompleted) {
      _appearanceController.forward();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      ref.read(isFocusModeProvider.notifier).stopListening();
    } else if (state == AppLifecycleState.resumed) {
      ref.read(isFocusModeProvider.notifier).startListening();
    }
  }

  @override
  void dispose() {
    _greetingTimer?.cancel();
    routeObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    // Focus listener is auto-disposed or stopped by notifier.
    _appearanceController.dispose();
    _moodRollController.dispose();
    _scrollController.dispose();
    _bentoPageController.dispose();
    super.dispose();
  }

  Future<void> _pickCustomAudio() async {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content:
              Text(DynamicTranslations.get(ref.read(localeProvider).languageCode, 'error_file_picker_needed'))),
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

      // Avoid interrupting the user's very first impression right after onboarding;
      // record today silently and prompt starting from the next day (or on manual tap).
      if (lastLoggedDate == null) {
        await prefs.setString(_prefDailyMoodKey, todayStr);
        return;
      }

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

        showGlassmorphicMoodBottomSheet(
          context: context,
          ref: ref,
          onMoodLogged: _markDailyMoodLogged,
        );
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
              color: Colors.white.withValues(alpha: 0.12),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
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
                      color: const Color(0xFF00E5FF).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF00E5FF).withValues(alpha: 0.30),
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
              ? accentColor.withValues(alpha: 0.12)
              : const Color(0xFF1E293B).withValues(alpha: 0.50),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? accentColor : Colors.white.withValues(alpha: 0.10),
            width: isSelected ? 1.8 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.25),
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
                color: accentColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.30),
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

  /// Bottom Navigation Item with Interactive Glowing Selection Pill & Label
  Widget _buildBottomNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required Color activeColor,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: isSelected ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected
                ? activeColor.withValues(alpha: 0.16)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? activeColor.withValues(alpha: 0.42)
                  : Colors.transparent,
              width: 1,
            ),
            boxShadow: isSelected
                ? <BoxShadow>[
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.24),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ]
                : <BoxShadow>[],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                isSelected ? activeIcon : icon,
                color: isSelected ? activeColor : Colors.white.withValues(alpha: 0.72),
                size: 21,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 9.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? activeColor : Colors.white.withValues(alpha: 0.62),
                ),
              ),
            ],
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
                    label: Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'select_custom_sound'),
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

    final Color dynamicTimerColor =
        SmokeFreeColorEngine.getColorForDuration(metrics.duration);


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
                imageFilter: ui.ImageFilter.blur(sigmaX: 32, sigmaY: 32),
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: currentRank.primaryColor.withValues(alpha: 0.18),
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
                imageFilter: ui.ImageFilter.blur(sigmaX: 32, sigmaY: 32),
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF00E5FF).withValues(alpha: 0.12),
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
                      // Left: Mood Emoji Trigger with Rolling Animation
                      Padding(
                        padding: const EdgeInsets.only(left: 4.0),
                        child: Consumer(
                          builder: (context, ref, _) {
                            final mood = ref.watch(selectedMoodProvider);

                            return AnimatedBuilder(
                              animation: _moodRollController,
                              builder: (context, child) {
                                final bool canRoll = _showAppName && (mood.level == 4);
                                if (!canRoll && (_moodRollController.isAnimating || _moodRollController.value > 0)) {
                                  _moodRollController.stop();
                                  _moodRollController.reset();
                                }

                                final bool isRollingNow = canRoll && (_moodRollController.isAnimating || _moodRollController.value > 0);
                                final double p = isRollingNow
                                    ? Curves.easeInOutCubic.transform(_moodRollController.value)
                                    : 0.0;
                                final double screenWidth = MediaQuery.of(context).size.width;
                                final double targetX = math.max(30.0, (screenWidth / 2) - 98.0); // N harfine değmeden hemen önünde durup geri döner
                                final double translateX = p * targetX;
                                final double rotationAngle = p * (4 * math.pi);

                                return Transform.translate(
                                  offset: Offset(translateX, 0),
                                  child: Transform.rotate(
                                    angle: rotationAngle,
                                    child: GestureDetector(
                                      onTap: () {
                                        HapticFeedback.lightImpact();
                                        showGlassmorphicMoodBottomSheet(
                                          context: context,
                                          ref: ref,
                                          onMoodLogged: _markDailyMoodLogged,
                                        );
                                      },
                                      behavior: HitTestBehavior.opaque,
                                      child: Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: mood.color.withValues(alpha: 0.16),
                                          border: Border.all(
                                            color: mood.color.withValues(alpha: 0.55),
                                            width: 1.4,
                                          ),
                                          boxShadow: <BoxShadow>[
                                            BoxShadow(
                                              color: mood.color.withValues(alpha: 0.25),
                                              blurRadius: 10,
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          mood.icon,
                                          color: mood.color,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),

                      // Center: Animated Greeting / App Name
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            setState(() {
                              _showQuoteWallArt = !_showQuoteWallArt;
                            });
                          },
                          behavior: HitTestBehavior.opaque,
                          child: Center(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 1500),
                              switchInCurve: Curves.easeInOutCubic,
                              switchOutCurve: Curves.easeInOutCubic,
                              child: Text(
                                _showAppName
                                    ? DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'app_name')
                                    : _getGreetingText(ref),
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
                      ),

                      // Right: Hamburger Menu
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.12),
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
                        : ceremonyState.isCeremonyActive &&
                                ceremonyState.ceremonyMedal != null
                            ? Center(
                                child: SingleChildScrollView(
                                  physics: const BouncingScrollPhysics(),
                                  child: MedalCeremonyOverlay(
                                    medal: ceremonyState.ceremonyMedal!,
                                    quitDate: metrics.startDate,
                                    userName:
                                        ref.watch(currentUserProvider)?.displayName ??
                                            "Kullanıcı",
                                    onAccept: () {
                                      ref
                                          .read(
                                              medalCeremonyNotifierProvider.notifier)
                                          .acceptCeremony();
                                    },
                                  ),
                                ),
                              )
                            : Column(
                                children: [
                                  // 2. Top Section: Büyütülmüş Devasa Kronometre VEYA Motivasyon Duvarı
                                  Expanded(
                                    flex: 6,
                                    child: _showQuoteWallArt
                                        ? MotivationalQuoteWallArtWidget(
                                            accentColor: dynamicTimerColor,
                                            onClose: () {
                                              setState(() {
                                                _showQuoteWallArt = false;
                                              });
                                            },
                                          )
                                        : HeroTimerCard(
                                            metrics: metrics,
                                            currentRank: currentRank,
                                            progressValue: progressValue,
                                            onLongPress: () =>
                                                _showTimerStyleMenu(context, ref),
                                          ),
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
                                                      child: BentoCard(
                                                        title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'total_savings'),
                                                        value: CurrencyFormatter.format(metrics.savedMoney),
                                                        accentColor: const Color(0xFF10B981),
                                                        onTap: () {
                                                          final lang = ref.watch(localeProvider).languageCode;
                                                          showMetricInfoDialog(
                                                            context,
                                                            title: DynamicTranslations.get(lang, 'savings_title'),
                                                            badgeText: DynamicTranslations.get(lang, 'savings_badge'),
                                                            icon: Icons.account_balance_wallet_rounded,
                                                            accentColor: const Color(0xFF10B981),
                                                            description: DynamicTranslations.get(lang, 'savings_info_desc'),
                                                            keyTakeaways: [
                                                              {"label": DynamicTranslations.get(lang, 'savings_info_label1'), "value": DynamicTranslations.get(lang, 'savings_info_val1')},
                                                              {"label": DynamicTranslations.get(lang, 'savings_info_label2'), "value": DynamicTranslations.get(lang, 'savings_info_val2')},
                                                            ],
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Expanded(
                                                      child: BentoCard(
                                                        title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'life_regained'),
                                                        value: _formatLifeRegained(metrics.lifeRegainedMinutes, ref.watch(localeProvider).languageCode),
                                                        accentColor: const Color(0xFFFF2A6D),
                                                        onTap: () {
                                                          final lang = ref.watch(localeProvider).languageCode;
                                                          showMetricInfoDialog(
                                                            context,
                                                            title: DynamicTranslations.get(lang, 'life_title'),
                                                            badgeText: DynamicTranslations.get(lang, 'life_badge'),
                                                            icon: Icons.favorite_rounded,
                                                            accentColor: const Color(0xFFFF2A6D),
                                                            description: DynamicTranslations.get(lang, 'life_info_desc'),
                                                            keyTakeaways: [
                                                              {"label": DynamicTranslations.get(lang, 'life_info_label1'), "value": DynamicTranslations.get(lang, 'life_info_val1')},
                                                              {"label": DynamicTranslations.get(lang, 'life_info_label2'), "value": DynamicTranslations.get(lang, 'life_info_val2')},
                                                            ],
                                                          );
                                                        },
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
                                                      child: BentoCard(
                                                        title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'smoke_free'),
                                                        value: CurrencyFormatter.formatInteger(
                                                          metrics.notSmokedCount,
                                                          suffix: ref.watch(localeProvider).languageCode == 'en'
                                                              ? ((metrics.notSmokedCount == 0 || metrics.notSmokedCount == 1) ? 'Piece' : 'Pieces')
                                                              : 'Adet',
                                                        ),
                                                        accentColor: const Color(0xFF00E5FF),
                                                        onTap: () {
                                                          final lang = ref.watch(localeProvider).languageCode;
                                                          showMetricInfoDialog(
                                                            context,
                                                            title: DynamicTranslations.get(lang, 'smoke_free_title'),
                                                            badgeText: DynamicTranslations.get(lang, 'smoke_free_badge'),
                                                            icon: Icons.smoke_free_rounded,
                                                            accentColor: const Color(0xFF00E5FF),
                                                            description: DynamicTranslations.get(lang, 'cigs_info_desc'),
                                                            keyTakeaways: [
                                                              {"label": DynamicTranslations.get(lang, 'cigs_info_label1'), "value": DynamicTranslations.get(lang, 'cigs_info_val1')},
                                                              {"label": DynamicTranslations.get(lang, 'cigs_info_label2'), "value": DynamicTranslations.get(lang, 'cigs_info_val2')},
                                                            ],
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Expanded(
                                                      child: BentoCard(
                                                        title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'clean_breath'),
                                                        value: CurrencyFormatter.formatInteger((metrics.notSmokedCount * 0.5).toInt(), suffix: 'L'),
                                                        accentColor: const Color(0xFF8B5CF6),
                                                        onTap: () {
                                                          final lang = ref.watch(localeProvider).languageCode;
                                                          showMetricInfoDialog(
                                                            context,
                                                            title: DynamicTranslations.get(lang, 'clean_breath_title'),
                                                            badgeText: DynamicTranslations.get(lang, 'clean_breath_badge'),
                                                            icon: Icons.air_rounded,
                                                            accentColor: const Color(0xFF8B5CF6),
                                                            description: DynamicTranslations.get(lang, 'breath_info_desc'),
                                                            keyTakeaways: [
                                                              {"label": DynamicTranslations.get(lang, 'breath_info_label1'), "value": DynamicTranslations.get(lang, 'breath_info_val1')},
                                                              {"label": DynamicTranslations.get(lang, 'breath_info_label2'), "value": DynamicTranslations.get(lang, 'breath_info_val2')},
                                                            ],
                                                          );
                                                        },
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
                                                      child: BentoCard(
                                                        title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'current_rank'),
                                                        value: currentRank.getLocalizedTitle(ref.watch(localeProvider).languageCode),
                                                        accentColor: currentRank.primaryColor,
                                                        onTap: () {
                                                          final lang = ref.watch(localeProvider).languageCode;
                                                          showMetricInfoDialog(
                                                            context,
                                                            title: DynamicTranslations.get(lang, 'rank_title'),
                                                            badgeText: DynamicTranslations.get(lang, 'rank_badge'),
                                                            icon: Icons.workspace_premium_rounded,
                                                            accentColor: currentRank.primaryColor,
                                                            description: DynamicTranslations.get(lang, 'rank_info_desc'),
                                                            keyTakeaways: [
                                                              {"label": DynamicTranslations.get(lang, 'rank_info_label1'), "value": currentRank.getLocalizedTitle(lang)},
                                                              {"label": DynamicTranslations.get(lang, 'rank_info_label1'), "value": DynamicTranslations.get(lang, 'rank_info_val1')},
                                                            ],
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Expanded(
                                                      child: BentoCard(
                                                        title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'willpower_streak'),
                                                        value: "${metrics.days} ${(metrics.days == 0 || metrics.days == 1) ? DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'day') : DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'day_plural')}",
                                                        accentColor: const Color(0xFFF59E0B),
                                                        onTap: () {
                                                          final lang = ref.watch(localeProvider).languageCode;
                                                          showMetricInfoDialog(
                                                            context,
                                                            title: DynamicTranslations.get(lang, 'streak_title'),
                                                            badgeText: DynamicTranslations.get(lang, 'streak_badge'),
                                                            icon: Icons.local_fire_department_rounded,
                                                            accentColor: const Color(0xFFF59E0B),
                                                            description: DynamicTranslations.get(lang, 'streak_info_desc'),
                                                            keyTakeaways: [
                                                              {"label": DynamicTranslations.get(lang, 'streak_info_label1'), "value": DynamicTranslations.get(lang, 'streak_info_val1')},
                                                              {"label": DynamicTranslations.get(lang, 'streak_info_label2'), "value": DynamicTranslations.get(lang, 'streak_info_val2')},
                                                            ],
                                                          );
                                                        },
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
                                                      child: BentoCard(
                                                        title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'health_recovery'),
                                                        value: ref.watch(localeProvider).languageCode == 'tr'
                                                            ? "%${(metrics.healthRecoveryProgress * 100).toInt()}"
                                                            : "${(metrics.healthRecoveryProgress * 100).toInt()}%",
                                                        accentColor: const Color(0xFFEC4899),
                                                        onTap: () {
                                                          final lang = ref.watch(localeProvider).languageCode;
                                                          showMetricInfoDialog(
                                                            context,
                                                            title: DynamicTranslations.get(lang, 'health_title'),
                                                            badgeText: DynamicTranslations.get(lang, 'health_badge'),
                                                            icon: Icons.health_and_safety_rounded,
                                                            accentColor: const Color(0xFFEC4899),
                                                            description: DynamicTranslations.get(lang, 'purif_info_desc'),
                                                            keyTakeaways: [
                                                              {"label": DynamicTranslations.get(lang, 'purif_info_label1'), "value": DynamicTranslations.get(lang, 'purif_info_val1')},
                                                              {"label": DynamicTranslations.get(lang, 'purif_info_label2'), "value": DynamicTranslations.get(lang, 'purif_info_val2')},
                                                            ],
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Expanded(
                                                      child: Builder(
                                                        builder: (context) {
                                                          final dashboardState = ref.watch(dashboardNotifierProvider);
                                                          final String activeLang = ref.watch(localeProvider).languageCode;
                                                          String goalName;
                                                          double goalCost;

                                                          if (metrics.dreamChestName != null &&
                                                              metrics.dreamChestName!.trim().isNotEmpty &&
                                                              metrics.dreamChestCost != null &&
                                                              metrics.dreamChestCost! > 0) {
                                                            goalName = metrics.dreamChestName!;
                                                            goalCost = metrics.dreamChestCost!;
                                                          } else {
                                                            final List<DreamChestGoal> allGoals = [
                                                              ...dashboardState.savingsGoals,
                                                              ...DreamChestScreen.defaultGoals,
                                                            ];
                                                            allGoals.sort((a, b) => a.targetAmount.compareTo(b.targetAmount));

                                                            final uncompleted = allGoals.where((g) => g.targetAmount > metrics.savedMoney).toList();
                                                            if (uncompleted.isNotEmpty) {
                                                              goalName = uncompleted.first.title ?? "Kahve & Çikolata";
                                                              goalCost = uncompleted.first.targetAmount;
                                                            } else if (allGoals.isNotEmpty) {
                                                              goalName = allGoals.last.title ?? "Ev Peşinatı / Yatırım";
                                                              goalCost = allGoals.last.targetAmount;
                                                            } else {
                                                              goalName = "Kahve & Çikolata";
                                                              goalCost = 150.0;
                                                            }
                                                          }

                                                          final double dreamPct = (goalCost > 0)
                                                              ? (metrics.savedMoney / goalCost).clamp(0.0, 1.0)
                                                              : 0.0;
                                                          final int dreamPctInt = (dreamPct * 100).toInt();
                                                          final String localizedGoalName = _getLocalizedGoalName(goalName, activeLang);
                                                          final String goalValueStr = activeLang == 'tr'
                                                              ? "%$dreamPctInt $localizedGoalName"
                                                              : "$dreamPctInt% $localizedGoalName";

                                                          return BentoCard(
                                                            title: DynamicTranslations.get(activeLang, 'dream_goal'),
                                                            value: goalValueStr,
                                                            accentColor: const Color(0xFF06B6D4),
                                                            onTap: () {
                                                              HapticFeedback.lightImpact();
                                                              Navigator.push(
                                                                context,
                                                                MaterialPageRoute<void>(
                                                                  builder: (context) => const DreamChestScreen(),
                                                                ),
                                                              );
                                                            },
                                                          );
                                                        },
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
                                                : Colors.white.withValues(alpha: 0.20),
                                            borderRadius: BorderRadius.circular(3),
                                            boxShadow: isActive
                                                ? [
                                                    BoxShadow(
                                                      color: currentRank.primaryColor.withValues(alpha: 0.5),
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
                    color: const Color(0xFF131B26).withValues(alpha: 0.85),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Consumer(
                    builder: (context, ref, child) {
                      final int navIndex = ref.watch(navigationIndexProvider);
                      final bool isTr = ref.watch(localeProvider).languageCode == 'tr';

                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          // 1. Dashboard (Home)
                          _buildBottomNavItem(
                            index: 0,
                            icon: Icons.space_dashboard_outlined,
                            activeIcon: Icons.space_dashboard_rounded,
                            label: isTr ? 'Ana Sayfa' : 'Home',
                            activeColor: dynamicTimerColor,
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
                            label: isTr ? 'Sağlık' : 'Health',
                            activeColor: dynamicTimerColor,
                            isSelected: navIndex == 1,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              ref.read(navigationIndexProvider.notifier).state = 1;
                            },
                          ),

                          // 3. Center Glowing SOS FAB
                          const GlassSphereSOSButton(),

                          // 4. Analytics & Stats
                          _buildBottomNavItem(
                            index: 2,
                            icon: Icons.bar_chart_outlined,
                            activeIcon: Icons.bar_chart_rounded,
                            label: isTr ? 'Analiz' : 'Stats',
                            activeColor: dynamicTimerColor,
                            isSelected: navIndex == 2,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              ref.read(navigationIndexProvider.notifier).state = 2;
                            },
                          ),

                          // 5. Achievements & Medals
                          _buildBottomNavItem(
                            index: 3,
                            icon: Icons.emoji_events_outlined,
                            activeIcon: Icons.emoji_events_rounded,
                            label: isTr ? 'Ödüller' : 'Awards',
                            activeColor: dynamicTimerColor,
                            isSelected: navIndex == 3,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              ref.read(navigationIndexProvider.notifier).state = 3;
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
              metrics: metrics,
              rank: rank,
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
                    color: const Color(0xFF00E5FF).withValues(alpha: 0.15),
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
                        milestone.getLocalizedTitle(Localizations.localeOf(context).languageCode),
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
                        ? const Color(0xFF10B981).withValues(alpha: 0.2)
                        : const Color(0xFF00E5FF).withValues(alpha: 0.2),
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
              milestone.getLocalizedDescription(Localizations.localeOf(context).languageCode),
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


