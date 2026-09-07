import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/navigation/app_router.dart';
import '../../providers/stats_provider.dart';
import '../../screens/savings_detail_screen.dart';
import '../../screens/avoided_detail_screen.dart';
import 'financial_savings_card.dart';
import 'cigarettes_not_smoked_card.dart';

class PremierMetricsRow extends ConsumerWidget {
  const PremierMetricsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<QuitStats> statsAsync = ref.watch(quitStatsProvider);

    return statsAsync.when(
      data: (QuitStats stats) {
        final double moneySaved = stats.savedMoney;
        final int cigarettesNotSmoked = stats.notSmokedCount;

        const Color profitColor = Color(0xFF69F0AE);
        const Color cyanColor = Color(0xFF00E5FF);

        return Column(
          children: <Widget>[
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              height: 1,
              color: Colors.white.withValues(alpha: 0.08),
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
                                  color: profitColor.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.account_balance_wallet_rounded, color: profitColor, size: 15),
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
                                        "KAZANILAN TASARRUF",
                                        maxLines: 1,
                                        softWrap: false,
                                        style: GoogleFonts.plusJakartaSans(
                                          color: profitColor,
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
                                            formatTurkishCurrency(moneySaved),
                                            style: GoogleFonts.jetBrainsMono(
                                              color: Colors.white,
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

                    // Hairline Divider
                    VerticalDivider(
                      color: Colors.white.withValues(alpha: 0.08),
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
                                  color: cyanColor.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.smoke_free_rounded, color: cyanColor, size: 15),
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
                                        "İÇİLMEYEN SİGARA",
                                        maxLines: 1,
                                        softWrap: false,
                                        style: GoogleFonts.plusJakartaSans(
                                          color: cyanColor,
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
                                            "${formatTurkishNumber(cigarettesNotSmoked)} Adet",
                                            style: GoogleFonts.jetBrainsMono(
                                              color: Colors.white,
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
