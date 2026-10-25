import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/pdf_report_service.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import '../../domain/analytics_calculation_engine.dart';
import '../providers/analytics_provider.dart';
import '../providers/mood_history_provider.dart';
import '../providers/stats_provider.dart';
import '../providers/willpower_score_provider.dart';
import '../widgets/bento_grid_showcase.dart';
import '../widgets/mood_trend_chart.dart';
import '../widgets/metric_info_dialog.dart';
import '../widgets/extra_cards/cigarettes_not_smoked_card.dart';
import '../widgets/extra_cards/financial_savings_card.dart';

class AnalyticsDashboard extends ConsumerStatefulWidget {
  static const String routeName = '/analytics_dashboard';

  const AnalyticsDashboard({super.key});

  @override
  ConsumerState<AnalyticsDashboard> createState() => _AnalyticsDashboardState();
}

class _AnalyticsDashboardState extends ConsumerState<AnalyticsDashboard> {
  final bool _isExportingPdf = false;

  void _showPdfPreviewDialog(BuildContext context) {
    HapticFeedback.mediumImpact();
    final QuitStats? metrics = ref.read(quitStatsProvider).value;
    final WillpowerScoreData willpowerData = ref.read(willpowerScoreProvider);
    final List<MoodEntry> moodHistory = ref.read(moodHistoryProvider);

    if (metrics == null) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              height: MediaQuery.of(sheetContext).size.height * 0.88,
              decoration: BoxDecoration(
                color: const Color(0xFF0F1115).withOpacity(0.96),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border(
                  top: BorderSide(
                    color: const Color(0xFF38BDF8).withOpacity(0.4),
                    width: 1.5,
                  ),
                ),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF38BDF8).withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.picture_as_pdf_rounded,
                            color: Color(0xFF38BDF8),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          "PDF RAPOR ÖN İZLEME",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: Colors.white70),
                          onPressed: () => Navigator.pop(sheetContext),
                        ),
                      ],
                    ),
                  ),
                  const Divider(color: Colors.white12, height: 1),
                  Expanded(
                    child: PdfPreview(
                      build: (PdfPageFormat format) => PdfReportService.generatePdfBytes(
                        stats: metrics,
                        willpowerData: willpowerData,
                        moodEntries: moodHistory,
                      ),
                      allowPrinting: true,
                      allowSharing: true,
                      canChangeOrientation: false,
                      canChangePageFormat: false,
                      pdfFileName: 'Nefes+_Saglik_ve_Mod_Raporu.pdf',
                      loadingWidget: const Center(
                        child: CircularProgressIndicator(color: Color(0xFF38BDF8)),
                      ),
                      scrollViewDecoration: const BoxDecoration(
                        color: Color(0xFF0F1115),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _handlePdfExport() async {
    _showPdfPreviewDialog(context);
  }

  @override
  Widget build(BuildContext context) {
    const Color accentColor = Color(0xFF38BDF8);
    final AsyncValue<AnalyticsData> analyticsAsync = ref.watch(analyticsEngineProvider);
    final double bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        title: Text(
          "GELİŞMİŞ ANALİZ",
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w900,
            fontSize: 16,
            letterSpacing: 0.8,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          tooltip: "Geri Dön",
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.pop(context);
          },
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: InkWell(
                onTap: _isExportingPdf ? null : _handlePdfExport,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: accentColor.withOpacity(0.35),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _isExportingPdf
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: accentColor,
                              ),
                            )
                          : const Icon(
                              Icons.picture_as_pdf_rounded,
                              color: accentColor,
                              size: 16,
                            ),
                      const SizedBox(width: 4),
                      Text(
                        "PDF Raporu",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: accentColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // 0. Base obsidian background
          Container(
            color: const Color(0xFF0F1115),
          ),

          // 1. Positioned with RepaintBoundary for Ambient Glow Background
          Positioned(
            top: -60,
            right: -60,
            child: RepaintBoundary(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 120, sigmaY: 120),
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accentColor.withOpacity(0.12),
                  ),
                ),
              ),
            ),
          ),

          // 2. SingleChildScrollView combined with Column wrapped in Positioned.fill
          Positioned.fill(
            child: analyticsAsync.when(
              data: (AnalyticsData analytics) => SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16, 12, 16, 120 + bottomInset),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Three Futuristic Circular Micro-Metric Cards (Brain 94%, Lungs 96%, Pulse 93%)
                    const RepaintBoundary(
                      child: FuturisticMicroMetricsRow(),
                    ),
                    const SizedBox(height: 16),

                    // Cigarettes Not Smoked & Financial Savings 3D Glass Cards
                    Row(
                      children: const <Widget>[
                        Expanded(
                          child: CigarettesNotSmokedCard(),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: FinancialSavingsCard(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 1. İradesel Mood Geçmişi Grafiği
                    const RepaintBoundary(
                      child: MoodTrendChartCard(),
                    ),
                    const SizedBox(height: 16),

                    // 2. Dumansız Gelecek Projeksiyonu Grafiği
                    RepaintBoundary(
                      child: FutureSavingsForecastCard(analyticsData: analytics),
                    ),
                    const SizedBox(height: 16),

                    // 3. Geçmiş Bilanço Kartı
                    RepaintBoundary(
                      child: BentoGridShowcase(analyticsData: analytics),
                    ),
                    const SizedBox(height: 16),

                    // 4. Kazanılan Kaynak & Canlı Dönüşüm Kartı
                    RepaintBoundary(
                      child: AssetConversionCard(analyticsData: analytics),
                    ),
                  ],
                ),
              ),
              loading: () => const Center(
                child: CircularProgressIndicator(color: accentColor),
              ),
              error: (Object err, StackTrace stack) => Center(
                child: Text(
                  "Analiz yüklenirken hata oluştu: $err",
                  style: GoogleFonts.plusJakartaSans(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dönüştürülen Canlı Varlıklar 3D Flip Card (Dolar, Altın, Akaryakıt, Kahve)
class AssetConversionCard extends StatefulWidget {
  final AnalyticsData analyticsData;

  const AssetConversionCard({
    super.key,
    required this.analyticsData,
  });

  @override
  State<AssetConversionCard> createState() => _AssetConversionCardState();
}

class _AssetConversionCardState extends State<AssetConversionCard>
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
    const Color successColor = Color(0xFF10B981);
    const Color goldColor = Color(0xFFEAB308);
    const Color fuelColor = Color(0xFFF43F5E);
    const Color coffeeColor = Color(0xFFF97316);

    final double moneySaved = widget.analyticsData.moneySaved;
    // Güncel kurlar (Tahmini ortalamalar)
    final double usdSaved = moneySaved / 33.0; 
    final double goldGrams = moneySaved / 2500.0; 
    final double fuelTanks = moneySaved / 1800.0;
    final double coffeeCups = moneySaved / 120.0;

    final List<Map<String, dynamic>> items = <Map<String, dynamic>>[
      <String, dynamic>{
        "title": "DOLAR",
        "value": "${usdSaved.toStringAsFixed(2)} \$",
        "progress": usdSaved == 0 ? 0.0 : (usdSaved < 1.0 ? usdSaved : usdSaved % 1.0),
        "category": "Döviz Varlığı",
        "color": successColor,
        "icon": Icons.attach_money_rounded,
      },
      <String, dynamic>{
        "title": "ALTIN",
        "value": "${goldGrams.toStringAsFixed(3)} gr",
        "progress": goldGrams == 0 ? 0.0 : (goldGrams < 1.0 ? goldGrams : goldGrams % 1.0),
        "category": "Gram Altın",
        "color": goldColor,
        "icon": Icons.stars_rounded,
      },
      <String, dynamic>{
        "title": "ALIM GÜCÜ",
        "value": "~${fuelTanks.toStringAsFixed(2)} Depo",
        "progress": fuelTanks == 0 ? 0.0 : (fuelTanks < 1.0 ? fuelTanks : fuelTanks % 1.0),
        "category": "Akaryakıt",
        "color": fuelColor,
        "icon": Icons.local_gas_station_rounded,
      },
      <String, dynamic>{
        "title": "GÜNLÜK KEYİF",
        "value": "~${coffeeCups.toStringAsFixed(1)} Fincan",
        "progress": coffeeCups == 0 ? 0.0 : (coffeeCups < 1.0 ? coffeeCups : coffeeCups % 1.0),
        "category": "Kahve & Yaşam",
        "color": coffeeColor,
        "icon": Icons.local_cafe_rounded,
      },
    ];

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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.account_balance_wallet_rounded,
                            size: 16,
                            color: accentColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Kazanılan Kaynaklar",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: successColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: successColor.withValues(alpha: 0.35),
                        width: 0.5,
                      ),
                    ),
                    child: Text(
                      "CANLI DÖNÜŞÜM",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        color: successColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Horizontally Scrollable Asset Cards Carousel in a Stack
              Stack(
                children: <Widget>[
                  SizedBox(
                    height: 110,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(right: 24),
                      itemCount: items.length,
                      separatorBuilder: (BuildContext context, int index) =>
                          const SizedBox(width: 12),
                      itemBuilder: (BuildContext context, int index) {
                        final Map<String, dynamic> item = items[index];
                        final Color itemColor = item["color"] as Color;
                        final double progress = item["progress"] as double;

                        return ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                            child: Container(
                              width: 135,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.03),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: itemColor.withValues(alpha: 0.4),
                                  width: 1.0,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: itemColor.withValues(alpha: 0.1),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Icon(
                                        item["icon"] as IconData,
                                        size: 14,
                                        color: itemColor,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        item["title"] as String,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.5,
                                          color: itemColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      item["value"] as String,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        item["category"] as String,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white60,
                                        ),
                                      ),
                                    ],
                                  ),
                                  // Mini Target Progress Bar
                                  Container(
                                    height: 4,
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(top: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                    child: FractionallySizedBox(
                                      alignment: Alignment.centerLeft,
                                      widthFactor: progress.clamp(0.0, 1.0),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: itemColor,
                                          borderRadius: BorderRadius.circular(2),
                                          boxShadow: [
                                            BoxShadow(
                                              color: itemColor.withValues(alpha: 0.5),
                                              blurRadius: 4,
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
                        );
                      },
                    ),
                  ),

                  // Right Edge Scroll Cue Gradient & Chevron Icon
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: IgnorePointer(
                      child: Container(
                        width: 32,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: <Color>[
                              Colors.transparent,
                              const Color(0xFF0F1115).withValues(alpha: 0.85),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: Colors.white54,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Bottom Banner Button ("Portföy Tercihleri & Detaylar")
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
                      "Portföy Tercihleri & Detaylar",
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
                "Canlı Varlık Dönüşüm Tercihleri",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),

              // Key Stats Summary Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: successColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: successColor.withValues(alpha: 0.3),
                    width: 0.8,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.insights_rounded,
                          size: 16,
                          color: successColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "Dönüşüm Hesabı & Model Parametreleri",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: successColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Sigarasız kaldığınız her saniye biriken tutar; Dolar, Altın, Akaryakıt ve Temel İhtiyaç kurlarına anlık olarak dönüştürülmektedir.",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10.5,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Bottom Banner Button ("Canlı Varlık Görünümü")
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
                      "Canlı Varlık Görünümü",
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

/// Three futuristic circular micro-metric cards showing glowing status icons
/// (brain for mental clarity, lungs for respiratory health, pulse for energy level) with percentages.
class FuturisticMicroMetricsRow extends StatelessWidget {
  const FuturisticMicroMetricsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Expanded(
          child: _buildCircularMetricCard(
            context: context,
            title: "Zihinsel Berraklık",
            percentage: "94%",
            icon: Icons.psychology_rounded,
            color: const Color(0xFF38BDF8),
            badgeText: "Nörolojik İyileşme",
            description:
                "Nikotin bağımlılığı beyindeki dopamin reseptörlerini baskılar. Nikotinden arındıkça prefrontal korteks aktivitesi normale döner ve zihinsel odaklanma %94 seviyesine ulaşır.",
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildCircularMetricCard(
            context: context,
            title: "Solunum Sağlığı",
            percentage: "96%",
            icon: Icons.air_rounded,
            color: const Color(0xFF10B981),
            badgeText: "Akciğer Detoksu",
            description:
                "Akciğerlerdeki siliyer (mikroskobik temizleyici) tüyler sigarayı bıraktıktan sonra hızla rejenerasyona uğrar. İltihap ve mukus tıkanıklığı %96 oranında temizlenmiştir.",
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildCircularMetricCard(
            context: context,
            title: "Enerji Seviyesi",
            percentage: "93%",
            icon: Icons.bolt_rounded,
            color: const Color(0xFFFFB703),
            badgeText: "Hücresel Oksijenasyon",
            description:
                "Karbonmonoksit kandan tamamen çekildiğinde alyuvarlar dokulara maksimum oksijen taşımaya başlar. Hücresel ATP üretiminiz %93 seviyesine yükselmiştir.",
          ),
        ),
      ],
    );
  }

  Widget _buildCircularMetricCard({
    required BuildContext context,
    required String title,
    required String percentage,
    required IconData icon,
    required Color color,
    required String badgeText,
    required String description,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: InkWell(
          onTap: () {
            showMetricInfoDialog(
              context,
              title: title.toUpperCase(),
              badgeText: badgeText,
              description: description,
              icon: icon,
              accentColor: color,
              keyTakeaways: <Map<String, String>>[
                <String, String>{
                  "label": "Mevcut Kapasite",
                  "value": percentage,
                },
                <String, String>{
                  "label": "Fizyolojik Durum",
                  "value": "Sürekli yükselen iyileşme ivmesi kaydetmektedir.",
                },
              ],
            );
          },
          borderRadius: BorderRadius.circular(22),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: color.withOpacity(0.3),
                width: 1,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: color.withOpacity(0.12),
                  blurRadius: 15,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withOpacity(0.15),
                    border:
                        Border.all(color: color.withOpacity(0.5), width: 1.2),
                  ),
                  child: Center(
                    child: Icon(icon, color: color, size: 22),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  percentage,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures()
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white70,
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
