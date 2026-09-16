import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';

import '../providers/stats_provider.dart';
import '../providers/willpower_score_provider.dart';
import '../../models/health_milestone.dart';
import '../widgets/bio_flip_card.dart';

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
    final bool isPureBlood = metricsAsync.value?.isPureBlood == true;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Column(
          children: <Widget>[
            Text(
              isPureBlood ? "KORUNAN BİYOLOJİ" : "BİYOLOJİK İYİLEŞME",
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                fontSize: 16,
              ),
            ),
            metricsAsync.maybeWhen(
              data: (QuitStats metrics) {
                final bool pure = metrics.isPureBlood;
                final List<double> progressValues = milestones
                    .map((m) => pure ? 1.0 : m.getProgress(metrics.duration, packYears: willpowerData.packYears))
                    .toList();
                int completedCount = pure ? milestones.length : 0;
                double totalProgress = pure ? milestones.length.toDouble() : 0;
                if (!pure) {
                  for (final p in progressValues) {
                    if (p >= 1.0) completedCount++;
                    totalProgress += p;
                  }
                }
                final double avgProgress = totalProgress / milestones.length;

                return Text(
                  pure
                      ? "%100 KORUNMUŞ DOKU | SAFKAN AKCİĞER"
                      : "$completedCount KAZANIM | %${(avgProgress * 100).toInt()} İYİLEŞME",
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                    letterSpacing: 1.2,
                    color: pure ? const Color(0xFF00E676) : Colors.white54,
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
        children: <Widget>[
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
                  color: isPureBlood
                      ? const Color(0xFF00E676).withValues(alpha: 0.2)
                      : Colors.purpleAccent.withValues(alpha: 0.15),
                ),
              ),
            ),
          ),
          metricsAsync.when(
            data: (QuitStats metrics) {
              final bool pure = metrics.isPureBlood;
              final List<double> progressValues = milestones
                  .map((m) => pure ? 1.0 : m.getProgress(metrics.duration, packYears: willpowerData.packYears))
                  .toList();

              double totalProgress = pure ? milestones.length.toDouble() : 0;
              if (!pure) {
                for (final p in progressValues) {
                  totalProgress += p;
                }
              }
              final double avgProgress = totalProgress / milestones.length;

              if (!pure &&
                  ((avgProgress >= 0.25 && avgProgress < 0.26) ||
                      (avgProgress >= 0.50 && avgProgress < 0.51) ||
                      (avgProgress >= 0.75 && avgProgress < 0.76) ||
                      avgProgress >= 1.0)) {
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
                                      color: Colors.white.withValues(alpha: 0.05),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: pure
                                            ? const Color(0xFF00E676).withValues(alpha: 0.4)
                                            : Colors.white.withValues(alpha: 0.1),
                                      ),
                                    ),
                                    child: Row(
                                      children: <Widget>[
                                        Icon(
                                          pure ? Icons.shield_rounded : Icons.health_and_safety_rounded,
                                          color: pure ? const Color(0xFF00E676) : Colors.cyanAccent,
                                          size: 22,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            pure
                                                ? "Safkan Biyolojik Koruma: %100"
                                                : "Toplam İyileşme: %${(avgProgress * 100).toInt()}",
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: pure
                                                ? const Color(0xFF00E676).withValues(alpha: 0.2)
                                                : Colors.cyanAccent.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            pure ? "%100 SAFKAN" : "%${(avgProgress * 100).toInt()}",
                                            style: GoogleFonts.jetBrainsMono(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w900,
                                              color: pure ? const Color(0xFF00E676) : Colors.cyanAccent,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // List of 12 Biological Phase Flip Cards
                            ...List<Widget>.generate(milestones.length, (int index) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: BioFlipCard(
                                  milestone: milestones[index],
                                  progress: progressValues[index],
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
