import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';

import '../providers/stats_provider.dart';
import '../providers/willpower_score_provider.dart';
import '../../models/health_milestone.dart';
import '../widgets/health_milestone_card.dart';
import '../../../../core/widgets/shimmer_widget.dart';

class ScrollOffsetProvider extends InheritedWidget {
  final double scrollOffset;
  const ScrollOffsetProvider({
    super.key,
    required this.scrollOffset,
    required super.child,
  });

  static double of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ScrollOffsetProvider>()?.scrollOffset ?? 0.0;
  }

  @override
  bool updateShouldNotify(ScrollOffsetProvider oldWidget) => scrollOffset != oldWidget.scrollOffset;
}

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
  double _scrollOffset = 0.0;
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(() {
      if (mounted) {
        setState(() {
          _scrollOffset = _scrollController.offset;
        });
      }
    });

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

  @override
  Widget build(BuildContext context) {
    final AsyncValue<QuitStats> metricsAsync = ref.watch(quitStatsProvider);
    final WillpowerScoreData willpowerData = ref.watch(willpowerScoreProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Column(
          children: [
            Text(
              "BİYOLOJİK İYİLEŞME",
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                fontSize: 16,
              ),
            ),
            metricsAsync.maybeWhen(
              data: (metrics) {
                final List<double> progressValues = milestones
                    .map((m) => m.getProgress(metrics.duration, packYears: willpowerData.packYears))
                    .toList();
                int completedCount = 0;
                double totalProgress = 0;
                for (final p in progressValues) {
                  if (p >= 1.0) completedCount++;
                  totalProgress += p;
                }
                final double avgProgress = totalProgress / milestones.length;

                return Text(
                  "$completedCount KAZANIM | %${(avgProgress * 100).toInt()} İYİLEŞME",
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                    letterSpacing: 1.2,
                    color: Colors.white54,
                  ),
                );
              },
              orElse: () => const SizedBox.shrink(),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          tooltip: "Geri Dön",
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Stack(
        children: [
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
                  color: Colors.purpleAccent.withOpacity(0.15),
                ),
              ),
            ),
          ),
          metricsAsync.when(
            data: (QuitStats metrics) {
              final List<double> progressValues = milestones
                  .map((m) => m.getProgress(metrics.duration, packYears: willpowerData.packYears))
                  .toList();

              double totalProgress = 0;
              for (final p in progressValues) {
                totalProgress += p;
              }
              final double avgProgress = totalProgress / milestones.length;

              if ((avgProgress >= 0.25 && avgProgress < 0.26) ||
                  (avgProgress >= 0.50 && avgProgress < 0.51) ||
                  (avgProgress >= 0.75 && avgProgress < 0.76) ||
                  avgProgress >= 1.0) {
                _confettiController.play();
              }

              return SafeArea(
                child: ScrollOffsetProvider(
                  scrollOffset: _scrollOffset,
                  child: CustomScrollView(
                    controller: _scrollController,
                    key: const PageStorageKey('health_gains_list'),
                    physics: const BouncingScrollPhysics(),
                    slivers: <Widget>[
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 120),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate(<Widget>[
                            // Top Overall Progress Glass Card
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.05),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.1),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.health_and_safety_rounded,
                                          color: Colors.cyanAccent,
                                          size: 22,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            "Toplam İyileşme: %${(avgProgress * 100).toInt()}",
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(6),
                                            child: LinearProgressIndicator(
                                              value: avgProgress.clamp(0.0, 1.0),
                                              minHeight: 8,
                                              backgroundColor: Colors.white.withOpacity(0.08),
                                              valueColor: const AlwaysStoppedAnimation<Color>(Colors.greenAccent),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Timeline List
                            ...List.generate(milestones.length, (int index) {
                              final HealthMilestone milestone = milestones[index];
                              final double progress = progressValues[index];

                              final bool isFirst = index == 0;
                              final bool isLast = index == milestones.length - 1;

                              final bool isCurrentCompleted = progress >= 1.0;
                              final bool isPrevCompleted = index > 0 && progressValues[index - 1] >= 1.0;

                              final Color activeTrackColor = Colors.greenAccent;
                              final Color inactiveTrackColor = Colors.white24;

                              final Color topTrackColor = (isPrevCompleted || isCurrentCompleted) ? activeTrackColor : inactiveTrackColor;
                              final Color bottomTrackColor = isCurrentCompleted ? activeTrackColor : inactiveTrackColor;

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      // Timeline Track Line Column
                                      SizedBox(
                                        width: 18,
                                        child: Column(
                                          children: <Widget>[
                                            Expanded(
                                              child: Container(
                                                width: 2,
                                                color: isFirst ? Colors.transparent : topTrackColor,
                                              ),
                                            ),
                                            Container(
                                              width: 10,
                                              height: 10,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: isCurrentCompleted
                                                    ? Colors.greenAccent
                                                    : (progress > 0 ? Colors.cyanAccent : Colors.white24),
                                                boxShadow: (progress > 0 && !isCurrentCompleted)
                                                    ? [
                                                        BoxShadow(
                                                          color: Colors.cyanAccent.withOpacity(0.6),
                                                          blurRadius: 6,
                                                        ),
                                                      ]
                                                    : null,
                                              ),
                                            ),
                                            Expanded(
                                              child: Container(
                                                width: 2,
                                                color: isLast ? Colors.transparent : bottomTrackColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),

                                      // Milestone Card Item
                                      Expanded(
                                        child: _buildAnimatedItem(
                                          index,
                                          HealthMilestoneCard(
                                            key: ValueKey<String>(milestone.title),
                                            milestone: milestone,
                                            progress: progress,
                                            onTap: () {},
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
            loading: () => const _HealthGainsSkeleton(),
            error: (Object e, StackTrace s) => Center(child: Text("Hata: $e", style: const TextStyle(color: Colors.white))),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedItem(int index, Widget child) {
    return AnimatedBuilder(
      animation: _appearanceController,
      builder: (BuildContext context, _) {
        final double start = (index * 0.05).clamp(0.0, 0.8);
        final double end = (start + 0.3).clamp(0.0, 1.0);
        final CurvedAnimation curve = CurvedAnimation(
          parent: _appearanceController,
          curve: Interval(start, end, curve: Curves.easeOutQuart),
        );

        return Opacity(
          opacity: curve.value,
          child: Transform.translate(
            offset: Offset(0, 15 * (1 - curve.value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _HealthGainsSkeleton extends StatelessWidget {
  const _HealthGainsSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: 6,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: ShimmerWidget.rounded(height: 90, borderRadius: 24),
      ),
    );
  }
}
