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
        ? Colors.black.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.06);

    final Color glassBorderColor = isLight
        ? Colors.black.withValues(alpha: 0.12)
        : Colors.white.withValues(alpha: 0.12);

    final Color textColor = isLight ? Colors.black87 : Colors.white;
    const Color primaryAccent = Color(0xFF00E5FF);

    final String versionText = _packageInfo != null
        ? "v${_packageInfo!.version} (Build ${_packageInfo!.buildNumber})"
        : "v1.0.0";

    const String developerText = "Kadir Cansaray";

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomAppBar(
        title: "Uygulama Hakkında",
        titleStyle: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w900,
          fontSize: 18,
          letterSpacing: 1.2,
          color: textColor,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: <Widget>[
              const SizedBox(height: 12),

              // 1. App Logo (Top Centered)
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isLight ? Colors.black.withValues(alpha: 0.05) : Colors.white.withValues(alpha: 0.08),
                  border: Border.all(
                    color: isLight ? Colors.black.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.20),
                    width: 1.2,
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: primaryAccent.withValues(alpha: 0.25),
                      blurRadius: 24,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.air_rounded,
                    size: 38,
                    color: isLight ? Colors.black87 : Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 2. App Name ("ZeroSmoke" in Bold Typography)
              Text(
                "ZeroSmoke",
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: textColor,
                  letterSpacing: 0.8,
                ),
              ),

              const SizedBox(height: 6),

              // 3. Version Number
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: isLight ? Colors.black.withValues(alpha: 0.05) : Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isLight ? Colors.black.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.12),
                    width: 0.8,
                  ),
                ),
                child: Text(
                  versionText,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: textColor.withValues(alpha: 0.75),
                    letterSpacing: 0.4,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // 4. "Vizyon" Card (Centered Title, No Icon)
              _buildCenteredInfoCard(
                title: "Vizyon",
                content:
                    "Gri alışkanlıkları geride bırakarak; daha temiz bir nefes, canlı renklerle dolu uzun bir yaşam ve irade dolu özgür bir gelecek inşa etmek.",
                glassCardBg: glassCardBg,
                glassBorderColor: glassBorderColor,
                textColor: textColor,
              ),

              const SizedBox(height: 14),

              // 5. "Hakkında" Card (Centered Title, No Icon)
              _buildCenteredInfoCard(
                title: "Hakkında",
                content:
                    "ZeroSmoke; dumanı dağıtıp yaşamın canlı renklerini yeniden keşfetmen, iradeni çelikleştirip sağlığını ve bütçeni koruman için tasarlanmış yenilikçi bir dijital performans ve disiplin asistanıdır.",
                glassCardBg: glassCardBg,
                glassBorderColor: glassBorderColor,
                textColor: textColor,
              ),

              const SizedBox(height: 14),

              // 6. "Geliştirici" Card (Centered Title, No Icon)
              _buildCenteredInfoCard(
                title: "Geliştirici",
                content: developerText,
                glassCardBg: glassCardBg,
                glassBorderColor: glassBorderColor,
                textColor: textColor,
              ),

              const SizedBox(height: 24),

              Text(
                "© 2026 ZeroSmoke. Tüm hakları saklıdır.",
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: textColor.withValues(alpha: 0.50),
                  letterSpacing: 0.3,
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCenteredInfoCard({
    required String title,
    required String content,
    required Color glassCardBg,
    required Color glassBorderColor,
    required Color textColor,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: glassCardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: glassBorderColor,
              width: 0.8,
            ),
          ),
          child: Column(
            children: <Widget>[
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: textColor,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                content,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: textColor.withValues(alpha: 0.85),
                  height: 1.5,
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
