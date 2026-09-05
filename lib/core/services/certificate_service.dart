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

  const CertificateParams({
    required this.userName,
    required this.startDate,
    required this.daysReached,
    required this.certificateTitle,
    required this.certificateDescription,
  });
}

class CertificateService {
  /// Compiles a gold-leaf calligraphic certificate PDF in a background isolate
  static Future<Uint8List> generateCertificatePdfBytes(CertificateParams params) async {
    return compute(_compileCertificateIsolate, params);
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

  /// Background isolate compiling A4 Landscape Tiered Calligraphy PDF with Vector QR Verification
  static Future<Uint8List> _compileCertificateIsolate(CertificateParams params) async {
    final pdf = pw.Document();

    // Dual-Font Harmonized Typography Setup
    final scriptFont = await PdfGoogleFonts.greatVibesRegular();
    final serifTitleFont = await PdfGoogleFonts.cinzelBold();
    final serifBodyFont = await PdfGoogleFonts.cormorantGaramondMedium();

    // Metallic Gold Leaf Colors
    final goldPrimary = PdfColor.fromHex('#D4AF37');
    final goldBright = PdfColor.fromHex('#F5D77F');
    final goldDark = PdfColor.fromHex('#AA771C');
    final obsidianBackground = PdfColor.fromHex('#0B0E14');

    final bool isImperialTier = params.daysReached >= 365;

    // Cryptographic & Time-Stamped Verification Payload Schema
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
              ),
              child: pw.Container(
                padding: const pw.EdgeInsets.all(24),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: goldBright, width: 1.5),
                ),
                child: pw.Stack(
                  children: <pw.Widget>[
                    // Baroque Corner Flourish Accents
                    _buildCornerFlourish(goldPrimary, isTop: true, isLeft: true),
                    _buildCornerFlourish(goldPrimary, isTop: true, isLeft: false),
                    _buildCornerFlourish(goldPrimary, isTop: false, isLeft: true),
                    _buildCornerFlourish(goldPrimary, isTop: false, isLeft: false),

                    // Vector Verification QR Code (Bottom-Left Corner)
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

                    // Main Certificate Content
                    pw.Center(
                      child: pw.Column(
                        mainAxisAlignment: pw.MainAxisAlignment.center,
                        children: <pw.Widget>[
                          // App Branding Header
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

                          // Dynamic Milestone Title in High-Contrast Editorial Serif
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

                          // Recipient Name in Ultra-Elegant Master Calligraphy Script Font
                          pw.Text(
                            params.userName,
                            style: pw.TextStyle(
                              font: scriptFont,
                              fontSize: 50,
                              color: isImperialTier ? goldBright : goldDark,
                            ),
                          ),
                          pw.SizedBox(height: 14),

                          // Milestone Description Body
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

                          // Bottom Signatures & Gold Seal
                          pw.Row(
                            mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                            children: <pw.Widget>[
                              // Start Date Column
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

                              // Shimmering Gold-Leaf Seal Graphic
                              _buildGoldLeafSeal(goldPrimary, goldBright, params.daysReached),

                              // Issue Date Column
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

  static pw.Widget _buildCornerFlourish(PdfColor color, {required bool isTop, required bool isLeft}) {
    return pw.Positioned(
      top: isTop ? 0 : null,
      bottom: !isTop ? 0 : null,
      left: isLeft ? 0 : null,
      right: !isLeft ? 0 : null,
      child: pw.Container(
        width: 30,
        height: 30,
        decoration: pw.BoxDecoration(
          border: pw.Border(
            top: isTop ? pw.BorderSide(color: color, width: 2) : pw.BorderSide.none,
            bottom: !isTop ? pw.BorderSide(color: color, width: 2) : pw.BorderSide.none,
            left: isLeft ? pw.BorderSide(color: color, width: 2) : pw.BorderSide.none,
            right: !isLeft ? pw.BorderSide(color: color, width: 2) : pw.BorderSide.none,
          ),
        ),
      ),
    );
  }

  static pw.Widget _buildGoldLeafSeal(PdfColor primary, PdfColor bright, int days) {
    return pw.Container(
      width: 60,
      height: 60,
      decoration: pw.BoxDecoration(
        shape: pw.BoxShape.circle,
        color: primary,
        border: pw.Border.all(color: bright, width: 2),
      ),
      child: pw.Center(
        child: pw.Column(
          mainAxisAlignment: pw.MainAxisAlignment.center,
          children: <pw.Widget>[
            pw.Text(
              '$days GÜN',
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
      ),
    );
  }
}
