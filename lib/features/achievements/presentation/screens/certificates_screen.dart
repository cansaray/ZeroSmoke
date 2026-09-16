import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/services/certificate_service.dart';
import '../../../../core/services/gallery_saver_service.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../features/auth/providers/auth_provider.dart';
import '../../../../features/dashboard/presentation/providers/stats_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/models/certificate_model.dart';
import 'certificate_viewer_screen.dart';

class CertificatesScreen extends ConsumerStatefulWidget {
  const CertificatesScreen({super.key});

  static Future<void> navigateTo(BuildContext context) {
    HapticFeedback.mediumImpact();
    return Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (BuildContext context) => const CertificatesScreen()),
    );
  }

  @override
  ConsumerState<CertificatesScreen> createState() => _CertificatesScreenState();
}

class _CertificatesScreenState extends ConsumerState<CertificatesScreen> {
  void _handleBackNavigation(BuildContext context) {
    HapticFeedback.lightImpact();
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed('/');
    }
  }

  void _openCertificateViewer(BuildContext context, WidgetRef ref, Certificate cert, QuitStats? stats) {
    HapticFeedback.mediumImpact();
    final user = ref.read(currentUserProvider);
    final String userName = (user?.displayName != null && user!.displayName!.trim().isNotEmpty)
        ? user.displayName!
        : "Kadir Can Saray";

    final params = CertificateParams(
      userName: userName,
      startDate: stats?.startDate ?? DateTime.now().subtract(Duration(days: cert.requiredDays)),
      daysReached: cert.requiredDays,
      certificateTitle: cert.title,
      certificateDescription: cert.description,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CertificateViewerScreen(params: params),
      ),
    );
  }

  Future<void> _shareCertificate(BuildContext context, WidgetRef ref, Certificate cert, QuitStats? stats) async {
    HapticFeedback.mediumImpact();
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.preparingCertificateShare),
        backgroundColor: const Color(0xFF00D4FF),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
    final user = ref.read(currentUserProvider);
    final String userName = (user?.displayName != null && user!.displayName!.trim().isNotEmpty)
        ? user.displayName!
        : "Kadir Can Saray";

    final params = CertificateParams(
      userName: userName,
      startDate: stats?.startDate ?? DateTime.now().subtract(Duration(days: cert.requiredDays)),
      daysReached: cert.requiredDays,
      certificateTitle: cert.title,
      certificateDescription: cert.description,
    );

    try {
      final pdfBytes = await CertificateService.generateCertificatePdfBytes(params);
      final imageBytes = await CertificateService.exportCertificateAsImageBytes(pdfBytes, dpi: 300);

      final Directory tempDir = await getTemporaryDirectory();
      final String timeStamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String fileName = 'ZeroSmoke_${cert.title.replaceAll(' ', '_')}_$timeStamp.png';
      final File imageFile = File('${tempDir.path}/$fileName');
      await imageFile.writeAsBytes(imageBytes);

      if (!context.mounted) return;

      await Share.shareXFiles(
        [XFile(imageFile.path, mimeType: 'image/png')],
        text: 'ZeroSmoke - ${cert.title}\nSigarasız ${cert.requiredDays} gün başarım sertifikam! 🚭✨',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${l10n.errorPrefix}: $e")),
        );
      }
    }
  }

  Future<void> _downloadCertificate(BuildContext context, WidgetRef ref, Certificate cert, QuitStats? stats) async {
    HapticFeedback.mediumImpact();
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.downloadingCertificate),
        backgroundColor: const Color(0xFF00E676),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
    final user = ref.read(currentUserProvider);
    final String userName = (user?.displayName != null && user!.displayName!.trim().isNotEmpty)
        ? user.displayName!
        : "Kadir Can Saray";

    final params = CertificateParams(
      userName: userName,
      startDate: stats?.startDate ?? DateTime.now().subtract(Duration(days: cert.requiredDays)),
      daysReached: cert.requiredDays,
      certificateTitle: cert.title,
      certificateDescription: cert.description,
    );

    try {
      final pdfBytes = await CertificateService.generateCertificatePdfBytes(params);
      final imageBytes = await CertificateService.exportCertificateAsImageBytes(pdfBytes, dpi: 300);

      final String savedPath = await GallerySaverService.saveImageToGallery(
        imageBytes,
        title: cert.title,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.certificateSaved(savedPath)),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: l10n.shareAction,
              textColor: Colors.white,
              onPressed: () {
                Share.shareXFiles([XFile(savedPath, mimeType: 'image/png')]);
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${l10n.errorPrefix}: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final QuitStats? stats = ref.watch(quitStatsProvider).value;
    final Duration currentDuration = stats?.duration ?? Duration.zero;
    final DayCycleTheme theme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.night;
    final l10n = AppLocalizations.of(context)!;

    final List<Certificate> certList = List<Certificate>.from(allCertificates)
      ..sort((a, b) {
        final int aVal = a.requiredDays * 24 + a.requiredHours;
        final int bVal = b.requiredDays * 24 + b.requiredHours;
        return aVal.compareTo(bVal);
      });

    return PopScope(
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (!didPop) {
          _handleBackNavigation(context);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              theme.topSkyColor,
              theme.horizonColor,
            ],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: CustomAppBar(
            title: l10n.certificatesTitle,
            titleStyle: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.2,
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
              tooltip: l10n.goBack,
              onPressed: () => _handleBackNavigation(context),
            ),
          ),
          body: SafeArea(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              physics: const BouncingScrollPhysics(),
              itemCount: certList.length,
              itemBuilder: (BuildContext context, int index) {
                final cert = certList[index];
                final bool isUnlocked = cert.isUnlocked(currentDuration);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: CertificateFlipCard(
                    cert: cert,
                    isUnlocked: isUnlocked,
                    stats: stats,
                    onPreview: () => _openCertificateViewer(context, ref, cert, stats),
                    onShare: () => _shareCertificate(context, ref, cert, stats),
                    onDownload: () => _downloadCertificate(context, ref, cert, stats),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class CertificateFlipCard extends StatefulWidget {
  final Certificate cert;
  final bool isUnlocked;
  final QuitStats? stats;
  final VoidCallback onPreview;
  final VoidCallback onShare;
  final VoidCallback onDownload;

  const CertificateFlipCard({
    super.key,
    required this.cert,
    required this.isUnlocked,
    required this.stats,
    required this.onPreview,
    required this.onShare,
    required this.onDownload,
  });

  @override
  State<CertificateFlipCard> createState() => _CertificateFlipCardState();
}

class _CertificateFlipCardState extends State<CertificateFlipCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isFront = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutBack),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flipCard() {
    if (!widget.isUnlocked) {
      HapticFeedback.lightImpact();
      return;
    }
    HapticFeedback.mediumImpact();
    if (_isFront) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    setState(() {
      _isFront = !_isFront;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (BuildContext context, Widget? child) {
        final double angle = _animation.value * math.pi;
        final bool isBack = angle >= math.pi / 2;

        return Transform(
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(angle),
          alignment: Alignment.center,
          child: isBack
              ? Transform(
                  transform: Matrix4.identity()..rotateY(math.pi),
                  alignment: Alignment.center,
                  child: _buildBackCard(context),
                )
              : _buildFrontCard(context),
        );
      },
    );
  }

  Widget _buildFrontCard(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final String timeLabel = widget.cert.requiredHours > 0 && widget.cert.requiredDays == 0
        ? l10n.oneHour
        : l10n.daysCount(widget.cert.requiredDays.toString());

    const Color borderCyan = Color(0xFF00D4FF);
    const Color borderLocked = Color(0xFF334155);

    final Widget cardContent = Container(
      height: 140,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF12161F),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.isUnlocked ? borderCyan.withValues(alpha: 0.40) : borderLocked,
          width: 1.0,
        ),
        boxShadow: widget.isUnlocked
            ? <BoxShadow>[
                BoxShadow(
                  color: borderCyan.withValues(alpha: 0.18),
                  blurRadius: 14,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: InkWell(
        onTap: _flipCard,
        borderRadius: BorderRadius.circular(20),
        child: Row(
          children: <Widget>[
            // Left: Icon Avatar
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.isUnlocked
                    ? borderCyan.withValues(alpha: 0.15)
                    : Colors.white.withValues(alpha: 0.05),
                border: Border.all(
                  color: widget.isUnlocked
                      ? borderCyan.withValues(alpha: 0.5)
                      : borderLocked,
                ),
              ),
              child: Icon(
                widget.cert.icon,
                size: 24,
                color: widget.isUnlocked ? borderCyan : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(width: 16),

            // Center: Title & Completion Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    widget.cert.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.isUnlocked
                        ? l10n.daysCompleted(timeLabel)
                        : l10n.targetDays(timeLabel),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: widget.isUnlocked ? borderCyan : const Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Right: Medal (Unlocked) or Lock Icon (Locked)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.isUnlocked
                    ? borderCyan.withValues(alpha: 0.15)
                    : Colors.white.withValues(alpha: 0.05),
                border: Border.all(
                  color: widget.isUnlocked
                      ? borderCyan.withValues(alpha: 0.4)
                      : borderLocked,
                ),
              ),
              child: Icon(
                widget.isUnlocked ? Icons.military_tech_rounded : Icons.lock_rounded,
                color: widget.isUnlocked ? borderCyan : const Color(0xFF64748B),
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );

    if (!widget.isUnlocked) {
      return Opacity(
        opacity: 0.5,
        child: cardContent,
      );
    }

    return cardContent;
  }

  Widget _buildBackCard(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const Color borderCyan = Color(0xFF00D4FF);

    return Container(
      height: 140,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF12161F),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: borderCyan.withValues(alpha: 0.50),
          width: 1.0,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: borderCyan.withValues(alpha: 0.20),
            blurRadius: 14,
            spreadRadius: 1,
          ),
        ],
      ),
      child: InkWell(
        onTap: _flipCard,
        borderRadius: BorderRadius.circular(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            // Centered Motivational Description
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    widget.cert.description,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.90),
                      height: 1.35,
                    ),
                  ),
                ),
              ),
            ),

            // Bottom Action Row: 3 Glassmorphism Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                _buildActionButton(
                  icon: Icons.visibility_rounded,
                  label: l10n.preview,
                  color: borderCyan,
                  onTap: widget.onPreview,
                ),
                _buildActionButton(
                  icon: Icons.share_rounded,
                  label: l10n.share,
                  color: const Color(0xFF00E676),
                  onTap: widget.onShare,
                ),
                _buildActionButton(
                  icon: Icons.file_download_rounded,
                  label: l10n.download,
                  color: Colors.white,
                  onTap: widget.onDownload,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: color.withValues(alpha: 0.35),
              width: 0.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
