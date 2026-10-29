import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/font_provider.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/services/home_widget_service.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../dashboard/presentation/providers/stats_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/sensory_settings_provider.dart';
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
  ];

  static const List<String> availableFonts = <String>[
    'Plus Jakarta Sans',
    'JetBrains Mono',
    'Outfit',
    'Montserrat',
    'Poppins',
    'Inter',
    'Space Grotesk',
    'Lexend',
    'Raleway',
    'Lora',
  ];

  final Set<String> _expandedCategoryIds = <String>{};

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



  void _showFontSelectionModal(
    BuildContext context,
    WidgetRef ref,
    String currentFont,
  ) {
    HapticFeedback.mediumImpact();
    final AppLocalizations l10n = AppLocalizations.of(context)!;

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
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.75,
              ),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              decoration: BoxDecoration(
                color: const Color(0xFF0B0E14).withValues(alpha: 0.92),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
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
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.typographyFontTitle,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00D4FF).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF00D4FF).withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          "${availableFonts.length} Fonts",
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF00D4FF),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      physics: const BouncingScrollPhysics(),
                      itemCount: availableFonts.length,
                      itemBuilder: (context, index) {
                        final String font = availableFonts[index];
                        final bool isSelected = font == currentFont;

                        TextStyle fontStyle;
                        try {
                          fontStyle = GoogleFonts.getFont(font);
                        } catch (_) {
                          fontStyle = const TextStyle();
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF00D4FF).withValues(alpha: 0.12)
                                  : Colors.white.withValues(alpha: 0.02),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected ? const Color(0xFF00D4FF) : Colors.white.withValues(alpha: 0.08),
                                width: isSelected ? 1.2 : 1.0,
                              ),
                            ),
                            child: ListTile(
                              dense: true,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              title: Text(
                                font,
                                style: fontStyle.copyWith(
                                  fontSize: 14,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                  color: isSelected ? const Color(0xFF00D4FF) : Colors.white,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  "Nefes+ • ABC - 123 • Sample",
                                  style: fontStyle.copyWith(
                                    fontSize: 11,
                                    color: isSelected ? const Color(0xFF00D4FF).withValues(alpha: 0.8) : const Color(0xFF8E9EB5),
                                  ),
                                ),
                              ),
                              trailing: isSelected
                                  ? const Icon(Icons.check_circle_rounded, color: Color(0xFF00D4FF), size: 20)
                                  : null,
                              onTap: () {
                                HapticFeedback.mediumImpact();
                                ref.read(fontProvider.notifier).setFont(font);
                                Navigator.pop(ctx);
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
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
    final sensorySettings = ref.watch(sensorySettingsProvider);

    final LanguageOption currentLang = supportedLanguages.firstWhere(
      (LanguageOption l) => l.code == currentLocale.languageCode,
      orElse: () => supportedLanguages[0],
    );

    final double bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0B0E14),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: CustomAppBar(
          title: l10n.settingsTitle,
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
          child: ListView(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 40 + bottomInset),
            physics: const BouncingScrollPhysics(),
            children: <Widget>[
              // Main Glassmorphism Card
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.02),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // Group 1: Typography Font Row
                    ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: const Icon(
                        Icons.font_download_outlined,
                        size: 20,
                        color: Color(0xFF00D4FF),
                      ),
                      title: Text(
                        l10n.typographyFontLabel,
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
                              color: const Color(0xFF8E9EB5),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: Color(0xFF8E9EB5),
                            size: 20,
                          ),
                        ],
                      ),
                      onTap: () => _showFontSelectionModal(context, ref, currentFont),
                    ),

                    Divider(
                      color: Colors.white.withValues(alpha: 0.05),
                      height: 1,
                    ),

                    // Group 2: Notifications and Alerts
                    _buildAccordionRow(
                      categoryId: 'notifications',
                      title: l10n.notificationsAndAlerts,
                      subtitle: l10n.notificationsAndAlertsSub,
                      icon: Icons.notifications_none_rounded,
                      trailing: Switch.adaptive(
                        value: notificationSettings.isEnabled,
                        activeColor: const Color(0xFF00D4FF),
                        activeTrackColor: const Color(0xFF00D4FF).withValues(alpha: 0.35),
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
                            color: notificationSettings.isEnabled ? const Color(0xFF00D4FF) : const Color(0xFF8E9EB5),
                          ),
                          title: Text(
                            l10n.pushNotifications,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          subtitle: Text(
                            l10n.pushNotificationsSub,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: const Color(0xFF8E9EB5),
                            ),
                          ),
                          trailing: Switch.adaptive(
                            value: notificationSettings.isEnabled,
                            activeColor: const Color(0xFF00D4FF),
                            activeTrackColor: const Color(0xFF00D4FF).withValues(alpha: 0.35),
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
                            color: Color(0xFF00D4FF),
                          ),
                          title: Text(
                            l10n.customScheduleTitle,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          subtitle: Text(
                            l10n.customScheduleSub,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: const Color(0xFF8E9EB5),
                            ),
                          ),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            color: Color(0xFF8E9EB5),
                            size: 20,
                          ),
                          onTap: () => _openCustomScheduleSheet(context),
                        ),
                      ],
                    ),

                    Divider(
                      color: Colors.white.withValues(alpha: 0.05),
                      height: 1,
                    ),

                    // Group 2.5: Sensory & Widget Settings
                    _buildAccordionRow(
                      categoryId: 'sensory_widgets',
                      title: "Sensör & Widget Ayarları",
                      subtitle: "Dokunsal geribildirim, sesler ve canlı widget",
                      icon: Icons.tune_rounded,
                      children: <Widget>[
                        // a) Dokunsal Geri Bildirim
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.vibration_rounded,
                            size: 20,
                            color: Color(0xFF00D4FF),
                          ),
                          title: Text(
                            "Dokunsal Geri Bildirim",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          subtitle: Text(
                            "Sistem geneli titreşim ve dokunsal bildirimler",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: const Color(0xFF8E9EB5),
                            ),
                          ),
                          trailing: Switch.adaptive(
                            value: sensorySettings.hapticsEnabled,
                            activeColor: const Color(0xFF00D4FF),
                            activeTrackColor: const Color(0xFF00D4FF).withValues(alpha: 0.35),
                            onChanged: (bool value) {
                              ref.read(sensorySettingsProvider.notifier).toggleHaptics(value);
                            },
                          ),
                        ),
                        Divider(color: Colors.white.withValues(alpha: 0.05), height: 12),
                        // b) Arayüz Sesleri
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.volume_up_rounded,
                            size: 20,
                            color: Color(0xFF00D4FF),
                          ),
                          title: Text(
                            "Arayüz Sesleri",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          subtitle: Text(
                            "Metalik ve futuristik ses efektlerini açın/kapatın",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: const Color(0xFF8E9EB5),
                            ),
                          ),
                          trailing: Switch.adaptive(
                            value: sensorySettings.uiSoundsEnabled,
                            activeColor: const Color(0xFF00D4FF),
                            activeTrackColor: const Color(0xFF00D4FF).withValues(alpha: 0.35),
                            onChanged: (bool value) {
                              ref.read(sensorySettingsProvider.notifier).toggleUiSounds(value);
                            },
                          ),
                        ),
                        Divider(color: Colors.white.withValues(alpha: 0.05), height: 12),
                        // c) Canlı Widget & Motivasyon
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.widgets_rounded,
                            size: 20,
                            color: Color(0xFF00D4FF),
                          ),
                          title: Text(
                            "Canlı Widget & Motivasyon",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          subtitle: Text(
                            "Ana ve kilit ekranı widget güncelleme görevi",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: const Color(0xFF8E9EB5),
                            ),
                          ),
                          trailing: Switch.adaptive(
                            value: sensorySettings.liveWidgetsEnabled,
                            activeColor: const Color(0xFF00D4FF),
                            activeTrackColor: const Color(0xFF00D4FF).withValues(alpha: 0.35),
                            onChanged: (bool value) async {
                              await ref.read(sensorySettingsProvider.notifier).toggleLiveWidgets(value);
                              final QuitStats? stats = ref.read(quitStatsProvider).value;
                              final PreferencesService prefService = ref.read(preferencesServiceProvider);
                              if (stats != null) {
                                final int days = stats.duration.inDays;
                                final int hours = stats.duration.inHours % 24;
                                await HomeWidgetService.updateWidgetIfEnabled(
                                  ref: ref,
                                  days: days,
                                  hours: hours,
                                  prefService: prefService,
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),

                    Divider(
                      color: Colors.white.withValues(alpha: 0.05),
                      height: 1,
                    ),

                    // Group 3: Language and Region
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.language_rounded,
                            size: 20,
                            color: Color(0xFF00D4FF),
                          ),
                          const SizedBox(width: 14),

                          // Title and Subtitle
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  l10n.languageAndRegion,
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
                                    color: const Color(0xFF8E9EB5),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Interactive Sliding Language Switch
                          LanguageSlidingSwitch(
                            currentCode: currentLocale.languageCode,
                            onChanged: (String newCode) {
                              ref.read(localeProvider.notifier).setLanguageCode(newCode);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: <Widget>[
                Icon(icon, size: 20, color: const Color(0xFF00D4FF)),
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
                          color: const Color(0xFF8E9EB5),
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
                      color: Color(0xFF8E9EB5),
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

class LanguageSlidingSwitch extends StatelessWidget {
  final String currentCode;
  final ValueChanged<String> onChanged;

  const LanguageSlidingSwitch({
    super.key,
    required this.currentCode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bool isTr = currentCode == 'tr';

    return GestureDetector(
      onHorizontalDragEnd: (DragEndDetails details) {
        if (details.primaryVelocity != null) {
          if (details.primaryVelocity! < 0 && !isTr) {
            HapticFeedback.mediumImpact();
            onChanged('tr');
          } else if (details.primaryVelocity! > 0 && isTr) {
            HapticFeedback.mediumImpact();
            onChanged('en');
          }
        }
      },
      child: Container(
        width: 126,
        height: 36,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: const Color(0xFF0F131C),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.12),
            width: 1.0,
          ),
        ),
        child: Stack(
          children: [
            // Sliding Background Pill
            AnimatedAlign(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOutCubic,
              alignment: isTr ? Alignment.centerLeft : Alignment.centerRight,
              child: Container(
                width: 58,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color(0xFF00D4FF).withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: const Color(0xFF00D4FF),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00D4FF).withValues(alpha: 0.30),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            ),

            // Segment Labels
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (!isTr) {
                        HapticFeedback.mediumImpact();
                        onChanged('tr');
                      }
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('🇹🇷', style: TextStyle(fontSize: 12)),
                          const SizedBox(width: 3),
                          Text(
                            'TR',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: isTr ? FontWeight.w900 : FontWeight.w600,
                              color: isTr ? const Color(0xFF00D4FF) : Colors.white60,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (isTr) {
                        HapticFeedback.mediumImpact();
                        onChanged('en');
                      }
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('🇬🇧', style: TextStyle(fontSize: 12)),
                          const SizedBox(width: 3),
                          Text(
                            'EN',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: !isTr ? FontWeight.w900 : FontWeight.w600,
                              color: !isTr ? const Color(0xFF00D4FF) : Colors.white60,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
