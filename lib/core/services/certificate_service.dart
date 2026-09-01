import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

class CertificateService {
  static Future<void> generateMasteryCertificate({
    required String userName,
    required DateTime startDate,
    required int daysReached,
  }) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.playfairDisplayBold();
    final normalFont = await PdfGoogleFonts.plusJakartaSansRegular();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(40),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.amber800, width: 5),
            ),
            child: pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.amber400, width: 2),
              ),
              child: pw.Center(
                child: pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Text(
                      'ZERO SMOKE',
                      style: pw.TextStyle(
                        font: font,
                        fontSize: 48,
                        color: PdfColors.amber900,
                      ),
                    ),
                    pw.SizedBox(height: 20),
                    pw.Text(
                      'USTALIK SERTİFİKASI',
                      style: pw.TextStyle(
                        font: font,
                        fontSize: 32,
                        color: PdfColors.black,
                      ),
                    ),
                    pw.SizedBox(height: 40),
                    pw.Text(
                      'Bu sertifika gururla şuna verilmektedir:',
                      style: pw.TextStyle(font: normalFont, fontSize: 16),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      userName.toUpperCase(),
                      style: pw.TextStyle(
                        font: font,
                        fontSize: 36,
                        color: PdfColors.black,
                      ),
                    ),
                    pw.SizedBox(height: 30),
                    pw.Text(
                      'Tam $daysReached gündür süren disiplinli ve kararlı duruşuyla,\nözgürlüğünü yeniden kazandığını ve iradesinin ustası olduğunu kanıtlamıştır.',
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(font: normalFont, fontSize: 18),
                    ),
                    pw.SizedBox(height: 50),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                      children: [
                        pw.Column(
                          children: [
                            pw.Container(width: 150, decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide()))),
                            pw.SizedBox(height: 5),
                            pw.Text('Başlangıç Tarihi: ${DateFormat('dd.MM.yyyy').format(startDate)}', style: pw.TextStyle(font: normalFont, fontSize: 12)),
                          ],
                        ),
                        pw.Column(
                          children: [
                            pw.Container(width: 150, decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide()))),
                            pw.SizedBox(height: 5),
                            pw.Text('Veriliş Tarihi: ${DateFormat('dd.MM.yyyy').format(DateTime.now())}', style: pw.TextStyle(font: normalFont, fontSize: 12)),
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

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'ZeroSmoke_Ustalik_Sertifikasi.pdf',
    );
  }
}
