import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/stats_provider.dart';

import '../../models/health_milestone.dart';
import 'package:flutter/services.dart';
import 'package:confetti/confetti.dart';
import '../widgets/health_milestone_card.dart';
import '../widgets/health_gains_header.dart';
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

  @override
  ConsumerState<HealthGainsScreen> createState() => _HealthGainsScreenState();
}

class _HealthGainsScreenState extends ConsumerState<HealthGainsScreen> with TickerProviderStateMixin {
  late final AnimationController _appearanceController;
  late final ScrollController _scrollController;
  double _scrollOffset = 0.0;
  bool _hasScrolledToProgress = false;
  late final ConfettiController _confettiController;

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

  @override
  Widget build(BuildContext context) {
    final AsyncValue<QuitStats> metricsAsync = ref.watch(quitStatsProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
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
              final List<double> progressValues = milestones.map((m) => m.getProgress(metrics.duration)).toList();
              
              int focusIndex = -1;
              double maxProgress = -1;
              for (int i = 0; i < progressValues.length; i++) {
                if (progressValues[i] > 0 && progressValues[i] < 1.0) {
                  if (progressValues[i] > maxProgress) {
                    maxProgress = progressValues[i];
                    focusIndex = i;
                  }
                }
              }

              // Kartları ilerlemeye göre sırala: Önce tamamlananlar (arkada kalacaklar), sonra aktif olanlar
              final List<int> sortedIndices = List.generate(milestones.length, (i) => i);
              sortedIndices.sort((a, b) {
                final pA = progressValues[a];
                final pB = progressValues[b];
                // 100% olanlar en başa (üstte/arkada kalacak şekilde)
                if (pA == 1.0 && pB < 1.0) return -1;
                if (pA < 1.0 && pB == 1.0) return 1;
                // Kalanları kronolojik sırada tut
                return a.compareTo(b);
              });

              int completedCount = 0;
              double totalProgress = 0;
              for (final p in progressValues) {
                if (p >= 1.0) completedCount++;
                totalProgress += p;
              }
              final double avgProgress = totalProgress / milestones.length;

              // Odaklanılacak kartın (en yakın tamamlanacak olan) yeni listedeki indeksi
              final int currentFocusIndexInSorted = sortedIndices.indexOf(focusIndex);

              // Konfeti Tetikleyici
              if (avgProgress >= 0.25 && avgProgress < 0.26 || 
                  avgProgress >= 0.50 && avgProgress < 0.51 || 
                  avgProgress >= 0.75 && avgProgress < 0.76 || 
                  avgProgress >= 1.0) {
                _confettiController.play();
              }

              if (!_hasScrolledToProgress) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  if (_scrollController.hasClients && currentFocusIndexInSorted != -1) {
                    _hasScrolledToProgress = true;
                    // Kart yüksekliği (88 + 16 margin) yaklaşık 104px. 
                    // Tamamlanan kartları tam olarak header'ın (251px) arkasına itecek offset.
                    final double jumpOffset = (currentFocusIndexInSorted * 104.0).clamp(0.0, _scrollController.position.maxScrollExtent);
                    _scrollController.jumpTo(jumpOffset);
                  }
                });
              }

              return NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification is ScrollUpdateNotification) {
                    setState(() {
                      _scrollOffset = notification.metrics.pixels;
                    });
                  }
                  return true;
                },
                child: ScrollOffsetProvider(
                  scrollOffset: _scrollOffset,
                  child: CustomScrollView(
                    controller: _scrollController,
                    key: const PageStorageKey('health_gains_list'),
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: HealthGainsHeader(
                          completedCount: completedCount,
                          avgProgress: avgProgress,
                          onStatsTap: () => _showHealthReport(completedCount, avgProgress, theme),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 140),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final int milestoneIndex = sortedIndices[index];
                              final HealthMilestone milestone = milestones[milestoneIndex];
                              final double progress = progressValues[milestoneIndex];
                              final bool isFocus = milestoneIndex == focusIndex;

                              return _buildAnimatedItem(
                                index,
                                HealthMilestoneCard(
                                  key: ValueKey(milestone.title),
                                  milestone: milestone,
                                  progress: progress,
                                  onTap: () => _showMilestoneDetails(milestone, progress, theme),
                                  initiallyExpanded: isFocus,
                                  isFocus: isFocus,
                                ),
                              );
                            },
                            childCount: milestones.length,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
            loading: () => ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 260, 20, 140),
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 5,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: ShimmerWidget.rounded(height: 160, borderRadius: 28),
              ),
            ),
            error: (Object e, StackTrace s) => Center(child: Text("Hata: $e", style: TextStyle(color: colorScheme.error))),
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

  void _showHealthReport(int completed, double avgProgress, ThemeData theme) {
    HapticFeedback.heavyImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "SAĞLIK KARNESİ",
              style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2),
            ),
            const SizedBox(height: 32),
            _buildReportRow(Icons.check_circle_outline, "Tamamlanan Kazanım", "$completed"),
            const SizedBox(height: 16),
            _buildReportRow(Icons.bolt_rounded, "Genel İyileşme", "%${(avgProgress * 100).toInt()}"),
            const SizedBox(height: 16),
            _buildReportRow(Icons.favorite_border_rounded, "Durum", avgProgress > 0.5 ? "Mükemmel" : "Gelişiyor"),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                foregroundColor: theme.colorScheme.primary,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: theme.colorScheme.primary.withOpacity(0.3)),
                ),
              ),
              child: const Text("KAPAT"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.white24, size: 20),
        const SizedBox(width: 16),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 14)),
        const Spacer(),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  void _showMilestoneDetails(HealthMilestone milestone, double progress, ThemeData theme) {
    HapticFeedback.mediumImpact();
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
  NoisePainter({required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random();
    final paint = Paint();
    for (var i = 0; i < 1500; i++) {
      paint.color = Colors.white.withOpacity(random.nextDouble() * opacity);
      canvas.drawCircle(
        Offset(random.nextDouble() * size.width, random.nextDouble() * size.height),
        0.4,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
