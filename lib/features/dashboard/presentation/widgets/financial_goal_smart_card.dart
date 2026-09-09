import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../providers/stats_provider.dart';
import '../providers/dashboard_provider.dart';
import '../screens/dream_chest_screen.dart';

class FinancialGoalSmartCard extends ConsumerWidget {
  const FinancialGoalSmartCard({super.key});

  String _formatCurrency(double amount) {
    return "₺${amount.toStringAsFixed(0)}";
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
    final bool isLight = dayCycleTheme.isLightPhase;

    final stats = ref.watch(quitStatsProvider).value;
    final dashboardState = ref.watch(dashboardNotifierProvider);

    final double moneySaved = stats?.savedMoney ?? 0.0;

    // Query active goal from UserStats or savingsGoals
    String? goalName = stats?.dreamChestName;
    double? goalCost = stats?.dreamChestCost;

    if ((goalName == null || goalName.trim().isEmpty || goalCost == null || goalCost <= 0) &&
        dashboardState.savingsGoals.isNotEmpty) {
      final uncompleted = dashboardState.savingsGoals.where((g) => g.targetAmount > moneySaved).toList();
      if (uncompleted.isNotEmpty) {
        goalName = uncompleted.first.title;
        goalCost = uncompleted.first.targetAmount;
      } else {
        goalName = dashboardState.savingsGoals.last.title;
        goalCost = dashboardState.savingsGoals.last.targetAmount;
      }
    }

    final bool hasGoal = goalName != null && goalName.trim().isNotEmpty && goalCost != null && goalCost > 0;

    final Color cardBg = dayCycleTheme.glassCardColor;
    final Color titleColor = isLight ? const Color(0xFF0F172A) : dayCycleTheme.textPrimary;
    final Color subtitleColor = dayCycleTheme.textSecondary;

    if (!hasGoal) {
      // STATE A: No Goal (Empty / CTA State - Tap to Add Goal)
      return RepaintBoundary(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => DreamChestScreen.navigateTo(context),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: dayCycleTheme.accentColor.withValues(alpha: 0.40),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      // Left Circle Icon
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: dayCycleTheme.accentColor.withValues(alpha: 0.15),
                        ),
                        child: Icon(
                          Icons.track_changes_rounded,
                          color: dayCycleTheme.accentColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Center Column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              l10n.setRewardTitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              l10n.setRewardDesc,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: subtitleColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Right Forward Chevron Icon
                      Icon(
                        Icons.chevron_right_rounded,
                        color: subtitleColor,
                        size: 22,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    // STATE B: Goal Exists (Active Tracking State)
    final double safeGoalCost = goalCost;
    final double remainingAmount = (safeGoalCost - moneySaved).clamp(0.0, safeGoalCost);
    final double progress = (moneySaved / safeGoalCost).clamp(0.0, 1.0);
    final int percent = (progress * 100).toInt();
    final bool isCompleted = progress >= 1.0;

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => DreamChestScreen.navigateTo(context),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: dayCycleTheme.glassBorderColor,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // Top Row: Goal Name & Target Amount
                    Row(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isCompleted
                                ? const Color(0xFF10B981).withValues(alpha: 0.18)
                                : dayCycleTheme.accentColor.withValues(alpha: 0.15),
                          ),
                          child: Icon(
                            isCompleted ? Icons.workspace_premium_rounded : Icons.inventory_2_rounded,
                            color: isCompleted ? const Color(0xFF10B981) : dayCycleTheme.accentColor,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "$goalName (${_formatCurrency(safeGoalCost)})",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: titleColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: subtitleColor,
                          size: 20,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: subtitleColor.withValues(alpha: 0.15),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isCompleted ? const Color(0xFF10B981) : dayCycleTheme.accentColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Bottom Line Info
                    Text(
                      isCompleted
                          ? l10n.goalReachedInfo(percent)
                          : l10n.goalRemainingInfo(_formatCurrency(remainingAmount), percent),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isCompleted ? const Color(0xFF10B981) : subtitleColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
