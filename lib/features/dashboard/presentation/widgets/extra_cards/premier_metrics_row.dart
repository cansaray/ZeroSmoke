import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/navigation/app_router.dart';
import '../../../../../core/localization/locale_provider.dart';
import '../../../../../core/theme/day_cycle_theme.dart';
import '../../../../../core/theme/day_cycle_controller.dart';
import '../../../../../core/utils/currency_formatter.dart';
import '../../providers/stats_provider.dart';
import '../../screens/savings_detail_screen.dart';
import '../../screens/avoided_detail_screen.dart';

class PremierMetricsRow extends ConsumerWidget {
  const PremierMetricsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<QuitStats> statsAsync = ref.watch(quitStatsProvider);
    final String langCode = ref.watch(localeProvider).languageCode;
    final bool isEn = langCode == 'en';
    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
    final bool isLight = dayCycleTheme.isLightPhase;
    final Color labelColor = isLight ? const Color(0xFF0F766E) : dayCycleTheme.accentColor;
    final Color textColor = dayCycleTheme.textPrimary;

    return statsAsync.when(
      data: (QuitStats stats) {
        final double moneySaved = stats.savedMoney;
        final int cigarettesNotSmoked = stats.notSmokedCount;

        return Column(
          children: <Widget>[
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              height: 1,
              color: isLight ? Colors.black.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.08),
            ),
            const SizedBox(height: 10),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: IntrinsicHeight(
                child: Row(
                  children: <Widget>[
                    // 1. Kazanılan Tasarruf
                    Expanded(
                      child: InkWell(
                        onTap: () => SavingsDetailScreen.navigateTo(context),
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                          child: Row(
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: labelColor.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.account_balance_wallet_rounded, color: labelColor, size: 15),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        isEn ? "TOTAL SAVINGS" : "KAZANILAN TASARRUF",
                                        maxLines: 1,
                                        softWrap: false,
                                        style: GoogleFonts.plusJakartaSans(
                                          color: labelColor,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 9,
                                          letterSpacing: 1.0,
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
                                            CurrencyFormatter.format(moneySaved),
                                            style: GoogleFonts.jetBrainsMono(
                                              color: textColor,
                                              fontSize: 14,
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
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Hairline Divider
                    VerticalDivider(
                      color: isLight ? Colors.black.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.08),
                      width: 16,
                      thickness: 0.8,
                    ),

                    // 2. İçilmeyen Sigara
                    Expanded(
                      child: InkWell(
                        onTap: () => AvoidedDetailScreen.navigateTo(context),
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                          child: Row(
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: labelColor.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.smoke_free_rounded, color: labelColor, size: 15),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        isEn ? "SMOKE FREE" : "İÇİLMEYEN SİGARA",
                                        maxLines: 1,
                                        softWrap: false,
                                        style: GoogleFonts.plusJakartaSans(
                                          color: labelColor,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 9,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Hero(
                                        tag: 'hero-avoided-metric-value',
                                        flightShuttleBuilder: metricFlightShuttleBuilder,
                                        child: Material(
                                          color: Colors.transparent,
                                          child: Text(
                                            CurrencyFormatter.formatInteger(
                                              cigarettesNotSmoked,
                                              suffix: isEn
                                                  ? ((cigarettesNotSmoked == 0 || cigarettesNotSmoked == 1) ? 'Piece' : 'Pieces')
                                                  : 'Adet',
                                            ),
                                            style: GoogleFonts.jetBrainsMono(
                                              color: textColor,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w900,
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
                  ],
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
