import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/services/certificate_service.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../features/dashboard/presentation/providers/stats_provider.dart';
import '../../../../features/auth/providers/auth_provider.dart';
import '../../domain/models/certificate_model.dart';
import 'certificate_viewer_screen.dart';

class CertificatesScreen extends ConsumerWidget {
  const CertificatesScreen({super.key});

  static Future<void> navigateTo(BuildContext context) {
    HapticFeedback.mediumImpact();
    return Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (BuildContext context) => const CertificatesScreen()),
    );
  }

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final QuitStats? stats = ref.watch(quitStatsProvider).value;
    final int currentDays = stats?.days ?? 0;

    final Color glassCardBg = Colors.white.withValues(alpha: 0.08);
    final Color glassBorderColor = Colors.white.withValues(alpha: 0.15);
    const Color textColor = Colors.white;
    final Color subtextColor = Colors.white.withValues(alpha: 0.70);

    return PopScope(
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (!didPop) {
          _handleBackNavigation(context);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0D0F12),
        appBar: CustomAppBar(
          title: "SERTİFİKALARIM",
          titleStyle: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 1.2,
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            tooltip: "Geri Dön",
            onPressed: () => _handleBackNavigation(context),
          ),
        ),
        body: SafeArea(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            physics: const BouncingScrollPhysics(),
            itemCount: allCertificates.length,
            itemBuilder: (BuildContext context, int index) {
              final cert = allCertificates[index];
              final bool isUnlocked = cert.isUnlocked(currentDays);

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _buildGlassCertificateCard(
                  context: context,
                  ref: ref,
                  cert: cert,
                  isUnlocked: isUnlocked,
                  stats: stats,
                  glassCardBg: glassCardBg,
                  glassBorderColor: glassBorderColor,
                  textColor: textColor,
                  subtextColor: subtextColor,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildGlassCertificateCard({
    required BuildContext context,
    required WidgetRef ref,
    required Certificate cert,
    required bool isUnlocked,
    required QuitStats? stats,
    required Color glassCardBg,
    required Color glassBorderColor,
    required Color textColor,
    required Color subtextColor,
  }) {
    final double contentOpacity = isUnlocked ? 1.0 : 0.4;
    final Color badgeColor = isUnlocked ? Colors.amberAccent : Colors.white38;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: InkWell(
          onTap: isUnlocked ? () => _openCertificateViewer(context, ref, cert, stats) : null,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isUnlocked ? glassCardBg : Colors.black.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isUnlocked
                    ? Colors.amberAccent.withValues(alpha: 0.4)
                    : glassBorderColor.withValues(alpha: 0.5),
                width: 0.8,
              ),
            ),
            child: Opacity(
              opacity: contentOpacity,
              child: Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isUnlocked
                          ? Colors.amberAccent.withValues(alpha: 0.15)
                          : Colors.white.withValues(alpha: 0.05),
                      border: Border.all(
                        color: isUnlocked
                            ? Colors.amberAccent.withValues(alpha: 0.4)
                            : Colors.white10,
                        width: 0.8,
                      ),
                    ),
                    child: Icon(
                      cert.icon,
                      size: 28,
                      color: badgeColor,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          cert.title,
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: textColor,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          cert.description,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: subtextColor,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (isUnlocked)
                    IconButton(
                      icon: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.amberAccent, size: 16),
                      onPressed: () => _openCertificateViewer(context, ref, cert, stats),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                          width: 0.5,
                        ),
                      ),
                      child: Text(
                        "${cert.requiredDays} GÜN",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.amberAccent.withValues(alpha: 0.70),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
