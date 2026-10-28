import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';
import 'package:zero_smoke/core/navigation/navigation_provider.dart';
import '../../../../core/localization/dynamic_translations.dart';
import '../../../../core/localization/locale_provider.dart';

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
    final bool isCompleted = clampedProgress >= 1.0;
    final bool isInProgress = clampedProgress > 0.0 && clampedProgress < 1.0;

    final Color nodeColor = isCompleted
        ? const Color(0xFF00FF87)
        : (isInProgress ? const Color(0xFF00E5FF) : Colors.white24);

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
                                      color: Colors.cyanAccent.withValues(alpha: 0.25),
                                      width: 1.0,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Row(
                                        children: <Widget>[
                                          const Icon(
                                            Icons.health_and_safety_rounded,
                                            color: Colors.cyanAccent,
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
                                          // Segmented Gauge Ring displaying overall percentage!
                                          SizedBox(
                                            width: 56,
                                            height: 56,
                                            child: Stack(
                                              alignment: Alignment.center,
                                              children: [
                                                CustomPaint(
                                                  size: const Size(56, 56),
                                                  painter: BioGaugeRingPainter(
                                                    progress: avgProgress,
                                                    activeColor: Colors.cyanAccent,
                                                    trackColor: Colors.white,
                                                  ),
                                                ),
                                                Text(
                                                  ref.watch(localeProvider).languageCode == 'tr'
                                                      ? "%${(avgProgress * 100).toInt()}"
                                                      : "${(avgProgress * 100).toInt()}%",
                                                  style: GoogleFonts.rajdhani(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w900,
                                                    color: Colors.cyanAccent,
                                                    shadows: const [
                                                      Shadow(
                                                        color: Colors.cyanAccent,
                                                        blurRadius: 6,
                                                      ),
                                                    ],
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
                                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.cyanAccent),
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
                                                color: Colors.cyanAccent,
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
