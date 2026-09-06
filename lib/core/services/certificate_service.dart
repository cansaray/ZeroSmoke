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
  final Uint8List? scriptFontBytes;
  final Uint8List? serifTitleFontBytes;
  final Uint8List? serifBodyFontBytes;

  const CertificateParams({
    required this.userName,
    required this.startDate,
    required this.daysReached,
    required this.certificateTitle,
    required this.certificateDescription,
    this.scriptFontBytes,
    this.serifTitleFontBytes,
    this.serifBodyFontBytes,
  });
}

class CertificateService {
  static Uint8List? _cachedScriptFontBytes;
  static Uint8List? _cachedSerifTitleFontBytes;
  static Uint8List? _cachedSerifBodyFontBytes;

  /// Global Main-Thread Font Memory Cache
  static Future<void> preloadCertificateFonts() async {
    if (_cachedScriptFontBytes != null &&
        _cachedSerifTitleFontBytes != null &&
        _cachedSerifBodyFontBytes != null) {
      return;
    }
    try {
      final scriptFont = await PdfGoogleFonts.greatVibesRegular();
      final titleFont = await PdfGoogleFonts.cinzelBold();
      final bodyFont = await PdfGoogleFonts.cormorantGaramondMedium();
      _cachedScriptFontBytes = (scriptFont as pw.TtfFont).data.buffer.asUint8List();
      _cachedSerifTitleFontBytes = (titleFont as pw.TtfFont).data.buffer.asUint8List();
      _cachedSerifBodyFontBytes = (bodyFont as pw.TtfFont).data.buffer.asUint8List();
    } catch (e) {
      debugPrint('Certificate font preloading fallback: $e');
    }
  }

  /// Formats name: First Name(s) Title Case, Last Name Strict UPPERCASE (e.g. "Kadir CANSARAY")
  static String formatRecipientName(String rawName) {
    final List<String> tokens = rawName.trim().split(RegExp(r'\s+'));
    if (tokens.isEmpty) return rawName;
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

  /// Compiles a gold-leaf calligraphic certificate PDF in a background isolate with zero I/O delays
  static Future<Uint8List> generateCertificatePdfBytes(CertificateParams params) async {
    await preloadCertificateFonts();
    final enrichedParams = CertificateParams(
      userName: params.userName,
      startDate: params.startDate,
      daysReached: params.daysReached,
      certificateTitle: params.certificateTitle,
      certificateDescription: params.certificateDescription,
      scriptFontBytes: params.scriptFontBytes ?? _cachedScriptFontBytes,
      serifTitleFontBytes: params.serifTitleFontBytes ?? _cachedSerifTitleFontBytes,
      serifBodyFontBytes: params.serifBodyFontBytes ?? _cachedSerifBodyFontBytes,
    );
    return compute(_compileCertificateIsolate, enrichedParams);
  }

  static Future<Uint8List> generateMasteryCertificate({
    required String userName,
    required DateTime startDate,
    required int daysReached,
    String certificateTitle = 'Özgürlük Sertifikası',
    String certificateDescription = 'Sigarasız sağlıklı bir yaşama adım atarak iradenizi kanıtladınız.',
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

  /// Rasterizes PDF bytes into a custom DPI PNG image byte array (150 DPI or 300 DPI)
  static Future<Uint8List> exportCertificateAsImageBytes(Uint8List pdfBytes, {int dpi = 300}) async {
    final Map<String, dynamic> args = <String, dynamic>{
      'pdfBytes': pdfBytes,
      'dpi': dpi,
    };
    return compute(_rasterizePdfIsolate, args);
  }

  static Future<Uint8List> _rasterizePdfIsolate(Map<String, dynamic> args) async {
    final Uint8List pdfBytes = args['pdfBytes'] as Uint8List;
    final int dpi = args['dpi'] as int;

    await for (final PdfRaster page in Printing.raster(pdfBytes, pages: <int>[0], dpi: dpi.toDouble())) {
      final Uint8List imageBytes = await page.toPng();
      return imageBytes;
    }
    throw Exception('Görsel dönüştürme başarısız.');
  }

  /// Background isolate compiling A4 Landscape Tiered Calligraphy PDF with Vector QR Verification
  static Future<Uint8List> _compileCertificateIsolate(CertificateParams params) async {
    final pdf = pw.Document();

    pw.Font scriptFont;
    pw.Font serifTitleFont;
    pw.Font serifBodyFont;

    try {
      if (params.scriptFontBytes != null &&
          params.serifTitleFontBytes != null &&
          params.serifBodyFontBytes != null) {
        scriptFont = pw.Font.ttf(ByteData.sublistView(params.scriptFontBytes!));
        serifTitleFont = pw.Font.ttf(ByteData.sublistView(params.serifTitleFontBytes!));
        serifBodyFont = pw.Font.ttf(ByteData.sublistView(params.serifBodyFontBytes!));
      } else {
        scriptFont = await PdfGoogleFonts.greatVibesRegular();
        serifTitleFont = await PdfGoogleFonts.cinzelBold();
        serifBodyFont = await PdfGoogleFonts.cormorantGaramondMedium();
      }
    } catch (_) {
      scriptFont = pw.Font.timesBoldItalic();
      serifTitleFont = pw.Font.timesBold();
      serifBodyFont = pw.Font.times();
    }

    // Metallic Gold Leaf Colors
    final goldPrimary = PdfColor.fromHex('#D4AF37');
    final goldBright = PdfColor.fromHex('#F5D77F');
    final goldDark = PdfColor.fromHex('#AA771C');
    final obsidianBackground = PdfColor.fromHex('#0B0E14');

    final bool isImperialTier = params.daysReached >= 365;

    final String certId = 'cert_${params.daysReached}_${params.startDate.millisecondsSinceEpoch}';
    final String utcTimestamp = DateTime.now().toUtc().toIso8601String();
    final String verificationPayload =
        'zerosmoke://verify?certId=$certId&user=${Uri.encodeComponent(params.userName)}&timestamp=$utcTimestamp';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: pw.EdgeInsets.zero,
        build: (pw.Context context) {
          return pw.Container(
            color: isImperialTier ? obsidianBackground : PdfColors.white,
            padding: const pw.EdgeInsets.all(24),
            child: pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: goldPrimary, width: 3),
                gradient: pw.LinearGradient(
                  begin: pw.Alignment.topLeft,
                  end: pw.Alignment.bottomRight,
                  colors: <PdfColor>[
                    isImperialTier ? obsidianBackground : PdfColors.white,
                    PdfColor(goldBright.red, goldBright.green, goldBright.blue, 0.02).flatten(background: isImperialTier ? obsidianBackground : PdfColors.white),
                  ],
                ),
              ),
              child: pw.Container(
                padding: const pw.EdgeInsets.all(24),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: goldBright, width: 1.5),
                ),
                child: pw.Stack(
                  children: <pw.Widget>[
                    _buildGuillocheFiligreeCorner(goldBright, isTop: true, isLeft: true),
                    _buildGuillocheFiligreeCorner(goldBright, isTop: true, isLeft: false),
                    _buildGuillocheFiligreeCorner(goldBright, isTop: false, isLeft: true),
                    _buildGuillocheFiligreeCorner(goldBright, isTop: false, isLeft: false),

                    _buildTieredCornerFlourish(goldPrimary, goldBright, params.daysReached, isTop: true, isLeft: true),
                    _buildTieredCornerFlourish(goldPrimary, goldBright, params.daysReached, isTop: true, isLeft: false),
                    _buildTieredCornerFlourish(goldPrimary, goldBright, params.daysReached, isTop: false, isLeft: true),
                    _buildTieredCornerFlourish(goldPrimary, goldBright, params.daysReached, isTop: false, isLeft: false),

                    pw.Positioned(
                      bottom: 0,
                      left: 0,
                      child: pw.Container(
                        padding: const pw.EdgeInsets.all(4),
                        decoration: pw.BoxDecoration(
                          color: isImperialTier ? obsidianBackground : PdfColors.white,
                          border: pw.Border.all(color: goldPrimary),
                          borderRadius: pw.BorderRadius.circular(4),
                        ),
                        child: pw.BarcodeWidget(
                          barcode: pw.Barcode.qrCode(),
                          data: verificationPayload,
                          width: 44,
                          height: 44,
                          color: isImperialTier ? goldBright : goldDark,
                        ),
                      ),
                    ),

                    pw.Center(
                      child: pw.Column(
                        mainAxisAlignment: pw.MainAxisAlignment.center,
                        children: <pw.Widget>[
                          pw.Text(
                            'ZeroSmoke',
                            style: pw.TextStyle(
                              font: serifTitleFont,
                              fontSize: 28,
                              letterSpacing: 4,
                              color: isImperialTier ? goldBright : goldDark,
                            ),
                          ),
                          pw.SizedBox(height: 6),

                          pw.Text(
                            params.certificateTitle.toUpperCase(),
                            style: pw.TextStyle(
                              font: serifTitleFont,
                              fontSize: 22,
                              letterSpacing: 2,
                              color: isImperialTier ? PdfColors.white : PdfColors.black,
                            ),
                          ),
                          pw.SizedBox(height: 18),

                          pw.Text(
                            'Bu sertifika yüksek irade ve disiplininden dolayı gururla takdim olunur:',
                            style: pw.TextStyle(
                              font: serifBodyFont,
                              fontSize: 13,
                              color: isImperialTier ? PdfColors.grey400 : PdfColors.grey700,
                            ),
                          ),
                          pw.SizedBox(height: 12),

                          pw.Text(
                            formatRecipientName(params.userName),
                            style: pw.TextStyle(
                              font: scriptFont,
                              fontSize: 48,
                              color: isImperialTier ? goldBright : goldDark,
                            ),
                          ),
                          pw.SizedBox(height: 14),

                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(horizontal: 48),
                            child: pw.Text(
                              params.certificateDescription,
                              textAlign: pw.TextAlign.center,
                              style: pw.TextStyle(
                                font: serifBodyFont,
                                fontSize: 14,
                                height: 1.4,
                                color: isImperialTier ? PdfColors.grey300 : PdfColors.grey800,
                              ),
                            ),
                          ),
                          pw.SizedBox(height: 28),

                          pw.Row(
                            mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                            children: <pw.Widget>[
                              pw.Column(
                                children: <pw.Widget>[
                                  pw.Container(
                                    width: 140,
                                    decoration: pw.BoxDecoration(
                                      border: pw.Border(
                                        bottom: pw.BorderSide(color: goldPrimary),
                                      ),
                                    ),
                                  ),
                                  pw.SizedBox(height: 4),
                                  pw.Text(
                                    'Başlangıç: ${DateFormat('dd.MM.yyyy').format(params.startDate)}',
                                    style: pw.TextStyle(
                                      font: serifBodyFont,
                                      fontSize: 11,
                                      color: isImperialTier ? PdfColors.grey400 : PdfColors.grey700,
                                    ),
                                  ),
                                ],
                              ),

                              _buildGoldLeafSeal(goldPrimary, goldBright, params.daysReached),

                              pw.Column(
                                children: <pw.Widget>[
                                  pw.Container(
                                    width: 140,
                                    decoration: pw.BoxDecoration(
                                      border: pw.Border(
                                        bottom: pw.BorderSide(color: goldPrimary),
                                      ),
                                    ),
                                  ),
                                  pw.SizedBox(height: 4),
                                  pw.Text(
                                    'Düzenleme: ${DateFormat('dd.MM.yyyy').format(DateTime.now())}',
                                    style: pw.TextStyle(
                                      font: serifBodyFont,
                                      fontSize: 11,
                                      color: isImperialTier ? PdfColors.grey400 : PdfColors.grey700,
                                    ),
                                  ),
                                ],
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
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildGuillocheFiligreeCorner(
    PdfColor color, {
    required bool isTop,
    required bool isLeft,
  }) {
    final filigreeColor = PdfColor(color.red, color.green, color.blue, 0.04);

    return pw.Positioned(
      top: isTop ? 10 : null,
      bottom: !isTop ? 10 : null,
      left: isLeft ? 10 : null,
      right: !isLeft ? 10 : null,
      child: pw.Container(
        width: 60,
        height: 60,
        decoration: pw.BoxDecoration(
          shape: pw.BoxShape.circle,
          border: pw.Border.all(color: filigreeColor, width: 0.8),
        ),
        child: pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Container(
            decoration: pw.BoxDecoration(
              shape: pw.BoxShape.circle,
              border: pw.Border.all(color: filigreeColor, width: 0.5),
            ),
          ),
        ),
      ),
    );
  }

  static pw.Widget _buildTieredCornerFlourish(
    PdfColor primary,
    PdfColor bright,
    int daysReached, {
    required bool isTop,
    required bool isLeft,
  }) {
    if (daysReached >= 1000) {
      return pw.Positioned(
        top: isTop ? 0 : null,
        bottom: !isTop ? 0 : null,
        left: isLeft ? 0 : null,
        right: !isLeft ? 0 : null,
        child: pw.Container(
          width: 44,
          height: 44,
          decoration: pw.BoxDecoration(
            border: pw.Border(
              top: isTop ? pw.BorderSide(color: primary, width: 3) : pw.BorderSide.none,
              bottom: !isTop ? pw.BorderSide(color: primary, width: 3) : pw.BorderSide.none,
              left: isLeft ? pw.BorderSide(color: primary, width: 3) : pw.BorderSide.none,
              right: !isLeft ? pw.BorderSide(color: primary, width: 3) : pw.BorderSide.none,
            ),
          ),
          child: pw.Padding(
            padding: const pw.EdgeInsets.all(4),
            child: pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border(
                  top: isTop ? pw.BorderSide(color: bright, width: 1.5) : pw.BorderSide.none,
                  bottom: !isTop ? pw.BorderSide(color: bright, width: 1.5) : pw.BorderSide.none,
                  left: isLeft ? pw.BorderSide(color: bright, width: 1.5) : pw.BorderSide.none,
                  right: !isLeft ? pw.BorderSide(color: bright, width: 1.5) : pw.BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      );
    } else if (daysReached >= 365) {
      return pw.Positioned(
        top: isTop ? 0 : null,
        bottom: !isTop ? 0 : null,
        left: isLeft ? 0 : null,
        right: !isLeft ? 0 : null,
        child: pw.Container(
          width: 36,
          height: 36,
          decoration: pw.BoxDecoration(
            border: pw.Border(
              top: isTop ? pw.BorderSide(color: primary, width: 2.5) : pw.BorderSide.none,
              bottom: !isTop ? pw.BorderSide(color: primary, width: 2.5) : pw.BorderSide.none,
              left: isLeft ? pw.BorderSide(color: primary, width: 2.5) : pw.BorderSide.none,
              right: !isLeft ? pw.BorderSide(color: primary, width: 2.5) : pw.BorderSide.none,
            ),
          ),
        ),
      );
    } else {
      return pw.Positioned(
        top: isTop ? 0 : null,
        bottom: !isTop ? 0 : null,
        left: isLeft ? 0 : null,
        right: !isLeft ? 0 : null,
        child: pw.Container(
          width: 28,
          height: 28,
          decoration: pw.BoxDecoration(
            border: pw.Border(
              top: isTop ? pw.BorderSide(color: primary, width: 1.5) : pw.BorderSide.none,
              bottom: !isTop ? pw.BorderSide(color: primary, width: 1.5) : pw.BorderSide.none,
              left: isLeft ? pw.BorderSide(color: primary, width: 1.5) : pw.BorderSide.none,
              right: !isLeft ? pw.BorderSide(color: primary, width: 1.5) : pw.BorderSide.none,
            ),
          ),
        ),
      );
    }
  }

  static pw.Widget _buildGoldLeafSeal(PdfColor primary, PdfColor bright, int days) {
    final crimsonDark = PdfColor.fromHex('#8B0000');
    final crimsonLight = PdfColor.fromHex('#B22222');
    const shimmerSheen = PdfColor(1.0, 1.0, 1.0, 0.12);

    return pw.Container(
      width: 70,
      height: 75,
      child: pw.Stack(
        alignment: pw.Alignment.topCenter,
        children: <pw.Widget>[
          pw.Positioned(
            top: 22,
            left: 0,
            child: pw.SizedBox(
              width: 70,
              height: 50,
              child: pw.Stack(
                children: <pw.Widget>[
                  pw.Positioned(
                    top: 0,
                    left: 10,
                    child: pw.SizedBox(
                      width: 22,
                      height: 32,
                      child: pw.Polygon(
                        points: <PdfPoint>[
                          const PdfPoint(0, 32),
                          const PdfPoint(18, 32),
                          const PdfPoint(22, 0),
                          const PdfPoint(9, 8),
                          const PdfPoint(0, 0),
                        ],
                        fillColor: crimsonDark,
                      ),
                    ),
                  ),

                  pw.Positioned(
                    top: 0,
                    right: 10,
                    child: pw.SizedBox(
                      width: 22,
                      height: 32,
                      child: pw.Polygon(
                        points: <PdfPoint>[
                          const PdfPoint(4, 32),
                          const PdfPoint(22, 32),
                          const PdfPoint(22, 0),
                          const PdfPoint(13, 8),
                          const PdfPoint(0, 0),
                        ],
                        fillColor: crimsonLight,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          pw.Positioned(
            top: 0,
            left: 5,
            child: pw.Container(
              width: 60,
              height: 60,
              decoration: pw.BoxDecoration(
                shape: pw.BoxShape.circle,
                color: primary,
                border: pw.Border.all(color: bright, width: 2),
                boxShadow: const <pw.BoxShadow>[
                  pw.BoxShadow(
                    blurRadius: 4,
                  ),
                ],
              ),
              child: pw.Stack(
                alignment: pw.Alignment.center,
                children: <pw.Widget>[
                  pw.Positioned(
                    top: 6,
                    left: 6,
                    child: pw.SizedBox(
                      width: 48,
                      height: 48,
                      child: pw.ClipOval(
                        child: pw.Polygon(
                          points: <PdfPoint>[
                            const PdfPoint(0, 28),
                            const PdfPoint(28, 48),
                            const PdfPoint(48, 20),
                            const PdfPoint(20, 0),
                          ],
                          fillColor: shimmerSheen,
                        ),
                      ),
                    ),
                  ),

                  pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    children: <pw.Widget>[
                      pw.Text(
                        days == 0 ? '1 SAAT' : '$days GÜN',
                        style: const pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.white,
                        ),
                      ),
                      pw.Text(
                        'ÖZGÜR',
                        style: pw.TextStyle(
                          fontSize: 8,
                          color: bright,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
