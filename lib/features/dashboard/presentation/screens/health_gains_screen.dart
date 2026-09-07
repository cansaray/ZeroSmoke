import 'dart:math' as math;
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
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
              color: Colors.white,
            ),
            titleStyle: const TextStyle(
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
              color: Colors.white,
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
                                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: dayCycleTheme.ambientColor.withValues(alpha: 0.18),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.12),
                                      ),
                                      gradient: LinearGradient(
                                        colors: [
                                          dayCycleTheme.topSkyColor.withValues(alpha: 0.30),
                                          dayCycleTheme.horizonColor.withValues(alpha: 0.30),
                                        ],
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.health_and_safety_rounded,
                                          color: dayCycleTheme.accentColor,
                                          size: 22,
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          "Toplam İyileşme: %${(avgProgress * 100).toInt()}",
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: dayCycleTheme.textPrimary,
                                            shadows: const [
                                              Shadow(color: Colors.black54, blurRadius: 3, offset: Offset(0, 1)),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(6),
                                            child: LinearProgressIndicator(
                                              value: avgProgress.clamp(0.0, 1.0),
                                              minHeight: 8,
                                              backgroundColor: Colors.white.withValues(alpha: 0.12),
                                              valueColor: AlwaysStoppedAnimation<Color>(dayCycleTheme.accentColor),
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

                              final Color activeTrackColor = dayCycleTheme.accentColor;
                              final Color inactiveTrackColor = dayCycleTheme.horizonColor.withValues(alpha: 0.30);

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
                                            // Top Line
                                            Expanded(
                                              child: Container(
                                                width: 2,
                                                color: isFirst ? Colors.transparent : topTrackColor,
                                              ),
                                            ),
                                            // Timeline Node Dot
                                            Container(
                                              width: 10,
                                              height: 10,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: (isCurrentCompleted || progress > 0) ? activeTrackColor : inactiveTrackColor,
                                                boxShadow: (isCurrentCompleted || progress > 0)
                                                    ? <BoxShadow>[
                                                        BoxShadow(
                                                          color: activeTrackColor.withValues(alpha: 0.60),
                                                          blurRadius: 6,
                                                          spreadRadius: 1,
                                                        ),
                                                      ]
                                                    : null,
                                              ),
                                            ),
                                            // Bottom Line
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
                                            onTap: () => _showMilestoneDetails(milestone, progress, theme),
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
            loading: () => ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 5,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: ShimmerWidget.rounded(height: 160, borderRadius: 28),
              ),
            ),
            error: (Object e, StackTrace s) =>
                Center(child: Text("Hata: $e", style: TextStyle(color: colorScheme.error))),
          ),
          IgnorePointer(
            child: Align(
              child: ConfettiWidget(
                confettiController: _confettiController,
                colors: const [Colors.greenAccent, Colors.white, Colors.blueAccent],
                numberOfParticles: 30,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedItem(int index, Widget child) {
    return AnimatedBuilder(
      animation: _appearanceController,
      builder: (BuildContext context, _) {
        final double start = (index * 0.05).clamp(0.0, 0.5);
        final double end = (start + 0.5).clamp(0.0, 1.0);
        final CurvedAnimation curve = CurvedAnimation(
          parent: _appearanceController,
          curve: Interval(start, end, curve: Curves.easeOutQuart),
        );

        return Opacity(
          opacity: curve.value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - curve.value)),
            child: child,
          ),
        );
      },
    );
  }

  void _showMilestoneDetails(HealthMilestone milestone, double progress, ThemeData theme) {
    HapticFeedback.heavyImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withOpacity(0.1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Icon(milestone.icon, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              milestone.title,
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              milestone.description,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Text("ANLADIM", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class NoisePainter extends CustomPainter {
  final double opacity;
  final Paint _paint = Paint();
  final math.Random _random = math.Random(42); // Deterministic seed to prevent continuous reallocation

  NoisePainter({required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 1500; i++) {
      _paint.color = Colors.white.withValues(alpha: _random.nextDouble() * opacity);
      canvas.drawCircle(
        Offset(_random.nextDouble() * size.width, _random.nextDouble() * size.height),
        0.4,
        _paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
