import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_smoke/core/localization/dynamic_translations.dart';
import 'package:zero_smoke/core/localization/locale_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/services/currency_rate_service.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../providers/stats_provider.dart';

enum CurrencyOption {
  tryLira('TRY', '₺', 'Türk Lirası'),
  usd('USD', '\$', 'Amerikan Doları'),
  eur('EUR', '€', 'Euro'),
  gbp('GBP', '£', 'İngiliz Sterlini'),
  jpy('JPY', '¥', 'Japon Yeni'),
  chf('CHF', 'Fr', 'İsviçre Frangı'),
  cad('CAD', 'C\$', 'Kanada Doları'),
  aud('AUD', 'A\$', 'Avustralya Doları'),
  sar('SAR', '﷼', 'Suudi Arabistan Riyali'),
  aed('AED', 'AED', 'BAE Dirhemi'),
  gold('GOLD', 'Gr', 'Gram Altın');

  final String code;
  final String symbol;
  final String name;

  const CurrencyOption(this.code, this.symbol, this.name);
}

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
  bool _isRefreshing = false;

  Future<void> _handleRefreshFxRates() async {
    HapticFeedback.mediumImpact();
    setState(() => _isRefreshing = true);
    try {
      final CurrencyRates freshRates = await CurrencyRateService.forceRefresh();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Canlı döviz kurları güncellendi! (1 USD = ${(1 / freshRates.usdRate).toStringAsFixed(2)} ₺)",
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
            ),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("${DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'error_currency_update')}: $e"),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  String _formatNumber(double amount) {
    return CurrencyFormatter.format(amount, symbol: '').trim();
  }

  double _convertAmount(double tryAmount) {
    return CurrencyRateService.convertFromTry(tryAmount, _selectedCurrency.code);
  }

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(quitStatsProvider).value;
    final double rawSavedMoney = stats?.savedMoney ?? 0.0;
    final double dailyCost = (stats?.pricePerPack ?? 0.0) / (stats?.cigarettesPerPack ?? 20) * (stats?.cigarettesPerDay ?? 20);

    final double totalConverted = _convertAmount(rawSavedMoney);
    final double dailyConverted = _convertAmount(dailyCost);
    final String symbol = _selectedCurrency.symbol;

    const Color profitColor = Color(0xFF10B981);
    final double bottomInset = MediaQuery.of(context).padding.bottom;

    return PopScope(
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (!didPop) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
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
            padding: EdgeInsets.fromLTRB(20, 16, 20, 40 + bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Currency Dropdown & Manual Refresh Control Row
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppThemeTokens.darkSlate,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppThemeTokens.metallicGold.withValues(alpha: 0.4),
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<CurrencyOption>(
                            value: _selectedCurrency,
                            dropdownColor: const Color(0xFF161A22),
                            icon: const Icon(
                              Icons.arrow_drop_down_circle_rounded,
                              color: AppThemeTokens.metallicGold,
                              size: 18,
                            ),
                            isExpanded: true,
                            onChanged: (CurrencyOption? newValue) {
                              if (newValue != null) {
                                HapticFeedback.selectionClick();
                                setState(() => _selectedCurrency = newValue);
                              }
                            },
                            items: CurrencyOption.values
                                .map((CurrencyOption opt) => DropdownMenuItem<CurrencyOption>(
                                      value: opt,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          Text(
                                            "${opt.code} (${opt.symbol})",
                                            style: GoogleFonts.plusJakartaSans(
                                              color: AppThemeTokens.metallicGold,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              "- ${opt.name}",
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.plusJakartaSans(
                                                color: Colors.white70,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ))
                                .toList(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Manuel Güncelle Butonu
                    InkWell(
                      onTap: _isRefreshing ? null : _handleRefreshFxRates,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppThemeTokens.metallicGold.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppThemeTokens.metallicGold.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            _isRefreshing
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppThemeTokens.metallicGold,
                                    ),
                                  )
                                : const Icon(
                                    Icons.sync_rounded,
                                    color: AppThemeTokens.metallicGold,
                                    size: 18,
                                  ),
                            const SizedBox(width: 4),
                            Text(
                              "Güncelle",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppThemeTokens.metallicGold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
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
                  isAchieved: rawSavedMoney >= dailyCost && rawSavedMoney > 0,
                ),
                const SizedBox(height: 10),
                _buildProjectionCard(
                  title: "Haftalık Tasarruf",
                  amount: dailyConverted * 7,
                  symbol: symbol,
                  subtitle: "7 günde elde edilen toplam kazanç",
                  isAchieved: rawSavedMoney >= (dailyCost * 7) && rawSavedMoney > 0,
                ),
                const SizedBox(height: 10),
                _buildProjectionCard(
                  title: "Aylık Tasarruf",
                  amount: dailyConverted * 30,
                  symbol: symbol,
                  subtitle: "30 günlük dumansız birikim projesi",
                  isAchieved: rawSavedMoney >= (dailyCost * 30) && rawSavedMoney > 0,
                ),
                const SizedBox(height: 10),
                _buildProjectionCard(
                  title: "Yıllık Tasarruf",
                  amount: dailyConverted * 365,
                  symbol: symbol,
                  subtitle: "1 yılda birikecek devasa bütçe",
                  isAchieved: rawSavedMoney >= (dailyCost * 365) && rawSavedMoney > 0,
                ),
              ],
            ),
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
    required bool isAchieved,
  }) {
    const Color emeraldColor = Color(0xFF10B981);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppThemeTokens.darkSlate,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isAchieved
              ? emeraldColor.withValues(alpha: 0.45)
              : AppThemeTokens.borderSubtleWhite,
          width: isAchieved ? 1.2 : 0.8,
        ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 2,
                  children: <Widget>[
                    Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    if (isAchieved)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: emeraldColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: emeraldColor.withValues(alpha: 0.4),
                            width: 0.6,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.check_circle_rounded,
                              color: emeraldColor,
                              size: 12,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              "BAŞARILDI",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                color: emeraldColor,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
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
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  "${_formatNumber(amount)} $symbol",
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: isAchieved ? emeraldColor : Colors.white70,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
