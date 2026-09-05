import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:printing/printing.dart';
import '../../../../core/services/certificate_service.dart';
import '../../../../core/widgets/custom_app_bar.dart';

class CertificateViewerScreen extends StatefulWidget {
  final CertificateParams params;

  const CertificateViewerScreen({
    super.key,
    required this.params,
  });

  @override
  State<CertificateViewerScreen> createState() => _CertificateViewerScreenState();
}

class _CertificateViewerScreenState extends State<CertificateViewerScreen> {
  Uint8List? _pdfBytes;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    try {
      final bytes = await CertificateService.generateCertificatePdfBytes(widget.params);
      if (mounted) {
        setState(() {
          _pdfBytes = bytes;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Sertifika oluşturulamadı: $e")),
        );
      }
    }
  }

  Future<void> _exportImage() async {
    if (_pdfBytes == null) return;
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Görsel 300 DPI Kalitesinde Hazırlanıyor... 🖼️"),
        backgroundColor: Color(0xFF00E5FF),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );

    try {
      final Uint8List imageBytes = await CertificateService.exportCertificateAsImageBytes(_pdfBytes!);
      await Printing.sharePdf(
        bytes: imageBytes,
        filename: 'ZeroSmoke_${widget.params.certificateTitle.replaceAll(' ', '_')}.png',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Görsel aktarma hatası: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0E14),
      appBar: CustomAppBar(
        title: widget.params.certificateTitle,
        titleStyle: GoogleFonts.plusJakartaSans(
          fontSize: 16,
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
        actions: <Widget>[
          if (_pdfBytes != null) ...<Widget>[
            IconButton(
              icon: const Icon(Icons.image_rounded, color: Color(0xFF00E5FF)),
              tooltip: "Görsel Olarak Dışa Aktar (PNG)",
              onPressed: _exportImage,
            ),
            IconButton(
              icon: const Icon(Icons.share_rounded, color: Color(0xFFFFD700)),
              tooltip: "Sertifikayı Paylaş / İndir (PDF)",
              onPressed: () async {
                HapticFeedback.mediumImpact();
                await Printing.sharePdf(
                  bytes: _pdfBytes!,
                  filename: 'ZeroSmoke_${widget.params.certificateTitle.replaceAll(' ', '_')}.pdf',
                );
              },
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    CircularProgressIndicator(color: Color(0xFFFFD700)),
                    SizedBox(height: 16),
                    Text(
                      "Sertifikanız Kaligrafi ve Altın Varak Kalitesinde Hazırlanıyor...",
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              )
            : _pdfBytes == null
                ? const Center(child: Text("Sertifika yüklenemedi.", style: TextStyle(color: Colors.white)))
                : Center(
                    child: InteractiveViewer(
                      maxScale: 4.0,
                      boundaryMargin: const EdgeInsets.all(20),
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 297 / 210, // A4 Landscape Aspect Ratio
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: PdfPreview(
                              build: (format) async => _pdfBytes!,
                              useActions: false,
                              canChangePageFormat: false,
                              loadingWidget: const CircularProgressIndicator(color: Color(0xFFFFD700)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
      ),
    );
  }
}
