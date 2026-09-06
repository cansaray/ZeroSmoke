import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/services/currency_rate_service.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../providers/stats_provider.dart';

enum CurrencyOption { tryLira, usd, eur, gbp }

class SavingsDetailScreen extends ConsumerStatefulWidget {
  const SavingsDetailScreen({super.key});

  static Future<void> navigateTo(BuildContext context) {
    HapticFeedback.mediumImpact();
    return Navigator.pushNamed(context, AppRouter.savingsDetail);
  }

  @override
  ConsumerState<SavingsDetailScreen> createState() => _SavingsDetailScreenState();
}

class _SavingsDetailScreenState extends ConsumerState<SavingsDetailScreen> {
  CurrencyOption _selectedCurrency = CurrencyOption.tryLira;

  String _formatNumber(double amount) {
    final parts = amount.toStringAsFixed(2).split('.');
    final integerPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return "$integerPart,${parts[1]}";
  }

  double _convertAmount(double tryAmount) {
    switch (_selectedCurrency) {
      case CurrencyOption.usd:
        return CurrencyRateService.convertFromTry(tryAmount, 'USD');
      case CurrencyOption.eur:
        return CurrencyRateService.convertFromTry(tryAmount, 'EUR');
      case CurrencyOption.gbp:
        return CurrencyRateService.convertFromTry(tryAmount, 'GBP');
      case CurrencyOption.tryLira:
        return tryAmount;
    }
  }

  String _getCurrencySymbol() {
    switch (_selectedCurrency) {
      case CurrencyOption.usd:
        return '\$';
      case CurrencyOption.eur:
        return '€';
      case CurrencyOption.gbp:
        return '£';
      case CurrencyOption.tryLira:
        return '₺';
    }
  }

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(quitStatsProvider).value;
    final double rawSavedMoney = stats?.savedMoney ?? 0.0;
    final double dailyCost = (stats?.pricePerPack ?? 0.0) / (stats?.cigarettesPerPack ?? 20) * (stats?.cigarettesPerDay ?? 20);

    final double totalConverted = _convertAmount(rawSavedMoney);
    final double dailyConverted = _convertAmount(dailyCost);
    final String symbol = _getCurrencySymbol();

    const Color profitColor = Color(0xFF10B981);

    return PopScope(
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (!didPop) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppThemeTokens.obsidian,
        appBar: CustomAppBar(
          title: "TASARRUF DETAYI",
          titleStyle: AppThemeTokens.headerTitle(),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            tooltip: "Geri Dön",
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Currency Selector Chips Row
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: <Widget>[
                      _buildCurrencyChip("TRY (₺)", CurrencyOption.tryLira),
                      const SizedBox(width: 8),
                      _buildCurrencyChip("USD (\$)", CurrencyOption.usd),
                      const SizedBox(width: 8),
                      _buildCurrencyChip("EUR (€)", CurrencyOption.eur),
                      const SizedBox(width: 8),
                      _buildCurrencyChip("GBP (£)", CurrencyOption.gbp),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Main Total Savings Hero Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppThemeTokens.darkSlate,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: profitColor.withValues(alpha: 0.35),
                      width: 1.2,
                    ),
                    gradient: LinearGradient(
                      colors: <Color>[
                        profitColor.withValues(alpha: 0.15),
                        profitColor.withValues(alpha: 0.02),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: profitColor.withValues(alpha: 0.18),
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_rounded,
                          color: profitColor,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "TOPLAM KAZANILAN TASARRUF",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: profitColor,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Hero(
                          tag: 'hero-savings-metric-value',
                          flightShuttleBuilder: metricFlightShuttleBuilder,
                          child: Material(
                            color: Colors.transparent,
                            child: Text(
                              "${_formatNumber(totalConverted)} $symbol",
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Text(
                  "GELECEK PROJEKSİYONU",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppThemeTokens.metallicGold,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 12),

                _buildProjectionCard(
                  title: "Günlük Tasarruf",
                  amount: dailyConverted,
                  symbol: symbol,
                  subtitle: "24 saatte cebinizde kalan miktar",
                ),
                const SizedBox(height: 10),
                _buildProjectionCard(
                  title: "Haftalık Tasarruf",
                  amount: dailyConverted * 7,
                  symbol: symbol,
                  subtitle: "7 günde elde edilen toplam kazanç",
                ),
                const SizedBox(height: 10),
                _buildProjectionCard(
                  title: "Aylık Tasarruf",
                  amount: dailyConverted * 30,
                  symbol: symbol,
                  subtitle: "30 günlük dumansız birikim projesi",
                ),
                const SizedBox(height: 10),
                _buildProjectionCard(
                  title: "Yıllık Tasarruf",
                  amount: dailyConverted * 365,
                  symbol: symbol,
                  subtitle: "1 yılda birikecek devasa bütçe",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrencyChip(String label, CurrencyOption option) {
    final bool isSelected = _selectedCurrency == option;
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedCurrency = option);
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppThemeTokens.metallicGold.withValues(alpha: 0.18) : AppThemeTokens.darkSlate,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppThemeTokens.metallicGold : AppThemeTokens.borderSubtleWhite,
            width: isSelected ? 1.2 : 0.8,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? AppThemeTokens.metallicGold : Colors.white60,
          ),
        ),
      ),
    );
  }

  Widget _buildProjectionCard({
    required String title,
    required double amount,
    required String symbol,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppThemeTokens.darkSlate,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppThemeTokens.borderSubtleWhite, width: 0.8),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: FittedBox(
              child: Text(
                "${_formatNumber(amount)} $symbol",
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF10B981),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
