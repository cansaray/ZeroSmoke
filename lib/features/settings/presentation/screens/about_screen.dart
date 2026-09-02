import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/widgets/custom_app_bar.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final int hour = DateTime.now().hour;
    final bool isLightGlobal = hour >= 6 && hour < 18;

    final Color glassCardBg = isLightGlobal
        ? Colors.black.withOpacity(0.15)
        : Colors.white.withOpacity(0.08);

    final Color glassBorderColor = Colors.white.withOpacity(0.15);
    const Color textColor = Colors.white;
    const Color primaryAccent = Color(0xFF00E5FF);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: const CustomAppBar(title: "Uygulama Hakkında"),
      extendBodyBehindAppBar: true,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverSafeArea(
            sliver: SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 10),
                  // App Logo & Title Header
                  Center(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.08),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.20),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: primaryAccent.withOpacity(0.25),
                                blurRadius: 30,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.air_rounded,
                            size: 48,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Zero Smoke",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.12),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            "Versiyon 1.0.0",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withOpacity(0.80),
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  _buildGlassInfoCard(
                    title: "Geliştirici",
                    content: "Kadir CANSARAY",
                    icon: Icons.code_rounded,
                    glassCardBg: glassCardBg,
                    glassBorderColor: glassBorderColor,
                    textColor: textColor,
                    iconColor: primaryAccent,
                  ),
                  const SizedBox(height: 16),
                  _buildGlassInfoCard(
                    title: "Hakkında",
                    content: "Zero Smoke; dumanı dağıtıp yaşamın canlı renklerini yeniden keşfetmen, iradeni çelikleştirip sağlığını ve bütçeni koruman için tasarlanmış yenilikçi bir dijital performans ve disiplin asistanıdır.",
                    icon: Icons.description_outlined,
                    glassCardBg: glassCardBg,
                    glassBorderColor: glassBorderColor,
                    textColor: textColor,
                    iconColor: const Color(0xFFFFD700),
                  ),
                  const SizedBox(height: 16),
                  _buildGlassInfoCard(
                    title: "Vizyon",
                    content: "Gri alışkanlıkları geride bırakarak; daha temiz bir nefes, canlı renklerle dolu uzun bir yaşam ve irade dolu özgür bir gelecek inşa etmek.",
                    icon: Icons.auto_awesome_rounded,
                    glassCardBg: glassCardBg,
                    glassBorderColor: glassBorderColor,
                    textColor: textColor,
                    iconColor: const Color(0xFF69F0AE),
                  ),
                  const SizedBox(height: 36),
                  Center(
                    child: Text(
                      "© 2026 Zero Smoke. Tüm hakları saklıdır.",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withOpacity(0.50),
                        letterSpacing: 0.3,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                ]),
              ),
            ),
          ),
        ],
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
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: glassCardBg,
            borderRadius: BorderRadius.circular(24),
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
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: iconColor.withOpacity(0.3),
                        width: 0.5,
                      ),
                    ),
                    child: Icon(icon, color: iconColor, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: textColor,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                content,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: textColor.withOpacity(0.85),
                  height: 1.6,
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
