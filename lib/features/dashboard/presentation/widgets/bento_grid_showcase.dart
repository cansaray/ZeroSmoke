import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../domain/analytics_calculation_engine.dart';
import 'metric_info_dialog.dart';

/// Geçmiş Bilanço 3D Flip Card (Tütüne Harcanan Net Tutar vs. Yatırım Fırsat Maliyeti)
class BentoGridShowcase extends ConsumerStatefulWidget {
  final AnalyticsData analyticsData;

  const BentoGridShowcase({
    super.key,
    required this.analyticsData,
  });

  @override
  ConsumerState<BentoGridShowcase> createState() => _BentoGridShowcaseState();
}

class _BentoGridShowcaseState extends ConsumerState<BentoGridShowcase>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flipController;
  bool _showFront = true;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    HapticFeedback.mediumImpact();
    if (_showFront) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
    setState(() {
      _showFront = !_showFront;
    });
  }

  String _formatLira(double amount) {
    final NumberFormat formatter = NumberFormat.currency(
      symbol: '',
      decimalDigits: 0,
      locale: 'tr_TR',
    );
    return "${formatter.format(amount).trim()} ₺";
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleFlip,
      child: AnimatedBuilder(
        animation: _flipController,
        builder: (BuildContext context, Widget? child) {
          final double angle = _flipController.value * math.pi;
          final bool isBack = _flipController.value >= 0.5;

          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001) // 3D Perspective
              ..rotateY(angle),
            alignment: Alignment.center,
            child: isBack
                ? Transform(
                    transform: Matrix4.identity()..rotateY(math.pi),
                    alignment: Alignment.center,
                    child: _buildBackFace(context),
                  )
                : _buildFrontFace(context),
          );
        },
      ),
    );
  }

  Widget _buildFrontFace(BuildContext context) {
    const Color accentColor = Color(0xFF38BDF8);
    const Color warningColor = Color(0xFFF59E0B);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Header
              Text(
                "Geçmiş Bilanço",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 14),

              // Net Historical Expenditure Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accentColor.withValues(alpha: 0.15),
                      ),
                      child: const Icon(
                        Icons.history_toggle_off_rounded,
                        size: 20,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            "GEÇMİŞTE TÜTÜNE HARCANAN NET PARANIZ",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: accentColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.analyticsData.formattedHistoricalExpenditure.isEmpty
                                ? "474.500 ₺"
                                : widget.analyticsData.formattedHistoricalExpenditure,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: -0.5,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Side-by-Side Comparison Box (Harcanan vs Fırsat Maliyeti)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.03),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            "Harcanan Tutar",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Colors.white54,
                            ),
                          ),
                          const SizedBox(height: 3),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              widget.analyticsData.formattedHistoricalExpenditure,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      height: 26,
                      width: 1,
                      color: Colors.white10,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.trending_up_rounded,
                                size: 12,
                                color: warningColor,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                "Fırsat Maliyeti",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: warningColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              widget.analyticsData.formattedOpportunityCost,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: warningColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Bottom Banner Button ("Kayıp Kaynak Detayları 🔄")
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.3),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Icon(
                      Icons.flip_rounded,
                      size: 14,
                      color: accentColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Kayıp Kaynak Detayları 🔄",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackFace(BuildContext context) {
    const Color accentColor = Color(0xFF38BDF8);
    const Color warningColor = Color(0xFFF59E0B);
    final double historicalLoss = widget.analyticsData.historicalExpenditure;
    final double opportunityCost = widget.analyticsData.opportunityCost;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Header
              Text(
                "Geçmiş Kayıp Detayı & Fırsat Maliyeti",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),

              // Lost Resource Equivalents Row (What that money could have bought)
              Row(
                children: <Widget>[
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                          width: 0.8,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.directions_car_rounded,
                                size: 14,
                                color: accentColor,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  "Araç Peşinatı",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatLira(historicalLoss),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: warningColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: warningColor.withValues(alpha: 0.3),
                          width: 0.8,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.trending_up_rounded,
                                size: 14,
                                color: warningColor,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  "Bileşik Getiri",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: warningColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatLira(opportunityCost),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: warningColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Info note
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.03),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "💡 Tütüne verilen düz paranın yanı sıra, bu tutarın Altın/Borsa gibi birikim araçlarında %12 yıllık reel getiri ile değerlendirilmiş olması durumundaki Fırsat Maliyeti hesaplanmıştır.",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 9.5,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                    color: Colors.white60,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Bottom Flip Banner Button ("Geçmiş Bilanço Görünümü 🔄")
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.3),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Icon(
                      Icons.flip_rounded,
                      size: 14,
                      color: accentColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Geçmiş Bilanço Görünümü 🔄",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SavingsMilestone {
  final String label;
  final double days;

  const _SavingsMilestone(this.label, this.days);
}

class _RewardOption {
  final String title;
  final String category;
  final double price;
  final IconData icon;

  const _RewardOption({
    required this.title,
    required this.category,
    required this.price,
    required this.icon,
  });
}

/// Planned Savings 3D Flip Card (Planlanan Tasarruf Timeline & Satın Alma Önerileri)
class FutureSavingsForecastCard extends ConsumerStatefulWidget {
  final AnalyticsData analyticsData;

  const FutureSavingsForecastCard({
    super.key,
    required this.analyticsData,
  });

  @override
  ConsumerState<FutureSavingsForecastCard> createState() =>
      _FutureSavingsForecastCardState();
}

class _FutureSavingsForecastCardState
    extends ConsumerState<FutureSavingsForecastCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flipController;
  Timer? _tickerTimer;
  bool _showFront = true;

  final List<_RewardOption> _customRewards = <_RewardOption>[];

  static const List<_SavingsMilestone> _milestones = <_SavingsMilestone>[
    _SavingsMilestone("1 Hafta", 7.0),
    _SavingsMilestone("1 Ay", 30.0),
    _SavingsMilestone("3 Ay", 90.0),
    _SavingsMilestone("6 Ay", 180.0),
    _SavingsMilestone("1 Yıl", 365.0),
    _SavingsMilestone("2 Yıl", 730.0),
    _SavingsMilestone("3 Yıl", 1095.0),
    _SavingsMilestone("4 Yıl", 1460.0),
    _SavingsMilestone("5 Yıl", 1825.0),
    _SavingsMilestone("8 Yıl", 2920.0),
    _SavingsMilestone("10 Yıl", 3650.0),
    _SavingsMilestone("15 Yıl", 5475.0),
  ];

  static const List<_RewardOption> _defaultRewards = <_RewardOption>[
    _RewardOption(
      title: "Kahve & Tatlı",
      category: "Günün Keyfi",
      price: 250,
      icon: Icons.local_cafe_rounded,
    ),
    _RewardOption(
      title: "Sinema Bilet & Mısır",
      category: "Eğlence",
      price: 500,
      icon: Icons.local_activity_rounded,
    ),
    _RewardOption(
      title: "Kablosuz Kulaklık",
      category: "Teknoloji",
      price: 1500,
      icon: Icons.headset_rounded,
    ),
    _RewardOption(
      title: "Spor Ayakkabı",
      category: "Sağlık & Spor",
      price: 3500,
      icon: Icons.directions_run_rounded,
    ),
    _RewardOption(
      title: "Akıllı Saat",
      category: "Yaşam",
      price: 7500,
      icon: Icons.watch_rounded,
    ),
    _RewardOption(
      title: "Hafta Sonu Tatili",
      category: "Kaçamak",
      price: 15000,
      icon: Icons.flight_takeoff_rounded,
    ),
    _RewardOption(
      title: "Yeni Akıllı Telefon",
      category: "Teknoloji",
      price: 35000,
      icon: Icons.phone_iphone_rounded,
    ),
    _RewardOption(
      title: "Scooter / Motor",
      category: "Ulaşım",
      price: 80000,
      icon: Icons.two_wheeler_rounded,
    ),
    _RewardOption(
      title: "Araç Peşinatı",
      category: "Büyük Hayal",
      price: 200000,
      icon: Icons.directions_car_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _tickerTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (mounted && !_showFront) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tickerTimer?.cancel();
    _flipController.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    HapticFeedback.mediumImpact();
    if (_showFront) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
    setState(() {
      _showFront = !_showFront;
    });
  }

  String _formatLira(double amount) {
    final NumberFormat formatter = NumberFormat.currency(
      symbol: '',
      decimalDigits: 0,
      locale: 'tr_TR',
    );
    return "${formatter.format(amount).trim()} ₺";
  }

  String _formatLiraWithCents(double amount) {
    final NumberFormat formatter = NumberFormat.currency(
      symbol: '',
      decimalDigits: 2,
      locale: 'tr_TR',
    );
    return "${formatter.format(amount).trim()} ₺";
  }

  void _showAddCustomGoalDialog(BuildContext context) {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController amountController = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: ClipRRect(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F1115).withValues(alpha: 0.95),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(24)),
                  border: Border(
                    top: BorderSide(
                      color: const Color(0xFF38BDF8).withValues(alpha: 0.4),
                      width: 1.5,
                    ),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Row(
                        children: <Widget>[
                          const Icon(
                            Icons.stars_rounded,
                            color: Color(0xFF38BDF8),
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            "Özel Birikim Hedefi Ekle",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Sigarayı bırakarak biriktirdiğiniz para ile satın almak istediğiniz hayalinizi ekleyin.",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.white60,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: titleController,
                        style: GoogleFonts.plusJakartaSans(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: "Hedef Adı (ör. PlayStation 5)",
                          labelStyle: GoogleFonts.plusJakartaSans(
                              color: Colors.white60),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.06),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        style: GoogleFonts.plusJakartaSans(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: "Hedef Tutarı (₺)",
                          labelStyle: GoogleFonts.plusJakartaSans(
                              color: Colors.white60),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.06),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF38BDF8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () {
                            final String title = titleController.text.trim();
                            final double? amount =
                                double.tryParse(amountController.text.trim());
                            if (title.isNotEmpty &&
                                amount != null &&
                                amount > 0) {
                              HapticFeedback.mediumImpact();
                              setState(() {
                                _customRewards.add(
                                  _RewardOption(
                                    title: title,
                                    category: "Kişisel Hayal",
                                    price: amount,
                                    icon: Icons.stars_rounded,
                                  ),
                                );
                              });
                              Navigator.of(sheetContext).pop();
                            }
                          },
                          child: Text(
                            "Hedefi Kaydet ✨",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0F1115),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showRewardCelebrationDialog(
      BuildContext context, _RewardOption reward, bool isCanAfford, double needed) {
    HapticFeedback.mediumImpact();
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F1115).withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isCanAfford
                        ? const Color(0xFF10B981).withValues(alpha: 0.5)
                        : const Color(0xFF38BDF8).withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isCanAfford
                            ? const Color(0xFF10B981).withValues(alpha: 0.2)
                            : const Color(0xFF38BDF8).withValues(alpha: 0.2),
                      ),
                      child: Icon(
                        isCanAfford ? Icons.emoji_events_rounded : reward.icon,
                        size: 36,
                        color: isCanAfford
                            ? const Color(0xFF10B981)
                            : const Color(0xFF38BDF8),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isCanAfford ? "TEBRİKLER! 🎉" : "HEDEFE ÇOK YAKIN! 💪",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: isCanAfford
                            ? const Color(0xFF10B981)
                            : const Color(0xFF38BDF8),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      isCanAfford
                          ? "Sigarayı bırakarak biriktirdiğiniz para ile '${reward.title}' (${_formatLira(reward.price)}) almayı hak ettiniz!\n\nKendinizi ödüllendirmeniz, dumansız yaşam motivasyonunuzu zirveye taşıyacak!"
                          : "'${reward.title}' hedefine ulaşmanıza sadece ${_formatLira(needed)} kaldı!\n\nKararlılığınızı sürdürün, çok yakında bu ödülü kazanacaksınız!",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isCanAfford
                              ? const Color(0xFF10B981)
                              : const Color(0xFF38BDF8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: Text(
                          isCanAfford ? "Kendimi Ödüllendirdim! 🥳" : "Devam Et 🔥",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF0F1115),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleFlip,
      child: AnimatedBuilder(
        animation: _flipController,
        builder: (BuildContext context, Widget? child) {
          final double angle = _flipController.value * math.pi;
          final bool isBack = _flipController.value >= 0.5;

          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001) // 3D Perspective
              ..rotateY(angle),
            alignment: Alignment.center,
            child: isBack
                ? Transform(
                    transform: Matrix4.identity()..rotateY(math.pi),
                    alignment: Alignment.center,
                    child: _buildBackFace(context),
                  )
                : _buildFrontFace(context),
          );
        },
      ),
    );
  }

  double _calculateSavingsForDays(double targetDays) {
    final double dailyCost = widget.analyticsData.dailyCost;
    final double moneySavedSoFar = widget.analyticsData.moneySaved;
    final double elapsedDays =
        widget.analyticsData.elapsedTime.inMilliseconds / (1000.0 * 86400.0);

    if (elapsedDays <= 0 || targetDays <= 0) {
      return targetDays * dailyCost;
    }
    if (targetDays <= elapsedDays) {
      return moneySavedSoFar * (targetDays / elapsedDays);
    } else {
      final double remainingDays = targetDays - elapsedDays;
      return moneySavedSoFar + (remainingDays * dailyCost);
    }
  }

  Widget _buildFrontFace(BuildContext context) {
    const Color accentColor = Color(0xFF38BDF8);
    final double elapsedDays =
        widget.analyticsData.elapsedTime.inMilliseconds / (1000.0 * 86400.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Header Row: Full Length Title
              Text(
                "Planlanan Tasarruf",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 18),

              // Horizontally Scrollable Timeline in a Stack with Right Edge Gradient Cue
              Stack(
                children: <Widget>[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding:
                        const EdgeInsets.only(left: 2, right: 26, top: 2, bottom: 2),
                    child: Row(
                      children: List.generate(_milestones.length, (int index) {
                        final _SavingsMilestone milestone = _milestones[index];
                        final double savingsAmount =
                            _calculateSavingsForDays(milestone.days);
                        final String amountStr = _formatLira(savingsAmount);

                        final bool isCompleted = elapsedDays >= milestone.days;
                        final double progress =
                            (elapsedDays / milestone.days).clamp(0.0, 1.0);

                        final bool hasNext = index < _milestones.length - 1;
                        final bool nextIsCompleted =
                            hasNext && (elapsedDays >= _milestones[index + 1].days);

                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            // Milestone Item
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                // Circular Node Indicator
                                SizedBox(
                                  width: 50,
                                  height: 50,
                                  child: isCompleted
                                      ? Container(
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: const Color(0xFF10B981)
                                                .withValues(alpha: 0.18),
                                            border: Border.all(
                                              color: const Color(0xFF10B981),
                                              width: 2.2,
                                            ),
                                            boxShadow: <BoxShadow>[
                                              BoxShadow(
                                                color: const Color(0xFF10B981)
                                                    .withValues(alpha: 0.35),
                                                blurRadius: 10,
                                                spreadRadius: 1,
                                              ),
                                            ],
                                          ),
                                          child: Center(
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: <Widget>[
                                                const Icon(
                                                  Icons.check_circle_rounded,
                                                  size: 14,
                                                  color: Color(0xFF10B981),
                                                ),
                                                const SizedBox(height: 1),
                                                Text(
                                                  milestone.label,
                                                  textAlign: TextAlign.center,
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                    fontSize: 8.5,
                                                    fontWeight: FontWeight.w900,
                                                    color: const Color(0xFF10B981),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        )
                                      : Stack(
                                          alignment: Alignment.center,
                                          children: <Widget>[
                                            SizedBox(
                                              width: 50,
                                              height: 50,
                                              child: CircularProgressIndicator(
                                                value: progress,
                                                strokeWidth: 3.2,
                                                strokeCap: StrokeCap.round,
                                                backgroundColor: Colors.white
                                                    .withValues(alpha: 0.08),
                                                valueColor:
                                                    const AlwaysStoppedAnimation<
                                                        Color>(
                                                  Color(0xFF38BDF8),
                                                ),
                                              ),
                                            ),
                                            Center(
                                              child: Text(
                                                milestone.label,
                                                textAlign: TextAlign.center,
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: const Color(0xFF38BDF8),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                ),

                                const SizedBox(height: 8),

                                // Formatted Savings Amount
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isCompleted
                                        ? const Color(0xFF10B981)
                                            .withValues(alpha: 0.12)
                                        : Colors.white.withValues(alpha: 0.04),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isCompleted
                                          ? const Color(0xFF10B981)
                                              .withValues(alpha: 0.3)
                                          : Colors.white.withValues(alpha: 0.08),
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Text(
                                    amountStr,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      color: isCompleted
                                          ? const Color(0xFF10B981)
                                          : Colors.white,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // Connecting Line
                            if (hasNext)
                              Container(
                                width: 22,
                                height: 3,
                                margin: const EdgeInsets.only(bottom: 30),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(2),
                                  color: isCompleted && nextIsCompleted
                                      ? const Color(0xFF10B981)
                                      : isCompleted
                                          ? const Color(0xFF38BDF8)
                                              .withValues(alpha: 0.5)
                                          : Colors.white.withValues(alpha: 0.12),
                                ),
                              ),
                          ],
                        );
                      }),
                    ),
                  ),

                  // Right Edge Scroll Cue Gradient & Chevron Icon
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 24,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: <Color>[
                            Colors.transparent,
                            const Color(0xFF0F1115).withValues(alpha: 0.75),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: accentColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Bottom Banner Button ("Öneri & Analiz")
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.3),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Icon(
                      Icons.flip_rounded,
                      size: 14,
                      color: accentColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Öneri & Analiz",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackFace(BuildContext context) {
    const Color accentColor = Color(0xFF38BDF8);
    const Color successColor = Color(0xFF10B981);

    final double dailyCost = widget.analyticsData.dailyCost;
    final double elapsedDays =
        widget.analyticsData.elapsedTime.inMilliseconds / (1000.0 * 86400.0);
    final double earnedSavings = dailyCost * elapsedDays;

    final List<_RewardOption> combinedRewards = <_RewardOption>[
      ..._defaultRewards,
      ..._customRewards,
    ];

    final List<_RewardOption> unlocked = combinedRewards
        .where((_RewardOption r) => earnedSavings >= r.price)
        .toList();
    final List<_RewardOption> upcoming = combinedRewards
        .where((_RewardOption r) => earnedSavings < r.price)
        .toList();

    final List<_RewardOption> displayRewards = <_RewardOption>[];
    if (unlocked.isNotEmpty) {
      displayRewards.add(unlocked.last);
    }
    displayRewards.addAll(upcoming.take(unlocked.isNotEmpty ? 2 : 3));

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Back Clean Header
              Text(
                "Hakedilen Birikim & Öneriler",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),

              // Suggestion 3: Real-Time Live Micro-Ticker Highlight Banner
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: successColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: successColor.withValues(alpha: 0.35),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: successColor.withValues(alpha: 0.2),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        size: 16,
                        color: successColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Text(
                                "CANLI BİRİKİM KAZANCI",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                  color: successColor,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: successColor,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            _formatLiraWithCents(earnedSavings),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: -0.5,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Suggestion 1 & 2: Horizontally Scrollable Rewards + "Özel Hedef Ekle" Card in a Stack
              Stack(
                children: <Widget>[
                  SizedBox(
                    height: 66,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(right: 24),
                      itemCount: displayRewards.length + 1,
                      separatorBuilder: (BuildContext context, int index) =>
                          const SizedBox(width: 8),
                      itemBuilder: (BuildContext context, int index) {
                        // Add Custom Goal Button Card at the end of the list
                        if (index == displayRewards.length) {
                          return InkWell(
                            onTap: () => _showAddCustomGoalDialog(context),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 130,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: accentColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: accentColor.withValues(alpha: 0.3),
                                  width: 0.8,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  const Icon(
                                    Icons.add_circle_outline_rounded,
                                    size: 18,
                                    color: accentColor,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "+ Özel Hedef Ekle",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: accentColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        final _RewardOption reward = displayRewards[index];
                        final bool isCanAfford = earnedSavings >= reward.price;
                        final double progress =
                            (earnedSavings / reward.price).clamp(0.0, 1.0);
                        final double needed =
                            (reward.price - earnedSavings).clamp(0.0, double.infinity);

                        return InkWell(
                          onTap: () => _showRewardCelebrationDialog(
                            context,
                            reward,
                            isCanAfford,
                            needed,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 170,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isCanAfford
                                  ? successColor.withValues(alpha: 0.12)
                                  : Colors.white.withValues(alpha: 0.04),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isCanAfford
                                    ? successColor.withValues(alpha: 0.4)
                                    : Colors.white.withValues(alpha: 0.1),
                                width: 0.8,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Icon(
                                      reward.icon,
                                      size: 14,
                                      color:
                                          isCanAfford ? successColor : accentColor,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        reward.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Text(
                                      _formatLira(reward.price),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                        color: isCanAfford
                                            ? successColor
                                            : Colors.white70,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 5, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isCanAfford
                                            ? successColor.withValues(alpha: 0.2)
                                            : accentColor.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        isCanAfford
                                            ? "ALABİLİRSİN ✅"
                                            : "%${(progress * 100).toInt()}",
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 8.5,
                                          fontWeight: FontWeight.w800,
                                          color: isCanAfford
                                              ? successColor
                                              : accentColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Right Edge Scroll Cue Gradient & Chevron Icon
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 24,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: <Color>[
                            Colors.transparent,
                            const Color(0xFF0F1115).withValues(alpha: 0.75),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: accentColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Bottom Flip Banner Button to Return to Timeline
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.3),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Icon(
                      Icons.flip_rounded,
                      size: 14,
                      color: accentColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Tasarruf Zaman Çizelgesi",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "The Heavy Cost of the Past" Comparison Badge
class HeavyCostOfPastBadge extends ConsumerWidget {
  final AnalyticsData analyticsData;

  const HeavyCostOfPastBadge({
    super.key,
    required this.analyticsData,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const Color accentColor = Color(0xFF38BDF8);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: InkWell(
          onTap: () {
            showMetricInfoDialog(
              context,
              title: "GELECEĞE DÖNÜŞEN BİRİKİM",
              badgeText: "Finansal Özgürleşme",
              description:
                  "Geçmişte sigaraya aktarılan kaynaklar artık durduruldu. Bundan sonra kazanılan her kuruş doğrudan kişisel hedeflerinize ve geleceğinize yatırılmaktadır.",
              icon: Icons.stars_rounded,
              accentColor: accentColor,
              keyTakeaways: [
                {
                  "label": "Geçmiş Harcama",
                  "value": analyticsData.formattedHistoricalExpenditure
                },
                {
                  "label": "Yatırım Potansiyeli",
                  "value": analyticsData.formattedOpportunityCost
                },
              ],
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
                width: 0.8,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accentColor.withValues(alpha: 0.15),
                  ),
                  child: const Icon(
                    Icons.stars_rounded,
                    size: 18,
                    color: accentColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        height: 1.4,
                        color: Colors.white70,
                      ),
                      children: <TextSpan>[
                        const TextSpan(
                          text: "Geçmişte tütüne yaklaşık ",
                        ),
                        TextSpan(
                          text: analyticsData.formattedHistoricalExpenditure,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontFeatures: <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                        const TextSpan(
                          text: " harcadınız. Artık bu para geleceğinize akıyor!",
                        ),
                      ],
                    ),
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
