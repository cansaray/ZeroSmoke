import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../../core/widgets/custom_app_bar.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  PackageInfo? _packageInfo;

  @override
  void initState() {
    super.initState();
    _initPackageInfo();
  }

  Future<void> _initPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      _packageInfo = info;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;

    final Color glassCardBg = isLight
        ? Colors.black.withOpacity(0.08)
        : Colors.white.withOpacity(0.08);

    final Color glassBorderColor = isLight
        ? Colors.black.withOpacity(0.12)
        : Colors.white.withOpacity(0.15);

    final Color textColor = isLight ? Colors.black87 : Colors.white;
    const Color primaryAccent = Color(0xFF00E5FF);

    final String versionText = _packageInfo != null
        ? "Versiyon ${_packageInfo!.version} (${_packageInfo!.buildNumber})"
        : "Versiyon 1.0.0";

    final String developerText = _packageInfo != null && _packageInfo!.packageName.isNotEmpty
        ? "Kadir Cansaray"
        : "Kadir Cansaray";

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomAppBar(
        title: "Uygulama Hakkında",
        titleStyle: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w900,
          fontSize: 18,
          letterSpacing: 1.2,
          color: isLight ? Colors.black87 : Colors.white,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              // App Logo & Title Header in a compact horizontal layout
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isLight ? Colors.black.withOpacity(0.05) : Colors.white.withOpacity(0.08),
                      border: Border.all(
                        color: isLight ? Colors.black.withOpacity(0.15) : Colors.white.withOpacity(0.20),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: primaryAccent.withOpacity(0.25),
                          blurRadius: 20,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.air_rounded,
                      size: 32,
                      color: isLight ? Colors.black87 : Colors.white,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _packageInfo?.appName ?? "Zero Smoke",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: textColor,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                        decoration: BoxDecoration(
                          color: isLight ? Colors.black.withOpacity(0.05) : Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isLight ? Colors.black.withOpacity(0.1) : Colors.white.withOpacity(0.12),
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          versionText,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: textColor.withOpacity(0.80),
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildGlassInfoCard(
                title: "Vizyon",
                content: "Gri alışkanlıkları geride bırakarak; daha temiz bir nefes, canlı renklerle dolu uzun bir yaşam ve irade dolu özgür bir gelecek inşa etmek.",
                icon: Icons.auto_awesome_rounded,
                glassCardBg: glassCardBg,
                glassBorderColor: glassBorderColor,
                textColor: textColor,
                iconColor: const Color(0xFF69F0AE),
              ),
              const SizedBox(height: 10),
              _buildGlassInfoCard(
                title: "Hakkında",
                content: "Zero Smoke; dumanı dağıtıp yaşamın canlı renklerini yeniden keşfetmen, iradeni çelikleştirip sağlığını ve bütçeni koruman için tasarlanmış yenilikçi bir dijital performans ve disiplin asistanıdır.",
                icon: Icons.description_outlined,
                glassCardBg: glassCardBg,
                glassBorderColor: glassBorderColor,
                textColor: textColor,
                iconColor: const Color(0xFFFFD700),
              ),
              const SizedBox(height: 10),
              _buildGlassInfoCard(
                title: "Geliştirici",
                content: developerText,
                icon: Icons.code_rounded,
                glassCardBg: glassCardBg,
                glassBorderColor: glassBorderColor,
                textColor: textColor,
                iconColor: primaryAccent,
              ),
              const SizedBox(height: 14),
              Text(
                "© 2026 Zero Smoke. Tüm hakları saklıdır.",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: textColor.withOpacity(0.50),
                  letterSpacing: 0.3,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassInfoCard({
    required String title,
    required String content,
    required IconData icon,
    required Color glassCardBg,
    required Color glassBorderColor,
    required Color textColor,
    required Color iconColor,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: glassCardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: glassBorderColor,
              width: 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: iconColor.withOpacity(0.3),
                        width: 0.5,
                      ),
                    ),
                    child: Icon(icon, color: iconColor, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: textColor,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                content,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: textColor.withOpacity(0.85),
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
              ),
        ),
      ),
    );
  }
}
