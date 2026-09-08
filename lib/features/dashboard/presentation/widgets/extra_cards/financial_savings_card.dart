import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/navigation/app_router.dart';
import '../../../../../core/theme/day_cycle_theme.dart';
import '../../../../../core/theme/day_cycle_controller.dart';
import '../../providers/stats_provider.dart';
import '../../screens/savings_detail_screen.dart';

String formatTurkishCurrency(double amount) {
  final parts = amount.toStringAsFixed(2).split('.');
  final integerPart = parts[0].replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (Match m) => '${m[1]}.',
  );
  return "$integerPart,${parts[1]} ₺";
}

class FinancialSavingsCard extends ConsumerWidget {
  final bool isCompact;

  const FinancialSavingsCard({
    super.key,
    this.isCompact = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(quitStatsProvider).value;
    final double moneySaved = stats?.savedMoney ?? 0.0;

    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
    final bool isLight = dayCycleTheme.isLightPhase;
    final Color textColor = dayCycleTheme.textPrimary;
    final Color headerLabelColor = isLight ? const Color(0xFF0F766E) : dayCycleTheme.accentColor;
    final Color cardBgColor = isLight ? Colors.white.withValues(alpha: 0.35) : Colors.black.withValues(alpha: 0.3);

    return InkWell(
      onTap: () => SavingsDetailScreen.navigateTo(context),
      borderRadius: BorderRadius.circular(18),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
          child: Container(
            padding: EdgeInsets.all(isCompact ? 10 : 14),
            decoration: BoxDecoration(
              color: cardBgColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isLight ? Colors.white.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.1),
              ),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  padding: EdgeInsets.all(isCompact ? 8 : 10),
                  decoration: BoxDecoration(
                    color: headerLabelColor.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: headerLabelColor.withValues(alpha: 0.30),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.account_balance_wallet_rounded,
                    color: headerLabelColor,
                    size: isCompact ? 18 : 22,
                  ),
                ),
                SizedBox(width: isCompact ? 10 : 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "KAZANILAN TASARRUF",
                          maxLines: 1,
                          softWrap: false,
                          style: GoogleFonts.plusJakartaSans(
                            color: headerLabelColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 9,
                            letterSpacing: 1.0,
                            shadows: <Shadow>[
                              Shadow(
                                color: Colors.black.withValues(alpha: isLight ? 0.15 : 0.6),
                                blurRadius: 4,
                              ),
                            ],
                          ),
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
                              formatTurkishCurrency(moneySaved),
                              maxLines: 1,
                              softWrap: false,
                              style: GoogleFonts.plusJakartaSans(
                                color: textColor,
                                fontSize: isCompact ? 15 : 18,
                                fontWeight: FontWeight.w900,
                                shadows: <Shadow>[
                                  Shadow(
                                    color: Colors.black.withValues(alpha: isLight ? 0.15 : 0.7),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
