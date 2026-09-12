import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../providers/stats_provider.dart';
import '../providers/dashboard_provider.dart';
import '../providers/water_intake_provider.dart';

/// 2. Nearest Financial Goal Card (En Yakın Finansal Hedef Kartı) - Collapsible
class NearestFinancialGoalCard extends ConsumerStatefulWidget {
  final bool isFrameless;

  const NearestFinancialGoalCard({
    super.key,
    this.isFrameless = true,
  });

  @override
  ConsumerState<NearestFinancialGoalCard> createState() => _NearestFinancialGoalCardState();
}

class _NearestFinancialGoalCardState extends ConsumerState<NearestFinancialGoalCard> {
  bool _isExpanded = false;

  String _formatCurrency(double amount) {
    final parts = amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return "$parts ₺";
  }

  @override
  Widget build(BuildContext context) {
    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
    final bool isLight = dayCycleTheme.isLightPhase;

    final stats = ref.watch(quitStatsProvider).value;
    final dashboardState = ref.watch(dashboardNotifierProvider);

    final double moneySaved = stats?.savedMoney ?? 0.0;

    String? goalName;
    double? goalCost;

    final goals = dashboardState.savingsGoals;
    if (goals.isNotEmpty) {
      final uncompleted = goals.where((g) => g.targetAmount > moneySaved).toList();
      if (uncompleted.isNotEmpty) {
        uncompleted.sort((a, b) => (a.targetAmount - moneySaved).compareTo(b.targetAmount - moneySaved));
        goalName = uncompleted.first.title;
        goalCost = uncompleted.first.targetAmount;
      } else {
        final sorted = List.of(goals)..sort((a, b) => (moneySaved - a.targetAmount).abs().compareTo((moneySaved - b.targetAmount).abs()));
        goalName = sorted.first.title;
        goalCost = sorted.first.targetAmount;
      }
    } else if (stats?.dreamChestName != null && stats!.dreamChestName!.trim().isNotEmpty && (stats.dreamChestCost ?? 0) > 0) {
      goalName = stats.dreamChestName;
      goalCost = stats.dreamChestCost;
    } else {
      goalName = "Yeni Koşu Ayakkabısı";
      goalCost = 2500.0;
    }

    final double safeGoalCost = goalCost ?? 2500.0;
    final double remainingAmount = (safeGoalCost - moneySaved).clamp(0.0, safeGoalCost);
    final double progress = (moneySaved / safeGoalCost).clamp(0.0, 1.0);
    final int percent = (progress * 100).toInt();

    final Color titleColor = isLight ? const Color(0xFF0F172A) : Colors.white;
    final Color accentColor = isLight ? const Color(0xFF0F766E) : dayCycleTheme.accentColor;
    final Color textColor = isLight ? const Color(0xFF0F766E) : dayCycleTheme.textSecondary;

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: AnimatedCrossFade(
              duration: const Duration(milliseconds: 250),
              crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              // Collapsed View: Icon + Goal Name + Chevron Down
              firstChild: Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accentColor.withValues(alpha: 0.15),
                    ),
                    child: Icon(
                      Icons.flag_rounded,
                      color: accentColor,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      goalName ?? "Finansal Hedef",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: accentColor.withValues(alpha: 0.35),
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      "%$percent",
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: accentColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: textColor,
                    size: 18,
                  ),
                ],
              ),
              // Expanded View: Header + Progress Bar + Hedefe Kalan
              secondChild: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accentColor.withValues(alpha: 0.15),
                        ),
                        child: Icon(
                          Icons.flag_rounded,
                          color: accentColor,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "$goalName - ${_formatCurrency(safeGoalCost)}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_up_rounded,
                        color: textColor,
                        size: 18,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                      backgroundColor: accentColor.withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      "Hedefe Kalan: ${_formatCurrency(remainingAmount)} (%$percent tamamlandı)",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 3. Compact Water Tracker Card (Quick Water Logger)
class CompactWaterTrackerCard extends ConsumerStatefulWidget {
  const CompactWaterTrackerCard({super.key});

  @override
  ConsumerState<CompactWaterTrackerCard> createState() => _CompactWaterTrackerCardState();
}

class _CompactWaterTrackerCardState extends ConsumerState<CompactWaterTrackerCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  void _onAddWater() {
    HapticFeedback.lightImpact();
    _scaleController.forward().then((_) {
      if (mounted) {
        _scaleController.reverse();
      }
    });
    ref.read(waterIntakeProvider.notifier).addWater(0.25);
  }

  @override
  Widget build(BuildContext context) {
    final waterAmount = ref.watch(waterIntakeProvider);
    const double targetWater = 2.50;
    final double waterProgress = (waterAmount / targetWater).clamp(0.0, 1.0);

    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
    final bool isLight = dayCycleTheme.isLightPhase;

    final Color cardBg = dayCycleTheme.glassCardColor;
    final Color titleColor = isLight ? const Color(0xFF0F172A) : Colors.white;
    final Color accentColor = isLight ? const Color(0xFF0F766E) : dayCycleTheme.accentColor;
    final Color labelColor = isLight ? const Color(0xFF0F766E) : dayCycleTheme.textSecondary;

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: dayCycleTheme.glassBorderColor,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: <Widget>[
                        // Left: Clickable water glass icon with micro-scale animation
                        GestureDetector(
                          onTap: _onAddWater,
                          child: ScaleTransition(
                            scale: _scaleAnimation,
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: accentColor.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: accentColor.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Icon(
                                Icons.local_drink_rounded,
                                color: accentColor,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Center/Right: "Daily Water Intake" label with current amount displayed in large figures below
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                "Günlük Su Tüketimi",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: labelColor,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "${waterAmount.toStringAsFixed(2)} L / ${targetWater.toStringAsFixed(2)} L",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: titleColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // A thin bottom-line indicator that fills up as the amount increases
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                    child: LinearProgressIndicator(
                      value: waterProgress,
                      minHeight: 4,
                      backgroundColor: accentColor.withValues(alpha: 0.12),
                      valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Alias for backwards compatibility
typedef FinancialGoalSmartCard = NearestFinancialGoalCard;
