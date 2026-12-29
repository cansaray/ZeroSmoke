import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zero_smoke/core/navigation/app_router.dart';
import 'package:zero_smoke/core/services/app_update_service.dart';
import 'package:zero_smoke/core/services/audio_service.dart';
import 'package:zero_smoke/core/services/home_widget_service.dart';
import 'package:zero_smoke/core/services/new_year_2027_service.dart';
import 'package:zero_smoke/core/services/notification_service.dart';
import 'package:zero_smoke/core/localization/dynamic_translations.dart';
import 'package:zero_smoke/core/localization/locale_provider.dart';
import 'package:zero_smoke/core/services/preferences_service.dart';
import 'package:zero_smoke/core/theme/new_year_theme_provider.dart';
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
import '../../../auth/providers/avatar_provider.dart';
import 'package:zero_smoke/features/dashboard/models/health_milestone.dart';
import '../widgets/zen_mode/zen_view_widget.dart';
import '../providers/hero_timer_style_provider.dart';
import '../widgets/dashboard_bottom_bar.dart';
import '../widgets/medal_ceremony_overlay.dart';
import '../widgets/new_year_midnight_celebration.dart';
import '../widgets/next_milestone_strip.dart';
import 'main_navigation_screen.dart';
import 'dream_chest_screen.dart';
import 'package:zero_smoke/features/dashboard/domain/models/gamification_rank.dart';
import '../widgets/bento_card.dart';
import '../widgets/metric_info_dialog.dart';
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
  int _headerTitleIndex = 0;

  bool _isZenMode = false;
  bool _showQuoteWallArt = false;

  Timer? _midnightWatchTimer;
  int? _finalTenSeconds; // 10..1 during final 10 seconds before 2027 (or preview)
  bool _showMidnightCelebration = false;
  bool _midnightAlreadyCelebrated = false;
  bool _isMidnightPreviewRun = false;

  String _formatLifeRegained(double minutes, String langCode) {
    final bool useComma = langCode == 'tr';
    if (minutes >= 1440) {
      final double days = minutes / 1440.0;
      final bool isSingular = (days.toInt() == 0 || days.toInt() == 1 || days == 1.0);
      final String unitKey = isSingular ? 'unit_day' : 'unit_day_plural';
      final String unit = DynamicTranslations.get(langCode, unitKey);
      final String formatted = useComma ? days.toStringAsFixed(1).replaceAll('.', ',') : days.toStringAsFixed(1);
      return "+$formatted $unit";
    } else if (minutes >= 60) {
      final double hours = minutes / 60.0;
      final bool isSingular = (hours.toInt() == 0 || hours.toInt() == 1 || hours == 1.0);
      final String unitKey = isSingular ? 'unit_hour' : 'unit_hour_plural';
      final String unit = DynamicTranslations.get(langCode, unitKey);
      final String formatted = useComma ? hours.toStringAsFixed(1).replaceAll('.', ',') : hours.toStringAsFixed(1);
      return "+$formatted $unit";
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
    // Kept as a no-op pulse trigger so the top-left mood button stays cleanly aligned.
    if (_headerTitleIndex % 2 == 0) {
      if (_moodRollController.isAnimating) {
        _moodRollController.stop();
      }
      _moodRollController.reset();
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

    _moodRollController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800), // Yavaşlatılmış, akıcı yuvarlanma süresi
    );

    _greetingTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) {
        setState(() {
          _headerTitleIndex = (_headerTitleIndex + 1) % 4;
        });
        if (_headerTitleIndex % 2 == 1) {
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
      Future<void>.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) {
          unawaited(NotificationService.requestPermissionIfNeeded());
        }
      });
      Future<void>.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          unawaited(AppUpdateService.checkAndPromptIfAvailable(context));
        }
      });
      unawaited(_initMidnightCelebrationWatcher());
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

  Future<void> _initMidnightCelebrationWatcher() async {
    _midnightAlreadyCelebrated = await NewYear2027Service.hasCelebratedMidnight2027();
    if (!mounted) return;

    _midnightWatchTimer?.cancel();
    _midnightWatchTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_isMidnightPreviewRun || _showMidnightCelebration || _midnightAlreadyCelebrated) return;

      final DateTime now = DateTime.now();
      final DateTime target = DateTime(2027, 1, 1);
      final int secsLeft = target.difference(now).inSeconds;

      if (secsLeft <= 10 && secsLeft >= 1) {
        HapticFeedback.lightImpact();
        unawaited(ref.read(audioServiceProvider).playTransitionChime());
        setState(() => _finalTenSeconds = secsLeft);
      } else if (secsLeft <= 0 && secsLeft >= -15) {
        _midnightAlreadyCelebrated = true;
        unawaited(NewYear2027Service.markMidnight2027Celebrated());
        setState(() {
          _finalTenSeconds = null;
          _showMidnightCelebration = true;
        });
      } else if (_finalTenSeconds != null) {
        setState(() => _finalTenSeconds = null);
      }
    });
  }

  void _startMidnightPreviewSequence() {
    if (_isMidnightPreviewRun || _showMidnightCelebration) return;
    _isMidnightPreviewRun = true;
    int sec = 10;
    setState(() => _finalTenSeconds = sec);
    HapticFeedback.lightImpact();
    unawaited(ref.read(audioServiceProvider).playTransitionChime());

    Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      sec--;
      if (sec >= 1) {
        HapticFeedback.lightImpact();
        unawaited(ref.read(audioServiceProvider).playTransitionChime());
        setState(() => _finalTenSeconds = sec);
      } else {
        t.cancel();
        setState(() {
          _finalTenSeconds = null;
          _showMidnightCelebration = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _midnightWatchTimer?.cancel();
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

    // Watch reactive New Year theme preference so Settings toggle updates Dashboard immediately
    ref.watch(newYearThemeModeProvider);

    // Listen for Developer Preview trigger of the 10-second countdown & midnight celebration
    ref.listen<bool>(previewMidnight2027Provider, (bool? prev, bool next) {
      if (next && !(prev ?? false)) {
        ref.read(previewMidnight2027Provider.notifier).state = false;
        _startMidnightPreviewSequence();
      }
    });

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

          // Gentle Winter Snowfall Overlay during New Year Window (Dec 31 – Jan 2)
          if (NewYear2027Service.isNewYearWindow())
            const Positioned.fill(
              child: IgnorePointer(
                child: _NewYearSnowfallOverlay(),
              ),
            ),

          // Main Single-Screen Non-Scrollable Viewport
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  // 1. Top Header Bar (Symmetric 40-Center-40 Alignment)
                  Row(
                    children: [
                      // Left: User Avatar + Mood Status Dot (replaces ambiguous lightning icon)
                      Consumer(
                        builder: (context, ref, _) {
                          final mood = ref.watch(selectedMoodProvider);
                          final String? avatarPath = ref.watch(userAvatarProvider);
                          final String displayName =
                              (ref.watch(currentUserProvider)?.displayName ?? '').trim();
                          final String initial = displayName.isNotEmpty
                              ? displayName.substring(0, 1).toUpperCase()
                              : 'N';
                          final bool hasAvatarFile =
                              !kIsWeb && avatarPath != null && File(avatarPath).existsSync();

                          return Tooltip(
                            message: ref.watch(localeProvider).languageCode == 'tr'
                                ? 'Bugünkü Ruh Halin'
                                : 'Daily Mood Check-in',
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
                              child: Semantics(
                                button: true,
                                label: ref.watch(localeProvider).languageCode == 'tr'
                                    ? 'Bugünkü Ruh Halin'
                                    : 'Daily Mood Check-in',
                                child: SizedBox(
                                  width: 48,
                                  height: 48,
                                  child: Center(
                                    child: SizedBox(
                                      width: 40,
                                      height: 40,
                                      child: Stack(
                                  clipBehavior: Clip.none,
                                  children: <Widget>[
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: <Color>[
                                            dynamicTimerColor.withValues(alpha: 0.32),
                                            const Color(0xFF131B26),
                                          ],
                                        ),
                                        border: Border.all(
                                          color: Colors.white.withValues(alpha: 0.22),
                                          width: 1.2,
                                        ),
                                      ),
                                      child: ClipOval(
                                        child: hasAvatarFile
                                            ? Image.file(
                                                File(avatarPath),
                                                fit: BoxFit.cover,
                                                width: 40,
                                                height: 40,
                                              )
                                            : Center(
                                                child: Text(
                                                  initial,
                                                  style: GoogleFonts.plusJakartaSans(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w800,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                      ),
                                    ),
                                    Positioned(
                                      right: -1,
                                      bottom: -1,
                                      child: Container(
                                        width: 13,
                                        height: 13,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: mood.color,
                                          border: Border.all(
                                            color: const Color(0xFF0B0E14),
                                            width: 2,
                                          ),
                                          boxShadow: <BoxShadow>[
                                            BoxShadow(
                                              color: mood.color.withValues(alpha: 0.6),
                                              blurRadius: 6,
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
                    );
                  },
                ),

                      // Center: Animated Greeting / App Name (+ New Year's Day 2027 festive rotation)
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
                            child: Builder(
                              builder: (BuildContext context) {
                                final String langCode = ref.watch(localeProvider).languageCode;
                                final bool isNewYearDay = NewYear2027Service.isNewYearDay2027();
                                final int slot = isNewYearDay
                                    ? (_headerTitleIndex % 4)
                                    : (_headerTitleIndex % 2);
                                final String titleText;
                                final bool isFestiveSlot = isNewYearDay && (slot == 2 || slot == 3);
                                switch (slot) {
                                  case 1:
                                    titleText = DynamicTranslations.get(langCode, 'app_name');
                                    break;
                                  case 2:
                                    titleText = 'Hoşgeldin 2027 ✨';
                                    break;
                                  case 3:
                                    titleText = 'Mutlu Yıllar 🎉';
                                    break;
                                  default:
                                    titleText = _getGreetingText(ref);
                                }
                                return AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 1500),
                                  switchInCurve: Curves.easeInOutCubic,
                                  switchOutCurve: Curves.easeInOutCubic,
                                  child: Text(
                                    titleText,
                                    key: ValueKey<String>(titleText),
                                    style: GoogleFonts.plusJakartaSans(
                                      color: isFestiveSlot
                                          ? const Color(0xFFFFE59E)
                                          : Colors.white,
                                      fontSize: 18,
                                      fontWeight: isFestiveSlot
                                          ? FontWeight.w800
                                          : FontWeight.w700,
                                      shadows: isFestiveSlot
                                          ? <Shadow>[
                                              Shadow(
                                                color: NewYear2027Service.champagneGold
                                                    .withValues(alpha: 0.45),
                                                blurRadius: 12,
                                              ),
                                            ]
                                          : null,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),

                      // Right: Hamburger Menu (48x48 accessible touch target)
                      Semantics(
                        button: true,
                        label: ref.watch(localeProvider).languageCode == 'tr' ? 'Menü' : 'Menu',
                        child: Builder(
                          builder: (BuildContext context) {
                            final bool isNewYear = NewYear2027Service.isNewYearWindow();
                            return SizedBox(
                              width: 48,
                              height: 48,
                              child: Center(
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: isNewYear
                                        ? NewYear2027Service.champagneGold.withValues(alpha: 0.10)
                                        : Colors.white.withValues(alpha: 0.06),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isNewYear
                                          ? NewYear2027Service.champagneGold.withValues(alpha: 0.45)
                                          : Colors.white.withValues(alpha: 0.12),
                                    ),
                                    boxShadow: isNewYear
                                        ? <BoxShadow>[
                                            BoxShadow(
                                              color: NewYear2027Service.champagneGold.withValues(alpha: 0.16),
                                              blurRadius: 10,
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    icon: Icon(
                                      Icons.segment_rounded,
                                      color: isNewYear
                                          ? NewYear2027Service.champagneGold
                                          : Colors.white,
                                      size: 22,
                                    ),
                                    onPressed: () {
                                      HapticFeedback.lightImpact();
                                      showTopDownNavigationMenu(context, ref);
                                    },
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  // Slim Live 2027 New Year Countdown Pill (Dec 31 – Jan 2 window)
                  if (NewYear2027Service.isNewYearWindow()) ...<Widget>[
                    const SizedBox(height: 2),
                    const _NewYear2027CountdownPill(),
                  ],

                  const SizedBox(height: 6),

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
                                  // 2. Top Section: Final 10-Second 2027 Countdown OR Hero Timer OR Quote Wall
                                  Expanded(
                                    flex: 6,
                                    child: _finalTenSeconds != null
                                        ? DialTenSecondCountdown(secondsLeft: _finalTenSeconds!)
                                        : (_showQuoteWallArt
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
                                              )),
                                  ),

                              const SizedBox(height: 6),

                              // Next Health Milestone Live Progress Strip
                              NextMilestoneStrip(
                                duration: metrics.duration,
                                accentColor: dynamicTimerColor,
                                langCode: ref.watch(localeProvider).languageCode,
                                onTapMilestone: (HealthMilestone m, int pct) =>
                                    _showMilestoneDetailSheet(context, m, pct),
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
                                          Builder(
                                            builder: (context) {
                                              final String lang = ref.watch(localeProvider).languageCode;
                                              final bool isTr = lang == 'tr';
                                              final int packsSaved = metrics.notSmokedCount ~/ 20;
                                              final String savingsSub = metrics.savedMoney < 1
                                                  ? (isTr ? 'Canlı birikiyor' : 'Growing live')
                                                  : (packsSaved > 0
                                                      ? (isTr ? '$packsSaved paket tasarruf' : '$packsSaved packs saved')
                                                      : (isTr ? 'İlk paket yolunda' : 'Toward 1st pack'));
                                              final String lifeSub = metrics.lifeRegainedMinutes < 1
                                                  ? (isTr ? 'İyileşme başladı' : 'Recovery active')
                                                  : (isTr ? 'Sağlıklı ömür' : 'Healthy time');
                                              final String cigsSub = metrics.notSmokedCount == 0
                                                  ? (isTr ? 'İlk sigara yolda' : 'First stick ahead')
                                                  : (isTr ? 'Dumansız zafer' : 'Smoke-free wins');
                                              final String breathSub = (metrics.notSmokedCount * 0.5).toInt() == 0
                                                  ? (isTr ? 'Temiz oksijen' : 'Fresh oxygen')
                                                  : (isTr ? 'Arınmış hava' : 'Clean air');

                                              final bool isNewYear = NewYear2027Service.isNewYearWindow();
                                              final Color savingsAccent = isNewYear
                                                  ? NewYear2027Service.champagneGold
                                                  : const Color(0xFF10B981);
                                              final Color lifeAccent = isNewYear
                                                  ? const Color(0xFFF59E0B)
                                                  : const Color(0xFFFF2A6D);
                                              final Color cigsAccent = isNewYear
                                                  ? const Color(0xFFBAE6FD)
                                                  : const Color(0xFF00E5FF);
                                              final Color breathAccent = isNewYear
                                                  ? const Color(0xFF34D399)
                                                  : const Color(0xFF8B5CF6);

                                              return Column(
                                                children: [
                                                  Expanded(
                                                    child: Row(
                                                      children: [
                                                        Expanded(
                                                          child: BentoCard(
                                                            title: DynamicTranslations.get(lang, 'total_savings'),
                                                            value: CurrencyFormatter.format(metrics.savedMoney),
                                                            icon: Icons.savings_rounded,
                                                            subtitle: savingsSub,
                                                            accentColor: savingsAccent,
                                                            onTap: () {
                                                              showMetricInfoDialog(
                                                                context,
                                                                title: DynamicTranslations.get(lang, 'savings_title'),
                                                                badgeText: DynamicTranslations.get(lang, 'savings_badge'),
                                                                icon: Icons.account_balance_wallet_rounded,
                                                                accentColor: savingsAccent,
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
                                                            title: DynamicTranslations.get(lang, 'life_regained'),
                                                            value: _formatLifeRegained(metrics.lifeRegainedMinutes, lang),
                                                            icon: Icons.favorite_rounded,
                                                            subtitle: lifeSub,
                                                            accentColor: lifeAccent,
                                                            onTap: () {
                                                              showMetricInfoDialog(
                                                                context,
                                                                title: DynamicTranslations.get(lang, 'life_title'),
                                                                badgeText: DynamicTranslations.get(lang, 'life_badge'),
                                                                icon: Icons.favorite_rounded,
                                                                accentColor: lifeAccent,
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
                                                            title: DynamicTranslations.get(lang, 'smoke_free'),
                                                            value: CurrencyFormatter.formatInteger(
                                                              metrics.notSmokedCount,
                                                              suffix: lang == 'en'
                                                                  ? ((metrics.notSmokedCount == 0 || metrics.notSmokedCount == 1) ? 'Piece' : 'Pieces')
                                                                  : 'Adet',
                                                            ),
                                                            icon: Icons.smoke_free_rounded,
                                                            subtitle: cigsSub,
                                                            accentColor: cigsAccent,
                                                            onTap: () {
                                                              showMetricInfoDialog(
                                                                context,
                                                                title: DynamicTranslations.get(lang, 'smoke_free_title'),
                                                                badgeText: DynamicTranslations.get(lang, 'smoke_free_badge'),
                                                                icon: Icons.smoke_free_rounded,
                                                                accentColor: cigsAccent,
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
                                                            title: DynamicTranslations.get(lang, 'clean_breath'),
                                                            value: CurrencyFormatter.formatInteger((metrics.notSmokedCount * 0.5).toInt(), suffix: 'L'),
                                                            icon: Icons.air_rounded,
                                                            subtitle: breathSub,
                                                            accentColor: breathAccent,
                                                            onTap: () {
                                                              showMetricInfoDialog(
                                                                context,
                                                                title: DynamicTranslations.get(lang, 'clean_breath_title'),
                                                                badgeText: DynamicTranslations.get(lang, 'clean_breath_badge'),
                                                                icon: Icons.air_rounded,
                                                                accentColor: breathAccent,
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
                                              );
                                            },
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
                                                ? dynamicTimerColor
                                                : Colors.white.withValues(alpha: 0.20),
                                            borderRadius: BorderRadius.circular(3),
                                            boxShadow: isActive
                                                ? [
                                                    BoxShadow(
                                                      color: dynamicTimerColor.withValues(alpha: 0.5),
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

          // Modular Floating Bottom Navigation Bar
          Positioned(
            bottom: 12,
            left: 16,
            right: 16,
            child: DashboardBottomBar(activeColor: dynamicTimerColor),
          ),

          // Full-Screen One-Time-Only Midnight 2027 Word-by-Word Celebration
          if (_showMidnightCelebration)
            NewYearMidnightCelebrationOverlay(
              onFinished: () {
                if (mounted) {
                  setState(() {
                    _showMidnightCelebration = false;
                    _isMidnightPreviewRun = false;
                  });
                }
              },
            ),
        ],
      ),
    );
  }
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

class _NewYear2027CountdownPill extends StatefulWidget {
  const _NewYear2027CountdownPill();

  @override
  State<_NewYear2027CountdownPill> createState() => _NewYear2027CountdownPillState();
}

class _NewYear2027CountdownPillState extends State<_NewYear2027CountdownPill> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DateTime target2027 = DateTime(2027, 1, 1);
    final Duration remaining = target2027.difference(_now);

    if (remaining.isNegative || remaining == Duration.zero) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Text(
          '❄ HOŞ GELDİN 2027 • DUMANSIZ YIL ❄',
          textAlign: TextAlign.center,
          style: GoogleFonts.cinzel(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: NewYear2027Service.champagneGold,
            letterSpacing: 1.4,
            shadows: <Shadow>[
              Shadow(
                color: NewYear2027Service.champagneGold.withValues(alpha: 0.65),
                blurRadius: 12,
              ),
            ],
          ),
        ),
      );
    }

    final int d = remaining.inDays;
    final int h = remaining.inHours % 24;
    final int m = remaining.inMinutes % 60;
    final int s = remaining.inSeconds % 60;
    final String timeStr = d >= 1
        ? '${d}g ${h.toString().padLeft(2, '0')}s ${m.toString().padLeft(2, '0')}dk ${s.toString().padLeft(2, '0')}sn'
        : '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';

    // Frameless, wallpaper-embedded luxury editorial typography
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          children: <InlineSpan>[
            TextSpan(
              text: '❄ 2027\'YE  ',
              style: GoogleFonts.cinzel(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: const Color(0xFFEAF6FF).withValues(alpha: 0.86),
                letterSpacing: 1.5,
                shadows: <Shadow>[
                  Shadow(
                    color: NewYear2027Service.champagneGold.withValues(alpha: 0.45),
                    blurRadius: 10,
                  ),
                ],
              ),
            ),
            TextSpan(
              text: timeStr,
              style: GoogleFonts.rajdhani(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: NewYear2027Service.champagneGold,
                letterSpacing: 0.8,
                fontFeatures: const <ui.FontFeature>[
                  ui.FontFeature.tabularFigures(),
                ],
                shadows: <Shadow>[
                  Shadow(
                    color: NewYear2027Service.champagneGold.withValues(alpha: 0.60),
                    blurRadius: 14,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Snowflake {
  final double x;
  final double y;
  final double radius;
  final double speed;
  final double sway;
  final double opacity;
  final double rotationOffset;
  final bool isCrystal;

  _Snowflake(math.Random rnd)
      : x = rnd.nextDouble(),
        y = rnd.nextDouble(),
        radius = 2.6 + rnd.nextDouble() * 4.4,
        speed = 0.18 + rnd.nextDouble() * 0.42,
        sway = 0.012 + rnd.nextDouble() * 0.022,
        opacity = 0.20 + rnd.nextDouble() * 0.34,
        rotationOffset = rnd.nextDouble() * math.pi,
        isCrystal = rnd.nextDouble() < 0.72;
}

class _NewYearSnowfallOverlay extends StatefulWidget {
  const _NewYearSnowfallOverlay();

  @override
  State<_NewYearSnowfallOverlay> createState() => _NewYearSnowfallOverlayState();
}

class _NewYearSnowfallOverlayState extends State<_NewYearSnowfallOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final List<_Snowflake> _flakes = <_Snowflake>[];

  @override
  void initState() {
    super.initState();
    final math.Random rnd = math.Random(2027);
    for (int i = 0; i < 26; i++) {
      _flakes.add(_Snowflake(rnd));
    }
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, _) {
          return CustomPaint(
            painter: _SnowfallPainter(
              flakes: _flakes,
              progress: _controller.value,
            ),
          );
        },
      ),
    );
  }
}

class _SnowfallPainter extends CustomPainter {
  final List<_Snowflake> flakes;
  final double progress;

  _SnowfallPainter({required this.flakes, required this.progress});

  void _drawCrystalSnowflake(
    Canvas canvas,
    Offset center,
    double r,
    double rotation,
    Paint paint,
  ) {
    for (int arm = 0; arm < 6; arm++) {
      final double angle = rotation + (arm * math.pi / 3);
      final double cosA = math.cos(angle);
      final double sinA = math.sin(angle);
      final Offset tip = Offset(center.dx + r * cosA, center.dy + r * sinA);
      canvas.drawLine(center, tip, paint);

      // Delicate crystalline side branches at 65% along each arm
      if (r >= 4.0) {
        final Offset mid = Offset(center.dx + r * 0.62 * cosA, center.dy + r * 0.62 * sinA);
        final double branchLen = r * 0.34;
        for (final double offset in const <double>[-0.55, 0.55]) {
          final double bAngle = angle + offset;
          final Offset bTip = Offset(
            mid.dx + branchLen * math.cos(bAngle),
            mid.dy + branchLen * math.sin(bAngle),
          );
          canvas.drawLine(mid, bTip, paint);
        }
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Paint strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05
      ..strokeCap = StrokeCap.round;
    final Paint dotPaint = Paint()..style = PaintingStyle.fill;

    for (final _Snowflake f in flakes) {
      final double dy = (f.y + progress * f.speed) % 1.0;
      final double dx = (f.x + math.sin((progress * 2 * math.pi) + f.y * 7) * f.sway) % 1.0;
      final Offset pos = Offset(dx * size.width, dy * size.height);

      if (f.isCrystal) {
        strokePaint.color = const Color(0xFFEAF6FF).withValues(alpha: f.opacity);
        final double rot = f.rotationOffset + (progress * 2 * math.pi * 0.5);
        _drawCrystalSnowflake(canvas, pos, f.radius, rot, strokePaint);
      } else {
        dotPaint.color = NewYear2027Service.champagneGold.withValues(alpha: f.opacity * 0.85);
        canvas.drawCircle(pos, f.radius * 0.38, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SnowfallPainter oldDelegate) =>
      oldDelegate.progress != progress;
}


