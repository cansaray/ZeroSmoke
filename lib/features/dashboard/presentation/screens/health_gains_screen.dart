import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';
import 'package:zero_smoke/core/navigation/navigation_provider.dart';
import '../../../../core/localization/dynamic_translations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/smoke_free_color_engine.dart';

import '../providers/stats_provider.dart';
import '../providers/willpower_score_provider.dart';
import '../../models/health_milestone.dart';
import '../widgets/bio_flip_card.dart';

class HealthGainsScreen extends ConsumerStatefulWidget {
  const HealthGainsScreen({super.key});

  static void navigateTo(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const HealthGainsScreen(),
      ),
    );
  }

  @override
  ConsumerState<HealthGainsScreen> createState() => _HealthGainsScreenState();
}

class _HealthGainsScreenState extends ConsumerState<HealthGainsScreen> with TickerProviderStateMixin {
  late final AnimationController _appearanceController;
  late final ScrollController _scrollController;
  late final ConfettiController _confettiController;
  bool _hasPlayedConfetti = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    _appearanceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();

    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _appearanceController.dispose();
    _scrollController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _checkAndPlayConfetti(double avgProgress) {
    if (!_hasPlayedConfetti && (avgProgress >= 0.25 || avgProgress >= 0.50 || avgProgress >= 0.75 || avgProgress >= 1.0)) {
      _hasPlayedConfetti = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _confettiController.play();
        }
      });
    }
  }

  Widget _buildTimelineItem({
    required HealthMilestone milestone,
    required double progress,
    required bool isFirst,
    required bool isLast,
  }) {
    final double clampedProgress = progress.clamp(0.0, 1.0);
    final int percentInt = (clampedProgress * 100).toInt();
    final bool isCompleted = percentInt >= 100 || clampedProgress >= 1.0;
    final bool isInProgress = percentInt > 0 && percentInt < 100;

    final Color dynamicTimerColor = SmokeFreeColorEngine.getColorForDuration(
        ref.watch(quitStatsProvider).value?.duration ?? Duration.zero);

    final Color nodeColor = isCompleted
        ? const Color(0xFF00FF87)
        : (isInProgress ? dynamicTimerColor : Colors.white24);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left Vertical Connected Timeline Bar Column
          SizedBox(
            width: 24,
            child: Column(
              children: [
                // Top connecting line
                Expanded(
                  child: Container(
                    width: 2,
                    color: isFirst
                        ? Colors.transparent
                        : (isCompleted
                            ? const Color(0xFF00FF87).withValues(alpha: 0.50)
                            : Colors.white12),
                  ),
                ),
                // Timeline Node Dot
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: nodeColor.withValues(alpha: 0.20),
                    border: Border.all(color: nodeColor, width: 2),
                    boxShadow: (isCompleted || isInProgress)
                        ? [
                            BoxShadow(
                              color: nodeColor.withValues(alpha: 0.40),
                              blurRadius: 8,
                              spreadRadius: 1,
                            )
                          ]
                        : [],
                  ),
                  child: Center(
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: nodeColor,
                      ),
                    ),
                  ),
                ),
                // Bottom connecting line
                Expanded(
                  child: Container(
                    width: 2,
                    color: isLast
                        ? Colors.transparent
                        : (isCompleted
                            ? const Color(0xFF00FF87).withValues(alpha: 0.50)
                            : Colors.white12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Right Content: Compact Sleek BioFlipCard
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: BioFlipCard(
                milestone: milestone,
                progress: progress,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<QuitStats> metricsAsync = ref.watch(quitStatsProvider);
    final WillpowerScoreData willpowerData = ref.watch(willpowerScoreProvider);
    final bool canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'nav_health').toUpperCase(),
          style: GoogleFonts.plusJakartaSans(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            fontSize: 16,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20,
          ),
          tooltip: "Geri Dön",
          onPressed: () {
            HapticFeedback.lightImpact();
            if (canPop) {
              Navigator.of(context).pop();
            } else {
              ref.read(navigationIndexProvider.notifier).state = 0;
            }
          },
        ),
      ),
      body: Stack(
        children: <Widget>[
          // Confetti overlay
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [Colors.greenAccent, Colors.cyanAccent, Colors.purpleAccent, Colors.amberAccent],
            ),
          ),

          // Ambient Glow Background
          Positioned(
            top: -40,
            right: -40,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.purpleAccent.withValues(alpha: 0.15),
                ),
              ),
            ),
          ),
          metricsAsync.when(
            data: (QuitStats metrics) {
              final List<double> progressValues = milestones
                  .map((m) => m.getProgress(metrics.duration, packYears: willpowerData.packYears))
                  .toList();

              int completedCount = 0;
              double totalProgress = 0;
              HealthMilestone? nextMilestone;
              double nextMilestoneProgress = 0;

              for (int i = 0; i < milestones.length; i++) {
                final double p = progressValues[i];
                totalProgress += p;
                if (p >= 1.0) {
                  completedCount++;
                } else if (nextMilestone == null) {
                  nextMilestone = milestones[i];
                  nextMilestoneProgress = p;
                }
              }
              final double avgProgress = totalProgress / milestones.length;
              _checkAndPlayConfetti(avgProgress);

              final Color dynamicTimerColor = SmokeFreeColorEngine.getColorForDuration(metrics.duration);

              return SafeArea(
                child: CustomScrollView(
                  controller: _scrollController,
                  key: const PageStorageKey('health_gains_list'),
                  physics: const BouncingScrollPhysics(),
                  slivers: <Widget>[
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 120),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate(<Widget>[
                          // Enhanced Top Overall Progress Glass Card
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.05),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: dynamicTimerColor.withValues(alpha: 0.35),
                                      width: 1.0,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Row(
                                        children: <Widget>[
                                          Icon(
                                            Icons.health_and_safety_rounded,
                                            color: dynamicTimerColor,
                                            size: 24,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'total_recovery_rate'),
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                          // Segmented Gauge Ring displaying overall percentage matching milestone cards
                                          SizedBox(
                                            width: 52,
                                            height: 52,
                                            child: Stack(
                                              alignment: Alignment.center,
                                              children: [
                                                CustomPaint(
                                                  size: const Size(52, 52),
                                                  painter: BioGaugeRingPainter(
                                                    progress: avgProgress,
                                                    activeColor: dynamicTimerColor,
                                                    trackColor: Colors.white,
                                                  ),
                                                ),
                                                Padding(
                                                  padding: const EdgeInsets.all(4.0),
                                                  child: FittedBox(
                                                    fit: BoxFit.scaleDown,
                                                    child: Text(
                                                      ref.watch(localeProvider).languageCode == 'tr'
                                                          ? "%${(avgProgress * 100).toInt()}"
                                                          : "${(avgProgress * 100).toInt()}%",
                                                      style: GoogleFonts.jetBrainsMono(
                                                        color: dynamicTimerColor,
                                                        fontSize: 9.5,
                                                        fontWeight: FontWeight.w900,
                                                        letterSpacing: -0.5,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      // Visual Progress Bar
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: LinearProgressIndicator(
                                          value: avgProgress.clamp(0.0, 1.0),
                                          minHeight: 8,
                                          backgroundColor: Colors.white.withValues(alpha: 0.1),
                                          valueColor: AlwaysStoppedAnimation<Color>(dynamicTimerColor),
                                        ),
                                      ),
                                      if (nextMilestone != null) ...[
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.track_changes_rounded,
                                              size: 14,
                                              color: Colors.white54,
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                "${DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'next_milestone_label')}: ${nextMilestone.getLocalizedTitle(ref.watch(localeProvider).languageCode)} (%${(nextMilestoneProgress * 100).toInt()})",
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.white70,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              nextMilestone.getLocalizedTimeText(ref.watch(localeProvider).languageCode),
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w800,
                                                color: dynamicTimerColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // List of Biological Recovery Connected Timeline Items
                          ...List<Widget>.generate(milestones.length, (int index) {
                            return _buildTimelineItem(
                              milestone: milestones[index],
                              progress: progressValues[index],
                              isFirst: index == 0,
                              isLast: index == milestones.length - 1,
                            );
                          }),
                        ]),
                      ),
                    ),
                  ],
                ),
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(color: Colors.cyanAccent),
            ),
            error: (Object error, StackTrace stack) => Center(
              child: Text(
                "Yükleme hatası: $error",
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
