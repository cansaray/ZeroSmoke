import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../dashboard/presentation/providers/stats_provider.dart';
import '../../domain/models/achievement_model.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../auth/providers/auth_provider.dart';
import '../providers/certificate_provider.dart';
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
                      if (stats.days >= 100) ...[
                        _buildCertificateCard(stats, theme, l10n),
                        const SizedBox(height: 32),
                        Text(
                          "DİĞER BAŞARILAR",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: Colors.white.withValues(alpha: 0.4),
                            letterSpacing: 2.0,
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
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

  Widget _buildCertificateCard(QuitStats stats, ThemeData theme, AppLocalizations l10n) {
    final certificateState = ref.watch(certificateNotifierProvider);
    final perfState = ref.watch(performanceProvider);
    final isGenerating = certificateState is AsyncLoading;

    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15 * perfState.blurFactor, sigmaY: 15 * perfState.blurFactor),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFB5C92B).withValues(alpha: 0.4),
                const Color(0xFF8A9B21).withValues(alpha: 0.2),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: const Color(0xFFB5C92B).withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 48),
              ),
              const SizedBox(height: 24),
              Text(
                "USTALIK SERTİFİKASI",
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "100 günlük disiplinli yolculuk sonunda dumanı dağıtıp canlı renkleri kucakladın.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: isGenerating ? null : () {
                  HapticFeedback.mediumImpact();
                  final user = ref.read(currentUserProvider);
                  ref.read(certificateNotifierProvider.notifier).generate(
                    userName: user?.displayName ?? "Özgür Ruh",
                    startDate: stats.startDate,
                    daysReached: stats.days,
                  );
                },
                icon: isGenerating 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF8A9B21)))
                    : const Icon(Icons.picture_as_pdf_rounded),
                label: Text(isGenerating ? "OLUŞTURULUYOR..." : "SERTİFİKAYI İNDİR"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF8A9B21),
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ],
          ),
        ),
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
