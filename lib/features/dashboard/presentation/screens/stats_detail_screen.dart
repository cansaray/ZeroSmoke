import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/localization/dynamic_translations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/services/pdf_report_service.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import '../widgets/mood_trend_chart.dart';
import '../widgets/bento_grid_showcase.dart';
import '../providers/stats_provider.dart';
import '../providers/willpower_score_provider.dart';
import '../providers/mood_history_provider.dart';
import '../providers/financial_analytics_provider.dart';
import '../providers/analytics_provider.dart';
import 'analytics_dashboard.dart'; // AssetConversionCard ve FutureSavingsForecastCard için

class StatsDetailScreen extends ConsumerStatefulWidget {
  const StatsDetailScreen({super.key});

  @override
  ConsumerState<StatsDetailScreen> createState() => _StatsDetailScreenState();
}

class _StatsDetailScreenState extends ConsumerState<StatsDetailScreen> with TickerProviderStateMixin {
  late final AnimationController _appearanceController;
  late final ScrollController _scrollController;
  bool _isExportingPdf = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _appearanceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
  }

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
  void dispose() {
    _appearanceController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<QuitStats> metricsAsync = ref.watch(quitStatsProvider);
    final DayCycleTheme dayTheme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.night;

    final double bottomInset = MediaQuery.of(context).padding.bottom;
    final double scrollBottomMargin = bottomInset + 145.0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomAppBar(
        title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'nav_analytics').toUpperCase(),
        showMenuButton: false,
        titleStyle: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
          color: dayTheme.textPrimary,
          fontSize: 14,
        ),
        actions: <Widget>[
          IconButton(
            icon: _isExportingPdf
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: dayTheme.accentText,
                    ),
                  )
                : Icon(
                    Icons.picture_as_pdf_rounded,
                    color: dayTheme.accentText,
                    size: 20,
                  ),
            tooltip: 'Raporu Dışa Aktar (PDF)',
            onPressed: _isExportingPdf ? null : _handlePdfExport,
          ),
        ],
      ),
      body: SafeArea(
        child: metricsAsync.when(
          data: (QuitStats metrics) => NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollEndNotification && notification.metrics.atEdge) {
                HapticFeedback.lightImpact();
              }
              return true;
            },
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(20, 10, 20, scrollBottomMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // 1. En Üst: İradesel Mood Geçmişi Grafiği
                  _buildAnimatedItem(
                    0,
                    const MoodTrendChartCard(),
                  ),
                  const SizedBox(height: 16),

                  // 2. Dumansız Gelecek Projeksiyonu & 3. Geçmiş Bilanço Kartı
                  _buildAnimatedItem(
                    1,
                    Consumer(
                      builder: (context, ref, child) {
                        final analyticsAsync = ref.watch(analyticsEngineProvider);
                        return analyticsAsync.when(
                          data: (analyticsData) => Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // 2. Dumansız Gelecek Projeksiyonu
                              FutureSavingsForecastCard(analyticsData: analyticsData),
                              const SizedBox(height: 12),
                              // 3. Geçmiş Bilanço
                              BentoGridShowcase(analyticsData: analyticsData),
                            ],
                          ),
                          loading: () => const SizedBox.shrink(),
                          error: (_, __) => const SizedBox.shrink(),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 4. En Alt: Kazanılan Kaynak Eşdeğeri Kartı (AssetConversionCard)
                  _buildAnimatedItem(
                    2,
                    Consumer(
                      builder: (context, ref, child) {
                        final analyticsAsync = ref.watch(analyticsEngineProvider);
                        return analyticsAsync.when(
                          data: (analyticsData) => AssetConversionCard(analyticsData: analyticsData),
                          loading: () => const SizedBox.shrink(),
                          error: (_, __) => const SizedBox.shrink(),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object e, StackTrace s) =>
              Center(child: Text("${DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'error_label')}: $e", style: TextStyle(color: dayTheme.textPrimary))),
        ),
      ),
    );
  }

  Widget _buildPurchasingPowerCard(
    DayCycleTheme dayTheme,
    PurchasingPowerAnalysis power,
  ) {
    final double usdVal = power.usdValueIfConverted;
    final int fuelTanks = (usdVal / 45).clamp(1, 999).toInt();

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: dayTheme.glassCardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: dayTheme.glassBorderColor,
              width: 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.account_balance_rounded,
                          size: 16,
                          color: dayTheme.accentText,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Kazanılan Kaynak Eşdeğeri",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: dayTheme.accentText.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: dayTheme.accentText.withValues(alpha: 0.3),
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      "CANLI DÖNÜŞÜM",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        color: dayTheme.accentText,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 3 Dynamic Bento Cards
              Row(
                children: <Widget>[
                  // Card 1: USD
                  Expanded(
                    child: _buildResourceCard(
                      icon: Icons.attach_money_rounded,
                      title: "DOLAR",
                      value: "${power.usdValueIfConverted.toStringAsFixed(0)} \$",
                      subtext: "Döviz",
                      accentColor: const Color(0xFF10B981),
                      dayTheme: dayTheme,
                    ),
                  ),
                  const SizedBox(width: 6),

                  // Card 2: Gold
                  Expanded(
                    child: _buildResourceCard(
                      icon: Icons.workspace_premium_rounded,
                      title: "ALTIN",
                      value: "${power.goldGramsIfConverted.toStringAsFixed(1)} gr",
                      subtext: "Gram Altın",
                      accentColor: const Color(0xFFFFD700),
                      dayTheme: dayTheme,
                    ),
                  ),
                  const SizedBox(width: 6),

                  // Card 3: Real Items
                  Expanded(
                    child: _buildResourceCard(
                      icon: Icons.local_gas_station_rounded,
                      title: "ALIM GÜCÜ",
                      value: "~$fuelTanks Depo",
                      subtext: "Yakıt",
                      accentColor: const Color(0xFF00E5FF),
                      dayTheme: dayTheme,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResourceCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtext,
    required Color accentColor,
    required DayCycleTheme dayTheme,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.25), width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: [
              Icon(icon, size: 12, color: accentColor),
              const SizedBox(width: 3),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    maxLines: 1,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      color: accentColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: GoogleFonts.rajdhani(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtext,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 8.5,
              fontWeight: FontWeight.w600,
              color: Colors.white54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedItem(int index, Widget child) {
    return AnimatedBuilder(
      animation: _appearanceController,
      builder: (BuildContext context, _) {
        final double start = index * 0.1;
        final double end = start + 0.5;
        final CurvedAnimation curve = CurvedAnimation(
          parent: _appearanceController,
          curve: Interval(start.clamp(0.0, 1.0), end.clamp(0.0, 1.0),
              curve: Curves.easeOutQuart),
        );

        return Opacity(
          opacity: curve.value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - curve.value)),
            child: child,
          ),
        );
      },
    );
  }
}
