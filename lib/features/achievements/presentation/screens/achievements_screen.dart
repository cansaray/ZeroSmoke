import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../dashboard/presentation/providers/willpower_score_provider.dart';
import '../../../dashboard/presentation/providers/stats_provider.dart';
import '../../domain/models/achievement_model.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../widgets/achievement_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/shimmer_widget.dart';
import '../../../../core/performance/performance_provider.dart';

class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> with TickerProviderStateMixin {
  late final AnimationController _appearanceController;
  late final ScrollController _scrollController;
  double _scrollOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _appearanceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
    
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
    _appearanceController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<QuitStats> statsAsync = ref.watch(quitStatsProvider);
    final willpowerData = ref.watch(willpowerScoreProvider);
    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final perfState = ref.watch(performanceProvider);
    
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomAppBar(
        title: l10n.achievementsTitle.toUpperCase(),
        titleStyle: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
          color: Colors.white,
        ),
      ),
      body: Stack(
        children: [
          // Background Blur
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10 * perfState.blurFactor, sigmaY: 10 * perfState.blurFactor),
              child: Container(color: Colors.transparent),
            ),
          ),
          statsAsync.when(
            data: (QuitStats stats) => SafeArea(
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification is ScrollEndNotification && notification.metrics.atEdge) {
                    HapticFeedback.lightImpact();
                  }
                  return true;
                },
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 140),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildWillpowerScoreHeader(willpowerData, dayCycleTheme),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.8,
                        ),
                        itemCount: allAchievements.length,
                        itemBuilder: (BuildContext context, int index) {
                          final Achievement achievement = allAchievements[index];
                          final bool isUnlocked = achievement.isUnlocked(stats.days);
                          final double progress = achievement.getProgress(stats.days);

                          return _buildAnimatedItem(
                            index, 
                            AchievementCard(
                              achievement: achievement,
                              isUnlocked: isUnlocked,
                              progress: progress,
                              scrollOffset: _scrollOffset,
                              l10n: l10n,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            loading: () => ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: 4,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: ShimmerWidget.rounded(height: 180, borderRadius: 28),
              ),
            ),
            error: (Object e, StackTrace s) => Center(child: Text("${l10n.errorPrefix}: $e", style: TextStyle(color: colorScheme.error))),
          ),
        ],
      ),
    );
  }

  Widget _buildWillpowerScoreHeader(WillpowerScoreData willpowerData, DayCycleTheme theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: theme.isLightPhase
            ? Colors.white.withValues(alpha: 0.55)
            : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.isLightPhase
              ? Colors.white.withValues(alpha: 0.8)
              : Colors.white.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.accentColor.withValues(alpha: 0.18),
                ),
                child: Icon(
                  Icons.emoji_events_rounded,
                  color: theme.accentColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    "İrade Puanı & Seviye",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: theme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "${willpowerData.willpowerScore} Puan • ${willpowerData.resilienceTier}",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: theme.isLightPhase ? const Color(0xFF0F172A) : theme.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: theme.accentColor.withValues(alpha: 0.20),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.accentColor.withValues(alpha: 0.40),
              ),
            ),
            child: Text(
              "🏆 ${willpowerData.willpowerScore}P",
              style: GoogleFonts.jetBrainsMono(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: theme.accentColor,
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
        final double start = (index % 10) * 0.05;
        final double end = start + 0.5;
        final CurvedAnimation curve = CurvedAnimation(
          parent: _appearanceController,
          curve: Interval(start.clamp(0.0, 1.0), end.clamp(0.0, 1.0), curve: Curves.easeOutQuart),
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
}
