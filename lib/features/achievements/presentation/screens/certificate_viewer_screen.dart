import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/services/certificate_service.dart';
import '../../../../core/services/gallery_saver_service.dart';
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

  void _showExportQualityModal() {
    if (_pdfBytes == null) return;
    HapticFeedback.mediumImpact();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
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
                        color: Colors.white30,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00E5FF).withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.image_rounded, color: Color(0xFF00E5FF), size: 22),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        "GÖRSEL DIŞA AKTARIM PROFİLİ",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Option 1: 150 DPI Fast Sharing Profile
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      _exportImageWithDpi(150);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white12, width: 0.8),
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(Icons.flash_on_rounded, color: Color(0xFF00E5FF), size: 22),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  "Hızlı Paylaşım (150 DPI)",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "Sosyal medya ve mesajlaşma için optimize düşük boyut (~1754x1240 px)",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    color: Colors.white60,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, color: Colors.white38),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Option 2: 300 DPI High-Density Print Profile
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      _exportImageWithDpi(300);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00E676).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF00E676).withValues(alpha: 0.3), width: 0.8),
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(Icons.high_quality_rounded, color: Color(0xFF00E676), size: 22),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  "Baskı Kalitesi (300 DPI Ultra HD)",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "Fiziksel baskı ve yüksek çözünürlük için vektör pürüzsüzlük (~3508x2480 px)",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    color: Colors.white60,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, color: Color(0xFF00E676)),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _exportImageWithDpi(int dpi) async {
    if (_pdfBytes == null) return;
    HapticFeedback.mediumImpact();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Görsel $dpi DPI Kalitesinde Hazırlanıyor... 🖼️"),
        backgroundColor: const Color(0xFF00E5FF),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );

    try {
      final Uint8List imageBytes = await CertificateService.exportCertificateAsImageBytes(_pdfBytes!, dpi: dpi);
      final String savedPath = await GallerySaverService.saveImageToGallery(
        imageBytes,
        title: widget.params.certificateTitle,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Sertifika Görseli Cihaza Kaydedildi! 🖼️"),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: "PAYLAŞ",
              textColor: Colors.white,
              onPressed: () {
                Share.shareXFiles([XFile(savedPath, mimeType: 'image/png')]);
              },
            ),
          ),
        );
      }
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
              onPressed: _showExportQualityModal,
            ),
            IconButton(
              icon: const Icon(Icons.share_rounded, color: Color(0xFF00D4FF)),
              tooltip: "Sertifikayı Paylaş (Görsel)",
              onPressed: () async {
                HapticFeedback.mediumImpact();
                if (_pdfBytes == null) return;
                try {
                  final Uint8List imageBytes = await CertificateService.exportCertificateAsImageBytes(_pdfBytes!, dpi: 300);
                  final Directory tempDir = await getTemporaryDirectory();
                  final String timeStamp = DateTime.now().millisecondsSinceEpoch.toString();
                  final String fileName = 'ZeroSmoke_${widget.params.certificateTitle.replaceAll(' ', '_')}_$timeStamp.png';
                  final File imageFile = File('${tempDir.path}/$fileName');
                  await imageFile.writeAsBytes(imageBytes);

                  await Share.shareXFiles(
                    [XFile(imageFile.path, mimeType: 'image/png')],
                    text: 'ZeroSmoke - ${widget.params.certificateTitle}\nSigarasız ${widget.params.daysReached} gün başarım sertifikam! 🚭✨',
                  );
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Paylaşım hatası: $e")),
                    );
                  }
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.print_rounded, color: Colors.white70),
              tooltip: "Yazdır / PDF Dışa Aktar",
              onPressed: () async {
                HapticFeedback.mediumImpact();
                await CertificateService.printCertificate(widget.params);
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
                    CircularProgressIndicator(color: Color(0xFF00E5FF)),
                    SizedBox(height: 16),
                    Text(
                      "Sertifikanız Dark Glassmorphism Kalitesinde Hazırlanıyor...",
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              )
            : _pdfBytes == null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Text("Sertifika yüklenemedi.", style: TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () {
                            setState(() => _isLoading = true);
                            _loadPdf();
                          },
                          icon: const Icon(Icons.refresh_rounded, color: Colors.black),
                          label: const Text("Tekrar Deneyin", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E5FF)),
                        ),
                      ],
                    ),
                  )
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
                              loadingWidget: const CircularProgressIndicator(color: Color(0xFF00E5FF)),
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
