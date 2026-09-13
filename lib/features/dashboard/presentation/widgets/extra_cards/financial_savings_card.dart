import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/navigation/app_router.dart';
import '../../../../../core/theme/day_cycle_theme.dart';
import '../../../../../core/theme/day_cycle_controller.dart';
import '../../../../../core/utils/currency_formatter.dart';
import '../../providers/stats_provider.dart';
import '../../screens/savings_detail_screen.dart';

class FinancialSavingsCard extends ConsumerWidget {
  final bool isCompact;
  final bool isFrameless;

  const FinancialSavingsCard({
    super.key,
    this.isCompact = false,
    this.isFrameless = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(quitStatsProvider).value;
    final double moneySaved = stats?.savedMoney ?? 0.0;

    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
    final bool isLight = dayCycleTheme.isLightPhase;
    final Color textColor = dayCycleTheme.textPrimary;
    final Color iconAccentColor = isLight ? const Color(0xFF047857) : const Color(0xFF10B981);

    final Widget contentRow = Row(
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconAccentColor.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.account_balance_wallet_rounded,
            color: iconAccentColor,
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                "KAZANILAN TASARRUF",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  color: iconAccentColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 10,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Hero(
                  tag: 'hero-savings-metric-value',
                  flightShuttleBuilder: metricFlightShuttleBuilder,
                  child: Material(
                    color: Colors.transparent,
                    child: Text(
                      CurrencyFormatter.format(moneySaved),
                      maxLines: 1,
                      style: GoogleFonts.plusJakartaSans(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Icon(
          Icons.arrow_forward_ios_rounded,
          size: 12,
          color: dayCycleTheme.textSecondary,
        ),
      ],
    );

    return InkWell(
      onTap: () => SavingsDetailScreen.navigateTo(context),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: contentRow,
      ),
    );
  }
}
