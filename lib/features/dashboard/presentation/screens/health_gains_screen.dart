import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';

import '../providers/stats_provider.dart';
import '../providers/willpower_score_provider.dart';
import '../../models/health_milestone.dart';
import '../widgets/health_milestone_card.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/shimmer_widget.dart';
import '../../../../core/navigation/navigation_provider.dart';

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
    ProviderScope.containerOf(context, listen: false)
        .read(navigationIndexProvider.notifier)
        .state = 1;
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
    final DayCycleTheme dayCycleTheme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.night;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: metricsAsync.when(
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

          return CustomAppBar(
            title: "BİYOLOJİK İYİLEŞME",
            subtitle: "$completedCount KAZANIM | %${(avgProgress * 100).toInt()} İYİLEŞME",
            subtitleStyle: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w900,
              fontSize: 10,
              letterSpacing: 1.2,
              color: dayCycleTheme.textSecondary,
            ),
            titleStyle: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
              color: dayCycleTheme.textPrimary,
              fontSize: 18,
            ),
          );
        },
        loading: () => const CustomAppBar(title: "BİYOLOJİK İYİLEŞME"),
        error: (_, __) => const CustomAppBar(title: "BİYOLOJİK İYİLEŞME"),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
              child: Container(
                color: Colors.transparent,
                child: CustomPaint(
                  painter: NoisePainter(opacity: 0.04),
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
                            // Tepe Genel İlerleme Özeti (Overview Glass Card)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: dayCycleTheme.glassCardColor,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: dayCycleTheme.glassBorderColor,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.health_and_safety_rounded,
                                          color: dayCycleTheme.accentText,
                                          size: 22,
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          "Toplam İyileşme: %${(avgProgress * 100).toInt()}",
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: dayCycleTheme.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(6),
                                            child: LinearProgressIndicator(
                                              value: avgProgress.clamp(0.0, 1.0),
                                              minHeight: 8,
                                              backgroundColor: dayCycleTheme.accentText.withValues(alpha: 0.15),
                                              valueColor: AlwaysStoppedAnimation<Color>(dayCycleTheme.accentText),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Chronological milestone timeline track listing
                            ...List.generate(milestones.length, (int index) {
                              final HealthMilestone milestone = milestones[index];
                              final double progress = progressValues[index];

                              final bool isFirst = index == 0;
                              final bool isLast = index == milestones.length - 1;

                              final bool isCurrentCompleted = progress >= 1.0;
                              final bool isPrevCompleted = index > 0 && progressValues[index - 1] >= 1.0;

                              final Color activeTrackColor = dayCycleTheme.accentText;
                              final Color inactiveTrackColor = dayCycleTheme.textSecondary.withValues(alpha: 0.25);

                              final Color topTrackColor = (isPrevCompleted || isCurrentCompleted) ? activeTrackColor : inactiveTrackColor;
                              final Color bottomTrackColor = isCurrentCompleted ? activeTrackColor : inactiveTrackColor;

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      // Left Timeline Line Column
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
                                                color: (isCurrentCompleted || progress > 0) ? activeTrackColor : inactiveTrackColor,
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

                                      // Right Card Item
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
            error: (Object e, StackTrace s) => Center(child: Text("Hata: $e", style: TextStyle(color: dayCycleTheme.textPrimary))),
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

class NoisePainter extends CustomPainter {
  final double opacity;
  NoisePainter({this.opacity = 0.05});

  @override
  void paint(Canvas canvas, Size size) {
    final math.Random random = math.Random(42);
    final Paint paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < 600; i++) {
      paint.color = Colors.white.withValues(alpha: random.nextDouble() * opacity);
      final double x = random.nextDouble() * size.width;
      final double y = random.nextDouble() * size.height;
      canvas.drawCircle(Offset(x, y), random.nextDouble() * 1.5, paint);
    }
  }

  @override
  bool shouldRepaint(covariant NoisePainter oldDelegate) => false;
}
