import 'dart:async';
import 'dart:math';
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
import 'package:zero_smoke/features/dashboard/presentation/providers/stats_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/milestone_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/focus_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/theme_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/precision_ticker.dart';
import 'package:zero_smoke/core/ui/animations/breathing_circle.dart';
import 'package:zero_smoke/core/widgets/shimmer_loading.dart';
import 'package:zero_smoke/core/widgets/custom_app_bar.dart';
import 'package:zero_smoke/core/theme/day_cycle_theme.dart';
import 'package:zero_smoke/core/theme/day_cycle_controller.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/dashboard_layout_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/health_milestone_lock_engine.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/dashboard_extra_cards.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/health_milestone_card.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/financial_goal_smart_card.dart';
import 'package:zero_smoke/features/dashboard/models/health_milestone.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import '../../domain/motivation_service.dart';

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
        if (now.difference(_lastAccelTime).inMilliseconds < 200) return; // Throttled to ~5 Hz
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
    final visibleCardKeys = ref.watch(
      dashboardLayoutProvider.select((s) {
        final layoutNotifier = ref.read(dashboardLayoutProvider.notifier);
        return s.cardOrder.where((key) => layoutNotifier.isCardVisible(key)).toList();
      }),
    );

    return metricsAsync.when(
      data: (QuitStats metrics) {
        return Container(
          color: Colors.transparent,
          child: Stack(
            children: <Widget>[
              Scaffold(
                backgroundColor: Colors.transparent,
                extendBodyBehindAppBar: true,
                appBar: CustomAppBar(
                  title: l10n.appTitle,
                  showLogo: true,
                  scrollController: _scrollController,
                ),
                body: SafeArea(
                  child: ReorderableListView.builder(
                    scrollController: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 80),
                    proxyDecorator: (Widget child, int index, Animation<double> animation) {
                      return AnimatedBuilder(
                        animation: animation,
                        builder: (BuildContext context, Widget? child) {
                          final double animValue = Curves.easeInOut.transform(animation.value);
                          final double scale = 1.0 + (0.02 * animValue);
                          return Transform.scale(
                            scale: scale,
                            child: Material(
                              color: Colors.transparent,
                              elevation: 8,
                              shadowColor: Colors.black38,
                              borderRadius: BorderRadius.circular(24),
                              child: child,
                            ),
                          );
                        },
                        child: child,
                      );
                    },
                    onReorder: (int oldIndex, int newIndex) {
                      HapticFeedback.mediumImpact();
                      ref.read(dashboardLayoutProvider.notifier).reorderVisibleCards(oldIndex, newIndex);
                    },
                    itemCount: visibleCardKeys.length,
                    itemBuilder: (BuildContext context, int index) {
                      final String cardKey = visibleCardKeys[index];
                      return Padding(
                        key: ValueKey<String>(cardKey),
                        padding: const EdgeInsets.only(bottom: 6),
                        child: _DashboardCardSlot(
                          index: index + 1,
                          cardKey: cardKey,
                          metrics: metrics,
                          appearanceController: _appearanceController,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => _buildLoadingSkeleton(theme),
      error: (Object e, StackTrace s) => CustomErrorBoundary(
        skeleton: _buildLoadingSkeleton(theme),
        child: const SizedBox.shrink(),
      ),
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

class _DashboardCardSlot extends StatelessWidget {
  final int index;
  final String cardKey;
  final QuitStats metrics;
  final AnimationController appearanceController;

  const _DashboardCardSlot({
    required this.index,
    required this.cardKey,
    required this.metrics,
    required this.appearanceController,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: appearanceController,
        builder: (BuildContext context, Widget? child) {
          final double start = 0.1 + (index * 0.08);
          final double end = start + 0.4;
          final CurvedAnimation curve = CurvedAnimation(
            parent: appearanceController,
            curve: Interval(start.clamp(0.0, 1.0), end.clamp(0.0, 1.0), curve: Curves.easeOutQuart),
          );

          return Opacity(
            opacity: curve.value,
            child: Transform.translate(
              offset: Offset(0, 20 * (1 - curve.value)),
              child: child,
            ),
          );
        },
        child: _buildCardContent(cardKey, metrics),
      ),
    );
  }

  Widget _buildCardContent(String key, QuitStats metrics) {
    switch (key) {
      case 'motivation':
        return const MotivationPosterWidget();
      case 'willpower':
        return const WillpowerTrackerCard();
      case 'ticker':
        return PrecisionTicker(
          startDate: metrics.startDate,
          totalVolumeSeconds: metrics.totalVolumeDuration.inSeconds - metrics.duration.inSeconds,
        );
      case 'financial':
        return const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            DashboardSavingsAndAvoidedRow(),
            SizedBox(height: 6),
            ClosestHealthMilestoneCard(),
            SizedBox(height: 6),
            NearestFinancialGoalCard(),
            SizedBox(height: 6),
            CompactWaterTrackerCard(),
          ],
        );
      case 'cigarettes':
        return const SizedBox.shrink();
      default:
        return const SizedBox.shrink();
    }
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
  const ClosestHealthMilestoneCard({super.key});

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

    final double computedProgress = closestMilestone.progress ?? 0.0;

    return HealthMilestoneCard(
      key: ValueKey<String>("closest_${closestMilestone.title}"),
      milestone: closestMilestone,
      progress: computedProgress,
      onTap: () {},
      isDashboardView: true,
    );
  }
}

/// 1. Purely Typographic Manifesto Poster
class MotivationPosterWidget extends ConsumerStatefulWidget {
  const MotivationPosterWidget({super.key});

  @override
  ConsumerState<MotivationPosterWidget> createState() => _MotivationPosterWidgetState();
}

class _MotivationPosterWidgetState extends ConsumerState<MotivationPosterWidget> with TickerProviderStateMixin {
  late List<MotivationItem> _items;
  int _currentIndex = 0;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _items = MotivationService.getAllItems();
    if (_items.isNotEmpty) {
      _currentIndex = Random().nextInt(_items.length);
    }
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _cycleQuote() {
    HapticFeedback.lightImpact();
    _controller.reverse().then((_) {
      if (!mounted) return;
      setState(() {
        _currentIndex = (_currentIndex + 1) % _items.length;
      });
      _controller.forward();
    });
  }

  Widget _buildHighlightedText(String text, BuildContext context, DayCycleTheme dayCycleTheme) {
    final cleanText = text.replaceAll('**', '').trim();

    const List<String> highlightKeywords = [
      'özgür', 'nefes', 'renk', 'renkler', 'güç', 'irade', 'başarı', 'temiz',
      'yaşam', 'zafer', 'ışık', 'mutluluk', 'temel', 'gelecek', 'adım', 'değişim',
      'duman', 'hiç', 'asla', 'bugün', 'yarın', 'karar', 'disiplin', 'zihin', 'beden',
      'negatif', 'pozitif', 'gölge', 'güneş', 'öz', 'özgürlük', 'özgürlüğün',
      'sigarasız', 'sağlık', 'sağlıklı', 'huzur', 'zaferdir', 'kararlılık'
    ];

    final bool isLight = dayCycleTheme.isLightPhase;
    final Color textColor = isLight ? const Color(0xFF0F172A) : Colors.white;
    final Color accentColor = isLight ? const Color(0xFF0F766E) : dayCycleTheme.accentColor;

    final words = cleanText.split(' ');
    final spans = <TextSpan>[];

    for (int i = 0; i < words.length; i++) {
      final word = words[i];
      final cleanWord = word.replaceAll(RegExp(r'[^\w\s]'), '').toLowerCase();
      final bool isKeyword = highlightKeywords.contains(cleanWord) || (word == word.toUpperCase() && word.length > 3);

      spans.add(
        TextSpan(
          text: "$word ",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            height: 1.35,
            fontWeight: FontWeight.w700,
            color: isKeyword ? accentColor : textColor,
          ),
        ),
      );
    }

    return RichText(
      text: TextSpan(children: spans),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) return const SizedBox.shrink();
    final currentItem = _items[_currentIndex];
    final cleanContent = currentItem.content.replaceAll('**', '').trim();

    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;

    final Color cardBgColor = dayCycleTheme.glassCardColor;
    final Color borderColor = dayCycleTheme.glassBorderColor;
    final bool isLight = dayCycleTheme.isLightPhase;
    final Color accentStripeColor = isLight ? const Color(0xFF0F766E) : dayCycleTheme.accentColor;

    return RepaintBoundary(
      child: GestureDetector(
        onTap: _cycleQuote,
        onLongPress: () {
          HapticFeedback.mediumImpact();
          Clipboard.setData(ClipboardData(text: cleanContent));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Motivasyon sözü panoya kopyalandı!"),
              duration: Duration(seconds: 2),
            ),
          );
        },
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.0, 0.05),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic)),
          child: FadeTransition(
            opacity: _controller,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: cardBgColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor),
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          // Sol Dikey Aksan Çizgisi (4 dp kalınlığında stripe)
                          Container(
                            width: 4,
                            decoration: BoxDecoration(
                              color: accentStripeColor,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(16),
                                bottomLeft: Radius.circular(16),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              child: _buildHighlightedText(cleanContent, context, dayCycleTheme),
                            ),
                          ),
                        ],
                      ),
                    ),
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
