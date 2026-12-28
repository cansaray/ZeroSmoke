import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zero_smoke/core/services/app_update_service.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';

import '../../../../core/widgets/custom_app_bar.dart';
import 'developer_gift_sender_screen.dart';

class AboutScreen extends ConsumerStatefulWidget {
  const AboutScreen({super.key});

  @override
  ConsumerState<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends ConsumerState<AboutScreen> {
  PackageInfo? _packageInfo;
  int _devTapCount = 0;
  DateTime? _lastDevTapTime;

  @override
  void initState() {
    super.initState();
    _initPackageInfo();
  }

  void _handleDeveloperTap() {
    final DateTime now = DateTime.now();
    if (_lastDevTapTime == null || now.difference(_lastDevTapTime!).inSeconds > 3) {
      _devTapCount = 1;
    } else {
      _devTapCount++;
    }
    _lastDevTapTime = now;

    if (_devTapCount >= 5) {
      _devTapCount = 0;
      HapticFeedback.heavyImpact();
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const DeveloperGiftSenderScreen(),
        ),
      );
    } else {
      HapticFeedback.selectionClick();
    }
  }

  Future<void> _initPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() {
        _packageInfo = info;
      });
    }
  }

  Future<void> _contactDeveloper() async {
    HapticFeedback.lightImpact();
    const String email = "kadir.cansaray@gmail.com";
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: <String, String>{
        'subject': 'Nefes+ Geri Bildirim',
      },
    );

    try {
      final bool launched = await launchUrl(
        emailUri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        _copyEmailToClipboard(email);
      }
    } catch (_) {
      _copyEmailToClipboard(email);
    }
  }

  void _copyEmailToClipboard(String email) {
    Clipboard.setData(ClipboardData(text: email));
    if (mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.developerEmailCopied,
            style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.white),
          ),
          backgroundColor: const Color(0xFF00D4FF).withValues(alpha: 0.90),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final String versionText = _packageInfo != null
        ? "v${_packageInfo!.version} (Build ${_packageInfo!.buildNumber})"
        : "v1.0.0 (Build 1)";

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0B0E14),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: CustomAppBar(
          title: l10n.aboutAppTitle,
          titleStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: 1.2,
            color: Colors.white,
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF8E9EB5), size: 20),
            tooltip: l10n.goBack,
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              children: <Widget>[
                const Spacer(),

                // 1. App Logo, Title & Version (Tap 5 times to unlock Developer Gift Mode)
                GestureDetector(
                  onTap: _handleDeveloperTap,
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.transparent,
                          border: Border.all(
                            color: const Color(0xFF00D4FF).withValues(alpha: 0.40),
                            width: 1.2,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: const Color(0xFF00D4FF).withValues(alpha: 0.25),
                              blurRadius: 28,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.air_rounded,
                            size: 38,
                            color: Color(0xFF00D4FF),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // App Title
                      Text(
                        l10n.appBrandName,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.8,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Tactical Version Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF334155),
                          ),
                        ),
                        child: Text(
                          versionText,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF8E9EB5),
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Manual GitHub Release Update Check Button
                TextButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    AppUpdateService.checkAndPromptIfAvailable(context, manual: true);
                  },
                  icon: const Icon(
                    Icons.system_update_rounded,
                    size: 16,
                    color: Color(0xFF00D4FF),
                  ),
                  label: Text(
                    'Güncellemeleri Kontrol Et',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF00D4FF),
                    ),
                  ),
                ),

                const Spacer(),

                // 2. Glassmorphism Card (Description)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.02),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.aboutTitle,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.aboutDescription,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          height: 1.55,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF8E9EB5),
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // 3. Interactive Developer & Contact Glassmorphism Card
                Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: _contactDeveloper,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.02),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.05),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.person_outline_rounded,
                                color: Color(0xFF8E9EB5),
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                l10n.developerLabel,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const Icon(
                            Icons.mail_outline_rounded,
                            color: Color(0xFF00D4FF),
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const Spacer(),

                // 4. Footer & Copyright
                SafeArea(
                  top: false,
                  child: Text(
                    l10n.allRightsReserved,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF8E9EB5).withValues(alpha: 0.60),
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
