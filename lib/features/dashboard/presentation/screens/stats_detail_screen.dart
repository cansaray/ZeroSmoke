import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/deficit_engine_card.dart';
import '../widgets/mood_trend_chart.dart';
import '../widgets/dashboard_extra_cards.dart';
import '../widgets/bento_grid_showcase.dart';
import '../providers/stats_provider.dart';
import '../providers/crisis_log_provider.dart';
import '../providers/willpower_score_provider.dart';
import '../providers/mood_history_provider.dart';
import '../providers/financial_analytics_provider.dart';
import '../providers/analytics_provider.dart';
import '../../domain/models/urge_log.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/services/pdf_report_service.dart';
import 'package:intl/intl.dart';

class StatsDetailScreen extends ConsumerStatefulWidget {
  const StatsDetailScreen({super.key});

  @override
  ConsumerState<StatsDetailScreen> createState() => _StatsDetailScreenState();
}

class _StatsDetailScreenState extends ConsumerState<StatsDetailScreen> with TickerProviderStateMixin {
  late final AnimationController _appearanceController;
  late final ScrollController _scrollController;
  double _scrollOffset = 0.0;
  bool _isExportingPdf = false;

  @override
  void initState() {
    super.initState();
    _appearanceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();

    _scrollController = ScrollController()..addListener(() {
      if (mounted) {
        setState(() {
          _scrollOffset = _scrollController.offset;
        });
      }
    });
  }

  Future<void> _handlePdfExport() async {
    HapticFeedback.mediumImpact();
    setState(() => _isExportingPdf = true);
    try {
      final QuitStats? metrics = ref.read(quitStatsProvider).value;
      final WillpowerScoreData willpowerData = ref.read(willpowerScoreProvider);
      final List<MoodEntry> moodHistory = ref.read(moodHistoryProvider);

      if (metrics != null && mounted) {
        await PdfReportService.exportHealthAndMoodReport(
          stats: metrics,
          willpowerData: willpowerData,
          moodEntries: moodHistory,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Resmi sağlık, finans & mod raporu (PDF) dışa aktarıldı!"),
              backgroundColor: Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("PDF export error: $e");
    } finally {
      if (mounted) {
        setState(() => _isExportingPdf = false);
      }
    }
  }

  void _showClinicalDetailsModalSheet(BuildContext context, WillpowerScoreData data) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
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
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: <Widget>[
                      const Icon(Icons.medical_information_rounded, color: Color(0xFF00E5FF), size: 24),
                      const SizedBox(width: 12),
                      Text(
                        "KLİNİK MARUZİYET ANALİZİ",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                          color: const Color(0xFF00E5FF),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Paket-Yıl Tanımı & Risk Sınıflandırması",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Paket-Yıl, kronik nikotin ve tütün maruziyetini ölçen tıbbi bir ölçüttür. Günde içilen paket sayısı ile sigara içilen yıl sayısının çarpımıyla hesaplanır. Mevcut değeriniz: ${data.packYears.toStringAsFixed(1)} Paket-Yıl (${data.exposureCategory}).",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: Colors.white70,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Sağlık İyileşmesi Zaman Çizelgesi",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Colors.amberAccent,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Sigarayı bıraktığınız andan itibaren hücresel yenilenme başlar. Dokuların temizlenme hızı paket-yıl maruziyet katsayısına göre kişiselleştirilmiş adaptasyon takvimi ile hesaplanır.",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: Colors.white60,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00E5FF),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(
                        "ANLADIM",
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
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

  @override
  void dispose() {
    _appearanceController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<QuitStats> metricsAsync = ref.watch(quitStatsProvider);
    final AsyncValue<List<UrgeLog>> logsAsync = ref.watch(crisisLogNotifierProvider);
    final WillpowerScoreData willpowerData = ref.watch(willpowerScoreProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    const Color activeColor = Color(0xFF00E5FF);

    final double bottomInset = MediaQuery.of(context).padding.bottom;
    final double scrollBottomMargin = bottomInset + 145.0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomAppBar(
        title: "GELİŞMİŞ ANALİZ",
        titleStyle: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
          color: Colors.white,
          fontSize: 14,
        ),
        actions: <Widget>[
          IconButton(
            icon: _isExportingPdf
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF00E5FF)),
                  )
                : const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFF00E5FF), size: 20),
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
                // Bento Grid Metric Showcase (2x2 Glassmorphism Cards)
                _buildAnimatedItem(
                  0,
                  Consumer(
                    builder: (context, ref, child) {
                      final analyticsAsync = ref.watch(analyticsEngineProvider);
                      return analyticsAsync.when(
                        data: (analyticsData) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BentoGridShowcase(analyticsData: analyticsData),
                            const SizedBox(height: 12),
                            FutureSavingsForecastCard(analyticsData: analyticsData),
                            const SizedBox(height: 12),
                            HeavyCostOfPastBadge(analyticsData: analyticsData),
                          ],
                        ),
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),

                // Financial Loss Summary Counter
                _buildAnimatedItem(
                  1,
                  Opacity(
                    opacity: (1 - (_scrollOffset / 300)).clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: (1 - (_scrollOffset / 1000)).clamp(0.9, 1.0),
                      child: DeficitEngineCard(amount: metrics.historicalLoss),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Historical Inflation & FX Purchasing Power Card
                _buildAnimatedItem(
                  1,
                  _buildPurchasingPowerCard(ref.watch(purchasingPowerAnalyticsProvider)),
                ),
                const SizedBox(height: 16),

                // 1. Willpower Performance Card
                _buildAnimatedItem(
                  1,
                  _buildWillpowerScoreCard(willpowerData),
                ),
                const SizedBox(height: 14),

                // 2. Chronic Exposure & Pack-Years Card (Interactive with Clinical Modal Sheet)
                _buildAnimatedItem(
                  2,
                  InkWell(
                    onTap: () => _showClinicalDetailsModalSheet(context, willpowerData),
                    borderRadius: BorderRadius.circular(28),
                    child: _buildPackYearsCard(willpowerData, activeColor),
                  ),
                ),
                const SizedBox(height: 14),

                // 3. Migrated Personalized Recovery Engine Card
                _buildAnimatedItem(
                  3,
                  _buildPersonalizedExposureCard(willpowerData),
                ),
                const SizedBox(height: 14),

                // 4. 7-Day Willpower & Mood Trend Chart Card
                _buildAnimatedItem(
                  4,
                  const MoodTrendChartCard(),
                ),

                const SizedBox(height: 32),

                // 3. Past Crises Header
                _buildAnimatedItem(
                  3,
                  Row(
                    children: <Widget>[
                      Container(
                        width: 4,
                        height: 16,
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        "GEÇMİŞ KRİZLER",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.4),
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Crisis Log List
                logsAsync.when(
                  data: (logs) => logs.isEmpty
                      ? _buildAnimatedItem(4, _buildEmptyLogPlaceholder(theme))
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: logs.length,
                          itemBuilder: (context, index) => _buildAnimatedItem(
                            index + 4,
                            _buildLogCard(logs[index], theme),
                          ),
                        ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, s) => const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object e, StackTrace s) =>
            Center(child: Text("Hata: $e", style: const TextStyle(color: Colors.white))),
      ),
    ),
    );
  }

  Widget _buildWillpowerScoreCard(WillpowerScoreData data) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withOpacity(0.15), width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amberAccent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.workspace_premium_rounded,
                        color: Colors.amberAccent, size: 26),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "İRADENİN PERFORMANSI",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            color: Colors.amberAccent,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "${data.willpowerScore} PUAN",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.amberAccent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: Colors.amberAccent.withOpacity(0.4), width: 0.8),
                    ),
                    child: Text(
                      data.resilienceTier.toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: Colors.amberAccent,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withOpacity(0.08), width: 0.5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Text(
                          "DİRENİLEN KRİZ",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: Colors.white54,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${data.totalCrisesResisted} Kez",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Container(width: 1, height: 28, color: Colors.white12),
                    Column(
                      children: [
                        Text(
                          "ORTALAMA İSTEK",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: Colors.white54,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${data.averageResistedIntensity.toStringAsFixed(1)} / 10",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF00E5FF),
                          ),
                        ),
                      ],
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

  Widget _buildPackYearsCard(WillpowerScoreData data, Color activeColor) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withOpacity(0.15), width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: activeColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(Icons.speed_rounded, color: activeColor, size: 26),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "KRONİK NİKOTİN YÜKÜ",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            color: activeColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "${data.packYears.toStringAsFixed(1)} PAKET-YIL",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: activeColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: activeColor.withOpacity(0.3), width: 0.8),
                    ),
                    child: Text(
                      data.exposureCategory.toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: activeColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                "Kişiselleştirilmiş İyileşme Zaman Çizelgesi Ölçeği: %${((data.recoveryFactor - 1.0) * 100).toStringAsFixed(0)} ek adaptasyon süresi hesaplandı.",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  color: Colors.white60,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPersonalizedExposureCard(WillpowerScoreData data) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withValues(alpha: 0.15), width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00E5FF).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.analytics_rounded, color: Color(0xFF00E5FF), size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          "KİŞİSELLEŞTİRİLMİŞ İYİLEŞME MOTORU",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                            color: const Color(0xFF00E5FF),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "${data.packYears.toStringAsFixed(1)} Paket-Yıl Maruziyet",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white24, width: 0.5),
                    ),
                    child: Text(
                      data.exposureCategory,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Colors.amberAccent,
                      ),
                    ),
                  ),
                ],
              ),
              if (data.personalGoalNote.isNotEmpty) ...<Widget>[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white10, width: 0.5),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.flag_rounded, color: Colors.amberAccent, size: 16),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "\"${data.personalGoalNote}\"",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            color: Colors.white70,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPurchasingPowerRow(String label, String valueStr, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.white70),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                valueStr,
                style: GoogleFonts.jetBrainsMono(fontSize: 12, fontWeight: FontWeight.w800, color: valueColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPurchasingPowerCard(PurchasingPowerAnalysis power) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.25), width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.show_chart_rounded, color: Color(0xFF10B981), size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "ENFLASYON & ALIM GÜCÜ ANALİZİ",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _buildPurchasingPowerRow("Reel Alım Gücü (TÜFE)", formatTurkishCurrency(power.realPurchasingPowerTL), const Color(0xFF10B981)),
          _buildPurchasingPowerRow("Dolar Yatırım (USD)", "${power.usdValueIfConverted.toStringAsFixed(2)} \$ (${formatTurkishCurrency(power.usdGainInTL)})", const Color(0xFF00E5FF)),
          _buildPurchasingPowerRow("Gram Altın Yatırım", "${power.goldGramsIfConverted.toStringAsFixed(2)} Gr (${formatTurkishCurrency(power.goldGainInTL)})", const Color(0xFFFFD700)),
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

  Widget _buildLogCard(UrgeLog log, ThemeData theme) {
    final dateStr = DateFormat('dd MMM, HH:mm').format(log.timestamp);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.2), width: 0.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      dateStr.toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white70,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "ŞİDDET: ${log.intensity}",
                        style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 10,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (log.trigger != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      "#${log.trigger}",
                      style: const TextStyle(
                          color: Colors.amberAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                if (log.notes != null && log.notes!.isNotEmpty)
                  Text(
                    log.notes!,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 14, height: 1.4),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildMetaTag(Icons.psychology_outlined, log.sentiment ?? "Neutral"),
                    const SizedBox(width: 8),
                    _buildMetaTag(Icons.wb_sunny_outlined, log.weather ?? "Güneşli"),
                    const SizedBox(width: 8),
                    _buildMetaTag(Icons.location_on_outlined, log.location ?? "Ev"),
                  ],
                ),
                if (log.hrv != null || log.heartRate != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (log.hrv != null)
                        _buildBioTag(Icons.monitor_heart_outlined,
                            "${log.hrv!.toStringAsFixed(0)} ms HRV", Colors.cyanAccent),
                      if (log.heartRate != null) ...[
                        const SizedBox(width: 8),
                        _buildBioTag(Icons.favorite_outline_rounded,
                            "${log.heartRate} BPM", Colors.pinkAccent),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBioTag(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color.withOpacity(0.7)),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  color: color.withOpacity(0.7),
                  fontSize: 10,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildMetaTag(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white24),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(color: Colors.white24, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildEmptyLogPlaceholder(ThemeData theme) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(48),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: Colors.white.withOpacity(0.2), width: 0.5),
          ),
          child: Column(
            children: <Widget>[
              Icon(Icons.history_toggle_off_rounded,
                  color: Colors.white.withOpacity(0.6), size: 56),
              const SizedBox(height: 20),
              Text(
                "Henüz kriz logu bulunmuyor.",
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
