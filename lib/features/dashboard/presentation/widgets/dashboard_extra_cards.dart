import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/widgets/dynamic_background_wrapper.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/services/currency_rate_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/ui/animations/fireworks_overlay.dart';
import '../providers/breathing_provider.dart';
import '../providers/stats_provider.dart';
import '../providers/willpower_streak_provider.dart';
import '../providers/willpower_score_provider.dart';
import '../screens/savings_detail_screen.dart';
import '../screens/avoided_detail_screen.dart';
import '../../models/health_milestone.dart';

String formatTurkishCurrency(double amount) {
  final parts = amount.toStringAsFixed(2).split('.');
  final integerPart = parts[0].replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (Match m) => '${m[1]}.',
  );
  return "$integerPart,${parts[1]} ₺";
}

String formatTurkishNumber(int number) {
  return number.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (Match m) => '${m[1]}.',
  );
}

/// 1. Kazanılan Tasarruf Kartı
class FinancialSavingsCard extends ConsumerWidget {
  const FinancialSavingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(quitStatsProvider).value;
    final double moneySaved = stats?.savedMoney ?? 0.0;

    final backgroundScope = DynamicBackgroundScope.of(context);
    final Color bgColor = backgroundScope?.primaryColor ?? Colors.black;
    final Color textColor = getAdaptiveTextColor(bgColor);
    const Color profitColor = Color(0xFF10B981);

    return InkWell(
      onTap: () => SavingsDetailScreen.navigateTo(context),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: profitColor.withOpacity(0.18),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: profitColor.withOpacity(0.30),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(Icons.account_balance_wallet_rounded, color: profitColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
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
                        fontSize: 10,
                        letterSpacing: 1.2,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.6),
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
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.7),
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
    );
  }
}

/// 2. İçilmeyen Sigara / Adet Kartı
class CigarettesNotSmokedCard extends ConsumerWidget {
  const CigarettesNotSmokedCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(quitStatsProvider).value;
    final int cigarettesNotSmoked = stats?.notSmokedCount ?? 0;

    final backgroundScope = DynamicBackgroundScope.of(context);
    final Color bgColor = backgroundScope?.primaryColor ?? Colors.black;
    final Color textColor = getAdaptiveTextColor(bgColor);
    const Color cyanColor = Color(0xFF00E5FF);

    return InkWell(
      onTap: () => AvoidedDetailScreen.navigateTo(context),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: cyanColor.withOpacity(0.18),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: cyanColor.withOpacity(0.30),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(Icons.smoke_free_rounded, color: cyanColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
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
                        fontSize: 10,
                        letterSpacing: 1.2,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.6),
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
                      tag: 'hero-avoided-metric-value',
                      flightShuttleBuilder: metricFlightShuttleBuilder,
                      child: Material(
                        color: Colors.transparent,
                        child: Text(
                          "${formatTurkishNumber(cigarettesNotSmoked)} Adet",
                          maxLines: 1,
                          softWrap: false,
                          style: GoogleFonts.plusJakartaSans(
                            color: textColor,
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.7),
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
    );
  }
}

enum CurrencyOption { tryLira, usd, eur, gbp }

class MetricBreakdownSheet extends StatefulWidget {
  final String title;
  final Color accentColor;
  final IconData icon;
  final double dailyValue;
  final String unitSymbol;
  final double totalValue;
  final int baselineDailyCigarettes;

  const MetricBreakdownSheet({
    super.key,
    required this.title,
    required this.accentColor,
    required this.icon,
    required this.dailyValue,
    required this.unitSymbol,
    required this.totalValue,
    this.baselineDailyCigarettes = 20,
  });

  static void show(
    BuildContext context, {
    required String title,
    required Color accentColor,
    required IconData icon,
    required double dailyValue,
    required String unitSymbol,
    required double totalValue,
    int baselineDailyCigarettes = 20,
  }) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) => MetricBreakdownSheet(
        title: title,
        accentColor: accentColor,
        icon: icon,
        dailyValue: dailyValue,
        unitSymbol: unitSymbol,
        totalValue: totalValue,
        baselineDailyCigarettes: baselineDailyCigarettes,
      ),
    );
  }

  @override
  State<MetricBreakdownSheet> createState() => _MetricBreakdownSheetState();
}

class PulsingHaloChoiceChip extends StatefulWidget {
  final Widget avatar;
  final String label;
  final bool isSelected;
  final Color accentColor;
  final ValueChanged<bool> onSelected;

  const PulsingHaloChoiceChip({
    super.key,
    required this.avatar,
    required this.label,
    required this.isSelected,
    required this.accentColor,
    required this.onSelected,
  });

  @override
  State<PulsingHaloChoiceChip> createState() => _PulsingHaloChoiceChipState();
}

class _PulsingHaloChoiceChipState extends State<PulsingHaloChoiceChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _haloController;
  late final Animation<double> _spreadAnimation;
  late final Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _haloController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _spreadAnimation = Tween<double>(begin: 1.0, end: 4.0).animate(
      CurvedAnimation(parent: _haloController, curve: Curves.easeInOut),
    );

    _opacityAnimation = Tween<double>(begin: 0.35, end: 0.05).animate(
      CurvedAnimation(parent: _haloController, curve: Curves.easeInOut),
    );

    if (widget.isSelected) {
      _haloController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(PulsingHaloChoiceChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected != oldWidget.isSelected) {
      if (widget.isSelected) {
        _haloController.repeat(reverse: true);
      } else {
        _haloController.stop();
        _haloController.reset();
      }
    }
  }

  @override
  void dispose() {
    _haloController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _haloController,
      builder: (BuildContext context, Widget? child) {
        final double spread = widget.isSelected ? _spreadAnimation.value : 0.0;
        final double opacity = widget.isSelected ? _opacityAnimation.value : 0.0;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: widget.isSelected
                ? <BoxShadow>[
                    BoxShadow(
                      color: widget.accentColor.withValues(alpha: opacity),
                      blurRadius: spread * 2,
                      spreadRadius: spread,
                    ),
                  ]
                : null,
          ),
          child: ChoiceChip(
            avatar: widget.avatar,
            label: Text(
              widget.label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: widget.isSelected ? Colors.black : Colors.white70,
              ),
            ),
            selected: widget.isSelected,
            selectedColor: widget.accentColor,
            backgroundColor: Colors.white.withValues(alpha: 0.06),
            side: BorderSide(
              color: widget.isSelected ? widget.accentColor : Colors.white12,
              width: 0.8,
            ),
            onSelected: widget.onSelected,
          ),
        );
      },
    );
  }
}

class _MetricBreakdownSheetState extends State<MetricBreakdownSheet>
    with SingleTickerProviderStateMixin {
  CurrencyOption _selectedCurrency = CurrencyOption.tryLira;
  CurrencyRates _rates = CurrencyRates.defaults;
  late final AnimationController _refreshController;
  bool _isRefreshing = false;

  static const Map<CurrencyOption, Color> _currencyColors = <CurrencyOption, Color>{
    CurrencyOption.tryLira: Color(0xFFFFD54F), // Warm Amber Gold
    CurrencyOption.usd: Color(0xFF00E676),     // Crisp Mint Emerald
    CurrencyOption.eur: Color(0xFF448AFF),     // Cobalt Sky Blue
    CurrencyOption.gbp: Color(0xFFB388FF),     // Royal Amethyst Violet
  };

  static const Map<CurrencyOption, String> _symbols = <CurrencyOption, String>{
    CurrencyOption.tryLira: '₺',
    CurrencyOption.usd: '\$',
    CurrencyOption.eur: '€',
    CurrencyOption.gbp: '£',
  };

  static const Map<CurrencyOption, String> _currencyNames = <CurrencyOption, String>{
    CurrencyOption.tryLira: 'TRY',
    CurrencyOption.usd: 'USD',
    CurrencyOption.eur: 'EUR',
    CurrencyOption.gbp: 'GBP',
  };

  @override
  void initState() {
    super.initState();
    _refreshController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fetchLiveRates();
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  Future<void> _fetchLiveRates() async {
    final CurrencyRates live = await CurrencyRateService.getExchangeRates();
    if (mounted) {
      setState(() {
        _rates = live;
      });
    }
  }

  Future<void> _handleForceRefresh() async {
    if (_isRefreshing) return;
    HapticFeedback.lightImpact();
    setState(() => _isRefreshing = true);
    _refreshController.repeat();

    final CurrencyRates fresh = await CurrencyRateService.forceRefresh();
    if (mounted) {
      _refreshController.stop();
      _refreshController.reset();
      setState(() {
        _rates = fresh;
        _isRefreshing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Canlı Döviz Kurları Güncellendi! 💱"),
          backgroundColor: Color(0xFF00E5FF),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  String _getRelativeTimeString(DateTime lastFetched) {
    if (lastFetched.millisecondsSinceEpoch == 0) {
      return "Az Önce Güncellendi";
    }
    final Duration diff = DateTime.now().difference(lastFetched);
    if (diff.inMinutes < 1) {
      return "Az Önce Güncellendi";
    } else if (diff.inMinutes < 60) {
      return "${diff.inMinutes} Dk Önce Güncellendi";
    } else if (diff.inHours < 24) {
      return "${diff.inHours} Saat Önce Güncellendi";
    } else {
      return "${diff.inDays} Gün Önce Güncellendi";
    }
  }

  double _getRateForOption(CurrencyOption option) {
    switch (option) {
      case CurrencyOption.tryLira:
        return _rates.tryRate;
      case CurrencyOption.usd:
        return _rates.usdRate;
      case CurrencyOption.eur:
        return _rates.eurRate;
      case CurrencyOption.gbp:
        return _rates.gbpRate;
    }
  }

  String _formatValue(double value) {
    if (widget.unitSymbol == '₺') {
      final double rate = _getRateForOption(_selectedCurrency);
      final String symbol = _symbols[_selectedCurrency] ?? '₺';
      final double converted = value * rate;

      if (_selectedCurrency == CurrencyOption.tryLira) {
        return formatTurkishCurrency(converted);
      } else {
        return "${converted.toStringAsFixed(2)} $symbol";
      }
    } else {
      return "${formatTurkishNumber(value.round())} ${widget.unitSymbol}";
    }
  }

  Widget _buildGoldFoilBadge(CurrencyOption option, bool isSelected) {
    final String symbol = _symbols[option] ?? '₺';
    final Color symbolColor = _currencyColors[option] ?? Colors.white;

    return Container(
      width: 20,
      height: 20,
      margin: const EdgeInsets.only(right: 6),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFFD4AF37), Color(0xFFF5D77F), Color(0xFFAA771C)],
        ),
        boxShadow: isSelected
            ? <BoxShadow>[
                BoxShadow(
                  color: symbolColor.withValues(alpha: 0.40),
                  blurRadius: 6,
                ),
              ]
            : null,
      ),
      child: Container(
        margin: const EdgeInsets.all(1.2),
        decoration: const BoxDecoration(
          color: Color(0xFF0D0F12),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            symbol,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: symbolColor,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isFinancial = widget.unitSymbol == '₺';
    final double weeklyVal = widget.dailyValue * 7;
    final double monthlyVal = widget.dailyValue * 30;

    // Pack calculation for cigarettes (1 Pack = 20 Cigarettes)
    final double totalPacks = widget.totalValue / 20.0;

    final Color activeAccentColor = isFinancial
        ? (_currencyColors[_selectedCurrency] ?? widget.accentColor)
        : widget.accentColor;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF0D0F12),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 0.8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white30,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: <Widget>[
                  TweenAnimationBuilder<Color?>(
                    tween: ColorTween(begin: widget.accentColor, end: activeAccentColor),
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    builder: (BuildContext context, Color? color, Widget? child) {
                      final Color iconColor = color ?? widget.accentColor;
                      return Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: iconColor.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(widget.icon, color: iconColor, size: 22),
                      );
                    },
                  ),
                  const SizedBox(width: 12),
                  Text(
                    widget.title.toUpperCase(),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Multi-Currency Converter Selector Chips (for Savings)
              if (isFinancial) ...<Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      "DÖVİZ DÖNÜŞTÜRÜCÜ",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: activeAccentColor,
                        letterSpacing: 1.0,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white10, width: 0.5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(Icons.access_time_rounded, size: 10, color: Color(0xFF9E9E9E)),
                          const SizedBox(width: 4),
                          Text(
                            _getRelativeTimeString(_rates.lastFetched),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF9E9E9E),
                            ),
                          ),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: _handleForceRefresh,
                            child: RotationTransition(
                              turns: _refreshController,
                              child: const Icon(Icons.refresh_rounded, size: 12, color: Color(0xFF00E5FF)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: CurrencyOption.values.map((CurrencyOption option) {
                      final bool isSelected = _selectedCurrency == option;
                      final Color optionColor = _currencyColors[option] ?? Colors.white;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: PulsingHaloChoiceChip(
                          avatar: _buildGoldFoilBadge(option, isSelected),
                          label: _currencyNames[option]!,
                          isSelected: isSelected,
                          accentColor: optionColor,
                          onSelected: (bool selected) {
                            if (selected) {
                              HapticFeedback.selectionClick();
                              setState(() => _selectedCurrency = option);
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),

                // Financial Breakdown Rows
                _buildRow("Toplam Birikim", _formatValue(widget.totalValue), activeAccentColor),
                const SizedBox(height: 8),
                _buildRow("Günlük Ortalama", _formatValue(widget.dailyValue), activeAccentColor),
                const SizedBox(height: 8),
                _buildRow("Haftalık (7 Gün)", _formatValue(weeklyVal), activeAccentColor),
                const SizedBox(height: 8),
                _buildRow("Aylık (30 Gün)", _formatValue(monthlyVal), activeAccentColor),
              ] else ...<Widget>[
                // Clean Cigarette Breakdown Rows (1 Pack = 20 Cigarettes)
                _buildRow("Toplam Paket", "${totalPacks.toStringAsFixed(1)} Paket", widget.accentColor),
                const SizedBox(height: 8),
                _buildRow("Günlük Ortalama", "${formatTurkishNumber(widget.dailyValue.round())} Adet", widget.accentColor),
                const SizedBox(height: 8),
                _buildRow("Haftalık (7 Gün)", "${formatTurkishNumber(weeklyVal.round())} Adet", widget.accentColor),
                const SizedBox(height: 8),
                _buildRow("Aylık (30 Gün)", "${formatTurkishNumber(monthlyVal.round())} Adet", widget.accentColor),
              ],

              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String valueStr, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 0.8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 150),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(scale: animation, child: child),
                  );
                },
                child: Text(
                  valueStr,
                  key: ValueKey<String>("$label-$valueStr"),
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: accent,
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

class _PulsingCurrencySymbol extends StatefulWidget {
  final String symbol;
  final Color glowColor;
  final double value;

  const _PulsingCurrencySymbol({
    required this.symbol,
    required this.glowColor,
    required this.value,
  });

  @override
  State<_PulsingCurrencySymbol> createState() => _PulsingCurrencySymbolState();
}

class _PulsingCurrencySymbolState extends State<_PulsingCurrencySymbol>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOutQuad),
    );

    _glowAnimation = Tween<double>(begin: 0.0, end: 0.20).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOutQuad),
    );

    _pulseController.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        _pulseController.reverse();
      }
    });
  }

  @override
  void didUpdateWidget(_PulsingCurrencySymbol oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _pulseController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (BuildContext context, Widget? child) {
          final double scale = _scaleAnimation.value;
          final double glowOpacity = _glowAnimation.value;

          return Transform.scale(
            scale: scale,
            child: Text(
              widget.symbol,
              style: GoogleFonts.jetBrainsMono(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w900,
                shadows: <Shadow>[
                  Shadow(
                    color: widget.glowColor.withValues(alpha: glowOpacity),
                    blurRadius: 10,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AnimatedGlowValue extends StatefulWidget {
  final String text;
  final Color glowColor;
  final TextStyle style;

  const _AnimatedGlowValue({
    required this.text,
    required this.glowColor,
    required this.style,
  });

  @override
  State<_AnimatedGlowValue> createState() => _AnimatedGlowValueState();
}

class _AnimatedGlowValueState extends State<_AnimatedGlowValue>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glowController;
  late final Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _glowAnimation = Tween<double>(begin: 0.8, end: 0.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeOutCubic),
    );

    _glowController.forward();
  }

  @override
  void didUpdateWidget(_AnimatedGlowValue oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _glowController.reset();
      _glowController.forward();
    }
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _glowAnimation,
        builder: (BuildContext context, Widget? child) {
          final double glowIntensity = _glowAnimation.value;

          return Text(
            widget.text,
            style: widget.style.copyWith(
              shadows: <Shadow>[
                Shadow(
                  color: widget.glowColor.withValues(alpha: 0.15 + glowIntensity * 0.50),
                  blurRadius: 12 + glowIntensity * 8,
                ),
                const Shadow(
                  color: Colors.black87,
                  blurRadius: 8,
                  offset: Offset(0, 1),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Slender Wallpaper-Embedded Metrics Row (Money Saved & Cigarettes Avoided)
class PremierMetricsRow extends ConsumerWidget {
  const PremierMetricsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<QuitStats> statsAsync = ref.watch(quitStatsProvider);

    return statsAsync.when(
      data: (QuitStats stats) {
        final double moneySaved = stats.savedMoney;
        final int cigarettesNotSmoked = stats.notSmokedCount;
        final int cleanDays = math.max(1, stats.duration.inDays);

        final double dailyMoney = moneySaved / cleanDays;
        final double dailyCigarettes = cigarettesNotSmoked / cleanDays.toDouble();

        const Color profitColor = Color(0xFF69F0AE);
        const Color cyanColor = Color(0xFF00E5FF);

        return Column(
          children: <Widget>[
            // Hairline Divider separating counter clock from metric row
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              height: 1,
              color: Colors.white.withValues(alpha: 0.08),
            ),
            const SizedBox(height: 10),

            // Slender Wallpaper-Embedded Metrics Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: IntrinsicHeight(
                child: Row(
                  children: <Widget>[
                    // 1. Kazanılan Tasarruf (Fast Tap Metric Breakdown with Multi-Currency Converter)
                    Expanded(
                      child: InkWell(
                        onTap: () => MetricBreakdownSheet.show(
                          context,
                          title: "Tasarruf Detayı",
                          accentColor: profitColor,
                          icon: Icons.account_balance_wallet_rounded,
                          dailyValue: dailyMoney,
                          unitSymbol: "₺",
                          totalValue: moneySaved,
                        ),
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
                                    Text(
                                      "TASARRUF",
                                      style: GoogleFonts.plusJakartaSans(
                                        color: profitColor,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 9,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: _AnimatedGlowValue(
                                        text: formatTurkishCurrency(moneySaved),
                                        glowColor: profitColor,
                                        style: GoogleFonts.jetBrainsMono(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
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

                    // Subtle Hairline Vertical Divider
                    VerticalDivider(
                      color: Colors.white.withValues(alpha: 0.08),
                      width: 16,
                      thickness: 0.8,
                    ),

                    // 2. İçilmeyen Sigara (Fast Tap Metric Breakdown with Pack Conversion)
                    Expanded(
                      child: InkWell(
                        onTap: () => MetricBreakdownSheet.show(
                          context,
                          title: "Sigara Detayı",
                          accentColor: cyanColor,
                          icon: Icons.smoke_free_rounded,
                          dailyValue: dailyCigarettes,
                          unitSymbol: "Adet",
                          totalValue: cigarettesNotSmoked.toDouble(),
                        ),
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
                                    Text(
                                      "İÇİLMEYEN",
                                      style: GoogleFonts.plusJakartaSans(
                                        color: cyanColor,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 9,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: _AnimatedGlowValue(
                                        text: "${formatTurkishNumber(cigarettesNotSmoked)} Adet",
                                        glowColor: cyanColor,
                                        style: GoogleFonts.jetBrainsMono(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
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
      loading: () => const ShimmerMetricsSkeleton(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

/// Compact Shimmer Skeleton Placeholder for Slender Metrics Row
class ShimmerMetricsSkeleton extends StatelessWidget {
  const ShimmerMetricsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: <Widget>[
          Expanded(child: ShimmerLoading(width: double.infinity, height: 32, borderRadius: 12)),
          SizedBox(width: 16),
          Expanded(child: ShimmerLoading(width: double.infinity, height: 32, borderRadius: 12)),
        ],
      ),
    );
  }
}

/// Subtle 100ms Ambient Background Flash & Radial Light Pulse Effect
class SparkFlashLightEffect extends StatefulWidget {
  final Color hueColor;
  final VoidCallback? onComplete;

  const SparkFlashLightEffect({
    super.key,
    required this.hueColor,
    this.onComplete,
  });

  @override
  State<SparkFlashLightEffect> createState() => _SparkFlashLightEffectState();
}

class _SparkFlashLightEffectState extends State<SparkFlashLightEffect>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );

    _opacityAnimation = Tween<double>(begin: 0.6, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward().then((_) {
      widget.onComplete?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _opacityAnimation,
        builder: (BuildContext context, Widget? child) {
          if (_opacityAnimation.value <= 0) return const SizedBox.shrink();
          return Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: 0.85,
                colors: <Color>[
                  widget.hueColor.withValues(alpha: _opacityAnimation.value * 0.45),
                  widget.hueColor.withValues(alpha: _opacityAnimation.value * 0.10),
                  Colors.transparent,
                ],
                stops: const <double>[0.0, 0.5, 1.0],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 3. Yaklaşan Sağlık Hedefi İlerleme Kartı
class NextMilestoneCard extends ConsumerWidget {
  const NextMilestoneCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(quitStatsProvider).value;
    final allMilestones = milestones;

    HealthMilestone? nextMilestone;
    double progress = 1.0;

    if (stats != null) {
      for (final m in allMilestones) {
        if (stats.duration < m.duration) {
          nextMilestone = m;
          progress = (stats.duration.inSeconds / m.duration.inSeconds).clamp(0.0, 1.0);
          break;
        }
      }
    }

    if (nextMilestone == null) {
      nextMilestone = allMilestones.last;
      progress = 1.0;
    }

    final backgroundScope = DynamicBackgroundScope.of(context);
    final Color bgColor = backgroundScope?.primaryColor ?? Colors.black;
    final Color textColor = getAdaptiveTextColor(bgColor);
    final Color glassFill = getAdaptiveGlassColor(bgColor);
    final bool isLight = bgColor.computeLuminance() > 0.5;
    const Color activeColor = Color(0xFF00E5FF);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: glassFill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isLight ? Colors.black.withOpacity(0.12) : Colors.white.withOpacity(0.18),
              width: 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: activeColor.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(nextMilestone.icon, color: activeColor, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "YAKLAŞAN BİYOLOJİK HEDEF",
                          style: GoogleFonts.plusJakartaSans(
                            color: activeColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 10,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          nextMilestone.title,
                          style: GoogleFonts.plusJakartaSans(
                            color: textColor,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    "%${(progress * 100).toInt()}",
                    style: GoogleFonts.plusJakartaSans(
                      color: activeColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: Colors.white12,
                  valueColor: const AlwaysStoppedAnimation<Color>(activeColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 4. Hayal Sandığı (Dream Chest) Wallpaper-Embedded Frameless Widget
class DreamChestPreviewCard extends ConsumerWidget {
  const DreamChestPreviewCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(quitStatsProvider).value;
    final double moneySaved = stats?.savedMoney ?? 0.0;

    const String goalName = "Kablosuz Kulaklık";
    const double goalCost = 1500.0;
    final double progress = (moneySaved / goalCost).clamp(0.0, 1.0);
    const Color amberColor = Colors.amberAccent;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.inventory_2_rounded,
                color: amberColor,
                size: 18,
                shadows: <Shadow>[
                  Shadow(color: Colors.black87, blurRadius: 8),
                ],
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "HAYAL SANDIĞI • $goalName",
                  style: GoogleFonts.plusJakartaSans(
                    color: amberColor,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                    letterSpacing: 1.2,
                    shadows: const <Shadow>[
                      Shadow(blurRadius: 8),
                    ],
                  ),
                ),
              ),
              Text(
                "%${(progress * 100).toInt()}",
                style: GoogleFonts.jetBrainsMono(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  shadows: const <Shadow>[
                    Shadow(blurRadius: 8),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(amberColor),
            ),
          ),
        ],
      ),
    );
  }
}

/// 5. Hızlı Rahatlama & Nefes Egzersizi Kısayolu Kartı
class QuickReliefCard extends ConsumerWidget {
  const QuickReliefCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backgroundScope = DynamicBackgroundScope.of(context);
    final Color bgColor = backgroundScope?.primaryColor ?? Colors.black;
    final Color textColor = getAdaptiveTextColor(bgColor);
    final Color glassFill = getAdaptiveGlassColor(bgColor);
    final bool isLight = bgColor.computeLuminance() > 0.5;
    const Color reliefColor = Color(0xFF69F0AE);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: glassFill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isLight ? Colors.black.withOpacity(0.12) : Colors.white.withOpacity(0.18),
              width: 0.8,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: reliefColor.withOpacity(0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.air_rounded, color: reliefColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "İSTEK BASTIRMA",
                      style: GoogleFonts.plusJakartaSans(
                        color: reliefColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 10,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "1 Dakikalık Derin Nefes",
                      style: GoogleFonts.plusJakartaSans(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  ref.read(breathingProvider.notifier).startExercise();
                },
                icon: const Icon(Icons.play_arrow_rounded, size: 18, color: Colors.black),
                label: Text(
                  "Başlat",
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    color: Colors.black,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: reliefColor,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Frameless Tactile Mood Button (Embedded in Wallpaper with Dynamic Radial Aura & Haptic Feedback)
class Tactile3DMoodButton extends StatefulWidget {
  final String emoji;
  final Color accentColor;
  final bool isSelected;
  final VoidCallback onTap;

  const Tactile3DMoodButton({
    super.key,
    required this.emoji,
    required this.accentColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<Tactile3DMoodButton> createState() => _Tactile3DMoodButtonState();
}

class _Tactile3DMoodButtonState extends State<Tactile3DMoodButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _springController;

  static const SpringDescription _springDescription = SpringDescription(
    mass: 1.0,
    stiffness: 300.0,
    damping: 18.0,
  );

  @override
  void initState() {
    super.initState();
    _springController = AnimationController.unbounded(vsync: this);
  }

  @override
  void dispose() {
    _springController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    HapticFeedback.heavyImpact();
    final simulation = SpringSimulation(_springDescription, _springController.value, 1.0, 0.0);
    _springController.animateWith(simulation);
  }

  void _handleTapUp(TapUpDetails details) {
    _releaseSpring();
    widget.onTap();
  }

  void _handleTapCancel() {
    _releaseSpring();
  }

  void _releaseSpring() {
    HapticFeedback.selectionClick();
    final simulation = SpringSimulation(_springDescription, _springController.value, 0.0, -12.0);
    _springController.animateWith(simulation);
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _springController,
        builder: (BuildContext context, Widget? child) {
          final double pressValue = _springController.value.clamp(0.0, 1.0);
          final double scale = (widget.isSelected ? 1.25 : 1.0) - (pressValue * 0.12);

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: _handleTapDown,
            onTapUp: _handleTapUp,
            onTapCancel: _handleTapCancel,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Transform.scale(
                    scale: scale,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        // Frameless Radial Glow Aura behind active Emoji
                        if (widget.isSelected)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: widget.accentColor.withValues(alpha: 0.60),
                                  blurRadius: 22,
                                  spreadRadius: 6,
                                ),
                                BoxShadow(
                                  color: widget.accentColor.withValues(alpha: 0.30),
                                  blurRadius: 36,
                                  spreadRadius: 10,
                                ),
                              ],
                            ),
                          ),

                        // Emoji Text embedded directly into the Wallpaper (No Frame/Container Box)
                        AnimatedOpacity(
                          duration: const Duration(milliseconds: 250),
                          opacity: widget.isSelected ? 1.0 : 0.65,
                          child: Text(
                            widget.emoji,
                            style: TextStyle(
                              fontSize: 32,
                              fontFamilyFallback: const <String>[
                                'Noto Color Emoji',
                                'Apple Color Emoji',
                                'Segoe UI Emoji',
                                'NotoColorEmoji',
                                'sans-serif',
                              ],
                              shadows: widget.isSelected
                                  ? <Shadow>[
                                      Shadow(
                                        color: widget.accentColor,
                                        blurRadius: 16,
                                      ),
                                      Shadow(
                                        color: widget.accentColor.withValues(alpha: 0.80),
                                        blurRadius: 28,
                                      ),
                                      const Shadow(
                                        color: Colors.black87,
                                        blurRadius: 8,
                                        offset: Offset(0, 2),
                                      ),
                                    ]
                                  : const <Shadow>[
                                      Shadow(
                                        color: Colors.black87,
                                        blurRadius: 10,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Sleek Active Dot Indicator (Frameless & Floating)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    width: widget.isSelected ? 16 : 0,
                    height: widget.isSelected ? 3 : 0,
                    decoration: BoxDecoration(
                      color: widget.accentColor,
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: widget.isSelected
                          ? <BoxShadow>[
                              BoxShadow(
                                color: widget.accentColor.withValues(alpha: 0.8),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ]
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 6. Günlük İrade & Mod Takibi Frameless Pure Emoji & Text Status Widget
class WillpowerTrackerCard extends ConsumerStatefulWidget {
  const WillpowerTrackerCard({super.key});

  @override
  ConsumerState<WillpowerTrackerCard> createState() => _WillpowerTrackerCardState();
}

class _WillpowerTrackerCardState extends ConsumerState<WillpowerTrackerCard>
    with SingleTickerProviderStateMixin {
  int _selectedMood = 0;
  // ignore: unused_field
  int? _animatingIndex;
  DateTime _lastTapTime = DateTime.fromMillisecondsSinceEpoch(0);
  bool _showAmbientFlash = false;
  Color _flashColor = const Color(0xFF69F0AE);
  bool _showCascadeFireworks = false;
  Color _fireworksColor = const Color(0xFF69F0AE);

  static const List<Map<String, dynamic>> _moods = <Map<String, dynamic>>[
    {"label": "Güçlü", "emoji": "😎", "color": Color(0xFF69F0AE), "level": 4},
    {"label": "Kararlı", "emoji": "😤", "color": Color(0xFF00E5FF), "level": 3},
    {"label": "Zor", "emoji": "😓", "color": Colors.orangeAccent, "level": 2},
    {"label": "Zayıf", "emoji": "🥺", "color": Color(0xFFFF5252), "level": 1},
  ];

  void _handleMoodTap(int index) {
    final DateTime now = DateTime.now();
    if (now.difference(_lastTapTime).inMilliseconds < 300) return;
    _lastTapTime = now;

    final mood = _moods[index];
    final String label = mood["label"] as String;
    final String emoji = mood["emoji"] as String;
    final int level = mood["level"] as int;
    final Color moodColor = mood["color"] as Color;

    // Differentiated Haptic Emotion Scale Calibration
    if (label == "Güçlü") {
      HapticFeedback.heavyImpact();
    } else if (label == "Kararlı") {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }

    setState(() {
      _selectedMood = index;
      _animatingIndex = index;
      _showAmbientFlash = true;
      _flashColor = moodColor;
    });

    // Record mood in Willpower Streak Engine
    ref.read(willpowerStreakProvider.notifier).recordMood(label, emoji, level);

    final WillpowerStreakData currentStreak = ref.read(willpowerStreakProvider);
    if ((label == "Güçlü" || label == "Kararlı") && currentStreak.streakDays >= 5) {
      setState(() {
        _showCascadeFireworks = true;
        _fireworksColor = label == "Güçlü" ? const Color(0xFF69F0AE) : const Color(0xFF00E5FF);
      });
    }

    // Adaptive Quiet Hours Engine: Suppress upcoming reminder for active slot
    NotificationService.suppressUpcomingMoodReminderForSlot(now);

    if (label == "Zayıf") {
      ref.read(breathingProvider.notifier).startExercise();
    }

    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) {
        setState(() => _animatingIndex = null);
      }
    });
  }

  Widget _buildFramelessStreakStrip(int cleanDays, WillpowerScoreData willpowerData, WillpowerStreakData streakData) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            // 1. Temiz Seri (Borderless & Minimalist)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: Color(0xFFFF6D00),
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  "$cleanDays Gün Temiz Seri",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    shadows: const <Shadow>[
                      Shadow(
                        color: Colors.black87,
                        blurRadius: 10,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(width: 8),

            // Divider dot
            Container(
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                color: Colors.white38,
                shape: BoxShape.circle,
              ),
            ),

            const SizedBox(width: 8),

            // 2. Resilience Tier / Efsanevi Mimar (Borderless & Minimalist)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.workspace_premium_rounded,
                  color: Color(0xFFFFD700),
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  "${willpowerData.willpowerScore} P • ${willpowerData.resilienceTier}",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    shadows: const <Shadow>[
                      Shadow(
                        color: Colors.black87,
                        blurRadius: 10,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color activeMoodColor = _moods[_selectedMood]["color"] as Color;
    final WillpowerStreakData streakData = ref.watch(willpowerStreakProvider);
    final QuitStats? stats = ref.watch(quitStatsProvider).value;
    final WillpowerScoreData willpowerData = ref.watch(willpowerScoreProvider);

    final int cleanDays = stats?.duration.inDays ?? 0;

    return Stack(
      alignment: Alignment.topCenter,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Dynamic Mood Selection Text Glow Shift (duration: 300ms, curve: Curves.easeInOut)
              TweenAnimationBuilder<Color?>(
                tween: ColorTween(
                  begin: activeMoodColor,
                  end: activeMoodColor,
                ),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                builder: (BuildContext context, Color? animatedColor, Widget? child) {
                  final Color glowColor = animatedColor ?? const Color(0xFF69F0AE);
                  return Text(
                    "Bugün nasıl hissediyorsun kendini?",
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: 0.5,
                      shadows: <Shadow>[
                        Shadow(
                          color: glowColor.withValues(alpha: 0.85),
                          blurRadius: 12,
                        ),
                        Shadow(
                          color: glowColor.withValues(alpha: 0.40),
                          blurRadius: 24,
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 12),

              // 3D Tactile Emoji Buttons (Strictly Pure Emoji, No Descriptive Text Labels)
              Row(
                children: List.generate(_moods.length, (int index) {
                  final mood = _moods[index];
                  final bool isSelected = index == _selectedMood;
                  final Color moodColor = mood["color"] as Color;

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: index < _moods.length - 1 ? 8.0 : 0.0,
                      ),
                      child: Tactile3DMoodButton(
                        emoji: mood["emoji"] as String,
                        accentColor: moodColor,
                        isSelected: isSelected,
                        onTap: () => _handleMoodTap(index),
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 14),

              // Relocated Frameless "Temiz Seri" and "Efsanevi Mimar" Status Bar
              _buildFramelessStreakStrip(cleanDays, willpowerData, streakData),
            ],
          ),
        ),

        // Subtle 100ms Ambient Background Flash / Radial Light Pulse
        if (_showAmbientFlash)
          Positioned.fill(
            child: SparkFlashLightEffect(
              hueColor: _flashColor,
              onComplete: () {
                if (mounted) {
                  setState(() => _showAmbientFlash = false);
                }
              },
            ),
          ),

        // Multi-Burst Cascade Fireworks (Exclusively Triggered on 5+ Day Willpower Streaks)
        if (_showCascadeFireworks)
          Positioned.fill(
            child: CascadeFireworksOverlay(
              primaryColor: _fireworksColor,
              onComplete: () {
                if (mounted) {
                  setState(() => _showCascadeFireworks = false);
                }
              },
            ),
          ),
      ],
    );
  }
}

