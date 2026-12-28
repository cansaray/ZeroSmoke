import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';

import 'package:zero_smoke/features/dashboard/domain/models/gamification_rank.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/bio_flip_card.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/rank_timeline_dialog.dart';
import 'package:zero_smoke/features/sharing/presentation/widgets/share_story_widget.dart';

import '../../../../core/navigation/navigation_provider.dart';
import '../../../../core/localization/dynamic_translations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/smoke_free_color_engine.dart';
import '../../../dashboard/presentation/providers/stats_provider.dart';
import '../../domain/models/achievement_model.dart';

class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
  @override
  Widget build(BuildContext context) {
    final AsyncValue<QuitStats> statsAsync = ref.watch(quitStatsProvider);
    final String langCode = ref.watch(localeProvider).languageCode;
    final bool isEn = langCode == 'en';

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Text(
          isEn ? "MEDAL SHOWCASE" : "MADALYA VİTRİNİ",
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w900,
            fontSize: 16,
            letterSpacing: 1.2,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          tooltip: "Geri Dön",
          onPressed: () {
            HapticFeedback.lightImpact();
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              ref.read(navigationIndexProvider.notifier).state = 0;
            }
          },
        ),
      ),
      body: statsAsync.when(
        data: (QuitStats stats) {
          final Color dynamicTimerColor =
              SmokeFreeColorEngine.getColorForDuration(stats.duration);

          // 1. Separate Unlocked and Locked Medals
          final List<Achievement> unlockedList =
              allAchievements.where((a) => a.isUnlocked(stats.days)).toList();
          unlockedList.sort((a, b) => a.requiredDays.compareTo(b.requiredDays));

          Achievement? latestUnlocked;
          List<Achievement> otherUnlockedList = [];

          if (unlockedList.isNotEmpty) {
            latestUnlocked = unlockedList.last; // Most recent unlocked
            otherUnlockedList =
                unlockedList.sublist(0, unlockedList.length - 1); // Earliest to second-latest
          }

          final List<Achievement> lockedList =
              allAchievements.where((a) => !a.isUnlocked(stats.days)).toList();
          lockedList.sort((a, b) => a.requiredDays.compareTo(b.requiredDays));

          return Column(
            children: [
              // 1. Header Banner: Champion Rank & Progress Overview (Clickable to open Rank Timeline)
              _buildHeaderBanner(
                unlockedCount: unlockedList.length,
                totalCount: allAchievements.length,
                currentDays: stats.days,
                startDate: stats.startDate,
                themeColor: dynamicTimerColor,
                langCode: langCode,
              ),

              const SizedBox(height: 14),

              // 2. Scrollable Trophy Hall View
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                  children: [
                    // Stage Showcase for Latest Unlocked Medal
                    if (latestUnlocked != null) ...[
                      _IlluminatedPedestalStage(
                        achievement: latestUnlocked,
                        currentDays: stats.days,
                        startDate: stats.startDate,
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Section: Other Unlocked Medals
                    if (otherUnlockedList.isNotEmpty) ...[
                      _buildSectionHeader(
                        title: isEn ? "OTHER UNLOCKED VICTORIES" : "DİĞER KAZANILAN ZAFERLER",
                        icon: Icons.military_tech_rounded,
                        accentColor: const Color(0xFF00E5FF),
                      ),
                      const SizedBox(height: 10),
                      _buildGridSection(
                        achievements: otherUnlockedList,
                        currentDays: stats.days,
                        startDate: stats.startDate,
                        isUnlocked: true,
                        themeColor: dynamicTimerColor,
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Section: Locked Target Medals
                    if (lockedList.isNotEmpty) ...[
                      _buildSectionHeader(
                        title: DynamicTranslations.get(langCode, 'pending_victories'),
                        icon: Icons.lock_clock_rounded,
                        accentColor: dynamicTimerColor,
                      ),
                      const SizedBox(height: 10),
                      _buildGridSection(
                        achievements: lockedList,
                        currentDays: stats.days,
                        startDate: stats.startDate,
                        isUnlocked: false,
                        themeColor: dynamicTimerColor,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: Colors.amberAccent),
        ),
        error: (Object e, StackTrace s) => Center(
          child: Text(
            "Yüklenirken hata oluştu: $e",
            style: GoogleFonts.plusJakartaSans(color: Colors.white70),
          ),
        ),
      ),
    );
  }

  /// 1. Header Banner (Rank, Progress % and Stats - Clickable for Rank Progression Modal)
  Widget _buildHeaderBanner({
    required int unlockedCount,
    required int totalCount,
    required int currentDays,
    required DateTime startDate,
    required Color themeColor,
    required String langCode,
  }) {
    final bool isEn = langCode == 'en';
    final double progress = (unlockedCount / totalCount).clamp(0.0, 1.0);
    final int percentInt = (progress * 100).toInt();

    String rankTitle;
    final Color rankColor = themeColor;
    IconData rankIcon;

    if (unlockedCount >= 10) {
      rankTitle = isEn ? "Legendary Champion" : "Efsanevi Şampiyon";
      rankIcon = Icons.military_tech_rounded;
    } else if (unlockedCount >= 6) {
      rankTitle = isEn ? "Invincible Mind" : "Yenilmez Zihin";
      rankIcon = Icons.auto_awesome_rounded;
    } else if (unlockedCount >= 3) {
      rankTitle = isEn ? "Steel Will" : "Çelik İrade";
      rankIcon = Icons.shield_rounded;
    } else {
      rankTitle = isEn ? "Candidate Fighter" : "Aday Savaşçı";
      rankIcon = Icons.eco_rounded;
    }

    final String cleanDaysText = isEn
        ? ((currentDays == 0 || currentDays == 1) ? "$currentDays DAY CLEAN" : "$currentDays DAYS CLEAN")
        : "$currentDays. GÜN TEMİZ";

    final String unlockedCountText = isEn
        ? ((unlockedCount == 0 || unlockedCount == 1) ? "$unlockedCount / $totalCount Badge Unlocked" : "$unlockedCount / $totalCount Badges Unlocked")
        : "$unlockedCount / $totalCount Rozet Kazanıldı";

    final String percentText = isEn ? "$percentInt%" : "%$percentInt";

    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        showRankTimelineDialog(context, startDate, currentDays);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF161B22).withOpacity(0.85),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: rankColor.withOpacity(0.35),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: rankColor.withOpacity(0.15),
              blurRadius: 20,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Rank Title & Clean Days Tag Underneath
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: rankColor.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          rankIcon,
                          color: rankColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              rankTitle.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.rajdhani(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                color: rankColor,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.15),
                                  width: 0.6,
                                ),
                              ),
                              child: Text(
                                cleanDaysText,
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white.withOpacity(0.90),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 52,
                  height: 52,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(52, 52),
                        painter: BioGaugeRingPainter(
                          progress: progress,
                          activeColor: rankColor,
                          trackColor: Colors.white,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            percentText,
                            style: GoogleFonts.jetBrainsMono(
                              color: rankColor,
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

            // Progress Row: Counter Text
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  unlockedCountText,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white70,
                  ),
                ),
                Row(
                  children: [
                    Icon(
                      Icons.touch_app_rounded,
                      size: 12,
                      color: rankColor.withOpacity(0.8),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isEn ? "Tap to view ranks" : "Rütbeleri gör",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: rankColor.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 6),

            // Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor: Colors.white.withOpacity(0.10),
                valueColor: AlwaysStoppedAnimation<Color>(rankColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Section Header Helper
  Widget _buildSectionHeader({
    required String title,
    String? countText,
    required IconData icon,
    required Color accentColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: accentColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.rajdhani(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 1.0,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (countText != null) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              countText,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                color: accentColor,
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// Grid Section Helper for 2-column Medals
  Widget _buildGridSection({
    required List<Achievement> achievements,
    required int currentDays,
    required DateTime startDate,
    required bool isUnlocked,
    required Color themeColor,
  }) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.82,
      ),
      itemCount: achievements.length,
      itemBuilder: (context, index) {
        final achievement = achievements[index];
        return _TrophyCard(
          achievement: achievement,
          isUnlocked: isUnlocked,
          currentDays: currentDays,
          startDate: startDate,
          themeColor: themeColor,
        );
      },
    );
  }
}

/// Illuminated Pedestal Stage Widget for Latest Unlocked Medal
class _IlluminatedPedestalStage extends StatelessWidget {
  final Achievement achievement;
  final int currentDays;
  final DateTime startDate;

  const _IlluminatedPedestalStage({
    required this.achievement,
    required this.currentDays,
    required this.startDate,
  });

  @override
  Widget build(BuildContext context) {
    final String langCode = ProviderScope.containerOf(context).read(localeProvider).languageCode;
    final bool isEn = langCode == 'en';
    final int days = achievement.requiredDays;

    final String achievementDaysText = isEn
        ? ((days == 0 || days == 1) ? "$days Day Smoke-Free Achievement" : "$days Days Smoke-Free Achievement")
        : "$days Gün Sigarasızlık Başarısı";

    final String bannerTitle = isEn ? "LATEST VICTORY UNLOCKED" : "SON KAZANILAN ZAFER";

    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        Navigator.push(
          context,
          PageRouteBuilder(
            opaque: false,
            pageBuilder: (context, animation, secondaryAnimation) =>
                InteractiveMedal3DView(
              achievement: achievement,
              assetPath: achievement.assetPath,
              startDate: startDate,
            ),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFFFFD700).withOpacity(0.50),
            width: 1.2,
          ),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF1E2638).withOpacity(0.95),
              const Color(0xFF0F131C).withOpacity(0.98),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFD700).withOpacity(0.20),
              blurRadius: 24,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          children: [
            // Stage Banner Title Tag
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD700).withOpacity(0.18),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFFFD700).withOpacity(0.50),
                  width: 0.8,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, size: 12, color: Color(0xFFFFD700)),
                  const SizedBox(width: 4),
                  Text(
                    bannerTitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFFFD700),
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Spotlight Beam & Medal Image
            Stack(
              alignment: Alignment.center,
              children: [
                // Upper Radial Spotlight Beam
                Container(
                  width: 220,
                  height: 170,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFFFFD700).withOpacity(0.35),
                        const Color(0xFF00E5FF).withOpacity(0.12),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                  ),
                ),

                // Main Medal Asset Image
                Hero(
                  tag: 'medal_${achievement.id}',
                  child: Image.asset(
                    achievement.assetPath,
                    width: 165,
                    height: 165,
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Title & Days
            Text(
              achievement.getLocalizedTitle(langCode).toUpperCase(),
              style: GoogleFonts.rajdhani(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              achievementDaysText,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFFFD700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Standalone Trophy Card
class _TrophyCard extends StatelessWidget {
  final Achievement achievement;
  final bool isUnlocked;
  final int currentDays;
  final DateTime startDate;
  final Color themeColor;

  const _TrophyCard({
    required this.achievement,
    required this.isUnlocked,
    required this.currentDays,
    required this.startDate,
    required this.themeColor,
  });

  Color _getTierColor() {
    switch (achievement.tier) {
      case AchievementTier.bronze:
        return const Color(0xFFCD7F32);
      case AchievementTier.silver:
        return const Color(0xFF00E5FF);
      case AchievementTier.gold:
        return const Color(0xFFFFD700);
    }
  }

  void _showMysteryModal(BuildContext context) {
    HapticFeedback.mediumImpact();
    final String langCode = ProviderScope.containerOf(context).read(localeProvider).languageCode;
    final bool isEn = langCode == 'en';
    final int daysLeft = (achievement.requiredDays - currentDays).clamp(1, 99999);
    final Color tierColor = _getTierColor();

    final String daysLeftText = isEn
        ? ((daysLeft == 0 || daysLeft == 1) ? "$daysLeft Day Remaining" : "$daysLeft Days Remaining")
        : "Açılmasına $daysLeft Gün Kaldı";

    final String buttonText = isEn ? "GOT IT" : "ANLADIM";

    showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF161B22),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: tierColor.withOpacity(0.4), width: 1.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_clock_rounded, size: 56, color: tierColor),
                const SizedBox(height: 16),
                Text(
                  achievement.getLocalizedTitle(langCode).toUpperCase(),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.rajdhani(
                    color: tierColor,
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: themeColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: themeColor.withOpacity(0.35),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    daysLeftText,
                    style: GoogleFonts.jetBrainsMono(
                      color: themeColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  achievement.getLocalizedDescription(langCode),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tierColor,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    minimumSize: const Size(double.infinity, 44),
                  ),
                  child: Text(
                    buttonText,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String langCode = ProviderScope.containerOf(context).read(localeProvider).languageCode;
    final bool isEn = langCode == 'en';
    final Color tierColor = _getTierColor();
    final int days = achievement.requiredDays;

    final String lockChipText = isEn
        ? ((days == 0 || days == 1) ? "$days Day" : "$days Days")
        : "$days Gün";

    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        if (isUnlocked) {
          Navigator.push(
            context,
            PageRouteBuilder(
              opaque: false,
              pageBuilder: (context, animation, secondaryAnimation) =>
                  InteractiveMedal3DView(
                achievement: achievement,
                assetPath: achievement.assetPath,
                startDate: startDate,
              ),
            ),
          );
        } else {
          _showMysteryModal(context);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isUnlocked
              ? const Color(0xFF161B22).withOpacity(0.85)
              : const Color(0xFF0F1217).withOpacity(0.70),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isUnlocked
                ? tierColor.withOpacity(0.45)
                : Colors.white.withOpacity(0.08),
            width: isUnlocked ? 1.2 : 0.8,
          ),
          boxShadow: isUnlocked
              ? [
                  BoxShadow(
                    color: tierColor.withOpacity(0.18),
                    blurRadius: 12,
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Top Badge (Status / Days)
            Align(
              alignment: Alignment.topRight,
              child: isUnlocked
                  ? Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withOpacity(0.18),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF10B981).withOpacity(0.40),
                          width: 0.6,
                        ),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: Color(0xFF10B981),
                      ),
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: themeColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: themeColor.withOpacity(0.35),
                          width: 0.6,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.lock_outline_rounded,
                              size: 10, color: themeColor),
                          const SizedBox(width: 3),
                          Text(
                            lockChipText,
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w700,
                              color: themeColor,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),

            // Center Medal Image Asset
            Hero(
              tag: 'medal_${achievement.id}',
              child: isUnlocked
                  ? Image.asset(
                      achievement.assetPath,
                      width: 96,
                      height: 96,
                      fit: BoxFit.contain,
                    )
                  : ColorFiltered(
                      colorFilter: const ColorFilter.matrix(<double>[
                        0.2126, 0.7152, 0.0722, 0, 0,
                        0.2126, 0.7152, 0.0722, 0, 0,
                        0.2126, 0.7152, 0.0722, 0, 0,
                        0,      0,      0,      0.3, 0,
                      ]),
                      child: Image.asset(
                        achievement.assetPath,
                        width: 90,
                        height: 90,
                        fit: BoxFit.contain,
                      ),
                    ),
            ),

            // Title & Requirement
            Column(
              children: [
                Text(
                  achievement.getLocalizedTitle(langCode),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: isUnlocked ? Colors.white : Colors.white60,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isUnlocked
                      ? (isEn ? "Unlocked" : "Kazanıldı")
                      : (isEn ? "Locked Badge" : "Kilitli Rozet"),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isUnlocked
                        ? const Color(0xFF10B981)
                        : Colors.white.withOpacity(0.35),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

void _showShareStorySheet(BuildContext context, QuitStats metrics) {
  final GamificationRank rank = GamificationRank.fromDuration(metrics.duration);
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF131B26),
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Başarı Paylaşım Kartı",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            ShareStoryWidget(
              metrics: metrics,
              rank: rank,
            ),
          ],
        ),
      );
    },
  );
}

/// 3D Interactive Medal Detail & Share Dialog
class InteractiveMedal3DView extends ConsumerStatefulWidget {
  final Achievement achievement;
  final String assetPath;
  final String username;
  final DateTime startDate;

  const InteractiveMedal3DView({
    super.key,
    required this.achievement,
    required this.assetPath,
    required this.startDate,
    this.username = "Kullanıcı",
  });

  @override
  ConsumerState<InteractiveMedal3DView> createState() => _InteractiveMedal3DViewState();
}

class _InteractiveMedal3DViewState extends ConsumerState<InteractiveMedal3DView> with TickerProviderStateMixin {
  bool _isFlipped = false;
  late final AnimationController _zoomController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _zoomController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.35).chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 30, // 0ms - 780ms: Growth zoom-in effect
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.35),
        weight: 40, // 780ms - 1820ms: Hold large (~1 sec)
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.35, end: 1.0).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 30, // 1820ms - 2600ms: Smoothly return to original size
      ),
    ]).animate(_zoomController);

    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) {
        _zoomController.forward();
      }
    });
  }

  @override
  void dispose() {
    _zoomController.dispose();
    super.dispose();
  }

  void _triggerShare() {
    HapticFeedback.lightImpact();
    final QuitStats? stats = ref.read(quitStatsProvider).value;
    if (stats != null) {
      _showShareStorySheet(context, stats);
    } else {
      final String shareText =
          "Nefes+ ile '${widget.achievement.getLocalizedTitle(ProviderScope.containerOf(context).read(localeProvider).languageCode)}' (${widget.achievement.requiredDays} Gün) şampiyonluk rozetimi kazandım! 🚀🏆";
      Share.share(shareText);
    }
  }

  void _toggleFlip() {
    HapticFeedback.lightImpact();
    setState(() {
      _isFlipped = !_isFlipped;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Backdrop Filter Blur
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
            child: Container(color: Colors.black.withOpacity(0.80)),
          ),

          // Close Button
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),

          // Center 3D Interactive Card (Tap to flip, pinch to zoom)
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InteractiveViewer(
                  minScale: 0.6,
                  maxScale: 3.5,
                  clipBehavior: Clip.none,
                  child: GestureDetector(
                    onTap: _toggleFlip,
                    behavior: HitTestBehavior.opaque,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.0, end: _isFlipped ? math.pi : 0.0),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeInOut,
                      builder: (context, angle, child) {
                        final bool isFront = angle < (math.pi / 2);

                        return Transform(
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001) // perspective
                            ..rotateY(angle),
                          alignment: Alignment.center,
                          child: SizedBox(
                            width: 290,
                            height: 420,
                            child: isFront
                                ? ScaleTransition(
                                    scale: _scaleAnimation,
                                    child: _buildFrontCard(),
                                  )
                                : Transform(
                                    // Invert back card
                                    transform: Matrix4.identity()..rotateY(math.pi),
                                    alignment: Alignment.center,
                                    child: _buildBackCard(),
                                  ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Share Button (Opens Story Preview Card Sheet)
                GestureDetector(
                  onTap: _triggerShare,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.amberAccent.withOpacity(0.4), width: 1.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amberAccent.withOpacity(0.15),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.ios_share_rounded, color: Colors.amberAccent, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          "Başarını Paylaş",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFrontCard() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFD700).withOpacity(0.30),
                blurRadius: 60,
                spreadRadius: 10,
              ),
            ],
          ),
          child: Center(
            child: Hero(
              tag: 'medal_${widget.achievement.id}',
              child: Image.asset(
                widget.assetPath,
                width: 280,
                height: 280,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),

        // Touch Icon Button on Top Right (Triggers Flip to Back Detail Card)
        Positioned(
          top: 12,
          right: 12,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _toggleFlip,
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.65),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFFFD700).withOpacity(0.70),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFD700).withOpacity(0.35),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.touch_app_rounded,
                  color: Color(0xFFFFD700),
                  size: 22,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBackCard() {
    final DateTime unlockDate = widget.startDate.add(Duration(days: widget.achievement.requiredDays));
    final String dateString = "${unlockDate.day.toString().padLeft(2, '0')}.${unlockDate.month.toString().padLeft(2, '0')}.${unlockDate.year}";

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF161B22).withOpacity(0.92),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.6), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFD700).withOpacity(0.20),
                blurRadius: 28,
                spreadRadius: 2,
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  const Icon(Icons.military_tech_rounded, color: Color(0xFFFFD700), size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.achievement.getLocalizedTitle(ProviderScope.containerOf(context).read(localeProvider).languageCode).toUpperCase(),
                      style: GoogleFonts.rajdhani(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFFFFD700),
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(color: Colors.white24, height: 32),
              _infoRow("Rütbe:", widget.achievement.tier.name.toUpperCase()),
              const SizedBox(height: 12),
              _infoRow("Gereksinim:", "${widget.achievement.requiredDays} Gün"),
              const SizedBox(height: 12),
              _infoRow("Kazanıldı:", dateString),
              const SizedBox(height: 24),
              Text(
                "AÇIKLAMA:",
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 11,
                  color: Colors.white54,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.achievement.getLocalizedDescription(ProviderScope.containerOf(context).read(localeProvider).languageCode),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: Colors.white.withOpacity(0.90),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),

        // Touch Icon Button on Top Right (Flip Back to Front)
        Positioned(
          top: 12,
          right: 12,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _toggleFlip,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFFFD700).withOpacity(0.5),
                    width: 1,
                  ),
                ),
                child: const Icon(
                  Icons.touch_app_rounded,
                  color: Color(0xFFFFD700),
                  size: 18,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.plusJakartaSans(color: Colors.white60, fontSize: 13)),
        Text(value, style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }
}

