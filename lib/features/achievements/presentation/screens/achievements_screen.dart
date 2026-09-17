import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../dashboard/presentation/providers/willpower_score_provider.dart';
import '../../../dashboard/presentation/providers/stats_provider.dart';
import '../../domain/models/achievement_model.dart';
import '../widgets/achievement_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/shimmer_widget.dart';

class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
  late final ScrollController _scrollController;
  double _scrollOffset = 0.0;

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
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<QuitStats> statsAsync = ref.watch(quitStatsProvider);
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final double bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "İRADE GALERİSİ",
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w900,
                fontSize: 15,
                letterSpacing: 1.4,
                color: Colors.white,
              ),
            ),
            statsAsync.when(
              data: (stats) {
                final int unlockedCount = allAchievements.where((a) => a.isUnlocked(stats.days)).length;
                return Text(
                  "Kazanılan: $unlockedCount / ${allAchievements.length}",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white54,
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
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
          // 1. Base Container
          Container(color: const Color(0xFF0F1115)),

          // 2. Ambient Glow Background
          Positioned(
            top: -60,
            right: -60,
            child: RepaintBoundary(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 120, sigmaY: 120),
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.cyanAccent.withOpacity(0.12),
                  ),
                ),
              ),
            ),
          ),

          // 3. Main Content Stream
          statsAsync.when(
            data: (QuitStats stats) => CustomScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              slivers: <Widget>[
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 120 + bottomInset),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.8,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (BuildContext context, int index) {
                        final Achievement achievement = allAchievements[index];
                        final bool isUnlocked = achievement.isUnlocked(stats.days);

                        return RepaintBoundary(
                          child: MedalCardWidget(
                            index: index,
                            achievement: achievement,
                            isUnlocked: isUnlocked,
                            l10n: l10n,
                          ),
                        );
                      },
                      childCount: allAchievements.length,
                    ),
                  ),
                ),
              ],
            ),
            loading: () => const Center(
              child: CircularProgressIndicator(color: Colors.cyanAccent),
            ),
            error: (Object e, StackTrace s) => Center(
              child: Text("Hata: $e", style: const TextStyle(color: Colors.redAccent)),
            ),
          ),
        ],
      ),
    );
  }
}

class MedalCardWidget extends StatelessWidget {
  final int index;
  final Achievement achievement;
  final bool isUnlocked;
  final AppLocalizations l10n;

  const MedalCardWidget({
    super.key,
    required this.index,
    required this.achievement,
    required this.isUnlocked,
    required this.l10n,
  });

  String _getMedalAssetPath(int index) {
    final List<String> files = [
      "medal_00_first_step.jpg",
      "medal_01_uyanis.jpg",
      "medal_02_rookie.jpg",
      "medal_03_resurrection.jpg",
      "medal_04_warrior.jpg",
      "medal_05_iron_will.jpg",
      "medal_06_bronze_breath.jpg",
      "medal_07_silver_blood.jpg",
      "medal_08_golden_capacity.jpg",
      "medal_09_platinum_mind.jpg",
      "medal_10_legend.jpg",
      "medal_11_titan.jpg",
      "medal_12_olympian.jpg",
      "medal_13_absolute.jpg",
      "medal_14_immortal.jpg"
    ];

    if (index >= 0 && index < files.length) {
      return "assets/images/medals/${files[index]}";
    }
    return "assets/images/medals/medal_00_first_step.jpg";
  }

  void _showMedalDetailSheet(BuildContext context) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF0F1115).withOpacity(0.92),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                border: Border(
                  top: BorderSide(
                    color: isUnlocked ? Colors.cyanAccent.withOpacity(0.4) : Colors.white24,
                    width: 1.5,
                  ),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Drag Handle
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),

                    // HD Image Preview
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: isUnlocked
                          ? Image.asset(
                              _getMedalAssetPath(index),
                              width: 200,
                              height: 200,
                              fit: BoxFit.cover,
                            )
                          : ColorFiltered(
                              colorFilter: const ColorFilter.mode(
                                Colors.grey,
                                BlendMode.saturation,
                              ),
                              child: Opacity(
                                opacity: 0.3,
                                child: Image.asset(
                                  _getMedalAssetPath(index),
                                  width: 200,
                                  height: 200,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(height: 24),

                    // Title
                    Text(
                      achievement.title.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.rajdhani(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isUnlocked ? Colors.cyanAccent.withOpacity(0.15) : Colors.orangeAccent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isUnlocked ? Colors.cyanAccent.withOpacity(0.4) : Colors.orangeAccent.withOpacity(0.4),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isUnlocked ? Icons.verified_rounded : Icons.lock_clock_rounded,
                            size: 16,
                            color: isUnlocked ? Colors.cyanAccent : Colors.orangeAccent,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isUnlocked ? "KAZANILDI" : "KİLİTLİ: Hedefe ${achievement.requiredDays} Gün",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: isUnlocked ? Colors.cyanAccent : Colors.orangeAccent,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Description Lore
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withOpacity(0.08)),
                      ),
                      child: Text(
                        achievement.description,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.85),
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Close Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.05),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(color: Colors.white.withOpacity(0.1)),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          "Kapat",
                          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showMedalDetailSheet(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isUnlocked ? Colors.cyanAccent.withOpacity(0.5) : Colors.white10,
              width: isUnlocked ? 1.5 : 1.0,
            ),
            boxShadow: isUnlocked
                ? [
                    BoxShadow(
                      color: Colors.cyanAccent.withOpacity(0.2),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ]
                : [],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Medal JPG Image
              if (isUnlocked)
                Image.asset(
                  _getMedalAssetPath(index),
                  fit: BoxFit.cover,
                )
              else
                ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    Colors.grey,
                    BlendMode.saturation,
                  ),
                  child: Opacity(
                    opacity: 0.3,
                    child: Image.asset(
                      _getMedalAssetPath(index),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

              // Locked Overlay
              if (!isUnlocked)
                Container(
                  color: Colors.black.withOpacity(0.4),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.lock_rounded, color: Colors.white38, size: 32),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "${achievement.requiredDays} Gün",
                            style: GoogleFonts.jetBrainsMono(
                              color: Colors.orangeAccent.withOpacity(0.8),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
