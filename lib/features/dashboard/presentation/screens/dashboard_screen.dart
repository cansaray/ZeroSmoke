import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:zero_smoke/core/navigation/app_router.dart';
import 'package:zero_smoke/core/providers/haptic_provider.dart';
import 'package:zero_smoke/core/services/auth_cleanup_service.dart';
import 'package:zero_smoke/core/widgets/custom_error_boundary.dart';
import 'package:zero_smoke/core/widgets/glass_container.dart';
import 'package:zero_smoke/core/theme/day_cycle_theme.dart';
import 'package:zero_smoke/core/theme/day_cycle_controller.dart';
import 'package:zero_smoke/features/dashboard/presentation/screens/health_gains_screen.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/stats_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/milestone_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/focus_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/theme_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/precision_ticker.dart';
import 'package:zero_smoke/core/ui/animations/breathing_circle.dart';
import 'package:zero_smoke/core/widgets/shimmer_loading.dart';
import 'package:zero_smoke/core/widgets/custom_app_bar.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/health_milestone_lock_engine.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/financial_goal_smart_card.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/hydration_macro_card.dart';

import 'package:zero_smoke/features/dashboard/models/health_milestone.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import 'package:zero_smoke/features/auth/providers/auth_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/dashboard_extra_cards.dart';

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
  }

  String _getGreetingText(WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final String? rawName = user?.displayName;
    final String userName = (rawName != null && rawName.trim().isNotEmpty)
        ? rawName.trim().split(' ').first
        : "Kadir";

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
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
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
      const SnackBar(content: Text("Ses seçme özelliği için 'file_picker' paketi gereklidir.")),
    );
  }

  void _checkMilestones(int notSmokedCount) {
    if (notSmokedCount == 10 || notSmokedCount == 20) {
      ref.read(milestonePulseProvider.notifier).state = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFocusMode = ref.watch(isFocusModeProvider);
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    if (isFocusMode) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: <Widget>[
            const BreathingCircle(),
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Center(
                child: TextButton.icon(
                  onPressed: _pickCustomAudio,
                  icon: const Icon(Icons.music_note_rounded, color: Colors.cyanAccent),
                  label: const Text("Özel Ses Seç", style: TextStyle(color: Colors.cyanAccent)),
                  style: TextButton.styleFrom(backgroundColor: Colors.white10),
                ),
              ),
            ),
          ],
        ),
      );
    }

    ref.listen(quitStatsProvider, (previous, next) {
      if (next.hasValue) {
        _checkMilestones(next.value!.notSmokedCount);
      }
    });

    final metricsAsync = ref.watch(quitStatsProvider);

    return metricsAsync.when(
      data: (QuitStats metrics) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          extendBodyBehindAppBar: true,
          appBar: CustomAppBar(
            title: l10n.appTitle,
            showLogo: true,
            scrollController: _scrollController,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Top Section (Free-floating): Greeting (90% opacity white)
                  Text(
                    _getGreetingText(ref),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withValues(alpha: 0.90),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Frameless minimalist mood emojis floating directly on background
                  const WillpowerTrackerCard(),
                  const SizedBox(height: 14),

                  // 2. Mid-Top Section (Free-floating): Motivational slogan in clean modern sans-serif typography (70% opacity white)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      l10n.appSlogan,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withValues(alpha: 0.70),
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const SizedBox(height: 14),

                  // 2. Middle Section: Counter & Water Tracker inside spacious rounded frosted glass card
                  GlassContainer(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "DUMANSIZ ZAMAN",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white70,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              const SizedBox(height: 12),
                              AspectRatio(
                                aspectRatio: 1.0,
                                child: PrecisionTicker(
                                  startDate: metrics.startDate,
                                  totalVolumeSeconds: metrics.totalVolumeDuration.inSeconds - metrics.duration.inSeconds,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "GÜNLÜK SU TAKİBİ",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white70,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const HydrationMacroCard(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 3. Lower Section: Two side-by-side rounded glass cards for Financial Savings & Cigarettes Not Smoked
                  const GlassContainer(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DashboardSavingsAndAvoidedRow(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 4. Larger glass card containing Felç Riski and Yeni Koşu Ayakkabısı
                  const GlassContainer(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ClosestHealthMilestoneCard(isFrameless: false),
                        SizedBox(height: 12),
                        NearestFinancialGoalCard(isFrameless: false),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
      loading: () => _buildLoadingSkeleton(theme),
      error: (Object e, StackTrace s) {
        debugPrint("Dashboard Error: $e\n$s");
        return CustomErrorBoundary(
          skeleton: _buildLoadingSkeleton(theme),
          child: Center(child: Text('Hata oluştu: $e', style: const TextStyle(color: Colors.red))),
        );
      },
    );
  }

  Widget _buildLoadingSkeleton(ThemeData theme) {
    return const SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 10, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(height: 10),
          ShimmerLoading(width: double.infinity, height: 200, borderRadius: 24),
          SizedBox(height: 16),
          Center(child: ShimmerLoading(width: 120, height: 32, borderRadius: 30)),
          SizedBox(height: 24),
          Row(
            children: <Widget>[
              Expanded(child: ShimmerLoading(width: double.infinity, height: 100, borderRadius: 24)),
              SizedBox(width: 16),
              Expanded(child: ShimmerLoading(width: double.infinity, height: 100, borderRadius: 24)),
            ],
          ),
          SizedBox(height: 16),
          ShimmerLoading(width: double.infinity, height: 120, borderRadius: 24),
          SizedBox(height: 24),
        ],
      ),
    );
  }
}

class DashboardSavingsAndAvoidedRow extends StatelessWidget {
  const DashboardSavingsAndAvoidedRow({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: <Widget>[
        Expanded(child: FinancialSavingsCard()),
        SizedBox(width: 8),
        Expanded(child: CigarettesNotSmokedCard()),
      ],
    );
  }
}

class ClosestHealthMilestoneCard extends ConsumerWidget {
  final bool isFrameless;

  const ClosestHealthMilestoneCard({
    super.key,
    this.isFrameless = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final milestoneState = ref.watch(healthMilestoneLockEngineProvider);
    final milestones = milestoneState.milestones;

    if (milestones.isEmpty) return const SizedBox.shrink();

    final uncompleted = milestones.where((m) => (m.progress ?? 0.0) < 1.0).toList();

    HealthMilestone closestMilestone;
    if (uncompleted.isNotEmpty) {
      uncompleted.sort((a, b) => (b.progress ?? 0.0).compareTo(a.progress ?? 0.0));
      closestMilestone = uncompleted.first;
    } else {
      closestMilestone = milestones.last;
    }

    final double computedProgress = (closestMilestone.progress ?? 0.0).clamp(0.0, 1.0);
    final dayCycleTheme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.night;

    final Color cardBg = dayCycleTheme.glassCardColor;
    final Color borderColor = dayCycleTheme.glassBorderColor;
    final Color titleColor = dayCycleTheme.textPrimary;
    final Color accentGreen = dayCycleTheme.isLightPhase
        ? const Color(0xFF047857)
        : const Color(0xFF10B981);

    final Widget contentRow = Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: accentGreen.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(
            closestMilestone.icon,
            color: accentGreen,
            size: 20,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "FELÇ RİSKİ",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: accentGreen,
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  closestMilestone.timeText,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: accentGreen.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: accentGreen.withValues(alpha: 0.35),
              width: 0.8,
            ),
          ),
          child: Text(
            "%${(computedProgress * 100).toInt()}",
            style: GoogleFonts.jetBrainsMono(
              color: accentGreen,
              fontWeight: FontWeight.w900,
              fontSize: 10,
            ),
          ),
        ),
      ],
    );

    if (isFrameless) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            HealthGainsScreen.navigateTo(context);
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: contentRow,
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              HealthGainsScreen.navigateTo(context);
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor, width: 0.8),
              ),
              child: contentRow,
            ),
          ),
        ),
      ),
    );
  }
}
