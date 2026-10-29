import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/pdf_report_service.dart';
import '../../../../core/services/currency_rate_service.dart';
import '../../../../core/localization/dynamic_translations.dart';
import '../../../../core/localization/locale_provider.dart';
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
    final String activeLang = ref.read(localeProvider).languageCode;
    final bool isEn = activeLang == 'en';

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
                          isEn ? "PDF REPORT PREVIEW" : "PDF RAPOR ÖN İZLEME",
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
                        langCode: activeLang,
                      ),
                      allowPrinting: true,
                      allowSharing: true,
                      canChangeOrientation: false,
                      canChangePageFormat: false,
                      pdfFileName: isEn ? 'Breath+_Health_and_Mood_Report.pdf' : 'Nefes+_Saglik_ve_Mod_Raporu.pdf',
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
          DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'nav_analytics').toUpperCase(),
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

/// Dönüştürülen Canlı Varlıklar 3D Flip Card (Dolar, Euro, Altın, Akaryakıt, Kahve, Bitcoin)
class AssetConversionCard extends ConsumerWidget {
  final AnalyticsData analyticsData;

  const AssetConversionCard({
    super.key,
    required this.analyticsData,
  });

  void _showAssetDetailModal(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> item,
  ) {
    final String lang = ref.read(localeProvider).languageCode;
    final Color itemColor = item["color"] as Color;
    final String id = item["id"] as String;
    final String title = item["title"] as String;
    final String value = item["value"] as String;
    final String category = item["category"] as String;
    final IconData icon = item["icon"] as IconData;

    String descriptionText = '';
    if (lang == 'en') {
      switch (id) {
        case 'usd':
          descriptionText =
              "Your total smoke-free savings converted to US Dollars at live market exchange rates. Holding savings in foreign currency preserves your purchasing power against local inflation.";
          break;
        case 'eur':
          descriptionText =
              "Your total smoke-free savings converted to Euros at live exchange rates. Holding reserves in the European currency strengthens your international purchasing power and financial security.";
          break;
        case 'gold':
          descriptionText =
              "The total grams of Gold you could purchase with your net smoke-free savings. Gold is a timeless safe-haven asset for building long-term wealth.";
          break;
        case 'fuel':
          descriptionText =
              "With your total savings, you could fill an average 50-liter vehicle fuel tank multiple times, directly covering your transportation and travel expenses.";
          break;
        case 'coffee':
          descriptionText =
              "Money saved from cigarettes is equivalent to multiple cups of specialty coffee or enjoyable social moments with friends and family.";
          break;
        case 'btc':
          descriptionText =
              "Your smoke-free savings converted to Bitcoin, representing your financial footprint in the future of decentralized digital assets.";
          break;
      }
    } else {
      switch (id) {
        case 'usd':
          descriptionText =
              "Sigarayı bırakarak biriktirdiğiniz tasarruf tutarının güncel piyasa kurları üzerinden ABD Doları karşılığıdır. Paranızı döviz cinsinden tuttuğunuzda satın alma gücünüz enflasyona karşı korunur.";
          break;
        case 'eur':
          descriptionText =
              "Sigarayı bırakarak biriktirdiğiniz tutarın Euro cinsinden karşılığıdır. Avrupa ortak para birimi cinsinden değerlenen birikimleriniz uluslararası alım gücünüzü ve finansal güvencenizi artırır.";
          break;
        case 'gold':
          descriptionText =
              "Sigarayı bıraktığınız andan itibaren cebinizde kalan net para ile satın alabileceğiniz toplam Gram Altın miktarıdır. Altın, tarih boyunca güvenli liman kabul edilen zamansız bir birikim aracıdır.";
          break;
        case 'fuel':
          descriptionText =
              "Biriktirdiğiniz bütçe ile ortalama 50 litrelik bir aracın deposunu defalarca fulleyebilirsiniz. Ulaşım ve seyahat masraflarınızı doğrudan karşılayan somut bir alım gücüdür.";
          break;
        case 'coffee':
          descriptionText =
              "Tütüne harcanmaktan kurtarılan para ile yüzlerce fincan kaliteli kahve içebilir veya sevdiklerinizle sosyalleşme keyfi yaşayabilirsiniz.";
          break;
        case 'btc':
          descriptionText =
              "Geleceğin dijital finans dünyasında sigarayı bırakarak elde ettiğiniz birikimlerin lider kripto varlık Bitcoin cinsinden güncel değeridir.";
          break;
      }
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF0F1115).withOpacity(0.96),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border(
                  top: BorderSide(
                    color: itemColor.withOpacity(0.5),
                    width: 1.5,
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: itemColor.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(icon, color: itemColor, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                category,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: itemColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.08)),
                      ),
                      child: Row(
                        children: [
                          Text(
                            lang == 'en' ? "Current Value:" : "Güncel Değer:",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: Colors.white60,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            value,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: itemColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      descriptionText,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: Colors.white70,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: itemColor,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          lang == 'en' ? "Got It" : "Anladım",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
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

  Widget _buildSubCard(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> item,
  ) {
    final Color itemColor = item["color"] as Color;
    final double progress = item["progress"] as double;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.mediumImpact();
          _showAssetDetailModal(context, ref, item);
        },
        borderRadius: BorderRadius.circular(16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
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
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        item["icon"] as IconData,
                        size: 14,
                        color: itemColor,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item["title"] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: itemColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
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
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item["category"] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9,
                            fontWeight: FontWeight.w500,
                            color: Colors.white60,
                          ),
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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String lang = ref.watch(localeProvider).languageCode;
    const Color accentColor = Color(0xFF38BDF8);
    const Color successColor = Color(0xFF10B981);
    const Color euroColor = Color(0xFF3B82F6);
    const Color goldColor = Color(0xFFEAB308);
    const Color fuelColor = Color(0xFFF43F5E);
    const Color coffeeColor = Color(0xFFF97316);
    const Color btcColor = Color(0xFFF59E0B);

    final double moneySaved = analyticsData.moneySaved;
    // Güncel kurlar (CurrencyRateService üzerinden canlı döviz kurları)
    final double usdSaved = CurrencyRateService.convertFromTry(moneySaved, 'USD'); 
    final double eurSaved = CurrencyRateService.convertFromTry(moneySaved, 'EUR'); 
    final double goldGrams = CurrencyRateService.convertFromTry(moneySaved, 'GOLD'); 
    final double btcAmount = CurrencyRateService.convertFromTry(moneySaved, 'BTC');
    final double fuelTanks = moneySaved / 1800.0;
    final double coffeeCups = moneySaved / 120.0;

    final List<Map<String, dynamic>> items = <Map<String, dynamic>>[
      <String, dynamic>{
        "id": "usd",
        "title": DynamicTranslations.get(lang, 'asset_usd_title'),
        "value": "\$${usdSaved.toStringAsFixed(2)}",
        "progress": usdSaved == 0 ? 0.0 : (usdSaved < 1.0 ? usdSaved : usdSaved % 1.0),
        "category": DynamicTranslations.get(lang, 'asset_usd_cat'),
        "color": successColor,
        "icon": Icons.attach_money_rounded,
        "rawAmount": usdSaved,
      },
      <String, dynamic>{
        "id": "eur",
        "title": DynamicTranslations.get(lang, 'asset_eur_title'),
        "value": "€${eurSaved.toStringAsFixed(2)}",
        "progress": eurSaved == 0 ? 0.0 : (eurSaved < 1.0 ? eurSaved : eurSaved % 1.0),
        "category": DynamicTranslations.get(lang, 'asset_eur_cat'),
        "color": euroColor,
        "icon": Icons.euro_rounded,
        "rawAmount": eurSaved,
      },
      <String, dynamic>{
        "id": "gold",
        "title": DynamicTranslations.get(lang, 'asset_gold_title'),
        "value": "${goldGrams.toStringAsFixed(2)} ${lang == 'tr' ? 'gr' : 'g'}",
        "progress": goldGrams == 0 ? 0.0 : (goldGrams < 1.0 ? goldGrams : goldGrams % 1.0),
        "category": DynamicTranslations.get(lang, 'asset_gold_cat'),
        "color": goldColor,
        "icon": Icons.stars_rounded,
        "rawAmount": goldGrams,
      },
      <String, dynamic>{
        "id": "fuel",
        "title": DynamicTranslations.get(lang, 'asset_fuel_title'),
        "value": "~${fuelTanks.toStringAsFixed(1)} ${lang == 'tr' ? 'Depo' : 'Tanks'}",
        "progress": fuelTanks == 0 ? 0.0 : (fuelTanks < 1.0 ? fuelTanks : fuelTanks % 1.0),
        "category": DynamicTranslations.get(lang, 'asset_fuel_cat'),
        "color": fuelColor,
        "icon": Icons.local_gas_station_rounded,
        "rawAmount": fuelTanks,
      },
      <String, dynamic>{
        "id": "coffee",
        "title": DynamicTranslations.get(lang, 'asset_coffee_title'),
        "value": "~${coffeeCups.toStringAsFixed(0)} ${lang == 'tr' ? 'Fincan' : 'Cups'}",
        "progress": coffeeCups == 0 ? 0.0 : (coffeeCups < 1.0 ? coffeeCups : coffeeCups % 1.0),
        "category": DynamicTranslations.get(lang, 'asset_coffee_cat'),
        "color": coffeeColor,
        "icon": Icons.local_cafe_rounded,
        "rawAmount": coffeeCups,
      },
      <String, dynamic>{
        "id": "btc",
        "title": DynamicTranslations.get(lang, 'asset_btc_title'),
        "value": "${btcAmount.toStringAsFixed(5)} BTC",
        "progress": btcAmount == 0 ? 0.0 : (btcAmount < 1.0 ? btcAmount : btcAmount % 1.0),
        "category": DynamicTranslations.get(lang, 'asset_btc_cat'),
        "color": btcColor,
        "icon": Icons.currency_bitcoin_rounded,
        "rawAmount": btcAmount,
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
                              DynamicTranslations.get(lang, 'reclaimed_resources'),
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
                ],
              ),
              const SizedBox(height: 16),

              // 3x2 Grid of Asset Cards
              Row(
                children: [
                  Expanded(child: _buildSubCard(context, ref, items[0])),
                  const SizedBox(width: 12),
                  Expanded(child: _buildSubCard(context, ref, items[1])),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildSubCard(context, ref, items[2])),
                  const SizedBox(width: 12),
                  Expanded(child: _buildSubCard(context, ref, items[3])),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildSubCard(context, ref, items[4])),
                  const SizedBox(width: 12),
                  Expanded(child: _buildSubCard(context, ref, items[5])),
                ],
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
