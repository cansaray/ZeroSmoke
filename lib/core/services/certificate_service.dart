import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class CertificateParams {
  final String userName;
  final DateTime startDate;
  final int daysReached;
  final String certificateTitle;
  final String certificateDescription;
  final Uint8List? titleFontBytes;
  final Uint8List? nameFontBytes;
  final Uint8List? bodyFontBytes;
  final Uint8List? monoFontBytes;

  const CertificateParams({
    required this.userName,
    required this.startDate,
    required this.daysReached,
    required this.certificateTitle,
    required this.certificateDescription,
    this.titleFontBytes,
    this.nameFontBytes,
    this.bodyFontBytes,
    this.monoFontBytes,
  });
}

class CertificateService {
  static Uint8List? _cachedTitleFontBytes;
  static Uint8List? _cachedNameFontBytes;
  static Uint8List? _cachedBodyFontBytes;
  static Uint8List? _cachedMonoFontBytes;

  /// Global Main-Thread Font Memory Cache
  static Future<void> preloadCertificateFonts() async {
    if (_cachedTitleFontBytes != null &&
        _cachedNameFontBytes != null &&
        _cachedBodyFontBytes != null &&
        _cachedMonoFontBytes != null) {
      return;
    }
    try {
      final titleFont = await PdfGoogleFonts.montserratBold();
      final nameFont = await PdfGoogleFonts.montserratExtraBold();
      final bodyFont = await PdfGoogleFonts.interMedium();
      final monoFont = await PdfGoogleFonts.jetBrainsMonoMedium();

      _cachedTitleFontBytes = (titleFont as pw.TtfFont).data.buffer.asUint8List();
      _cachedNameFontBytes = (nameFont as pw.TtfFont).data.buffer.asUint8List();
      _cachedBodyFontBytes = (bodyFont as pw.TtfFont).data.buffer.asUint8List();
      _cachedMonoFontBytes = (monoFont as pw.TtfFont).data.buffer.asUint8List();
    } catch (e) {
      debugPrint('Certificate font preloading fallback: $e');
    }
  }

  /// Formats name: First Name(s) Title Case, Last Name Strict UPPERCASE (e.g. "Kadir CANSARAY")
  static String formatRecipientName(String rawName) {
    final List<String> tokens = rawName.trim().split(RegExp(r'\s+'));
    if (tokens.isEmpty) return rawName.toUpperCase();
    if (tokens.length == 1) {
      return tokens.first.toUpperCase();
    }
    final String lastName = tokens.last.toUpperCase();
    final String firstNames = tokens.sublist(0, tokens.length - 1).map((String name) {
      if (name.isEmpty) return name;
      return name[0].toUpperCase() + name.substring(1).toLowerCase();
    }).join(' ');
    return '$firstNames $lastName';
  }

  /// Compiles a Dark Glassmorphic certificate PDF in a background isolate with pre-cached fonts
  static Future<Uint8List> generateCertificatePdfBytes(CertificateParams params) async {
    await preloadCertificateFonts();
    final enrichedParams = CertificateParams(
      userName: params.userName,
      startDate: params.startDate,
      daysReached: params.daysReached,
      certificateTitle: params.certificateTitle,
      certificateDescription: params.certificateDescription,
      titleFontBytes: params.titleFontBytes ?? _cachedTitleFontBytes,
      nameFontBytes: params.nameFontBytes ?? _cachedNameFontBytes,
      bodyFontBytes: params.bodyFontBytes ?? _cachedBodyFontBytes,
      monoFontBytes: params.monoFontBytes ?? _cachedMonoFontBytes,
    );
    return compute(_compileCertificateIsolate, enrichedParams);
  }

  static Future<Uint8List> generateMasteryCertificate({
    required String userName,
    required DateTime startDate,
    required int daysReached,
    String certificateTitle = 'Özgürlük Sertifikası',
    String certificateDescription = 'Sigarasız sağlıklı bir yaşama adım atarak iradenizi ve kararlılığınızı kanıtladınız.',
  }) async {
    return generateCertificatePdfBytes(
      CertificateParams(
        userName: userName,
        startDate: startDate,
        daysReached: daysReached,
        certificateTitle: certificateTitle,
        certificateDescription: certificateDescription,
      ),
    );
  }

  /// Triggers standard printing layout sheet
  static Future<void> printCertificate(CertificateParams params) async {
    final Uint8List pdfBytes = await generateCertificatePdfBytes(params);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
      name: 'ZeroSmoke_${params.certificateTitle.replaceAll(' ', '_')}.pdf',
    );
  }

  /// Rasterizes PDF bytes into a custom DPI PNG image byte array on the main isolate to prevent channel errors
  static Future<Uint8List> exportCertificateAsImageBytes(Uint8List pdfBytes, {int dpi = 300}) async {
    await for (final PdfRaster page in Printing.raster(pdfBytes, pages: <int>[0], dpi: dpi.toDouble())) {
      final Uint8List imageBytes = await page.toPng();
      return imageBytes;
    }
    throw Exception('Görsel dönüştürme başarısız.');
  }

  /// Background isolate compiling A4 Landscape Dark Glassmorphic PDF with Digital Verification ID & QR Code
  static Future<Uint8List> _compileCertificateIsolate(CertificateParams params) async {
    final pdf = pw.Document();

    pw.Font titleFont;
    pw.Font nameFont;
    pw.Font bodyFont;
    pw.Font monoFont;

    try {
      if (params.titleFontBytes != null &&
          params.nameFontBytes != null &&
          params.bodyFontBytes != null &&
          params.monoFontBytes != null) {
        titleFont = pw.Font.ttf(ByteData.sublistView(params.titleFontBytes!));
        nameFont = pw.Font.ttf(ByteData.sublistView(params.nameFontBytes!));
        bodyFont = pw.Font.ttf(ByteData.sublistView(params.bodyFontBytes!));
        monoFont = pw.Font.ttf(ByteData.sublistView(params.monoFontBytes!));
      } else {
        titleFont = pw.Font.helveticaBold();
        nameFont = pw.Font.helveticaBold();
        bodyFont = pw.Font.helvetica();
        monoFont = pw.Font.courierBold();
      }
    } catch (_) {
      titleFont = pw.Font.helveticaBold();
      nameFont = pw.Font.helveticaBold();
      bodyFont = pw.Font.helvetica();
      monoFont = pw.Font.courierBold();
    }

    // Futuristic Dark Glassmorphism Palette
    final bgDark = PdfColor.fromHex('#0B0E14');
    final cardDark = PdfColor.fromHex('#111827');
    final cyanNeon = PdfColor.fromHex('#00D4FF');
    final greenNeon = PdfColor.fromHex('#00E676');
    final slateBorder = PdfColor.fromHex('#1E293B');
    final slateLight = PdfColor.fromHex('#F8FAFC');
    final slateMuted = PdfColor.fromHex('#94A3B8');
    final slateBody = PdfColor.fromHex('#CBD5E1');

    final String certId = 'ZS-${params.daysReached}D-${params.startDate.millisecondsSinceEpoch.toString().padLeft(12, '0').substring(4, 10)}';
    final String utcTimestamp = DateTime.now().toUtc().toIso8601String();
    final String verificationPayload =
        'zerosmoke://verify?certId=$certId&user=${Uri.encodeComponent(params.userName)}&timestamp=$utcTimestamp';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: pw.EdgeInsets.zero,
        build: (pw.Context context) {
          return pw.Container(
            color: bgDark,
            padding: const pw.EdgeInsets.all(20),
            child: pw.Container(
              decoration: pw.BoxDecoration(
                color: cardDark,
                borderRadius: pw.BorderRadius.circular(16),
                border: pw.Border.all(color: cyanNeon, width: 1.5),
              ),
              child: pw.Container(
                margin: const pw.EdgeInsets.all(8),
                padding: const pw.EdgeInsets.symmetric(horizontal: 28, vertical: 20),
                decoration: pw.BoxDecoration(
                  borderRadius: pw.BorderRadius.circular(12),
                  border: pw.Border.all(color: slateBorder, width: 1),
                ),
                child: pw.Stack(
                  children: <pw.Widget>[
                    // Corner Tech Brackets (L-shapes)
                    _buildCornerBracket(cyanNeon, isTop: true, isLeft: true),
                    _buildCornerBracket(cyanNeon, isTop: true, isLeft: false),
                    _buildCornerBracket(cyanNeon, isTop: false, isLeft: true),
                    _buildCornerBracket(cyanNeon, isTop: false, isLeft: false),

                    pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: <pw.Widget>[
                        // Top Header / Brand
                        pw.Column(
                          children: <pw.Widget>[
                            pw.Row(
                              mainAxisAlignment: pw.MainAxisAlignment.center,
                              children: <pw.Widget>[
                                pw.Container(width: 30, height: 1.5, color: cyanNeon),
                                pw.SizedBox(width: 8),
                                pw.Text(
                                  'ZEROSMOKE',
                                  style: pw.TextStyle(
                                    font: monoFont,
                                    fontSize: 14,
                                    letterSpacing: 6,
                                    color: cyanNeon,
                                  ),
                                ),
                                pw.SizedBox(width: 8),
                                pw.Container(width: 30, height: 1.5, color: cyanNeon),
                              ],
                            ),
                            pw.SizedBox(height: 10),
                            pw.Text(
                              params.certificateTitle.toUpperCase(),
                              style: pw.TextStyle(
                                font: titleFont,
                                fontSize: 24,
                                letterSpacing: 3,
                                color: slateLight,
                              ),
                            ),
                            pw.SizedBox(height: 6),
                            pw.Text(
                              'BU SERTİFİKA YÜKSEK İRADE VE KARARLILIKLA ELDE EDİLEN BAŞARI ANISINA VERİLMİŞTİR',
                              style: pw.TextStyle(
                                font: bodyFont,
                                fontSize: 9,
                                letterSpacing: 1.5,
                                color: slateMuted,
                              ),
                            ),
                          ],
                        ),

                        // Center Recipient Name & Description
                        pw.Column(
                          children: <pw.Widget>[
                            pw.Container(
                              padding: const pw.EdgeInsets.symmetric(horizontal: 24, vertical: 6),
                              decoration: pw.BoxDecoration(
                                border: pw.Border(
                                  bottom: pw.BorderSide(color: cyanNeon, width: 2),
                                ),
                              ),
                              child: pw.Text(
                                formatRecipientName(params.userName),
                                textAlign: pw.TextAlign.center,
                                style: pw.TextStyle(
                                  font: nameFont,
                                  fontSize: 34,
                                  letterSpacing: 1.5,
                                  color: slateLight,
                                ),
                              ),
                            ),
                            pw.SizedBox(height: 14),
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(horizontal: 40),
                              child: pw.Text(
                                params.certificateDescription,
                                textAlign: pw.TextAlign.center,
                                style: pw.TextStyle(
                                  font: bodyFont,
                                  fontSize: 12,
                                  height: 1.4,
                                  color: slateBody,
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Bottom Footer Row
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: pw.CrossAxisAlignment.end,
                          children: <pw.Widget>[
                            // Left: Dates
                            pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: <pw.Widget>[
                                pw.Text(
                                  'BAŞLANGIÇ: ${DateFormat('dd.MM.yyyy').format(params.startDate)}',
                                  style: pw.TextStyle(
                                    font: monoFont,
                                    fontSize: 9,
                                    color: slateMuted,
                                  ),
                                ),
                                pw.SizedBox(height: 4),
                                pw.Text(
                                  'DÜZENLEME: ${DateFormat('dd.MM.yyyy').format(DateTime.now())}',
                                  style: pw.TextStyle(
                                    font: monoFont,
                                    fontSize: 9,
                                    color: slateMuted,
                                  ),
                                ),
                              ],
                            ),

                            // Center Badge
                            pw.Container(
                              padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: pw.BoxDecoration(
                                color: bgDark,
                                borderRadius: pw.BorderRadius.circular(8),
                                border: pw.Border.all(color: greenNeon, width: 1.2),
                              ),
                              child: pw.Row(
                                mainAxisSize: pw.MainAxisSize.min,
                                children: <pw.Widget>[
                                  pw.Container(
                                    width: 8,
                                    height: 8,
                                    decoration: pw.BoxDecoration(
                                      color: greenNeon,
                                      shape: pw.BoxShape.circle,
                                    ),
                                  ),
                                  pw.SizedBox(width: 8),
                                  pw.Text(
                                    params.daysReached == 0 ? '1 SAAT SİGARASIZ' : '${params.daysReached} GÜN SİGARASIZ ÖZGÜR YAŞAM',
                                    style: pw.TextStyle(
                                      font: monoFont,
                                      fontSize: 10,
                                      color: greenNeon,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Right: QR Code & ID
                            pw.Row(
                              crossAxisAlignment: pw.CrossAxisAlignment.center,
                              children: <pw.Widget>[
                                pw.Column(
                                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                                  children: <pw.Widget>[
                                    pw.Text(
                                      'VERIFIED ID',
                                      style: pw.TextStyle(
                                        font: monoFont,
                                        fontSize: 8,
                                        color: slateMuted,
                                      ),
                                    ),
                                    pw.SizedBox(height: 2),
                                    pw.Text(
                                      certId,
                                      style: pw.TextStyle(
                                        font: monoFont,
                                        fontSize: 9,
                                        color: cyanNeon,
                                      ),
                                    ),
                                  ],
                                ),
                                pw.SizedBox(width: 8),
                                pw.Container(
                                  padding: const pw.EdgeInsets.all(3),
                                  decoration: pw.BoxDecoration(
                                    color: bgDark,
                                    borderRadius: pw.BorderRadius.circular(4),
                                    border: pw.Border.all(color: cyanNeon, width: 1),
                                  ),
                                  child: pw.BarcodeWidget(
                                    barcode: pw.Barcode.qrCode(),
                                    data: verificationPayload,
                                    width: 36,
                                    height: 36,
                                    color: cyanNeon,
                                    backgroundColor: bgDark,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildCornerBracket(
    PdfColor color, {
    required bool isTop,
    required bool isLeft,
  }) {
    const double size = 18;
    const double thickness = 2;

    return pw.Positioned(
      top: isTop ? 0 : null,
      bottom: !isTop ? 0 : null,
      left: isLeft ? 0 : null,
      right: !isLeft ? 0 : null,
      child: pw.Container(
        width: size,
        height: size,
        child: pw.Stack(
          children: <pw.Widget>[
            pw.Positioned(
              top: isTop ? 0 : null,
              bottom: !isTop ? 0 : null,
              left: isLeft ? 0 : null,
              right: !isLeft ? 0 : null,
              child: pw.Container(
                width: size,
                height: thickness,
                color: color,
              ),
            ),
            pw.Positioned(
              top: isTop ? 0 : null,
              bottom: !isTop ? 0 : null,
              left: isLeft ? 0 : null,
              right: !isLeft ? 0 : null,
              child: pw.Container(
                width: thickness,
                height: size,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
