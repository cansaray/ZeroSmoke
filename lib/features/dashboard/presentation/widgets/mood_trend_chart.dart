import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../domain/analytics_calculation_engine.dart';
import '../../../../core/localization/dynamic_translations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../providers/mood_history_provider.dart';

/// Modernized 3D Flip Interactive Willpower & Mood Trend Chart Component
class MoodTrendChartCard extends ConsumerStatefulWidget {
  const MoodTrendChartCard({super.key});

  @override
  ConsumerState<MoodTrendChartCard> createState() => _MoodTrendChartCardState();
}

class _MoodTrendChartCardState extends ConsumerState<MoodTrendChartCard>
    with SingleTickerProviderStateMixin {
  int _selectedTimeframeDays = 7; // 7, 14, 30, 60, or 90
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

  List<Color> _getBarGradientColors(double heightFactor) {
    if (heightFactor >= 0.75) {
      return const [Color(0xFF10B981), Color(0xFF34D399)]; // Emerald Green
    } else if (heightFactor >= 0.55) {
      return const [Color(0xFF00E5FF), Color(0xFF38BDF8)]; // Cyan Blue
    } else if (heightFactor >= 0.35) {
      return const [Color(0xFFF59E0B), Color(0xFFEAB308)]; // Amber Gold
    } else {
      return const [Color(0xFFEF4444), Color(0xFFF97316)]; // Coral Red
    }
  }

  Color _getBarPrimaryColor(double heightFactor) {
    return _getBarGradientColors(heightFactor).first;
  }

  void _showDayDetailModal(BuildContext context, MoodChartBarData item) {
    HapticFeedback.mediumImpact();
    final String activeLang = ref.read(localeProvider).languageCode;
    final String formattedDate = DateFormat('d MMMM yyyy, EEEE', activeLang).format(item.timestamp);
    final Color accentColor = _getBarPrimaryColor(item.heightFactor);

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
                color: const Color(0xFF0F1115).withOpacity(0.95),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border(
                  top: BorderSide(
                    color: accentColor.withOpacity(0.4),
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
                        Text(
                          item.emoji,
                          style: const TextStyle(fontSize: 36),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.dayName.toUpperCase(),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                formattedDate,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white60,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: accentColor.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: accentColor.withOpacity(0.5),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            activeLang == 'en'
                                ? "${(item.heightFactor * 100).toInt()}% Balance"
                                : "%${(item.heightFactor * 100).toInt()} Denge",
                            style: GoogleFonts.rajdhani(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: accentColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withOpacity(0.08)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.psychology_rounded, color: accentColor, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              activeLang == 'en'
                                  ? "Your recorded mood level for this day showed ${(item.heightFactor * 100).toInt()}% mental and willpower balance."
                                  : "Bu güne ait kaydedilen duygu-durumu seviyeniz %${(item.heightFactor * 100).toInt()} oranında yüksek zihinsel ve iradesel denge gösterdi.",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: Colors.white70,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor.withOpacity(0.2),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: accentColor.withOpacity(0.4)),
                          ),
                        ),
                        onPressed: () => Navigator.pop(sheetContext),
                        child: Text(
                          activeLang == 'en' ? "Got It" : "Tamam",
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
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
    const Color barColor = Color(0xFF38BDF8);

    final List<MoodEntry> history = ref.watch(moodHistoryProvider);
    final String activeLang = ref.watch(localeProvider).languageCode;

    final List<MoodChartBarData> rawBars = history.map((entry) {
      final String dayName = DateFormat('E', activeLang).format(entry.timestamp).toUpperCase();
      final double barHeightFactor = (entry.level / 4.0).clamp(0.2, 1.0);
      return MoodChartBarData(
        dayName: dayName,
        emoji: entry.emoji,
        heightFactor: barHeightFactor,
        timestamp: entry.timestamp,
      );
    }).toList();

    final List<MoodChartBarData> chartBars = rawBars.length > _selectedTimeframeDays
        ? rawBars.sublist(rawBars.length - _selectedTimeframeDays)
        : rawBars;

    return GestureDetector(
      onTap: _toggleFlip,
      child: AnimatedBuilder(
        animation: _flipController,
        builder: (context, child) {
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
                    child: _buildGlassCardContainer(
                      child: _buildBackFace(context, barColor),
                    ),
                  )
                : _buildGlassCardContainer(
                    child: _buildFrontFace(context, barColor, chartBars),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildGlassCardContainer({required Widget child}) {
    const Color cardBg = Color(0x0DFFFFFF);
    const Color borderColor = Color(0x19FFFFFF);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor, width: 0.8),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildFrontFace(
    BuildContext context,
    Color barColor,
    List<MoodChartBarData> chartBars,
  ) {
    final String lang = ref.watch(localeProvider).languageCode;
    final String unitDay = lang == 'en' ? 'Days' : 'Gün';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Header Row (Title on Left, Time Dropdown on Right)
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                DynamicTranslations.get(lang, 'mood_history'),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                  color: barColor,
                ),
              ),
            ),
            const SizedBox(width: 8),

            // Timeframe Filter Switcher Dropdown (7, 14, 30, 60, 90 Days)
            GestureDetector(
              onTap: () {}, // Prevent tap propagation to card flip
              child: PopupMenuButton<int>(
                initialValue: _selectedTimeframeDays,
                onSelected: (int value) {
                  HapticFeedback.lightImpact();
                  setState(() {
                    _selectedTimeframeDays = value;
                  });
                },
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.white.withOpacity(0.15)),
                ),
                color: const Color(0xFF1A1D24),
                elevation: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white.withOpacity(0.12), width: 0.8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "$_selectedTimeframeDays $unitDay",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: barColor,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: barColor,
                        size: 16,
                      ),
                    ],
                  ),
                ),
                itemBuilder: (BuildContext context) => <PopupMenuEntry<int>>[
                  _buildPopupMenuItem(7, "7 $unitDay"),
                  _buildPopupMenuItem(14, "14 $unitDay"),
                  _buildPopupMenuItem(30, "30 $unitDay"),
                  _buildPopupMenuItem(60, "60 $unitDay"),
                  _buildPopupMenuItem(90, "90 $unitDay"),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Interactive Color-Coded Bar Chart
        chartBars.isEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    lang == 'en' ? 'No saved mood history found yet.' : 'Henüz kaydedilmiş mood geçmişiniz bulunmuyor.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),
                ),
              )
            : _selectedTimeframeDays <= 7
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: chartBars.map((item) => _buildBarItem(item)).toList(),
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: chartBars.map((item) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: _buildBarItem(item),
                        );
                      }).toList(),
                    ),
                  ),

        const SizedBox(height: 18),

        // Bottom Tap-to-Flip Prompt Banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: barColor.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: barColor.withOpacity(0.2), width: 0.8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.flip_camera_android_rounded, size: 14, color: barColor),
              const SizedBox(width: 8),
              Text(
                DynamicTranslations.get(lang, 'summary_analysis'),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: barColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBarItem(MoodChartBarData item) {
    final double heightFactor = item.heightFactor.clamp(0.2, 1.0);
    final List<Color> gradientColors = _getBarGradientColors(heightFactor);
    final Color barPrimary = gradientColors.first;

    return GestureDetector(
      onTap: () => _showDayDetailModal(context, item),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            item.emoji,
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Container(
            height: 56,
            alignment: Alignment.bottomCenter,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              width: 12,
              height: 56 * heightFactor,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: gradientColors,
                ),
                borderRadius: BorderRadius.circular(6),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: barPrimary.withValues(alpha: 0.45 * heightFactor),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.dayName,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<int> _buildPopupMenuItem(int value, String label) {
    const Color barColor = Color(0xFF38BDF8);
    final bool isSelected = _selectedTimeframeDays == value;
    return PopupMenuItem<int>(
      value: value,
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
          color: isSelected ? barColor : Colors.white,
        ),
      ),
    );
  }

  Widget _buildBackFace(BuildContext context, Color barColor) {
    final String lang = ref.watch(localeProvider).languageCode;
    final bool isEn = lang == 'en';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Back Header
        Row(
          children: [
            Expanded(
              child: Text(
                isEn ? "WILLPOWER ANALYSIS - SUMMARY" : "İRADESEL MOOD - ÖZET ANALİZ",
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                  color: barColor,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // Prominent Ultra-Compact Detail Cards on Back Side
        _buildDetailMetricCard(
          icon: Icons.psychology_rounded,
          title: isEn ? "Dominant Mood" : "Baskın Duygu",
          value: isEn ? "Balanced (68%)" : "Dengeli (%68)",
          description: isEn ? "Shows 68% high willpower balance." : "%68 oranında yüksek iradesel denge gösteriyor.",
          fillProgress: 0.68,
          accentColor: const Color(0xFF10B981),
        ),

        const SizedBox(height: 6),

        _buildDetailMetricCard(
          icon: Icons.auto_graph_rounded,
          title: isEn ? "Recovery Rate" : "İyileşme Oranı",
          value: isEn ? "84% Stable" : "%84 Stabil",
          description: isEn ? "84% stabilization achieved against withdrawal triggers." : "Yoksunluk tetikleyicilerinde %84 stabilizasyon sağlandı.",
          fillProgress: 0.84,
          accentColor: const Color(0xFF00E5FF),
        ),

        const SizedBox(height: 6),

        _buildDetailMetricCard(
          icon: Icons.star_rounded,
          title: isEn ? "Most Stable Day" : "Kararlı Gün",
          value: isEn ? "Sunday" : "Pazar",
          description: isEn ? "The day with the most consistent mood level." : "Duygu durumunun en stabil olduğu gün.",
          fillProgress: 1.0,
          accentColor: const Color(0xFFF59E0B),
        ),

        const SizedBox(height: 8),

        // Bottom Tap-to-Flip Back Prompt Banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: barColor.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: barColor.withOpacity(0.2), width: 0.8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.flip_camera_android_rounded, size: 14, color: barColor),
              const SizedBox(width: 8),
              Text(
                isEn ? "Chart View" : "Grafik Görünümü",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: barColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailMetricCard({
    required IconData icon,
    required String title,
    required String value,
    required String description,
    required double fillProgress,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: accentColor.withOpacity(0.22), width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: accentColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white70,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 9.5,
              fontWeight: FontWeight.w500,
              height: 1.3,
              color: Colors.white.withOpacity(0.75),
            ),
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: fillProgress,
              backgroundColor: Colors.white10,
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
              minHeight: 3,
            ),
          ),
        ],
      ),
    );
  }
}
