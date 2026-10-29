import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:zero_smoke/core/localization/locale_provider.dart';
import 'package:zero_smoke/core/localization/dynamic_translations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zero_smoke/core/utils/currency_formatter.dart';
import 'package:zero_smoke/features/achievements/domain/models/achievement_model.dart';
import 'package:zero_smoke/features/dashboard/domain/models/gamification_rank.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/stats_provider.dart';

class ShareThemeOption {
  final String name;
  final Color primaryColor;
  final Color secondaryColor;
  final IconData icon;

  const ShareThemeOption({
    required this.name,
    required this.primaryColor,
    required this.secondaryColor,
    required this.icon,
  });

  static const List<ShareThemeOption> options = [
    ShareThemeOption(
      name: "Siber Mavi",
      primaryColor: Color(0xFF00E5FF),
      secondaryColor: Color(0xFF3B82F6),
      icon: Icons.auto_awesome_rounded,
    ),
    ShareThemeOption(
      name: "Altın Prestij",
      primaryColor: Color(0xFFFFD700),
      secondaryColor: Color(0xFFF59E0B),
      icon: Icons.workspace_premium_rounded,
    ),
    ShareThemeOption(
      name: "Zümrüt Sağlık",
      primaryColor: Color(0xFF10B981),
      secondaryColor: Color(0xFF059669),
      icon: Icons.eco_rounded,
    ),
    ShareThemeOption(
      name: "Kraliyet Mor",
      primaryColor: Color(0xFFA855F7),
      secondaryColor: Color(0xFFEC4899),
      icon: Icons.diamond_rounded,
    ),
    ShareThemeOption(
      name: "Yakut Tutku",
      primaryColor: Color(0xFFFF2A6D),
      secondaryColor: Color(0xFFE11D48),
      icon: Icons.favorite_rounded,
    ),
    ShareThemeOption(
      name: "Gün Batımı",
      primaryColor: Color(0xFFFF7A00),
      secondaryColor: Color(0xFFFF2E93),
      icon: Icons.wb_sunny_rounded,
    ),
    ShareThemeOption(
      name: "Gece Mavisi",
      primaryColor: Color(0xFF6366F1),
      secondaryColor: Color(0xFF4F46E5),
      icon: Icons.nightlight_round,
    ),
  ];
}

class ShareStoryWidget extends StatefulWidget {
  final QuitStats metrics;
  final GamificationRank rank;
  final Achievement? achievement;

  const ShareStoryWidget({
    super.key,
    required this.metrics,
    required this.rank,
    this.achievement,
  });

  @override
  State<ShareStoryWidget> createState() => _ShareStoryWidgetState();
}

class _ShareStoryWidgetState extends State<ShareStoryWidget> {
  final GlobalKey _cardKey = GlobalKey();
  ShareThemeOption _selectedTheme = ShareThemeOption.options[0];
  bool _isSharing = false;

  String _formatLifeRegained(double minutes) {
    if (minutes >= 1440) {
      return "${(minutes / 1440).toStringAsFixed(1)} Gün";
    } else {
      return "${(minutes / 60).toStringAsFixed(1)} Saat";
    }
  }

  Future<void> _captureAndShareImage() async {
    if (_isSharing) return;

    setState(() {
      _isSharing = true;
    });

    try {
      HapticFeedback.mediumImpact();
      await Future.delayed(const Duration(milliseconds: 120));

      final RenderRepaintBoundary? boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;

      if (boundary == null) {
        throw Exception("Paylaşım kartı hazırlanamadı.");
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        throw Exception("Görsel dönüştürülemedi.");
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();

      final Directory tempDir = await getTemporaryDirectory();
      final String filePath =
          '${tempDir.path}/nefes_plus_story_${DateTime.now().millisecondsSinceEpoch}.png';
      final File imgFile = File(filePath);
      await imgFile.writeAsBytes(pngBytes, flush: true);

      if (!mounted) return;

      final String langCode = Localizations.localeOf(context).languageCode;
      final String shareText = DynamicTranslations.get(
        langCode,
        'share_story_text',
        params: {'days': '${widget.metrics.duration.inDays}'},
      );

      await Share.shareXFiles(
        [XFile(imgFile.path)],
        text: shareText,
      );
    } catch (e) {
      debugPrint("Story card capture error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${DynamicTranslations.get(ProviderScope.containerOf(context).read(localeProvider).languageCode, 'share_failed')}: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSharing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final int cleanDays = widget.metrics.duration.inDays;
    final String savedMoney = CurrencyFormatter.format(widget.metrics.savedMoney);
    final String notSmoked = CurrencyFormatter.formatInteger(widget.metrics.notSmokedCount, suffix: 'Adet');
    final String lifeRegained = _formatLifeRegained(widget.metrics.lifeRegainedMinutes);

    final Achievement currentMedal = allAchievements.lastWhere(
      (Achievement a) => a.isUnlocked(cleanDays),
      orElse: () => allAchievements.first,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Color Theme Dropdown Menu
        PopupMenuButton<ShareThemeOption>(
          onSelected: (ShareThemeOption theme) {
            setState(() {
              _selectedTheme = theme;
            });
          },
          color: const Color(0xFF0F172A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: _selectedTheme.primaryColor.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          itemBuilder: (BuildContext context) {
            return ShareThemeOption.options.map((ShareThemeOption theme) {
              final bool isSelected = theme.name == _selectedTheme.name;
              return PopupMenuItem<ShareThemeOption>(
                value: theme,
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      theme.name,
                      style: GoogleFonts.plusJakartaSans(
                        color: isSelected ? theme.primaryColor : Colors.white,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 13,
                      ),
                    ),
                    if (isSelected) ...[
                      const Spacer(),
                      Icon(Icons.check_rounded, color: theme.primaryColor, size: 16),
                    ],
                  ],
                ),
              );
            }).toList();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _selectedTheme.primaryColor.withValues(alpha: 0.40),
                width: 1.2,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _selectedTheme.primaryColor,
                    boxShadow: [
                      BoxShadow(
                        color: _selectedTheme.primaryColor.withValues(alpha: 0.6),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  "Tema: ${_selectedTheme.name}",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: _selectedTheme.primaryColor,
                  size: 20,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 14),

        // Main Capturable Card
        RepaintBoundary(
          key: _cardKey,
          child: Container(
            width: double.infinity,
            height: 420,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F172A),
                  Color(0xFF090D16),
                ],
              ),
              border: Border.all(
                color: _selectedTheme.primaryColor.withValues(alpha: 0.35),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: _selectedTheme.primaryColor.withValues(alpha: 0.15),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Stack(
              children: [
                // Ambient Glow Orbs
                Positioned(
                  top: -40,
                  left: -40,
                  child: ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 70, sigmaY: 70),
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _selectedTheme.primaryColor.withValues(alpha: 0.25),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -50,
                  right: -50,
                  child: ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 70, sigmaY: 70),
                    child: Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _selectedTheme.secondaryColor.withValues(alpha: 0.20),
                      ),
                    ),
                  ),
                ),

                // Card Content
                Padding(
                  padding: const EdgeInsets.all(22.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Top Row: App Logo (Top Left, frameless) & Badge (Top Right)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Image.asset(
                                'assets/icon.png',
                                width: 24,
                                height: 24,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) => Icon(
                                  Icons.eco_rounded,
                                  size: 24,
                                  color: _selectedTheme.primaryColor,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                DynamicTranslations.get(ProviderScope.containerOf(context).read(localeProvider).languageCode, 'app_name'),
                                style: GoogleFonts.rajdhani(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _selectedTheme.primaryColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: _selectedTheme.primaryColor.withValues(alpha: 0.40),
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              widget.achievement != null
                                  ? widget.achievement!.getLocalizedTitle(ProviderScope.containerOf(context).read(localeProvider).languageCode).toUpperCase()
                                  : widget.rank.getLocalizedTitle(ProviderScope.containerOf(context).read(localeProvider).languageCode),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: _selectedTheme.primaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Central Hero Stat: Medal Image directly above Clean Days
                      Column(
                        children: [
                          Image.asset(
                            currentMedal.assetPath,
                            width: 68,
                            height: 68,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              Icons.military_tech_rounded,
                              color: _selectedTheme.primaryColor,
                              size: 54,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "$cleanDays",
                            style: GoogleFonts.rajdhani(
                              fontSize: 72,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: -2,
                              height: 1.0,
                              shadows: [
                                Shadow(
                                  color: _selectedTheme.primaryColor.withValues(alpha: 0.8),
                                  blurRadius: 22,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "GÜNDÜR DUMANSIZ & ÖZGÜR",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: _selectedTheme.primaryColor,
                              letterSpacing: 1.8,
                            ),
                          ),
                        ],
                      ),

                      // 2x2 Bento Metrics Grid
                      Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildMetricTile(
                                  title: "TASARRUF",
                                  value: savedMoney,
                                  color: const Color(0xFF10B981),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _buildMetricTile(
                                  title: "KAZANILAN ÖMÜR",
                                  value: lifeRegained,
                                  color: const Color(0xFFFF2A6D),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: _buildMetricTile(
                                  title: "İÇİLMEYEN",
                                  value: notSmoked,
                                  color: const Color(0xFF00E5FF),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _buildMetricTile(
                                  title: "GÜNCEL RÜTBE",
                                  value: widget.rank.getLocalizedTitle(ProviderScope.containerOf(context).read(localeProvider).languageCode),
                                  color: _selectedTheme.primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      // Footer Tag
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.qr_code_2_rounded, size: 14, color: Colors.white38),
                          const SizedBox(width: 6),
                          Text(
                            DynamicTranslations.get(Localizations.localeOf(context).languageCode, 'share_story_slogan'),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Colors.white38,
                            ),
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

        const SizedBox(height: 20),

        // Action Share Button
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: _selectedTheme.primaryColor,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 4,
          ),
          icon: _isSharing
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.black,
                  ),
                )
              : const Icon(Icons.share_rounded, color: Colors.black),
          label: Text(
            _isSharing ? "Görsel Hazırlanıyor..." : "Hikayede Paylaş",
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: Colors.black,
            ),
          ),
          onPressed: _isSharing ? null : _captureAndShareImage,
        ),
      ],
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 8,
              fontWeight: FontWeight.bold,
              color: Colors.white54,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.rajdhani(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
