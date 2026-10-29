import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../features/dashboard/presentation/providers/mood_history_provider.dart';
import '../../features/dashboard/presentation/providers/stats_provider.dart';
import '../../features/dashboard/presentation/providers/willpower_score_provider.dart';
import '../utils/currency_formatter.dart';

/// Serializable data model passed safely across isolates
class PdfReportData {
  final String userName;
  final int cleanDays;
  final double savedMoney;
  final int avoidedCigarettes;
  final double packYears;
  final String exposureCategory;
  final double recoveryFactor;
  final int totalCrisesResisted;
  final int willpowerScore;
  final String resilienceTier;
  final List<Map<String, dynamic>> moodHistoryRaw;
  final String langCode;

  const PdfReportData({
    required this.userName,
    required this.cleanDays,
    required this.savedMoney,
    required this.avoidedCigarettes,
    required this.packYears,
    required this.exposureCategory,
    required this.recoveryFactor,
    required this.totalCrisesResisted,
    required this.willpowerScore,
    required this.resilienceTier,
    required this.moodHistoryRaw,
    this.langCode = 'tr',
  });
}

class PdfReportService {
  /// Compiles PDF binary bytes in background isolate
  static Future<Uint8List> generatePdfBytes({
    required QuitStats stats,
    required WillpowerScoreData willpowerData,
    required List<MoodEntry> moodEntries,
    String? langCode,
    String userName = "Nefes+ Kullanıcısı",
  }) async {
    final List<Map<String, dynamic>> rawMoods = moodEntries.map((e) => e.toJson()).toList();

    final PdfReportData reportData = PdfReportData(
      userName: userName,
      cleanDays: stats.duration.inDays,
      savedMoney: stats.savedMoney,
      avoidedCigarettes: stats.notSmokedCount,
      packYears: willpowerData.packYears,
      exposureCategory: willpowerData.exposureCategory,
      recoveryFactor: willpowerData.recoveryFactor,
      totalCrisesResisted: willpowerData.totalCrisesResisted,
      willpowerScore: willpowerData.willpowerScore,
      resilienceTier: willpowerData.resilienceTier,
      moodHistoryRaw: rawMoods,
      langCode: langCode ?? 'tr',
    );

    return await compute(_buildPdfDocumentIsolate, reportData);
  }

  /// Entry point for non-blocking PDF generation and layout/export
  static Future<void> exportHealthAndMoodReport({
    required QuitStats stats,
    required WillpowerScoreData willpowerData,
    required List<MoodEntry> moodEntries,
    String? langCode,
    String userName = "Nefes+ Kullanıcısı",
  }) async {
    final String activeLang = langCode ?? 'tr';
    final Uint8List pdfBytes = await generatePdfBytes(
      stats: stats,
      willpowerData: willpowerData,
      moodEntries: moodEntries,
      langCode: activeLang,
      userName: userName,
    );

    final String fileName = activeLang == 'en'
        ? 'Breath+_Health_and_Mood_Report.pdf'
        : 'Nefes+_Saglik_ve_Mod_Raporu.pdf';

    // Trigger printing / export sheet
    await Printing.sharePdf(
      bytes: pdfBytes,
      filename: fileName,
    );
  }

  /// Isolate compilation function compiling vector PDF layout
  static Future<Uint8List> _buildPdfDocumentIsolate(PdfReportData data) async {
    final pdf = pw.Document();
    final fontBold = await PdfGoogleFonts.plusJakartaSansBold();
    final fontRegular = await PdfGoogleFonts.plusJakartaSansRegular();

    final bool isEn = data.langCode == 'en';

    // Last 7 days filtering
    final List<Map<String, dynamic>> recentMoods = data.moodHistoryRaw.length > 7
        ? data.moodHistoryRaw.sublist(data.moodHistoryRaw.length - 7)
        : data.moodHistoryRaw;

    pdf.addPage(
      pw.Page(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          buildBackground: (pw.Context context) => _buildVectorWatermark(fontBold, isEn),
        ),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        isEn ? "BREATH+" : "NEFES+",
                        style: pw.TextStyle(
                          font: fontBold,
                          fontSize: 24,
                          color: PdfColors.teal900,
                        ),
                      ),
                      pw.Text(
                        isEn
                            ? "Official Health, Finance & Willpower Analytics Report"
                            : "Resmi Sağlık, Finans & İrade Analiz Raporu",
                        style: pw.TextStyle(
                          font: fontRegular,
                          fontSize: 10,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                  pw.Text(
                    DateFormat('dd.MM.yyyy HH:mm').format(DateTime.now()),
                    style: pw.TextStyle(
                      font: fontRegular,
                      fontSize: 10,
                      color: PdfColors.grey600,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 16),
              pw.Divider(color: PdfColors.teal200, thickness: 1.5),
              pw.SizedBox(height: 16),

              // Summary Metric Cards
              pw.Text(
                isEn ? "OVERALL PROGRESS & FINANCIAL SUMMARY" : "GENEL BAŞARI & FİNANSAL ÖZET",
                style: pw.TextStyle(font: fontBold, fontSize: 12, color: PdfColors.teal900),
              ),
              pw.SizedBox(height: 8),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  _buildPdfStatTile(
                    isEn ? "Clean Days" : "Temiz Gün",
                    "${data.cleanDays} ${isEn ? 'Days' : 'Gün'}",
                    fontBold,
                    fontRegular,
                  ),
                  _buildPdfStatTile(
                    isEn ? "Savings" : "Tasarruf",
                    CurrencyFormatter.format(data.savedMoney),
                    fontBold,
                    fontRegular,
                  ),
                  _buildPdfStatTile(
                    isEn ? "Avoided Cigs" : "İçilmeyen",
                    CurrencyFormatter.formatInteger(data.avoidedCigarettes, suffix: isEn ? 'Cigs' : 'Adet'),
                    fontBold,
                    fontRegular,
                  ),
                  _buildPdfStatTile(
                    isEn ? "Willpower Score" : "İrade Skoru",
                    "${data.willpowerScore}",
                    fontBold,
                    fontRegular,
                  ),
                ],
              ),
              pw.SizedBox(height: 20),

              // Chronic Exposure Analysis
              pw.Text(
                isEn ? "CLINICAL EXPOSURE & RESILIENCE ANALYSIS" : "KLİNİK MARUZİYET VE DİRENÇ ANALİZİ",
                style: pw.TextStyle(font: fontBold, fontSize: 12, color: PdfColors.teal900),
              ),
              pw.SizedBox(height: 8),
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: pw.BorderRadius.circular(8),
                  border: pw.Border.all(color: PdfColors.grey300),
                ),
                child: pw.Column(
                  children: [
                    _buildPdfRow(
                      isEn ? "Pack-Year Load:" : "Paket-Yıl Yükü:",
                      "${data.packYears.toStringAsFixed(1)} P-Y",
                      fontBold,
                      fontRegular,
                    ),
                    pw.SizedBox(height: 4),
                    _buildPdfRow(
                      isEn ? "Risk Level:" : "Risk Derecesi:",
                      _getLocalizedRiskLevel(data.exposureCategory, isEn),
                      fontBold,
                      fontRegular,
                    ),
                    pw.SizedBox(height: 4),
                    _buildPdfRow(
                      isEn ? "Clinical Recovery Factor:" : "Klinik İyileşme Faktörü:",
                      "%${(data.recoveryFactor * 100).toInt()}",
                      fontBold,
                      fontRegular,
                    ),
                    pw.SizedBox(height: 4),
                    _buildPdfRow(
                      isEn ? "Resisted Cravings:" : "Püskürtülen Kriz Sayısı:",
                      "${data.totalCrisesResisted} ${isEn ? 'Crises' : 'Kriz'}",
                      fontBold,
                      fontRegular,
                    ),
                    pw.SizedBox(height: 4),
                    _buildPdfRow(
                      isEn ? "Resilience Level:" : "Dayanıklılık Seviyesi:",
                      _getLocalizedResilienceTier(data.resilienceTier, isEn),
                      fontBold,
                      fontRegular,
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // 7-Day Mood Analytics Grid & Vector Chart
              pw.Text(
                isEn ? "LAST 7-DAY MOOD & WILLPOWER TREND" : "SON 7 GÜNLÜK MOD VE İRADE TRENDİ",
                style: pw.TextStyle(font: fontBold, fontSize: 12, color: PdfColors.teal900),
              ),
              pw.SizedBox(height: 8),

              // Vector Bar Chart Representation
              pw.Container(
                height: 90,
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.teal50,
                  borderRadius: pw.BorderRadius.circular(8),
                  border: pw.Border.all(color: PdfColors.teal200),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: recentMoods.map((m) {
                    final int level = (m['level'] as int?) ?? 3;
                    final String rawLabel = (m['label'] as String?) ?? 'Kararlı';
                    final String label = _getLocalizedMoodLabel(rawLabel, isEn);
                    final double barHeight = (level / 4.0) * 50.0;
                    final PdfColor barColor = level == 4
                        ? PdfColors.teal500
                        : level == 3
                            ? PdfColors.cyan500
                            : level == 2
                                ? PdfColors.orange400
                                : PdfColors.red400;

                    return pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.end,
                      children: [
                        pw.Container(
                          width: 22,
                          height: barHeight,
                          decoration: pw.BoxDecoration(
                            color: barColor,
                            borderRadius: pw.BorderRadius.circular(4),
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          label,
                          style: pw.TextStyle(font: fontRegular, fontSize: 8, color: PdfColors.grey800),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
              pw.SizedBox(height: 12),

              // Data Table
              pw.TableHelper.fromTextArray(
                context: context,
                headers: isEn ? <String>['Date', 'Mood Status', 'Score'] : <String>['Tarih', 'Mod Durumu', 'Seviye'],
                data: recentMoods.map((m) {
                  final DateTime dt = DateTime.tryParse(m['timestamp'] as String? ?? '') ?? DateTime.now();
                  final String dateStr = DateFormat('dd.MM.yyyy').format(dt);
                  final String rawLabel = (m['label'] as String?) ?? 'Not Specified';
                  final String label = _getLocalizedMoodLabel(rawLabel, isEn);
                  final int level = (m['level'] as int?) ?? 0;
                  return <String>[dateStr, label, '$level / 4'];
                }).toList(),
                headerStyle: pw.TextStyle(font: fontBold, fontSize: 9, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.teal800),
                cellStyle: pw.TextStyle(font: fontRegular, fontSize: 9),
                cellAlignment: pw.Alignment.center,
              ),

              pw.Spacer(),

              // Footer Note
              pw.Divider(color: PdfColors.grey300),
              pw.SizedBox(height: 4),
              pw.Center(
                child: pw.Text(
                  isEn
                      ? "This report was generated automatically by the Breath+ digital performance & discipline platform."
                      : "Bu rapor Nefes+ dijital performans & disiplin platformu tarafından otomatik oluşturulmuştur.",
                  style: pw.TextStyle(font: fontRegular, fontSize: 8, color: PdfColors.grey600),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static String _getLocalizedRiskLevel(String raw, bool isEn) {
    if (!isEn) return raw;
    if (raw.contains('Yüksek')) return 'High Exposure';
    if (raw.contains('Orta')) return 'Moderate Exposure';
    if (raw.contains('Düşük')) return 'Low Exposure';
    return raw;
  }

  static String _getLocalizedResilienceTier(String raw, bool isEn) {
    if (!isEn) return raw;
    if (raw.contains('Başlangıç')) return 'Beginner Tier';
    if (raw.contains('Orta')) return 'Intermediate Tier';
    if (raw.contains('İleri') || raw.contains('Çelik')) return 'Steel Will Tier';
    return raw;
  }

  static String _getLocalizedMoodLabel(String raw, bool isEn) {
    if (!isEn) return raw;
    switch (raw.toLowerCase()) {
      case 'güçlü':
        return 'Strong';
      case 'kararlı':
        return 'Stable';
      case 'zorlu':
        return 'Challenging';
      case 'hassas':
        return 'Vulnerable';
      default:
        return raw;
    }
  }

  /// Builds a lightweight full-page vector watermark rendered at strict 5% opacity
  static pw.Widget _buildVectorWatermark(pw.Font fontBold, bool isEn) {
    return pw.FullPage(
      ignoreMargins: true,
      child: pw.Center(
        child: pw.Opacity(
          opacity: 0.05,
          child: pw.Transform.rotateBox(
            angle: -0.25,
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Container(
                  width: 220,
                  height: 220,
                  decoration: pw.BoxDecoration(
                    shape: pw.BoxShape.circle,
                    border: pw.Border.all(color: PdfColors.teal900, width: 8),
                  ),
                  child: pw.Center(
                    child: pw.Text(
                      "0",
                      style: pw.TextStyle(
                        font: fontBold,
                        fontSize: 120,
                        color: PdfColors.teal900,
                      ),
                    ),
                  ),
                ),
                pw.SizedBox(height: 18),
                pw.Text(
                  isEn ? "BREATH+" : "NEFES+",
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 44,
                    letterSpacing: 8,
                    color: PdfColors.teal900,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  "OFFICIAL HEALTH & RECOVERY REPORT",
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 11,
                    letterSpacing: 4,
                    color: PdfColors.teal900,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static pw.Widget _buildPdfStatTile(String title, String value, pw.Font fontBold, pw.Font fontRegular) {
    return pw.Container(
      width: 110,
      padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(6),
        border: pw.Border.all(color: PdfColors.grey300),
      ),
      child: pw.Column(
        children: [
          pw.Text(title, style: pw.TextStyle(font: fontRegular, fontSize: 8, color: PdfColors.grey700)),
          pw.SizedBox(height: 2),
          pw.Text(value, style: pw.TextStyle(font: fontBold, fontSize: 11, color: PdfColors.teal900)),
        ],
      ),
    );
  }

  static pw.Widget _buildPdfRow(String label, String value, pw.Font fontBold, pw.Font fontRegular) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: pw.TextStyle(font: fontRegular, fontSize: 9, color: PdfColors.grey800)),
        pw.Text(value, style: pw.TextStyle(font: fontBold, fontSize: 9, color: PdfColors.black)),
      ],
    );
  }
}
