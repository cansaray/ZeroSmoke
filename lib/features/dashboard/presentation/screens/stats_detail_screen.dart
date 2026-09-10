import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/services/pdf_report_service.dart';
import '../widgets/deficit_engine_card.dart';
import '../widgets/mood_trend_chart.dart';
import '../widgets/bento_grid_showcase.dart';
import '../providers/stats_provider.dart';
import '../providers/crisis_log_provider.dart';
import '../providers/willpower_score_provider.dart';
import '../providers/mood_history_provider.dart';
import '../providers/financial_analytics_provider.dart';
import '../providers/analytics_provider.dart';
import '../../domain/models/urge_log.dart';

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
    final ThemeData theme = Theme.of(context);
    final DayCycleTheme dayTheme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.night;

    final double bottomInset = MediaQuery.of(context).padding.bottom;
    final double scrollBottomMargin = bottomInset + 145.0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomAppBar(
        title: "GELİŞMİŞ ANALİZ",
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
                    _buildPurchasingPowerCard(dayTheme, ref.watch(purchasingPowerAnalyticsProvider)),
                  ),
                  const SizedBox(height: 16),

                  // 7-Day Willpower & Mood Trend Chart Card
                  _buildAnimatedItem(
                    2,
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
                            color: dayTheme.accentText,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          "GEÇMİŞ KRİZLER",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: dayTheme.textSecondary,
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
                        ? _buildAnimatedItem(4, _buildEmptyLogPlaceholder(dayTheme))
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: logs.length,
                            itemBuilder: (context, index) => _buildAnimatedItem(
                              index + 4,
                              _buildLogCard(logs[index], theme, dayTheme),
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
              Center(child: Text("Hata: $e", style: TextStyle(color: dayTheme.textPrimary))),
        ),
      ),
    );
  }

  Widget _buildPurchasingPowerCard(
    DayCycleTheme dayTheme,
    PurchasingPowerAnalysis power,
  ) {
    final Color numberColor = dayTheme.accentText;

    final Color chipBg = dayTheme.accentText.withValues(alpha: 0.12);

    final Color chipBorder = dayTheme.accentText.withValues(alpha: 0.30);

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
                children: <Widget>[
                  Icon(
                    Icons.account_balance_rounded,
                    size: 16,
                    color: dayTheme.accentText,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Recovered Resource Equivalent",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: dayTheme.textSecondary,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  // Chip 1: USD
                  Expanded(
                    child: _buildResourceChip(
                      emoji: "💵",
                      text: "\$${power.usdValueIfConverted.toStringAsFixed(2)}",
                      numberColor: numberColor,
                      chipBg: chipBg,
                      chipBorder: chipBorder,
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Chip 2: Gold
                  Expanded(
                    child: _buildResourceChip(
                      emoji: "🪙",
                      text: "${power.goldGramsIfConverted.toStringAsFixed(2)}g Gold",
                      numberColor: numberColor,
                      chipBg: chipBg,
                      chipBorder: chipBorder,
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Chip 3: Real Purchasing Power
                  Expanded(
                    child: _buildResourceChip(
                      emoji: "📈",
                      text: "Real Purchasing Power",
                      numberColor: numberColor,
                      chipBg: chipBg,
                      chipBorder: chipBorder,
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

  Widget _buildResourceChip({
    required String emoji,
    required String text,
    required Color numberColor,
    required Color chipBg,
    required Color chipBorder,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: chipBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: chipBorder, width: 0.8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(emoji, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                maxLines: 1,
                softWrap: false,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: numberColor,
                ),
              ),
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

  Widget _buildLogCard(UrgeLog log, ThemeData theme, DayCycleTheme dayTheme) {
    final dateStr = DateFormat('dd MMM, HH:mm').format(log.timestamp);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: dayTheme.glassCardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: dayTheme.glassBorderColor, width: 0.8),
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
                        color: dayTheme.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.15),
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
                      style: TextStyle(
                          color: dayTheme.accentText,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                if (log.notes != null && log.notes!.isNotEmpty)
                  Text(
                    log.notes!,
                    style: TextStyle(
                        color: dayTheme.textPrimary, fontSize: 14, height: 1.4),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildMetaTag(Icons.psychology_outlined, log.sentiment ?? "Neutral", dayTheme),
                    const SizedBox(width: 8),
                    _buildMetaTag(Icons.wb_sunny_outlined, log.weather ?? "Güneşli", dayTheme),
                    const SizedBox(width: 8),
                    _buildMetaTag(Icons.location_on_outlined, log.location ?? "Ev", dayTheme),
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

  Widget _buildMetaTag(IconData icon, String label, DayCycleTheme dayTheme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: dayTheme.textSecondary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: dayTheme.textSecondary),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: dayTheme.textSecondary, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildBioTag(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyLogPlaceholder(DayCycleTheme dayTheme) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: dayTheme.glassCardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: dayTheme.glassBorderColor,
              width: 0.8,
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.check_circle_outline_rounded,
                size: 16,
                color: dayTheme.accentText,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "No crisis logs recorded yet — keep up the strong willpower!",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    color: dayTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
