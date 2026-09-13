import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/font_provider.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../providers/notification_provider.dart';
import '../widgets/custom_notification_schedule_sheet.dart';

class LanguageOption {
  final String code;
  final String flag;
  final String name;
  final String label;

  const LanguageOption({
    required this.code,
    required this.flag,
    required this.name,
    required this.label,
  });
}

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  static const List<LanguageOption> supportedLanguages = <LanguageOption>[
    LanguageOption(code: 'tr', flag: '🇹🇷', name: 'Türkçe', label: 'Türkçe (TR)'),
    LanguageOption(code: 'en', flag: '🇬🇧', name: 'English', label: 'English (EN)'),
    LanguageOption(code: 'fr', flag: '🇫🇷', name: 'Français', label: 'Français (FR)'),
    LanguageOption(code: 'de', flag: '🇩🇪', name: 'Deutsch', label: 'Deutsch (DE)'),
    LanguageOption(code: 'es', flag: '🇪🇸', name: 'Español', label: 'Español (ES)'),
    LanguageOption(code: 'it', flag: '🇮🇹', name: 'Italiano', label: 'Italiano (IT)'),
    LanguageOption(code: 'ja', flag: '🇯🇵', name: '日本語', label: '日本語 (JA)'),
  ];

  static const List<String> availableFonts = <String>[
    'Plus Jakarta Sans',
    'JetBrains Mono',
    'Outfit',
    'Montserrat',
    'Cinzel',
  ];

  final Set<String> _expandedCategoryIds = <String>{};

  @override
  void initState() {
    super.initState();
  }

  void _toggleCategory(String categoryId) {
    HapticFeedback.lightImpact();
    setState(() {
      if (_expandedCategoryIds.contains(categoryId)) {
        _expandedCategoryIds.remove(categoryId);
      } else {
        _expandedCategoryIds.add(categoryId);
      }
    });
  }

  void _openCustomScheduleSheet(BuildContext context) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) => const CustomNotificationScheduleSheet(),
    );
  }

  void _showLanguageSelectionModal(
    BuildContext context,
    WidgetRef ref,
    String currentCode,
  ) {
    HapticFeedback.mediumImpact();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext ctx) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              decoration: BoxDecoration(
                color: const Color(0xFF0F1115).withValues(alpha: 0.85),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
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
                        color: Colors.white54.withValues(alpha: 0.30),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "DİL VE BÖLGE SEÇİMİ",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...supportedLanguages.map((LanguageOption lang) {
                    final bool isSelected = lang.code == currentCode;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF00E5FF).withValues(alpha: 0.15)
                              : Colors.white.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? const Color(0xFF00E5FF) : Colors.white12,
                            width: isSelected ? 1.2 : 0.8,
                          ),
                        ),
                        child: ListTile(
                          dense: true,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                          leading: Text(
                            lang.flag,
                            style: const TextStyle(fontSize: 22),
                          ),
                          title: Text(
                            lang.label,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                              color: isSelected ? const Color(0xFF00E5FF) : Colors.white,
                            ),
                          ),
                          trailing: isSelected
                              ? const Icon(Icons.check_circle_rounded, color: Color(0xFF00E5FF), size: 20)
                              : null,
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            ref.read(localeProvider.notifier).setLocale(Locale(lang.code));
                            Navigator.pop(ctx);
                          },
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showFontSelectionModal(
    BuildContext context,
    WidgetRef ref,
    String currentFont,
  ) {
    HapticFeedback.mediumImpact();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext ctx) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              decoration: BoxDecoration(
                color: const Color(0xFF0F1115).withValues(alpha: 0.85),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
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
                        color: Colors.white54.withValues(alpha: 0.30),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "TYPOGRAPHY FONT",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...availableFonts.map((String font) {
                    final bool isSelected = font == currentFont;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF00E5FF).withValues(alpha: 0.15)
                              : Colors.white.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? const Color(0xFF00E5FF) : Colors.white12,
                            width: isSelected ? 1.2 : 0.8,
                          ),
                        ),
                        child: ListTile(
                          dense: true,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                          title: Text(
                            font,
                            style: GoogleFonts.getFont(
                              font,
                              fontSize: 14,
                              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                              color: isSelected ? const Color(0xFF00E5FF) : Colors.white,
                            ),
                          ),
                          trailing: isSelected
                              ? const Icon(Icons.check_circle_rounded, color: Color(0xFF00E5FF), size: 20)
                              : null,
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            ref.read(fontProvider.notifier).setFont(font);
                            Navigator.pop(ctx);
                          },
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final Locale currentLocale = ref.watch(localeProvider);
    final String currentFont = ref.watch(fontProvider);
    final notificationSettings = ref.watch(notificationProvider);

    final LanguageOption currentLang = supportedLanguages.firstWhere(
      (LanguageOption l) => l.code == currentLocale.languageCode,
      orElse: () => supportedLanguages[0],
    );

    final double bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F1115),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: CustomAppBar(
          title: l10n.settingsTitle,
          titleStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w900,
            fontSize: 18,
            letterSpacing: 1.2,
            color: Colors.white,
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            tooltip: "Geri Dön",
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 40 + bottomInset),
            physics: const BouncingScrollPhysics(),
            children: <Widget>[
              // Grouped Single Glass Panel
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F1115).withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                        width: 0.8,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        // Group 1: Typography Font Row (Replaced Appearance and Theme)
                        ListTile(
                          dense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: const Icon(
                            Icons.font_download_outlined,
                            size: 20,
                            color: Color(0xFF00E5FF),
                          ),
                          title: Text(
                            "Typography Font",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                currentFont,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white54,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: Colors.white54,
                                size: 20,
                              ),
                            ],
                          ),
                          onTap: () => _showFontSelectionModal(context, ref, currentFont),
                        ),

                        Divider(
                          color: Colors.white.withValues(alpha: 0.05),
                          height: 1,
                          thickness: 0.8,
                        ),

                        // Group 2: Notifications and Alerts with Flat ListTiles
                        _buildAccordionRow(
                          categoryId: 'notifications',
                          title: "Notifications and Alerts",
                          subtitle: "Hatırlatıcılar ve motivasyon mesajları",
                          icon: Icons.notifications_none_rounded,
                          trailing: Switch.adaptive(
                            value: notificationSettings.isEnabled,
                            activeColor: const Color(0xFF00E5FF),
                            onChanged: (bool value) {
                              ref.read(notificationProvider.notifier).toggleNotifications(value);
                            },
                          ),
                          children: <Widget>[
                            ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(
                                Icons.emoji_events_outlined,
                                size: 20,
                                color: notificationSettings.isEnabled ? const Color(0xFF00E5FF) : Colors.white54,
                              ),
                              title: Text(
                                "Anlık Bildirimler",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              subtitle: Text(
                                "Önemli kilometre taşlarında bildirim al",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: Colors.white54,
                                ),
                              ),
                              trailing: Switch.adaptive(
                                value: notificationSettings.isEnabled,
                                activeColor: const Color(0xFF00E5FF),
                                onChanged: (bool value) {
                                  ref.read(notificationProvider.notifier).toggleNotifications(value);
                                },
                              ),
                            ),
                            Divider(color: Colors.white.withValues(alpha: 0.05), height: 12),
                            ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(
                                Icons.schedule_rounded,
                                size: 20,
                                color: Color(0xFF00E5FF),
                              ),
                              title: Text(
                                "Özel Bildirim Takvimi",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              subtitle: Text(
                                "Günün özel saatlerinde destek mesajı al",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: Colors.white54,
                                ),
                              ),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                color: Colors.white54,
                                size: 20,
                              ),
                              onTap: () => _openCustomScheduleSheet(context),
                            ),
                          ],
                        ),

                        Divider(
                          color: Colors.white.withValues(alpha: 0.05),
                          height: 1,
                          thickness: 0.8,
                        ),

                        // Group 3: Language and Region - Single Clean ListTile
                        InkWell(
                          onTap: () => _showLanguageSelectionModal(
                            context,
                            ref,
                            currentLocale.languageCode,
                          ),
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(20),
                            bottomRight: Radius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            child: Row(
                              children: <Widget>[
                                // Circular Icon Slot
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: const Color(0xFF00E5FF).withValues(alpha: 0.15),
                                  ),
                                  child: const Icon(
                                    Icons.language_rounded,
                                    size: 20,
                                    color: Color(0xFF00E5FF),
                                  ),
                                ),
                                const SizedBox(width: 14),

                                // Title and Active Selected Language
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Text(
                                        "Language and Region",
                                        style: GoogleFonts.plusJakartaSans(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13,
                                          color: Colors.white,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        "${currentLang.flag} ${currentLang.name}",
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white54,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Trailing Right Arrow Icon
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: Colors.white54,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccordionRow({
    required String categoryId,
    required String title,
    required String subtitle,
    required IconData icon,
    Widget? trailing,
    required List<Widget> children,
  }) {
    final bool isExpanded = _expandedCategoryIds.contains(categoryId);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        InkWell(
          onTap: () => _toggleCategory(categoryId),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: <Widget>[
                // Circular Icon Slot
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF00E5FF).withValues(alpha: 0.15),
                  ),
                  child: Icon(icon, size: 20, color: const Color(0xFF00E5FF)),
                ),
                const SizedBox(width: 14),

                // Title and Sub-description
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        title,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Colors.white54,
                        ),
                      ),
                    ],
                  ),
                ),

                if (trailing != null) ...<Widget>[
                  trailing,
                ] else
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 250),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Colors.white54,
                      size: 20,
                    ),
                  ),
              ],
            ),
          ),
        ),

        AnimatedCrossFade(
          duration: const Duration(milliseconds: 250),
          crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          firstChild: const SizedBox(width: double.infinity, height: 0),
          secondChild: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: <Widget>[
                Divider(
                  color: Colors.white.withValues(alpha: 0.05),
                  height: 16,
                  thickness: 0.8,
                ),
                ...children,
              ],
            ),
          ),
        ),
      ],
    );
  }
}
