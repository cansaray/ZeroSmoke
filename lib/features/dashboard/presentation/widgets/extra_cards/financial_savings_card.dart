import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/navigation/app_router.dart';
import '../../../../../core/theme/app_theme_tokens.dart';
import '../../../../../core/widgets/dynamic_background_wrapper.dart';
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
  const FinancialSavingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(quitStatsProvider).value;
    final double moneySaved = stats?.savedMoney ?? 0.0;

    final backgroundScope = DynamicBackgroundScope.of(context);
    final Color bgColor = backgroundScope?.primaryColor ?? Colors.black;
    final Color textColor = getAdaptiveTextColor(bgColor);
    final Color glassFill = getAdaptiveGlassColor(bgColor);
    final bool isLight = bgColor.computeLuminance() > 0.5;
    const Color profitColor = Color(0xFF10B981);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: AppThemeTokens.blurSigma, sigmaY: AppThemeTokens.blurSigma),
        child: InkWell(
          onTap: () => SavingsDetailScreen.navigateTo(context),
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: glassFill,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isLight ? Colors.black.withValues(alpha: 0.12) : Colors.white.withValues(alpha: 0.18),
                width: AppThemeTokens.borderWidthThin,
              ),
              gradient: LinearGradient(
                colors: <Color>[
                  profitColor.withValues(alpha: 0.15),
                  profitColor.withValues(alpha: 0.03),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: profitColor.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.account_balance_wallet_rounded, color: profitColor, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        "KAZANILAN TASARRUF",
                        style: GoogleFonts.plusJakartaSans(
                          color: profitColor,
                          fontWeight: FontWeight.w800,
                          fontSize: 10,
                          letterSpacing: 1.2,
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
                              style: GoogleFonts.plusJakartaSans(
                                color: textColor,
                                fontSize: 20,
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
    );
  }
}
