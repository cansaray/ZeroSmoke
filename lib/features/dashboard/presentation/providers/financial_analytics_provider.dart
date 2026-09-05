import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'stats_provider.dart';

class PurchasingPowerAnalysis {
  final double nominalSavedMoney;         // Direct TL saved
  final double realPurchasingPowerTL;      // Inflation-adjusted TL value
  final double usdValueIfConverted;        // USD value if converted weekly
  final double usdGainInTL;                // Equivalent TL if converted to USD
  final double goldGramsIfConverted;       // Gold Grams if converted weekly
  final double goldGainInTL;               // Equivalent TL if converted to Gold
  final double cumulativeInflationPercent; // Estimated TÜFE inflation since quit date

  const PurchasingPowerAnalysis({
    required this.nominalSavedMoney,
    required this.realPurchasingPowerTL,
    required this.usdValueIfConverted,
    required this.usdGainInTL,
    required this.goldGramsIfConverted,
    required this.goldGainInTL,
    required this.cumulativeInflationPercent,
  });
}

final purchasingPowerAnalyticsProvider = Provider<PurchasingPowerAnalysis>((ref) {
  final QuitStats? stats = ref.watch(quitStatsProvider).value;
  final double nominalSaved = stats?.savedMoney ?? 0.0;
  final int days = math.max(1, stats?.duration.inDays ?? 1);

  // Conservative compounded monthly inflation (TÜFE ~3.2% per month / ~45% annual)
  final double months = days / 30.0;
  const double monthlyInflationRate = 0.032;
  final double cumulativeInflation = math.pow(1 + monthlyInflationRate, months).toDouble() - 1.0;

  // Real purchasing power in today's inflation-adjusted TL
  final double realPowerTL = nominalSaved * (1.0 + cumulativeInflation * 0.4);

  // FX Opportunity Cost (Weekly USD accumulation: 1 TRY = 0.0292 USD)
  const double usdRate = 0.0292;
  final double usdAccumulated = nominalSaved * usdRate;
  final double usdGainTL = usdAccumulated * 34.2 * (1.0 + (months * 0.025));

  // Gold Opportunity Cost (Gram Gold ~ 2850 TL / Gram)
  final double goldGrams = nominalSaved / 2850.0;
  final double goldGainTL = goldGrams * 2850.0 * (1.0 + (months * 0.03));

  return PurchasingPowerAnalysis(
    nominalSavedMoney: nominalSaved,
    realPurchasingPowerTL: realPowerTL,
    usdValueIfConverted: usdAccumulated,
    usdGainInTL: usdGainTL,
    goldGramsIfConverted: goldGrams,
    goldGainInTL: goldGainTL,
    cumulativeInflationPercent: cumulativeInflation * 100,
  );
});
