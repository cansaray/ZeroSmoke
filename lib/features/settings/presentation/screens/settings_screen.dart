import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/constants.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import '../../../../core/auth/data/auth_service.dart';
import '../../../../core/database/isar_service.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/services/new_year_2027_service.dart';
import '../../../../core/theme/font_provider.dart';
import '../../../../core/theme/new_year_theme_provider.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/services/home_widget_service.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../dashboard/presentation/providers/stats_provider.dart';
import '../../../onboarding/presentation/screens/new_year_2027_intro_screen.dart';
import '../../../onboarding/presentation/screens/splash_screen.dart';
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

  void _showPrivacyPolicyDialog(BuildContext context, String langCode) {
    HapticFeedback.mediumImpact();
    final bool isEn = langCode == 'en';

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0B0E14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: const Color(0xFF00D4FF).withValues(alpha: 0.3)),
        ),
        title: Row(
          children: [
            const Icon(Icons.shield_outlined, color: Color(0xFF00D4FF), size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isEn ? "Privacy & Security" : "Gizlilik ve Güvenlik",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(
            isEn
                ? "Nefes+ operates 100% offline and locally on your device. No personal data, account information, or quit stats are transmitted to external servers or shared with third parties. All your information remains strictly private on your device."
                : "Nefes+ %100 çevrimdışı ve yerel olarak cihazınızda çalışır. Hiçbir kişisel veri, hesap bilgisi veya sigara bırakma istatistiği harici sunuculara aktarılmaz veya üçüncü taraflarla paylaşılmaz. Tüm verileriniz yalnızca cihazınızda gizlilikle saklanır.",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              color: const Color(0xFF8E9EB5),
              height: 1.45,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              isEn ? "CLOSE" : "KAPAT",
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF00D4FF),
              ),
            ),
          ),
        ],
      ),
    );
  }



  void _showFontSelectionModal(
    BuildContext context,
    WidgetRef ref,
    String currentFont,
  ) {
    HapticFeedback.mediumImpact();
    final String langCode = ref.read(localeProvider).languageCode;
    final bool isEn = langCode == 'en';

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext ctx) {
        return _FontSelectionSheetContent(
          currentFont: currentFont,
          isEn: isEn,
          onFontSelected: (String font) {
            ref.read(fontProvider.notifier).setFont(font);
          },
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
                        activeThumbColor: const Color(0xFF00D4FF),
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
                            activeThumbColor: const Color(0xFF00D4FF),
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
                            activeThumbColor: const Color(0xFF00D4FF),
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
                            activeThumbColor: const Color(0xFF00D4FF),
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
                            activeThumbColor: const Color(0xFF00D4FF),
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

                    if (!GiftEditionConfig.isGiftEdition) ...<Widget>[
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

                      Divider(
                        color: Colors.white.withValues(alpha: 0.05),
                        height: 1,
                      ),
                    ],

                    // New Year Midnight Gold Theme Selector (Auto / Midnight Gold / Classic)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Builder(
                        builder: (BuildContext context) {
                          final String nyMode = ref.watch(newYearThemeModeProvider);
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  const Icon(
                                    Icons.ac_unit_rounded,
                                    size: 20,
                                    color: NewYear2027Service.champagneGold,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          'Tema Modu (Yılbaşı / Otomatik)',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13,
                                            color: Colors.white,
                                            letterSpacing: 0.4,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          nyMode == 'midnight_gold'
                                              ? 'Yılbaşı Altın & Kar teması kalıcı olarak aktif'
                                              : (nyMode == 'classic'
                                                  ? 'Klasik dinamik süre renkleri aktif'
                                                  : '31 Ara 08:00 – 2 Oca 00:00 Yılbaşı, sonra dinamik tema'),
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                            color: const Color(0xFF8E9EB5),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: <({String id, String label})>[
                                  (id: 'auto', label: 'Otomatik'),
                                  (id: 'midnight_gold', label: '✨ Yılbaşı'),
                                  (id: 'classic', label: 'Klasik'),
                                ].map((({String id, String label}) opt) {
                                  final bool selected = nyMode == opt.id;
                                  return Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        ref.read(newYearThemeModeProvider.notifier).setMode(opt.id);
                                      },
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        margin: EdgeInsets.only(right: opt.id == 'classic' ? 0 : 6),
                                        padding: const EdgeInsets.symmetric(vertical: 8),
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? NewYear2027Service.champagneGold.withValues(alpha: 0.20)
                                              : Colors.white.withValues(alpha: 0.04),
                                          borderRadius: BorderRadius.circular(11),
                                          border: Border.all(
                                            color: selected
                                                ? NewYear2027Service.champagneGold
                                                : Colors.white.withValues(alpha: 0.12),
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          opt.label,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                            color: selected
                                                ? NewYear2027Service.champagneGold
                                                : Colors.white70,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          );
                        },
                      ),
                    ),

                    Divider(
                      color: Colors.white.withValues(alpha: 0.05),
                      height: 1,
                    ),

                    // Group 4: Privacy Policy & Data Security
                    InkWell(
                      onTap: () => _showPrivacyPolicyDialog(context, currentLocale.languageCode),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Row(
                          children: <Widget>[
                            const Icon(
                              Icons.privacy_tip_outlined,
                              size: 20,
                              color: Color(0xFF00D4FF),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    currentLocale.languageCode == 'en' ? "Privacy Policy & Offline Security" : "Gizlilik Politikası & Veri Güvenliği",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                      color: Colors.white,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    currentLocale.languageCode == 'en' ? "100% Offline & Private • Zero Data Collection" : "%100 Çevrimdışı • Cihaz İçi Gizli Veri",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF8E9EB5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.verified_user_outlined,
                              color: Color(0xFF00D4FF),
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),

                    if (NewYear2027Service.isNewYearWindow() || GiftEditionConfig.isGiftEdition) ...<Widget>[
                      Divider(
                        color: Colors.white.withValues(alpha: 0.06),
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                      ),
                      InkWell(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => NewYear2027IntroScreen(
                                onComplete: (BuildContext introContext) =>
                                    Navigator.of(introContext).pop(),
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          child: Row(
                            children: <Widget>[
                              const Icon(
                                Icons.auto_awesome_rounded,
                                size: 20,
                                color: NewYear2027Service.champagneGold,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Text(
                                      currentLocale.languageCode == 'tr'
                                          ? '2027 Yeni Yıl Hediyesi & 2028 Simülasyonu'
                                          : '2027 New Year Gift & 2028 Projection',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                        color: NewYear2027Service.champagneGold,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      currentLocale.languageCode == 'tr'
                                          ? '1 yılda kazanacaklarını tekrar incele'
                                          : 'Replay your 2028 gains simulator',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF8E9EB5),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: NewYear2027Service.champagneGold,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Divider(
                        color: Colors.white.withValues(alpha: 0.06),
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                      ),
                      InkWell(
                        onTap: () => _showGiftFeedbackDialog(context, currentLocale.languageCode == 'tr'),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          child: Row(
                            children: <Widget>[
                              const Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 20,
                                color: Color(0xFF10B981),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Text(
                                      currentLocale.languageCode == 'tr'
                                          ? '${GiftEditionConfig.senderName}\'e Geri Bildirim Gönder'
                                          : 'Send Feedback to ${GiftEditionConfig.senderName}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                        color: Colors.white,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      currentLocale.languageCode == 'tr'
                                          ? 'Öneri ve fikirlerin ticari sürüme yön versin'
                                          : 'Help shape the upcoming commercial release',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF8E9EB5),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.send_rounded,
                                color: Color(0xFF10B981),
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    if (!kIsWeb && FirebaseAuth.instance.currentUser != null) ...<Widget>[
                      Divider(
                        color: Colors.white.withValues(alpha: 0.06),
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                      ),
                      InkWell(
                        onTap: () => _showDeleteAccountDialog(context, l10n, currentLocale.languageCode == 'tr'),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          child: Row(
                            children: <Widget>[
                              const Icon(
                                Icons.delete_forever_rounded,
                                size: 20,
                                color: Color(0xFFEF4444),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Text(
                                      l10n.deleteAccount,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                        color: const Color(0xFFEF4444),
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      currentLocale.languageCode == 'tr'
                                          ? 'Hesabını ve tüm verilerini kalıcı olarak sil'
                                          : 'Permanently delete your account and all data',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF8E9EB5),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: Color(0xFFEF4444),
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showDeleteAccountDialog(
    BuildContext context,
    AppLocalizations l10n,
    bool isTr,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF131B26),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: const Color(0xFFEF4444).withValues(alpha: 0.45)),
          ),
          title: Text(
            l10n.deleteAccountTitle,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            l10n.deleteAccountConfirmation,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white70,
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                isTr ? 'Vazgeç' : 'Cancel',
                style: GoogleFonts.plusJakartaSans(color: Colors.white70),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                l10n.deleteAccountConfirmButton,
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(authServiceProvider).deleteAccount(
            isarService: ref.read(isarServiceProvider),
            preferencesService: ref.read(preferencesServiceProvider),
          );
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const SplashScreen()),
        (_) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;
      final String msg = e.code == 'requires-recent-login'
          ? (isTr
              ? 'Güvenlik için lütfen çıkış yapıp tekrar giriş yaptıktan sonra hesabınızı silin.'
              : 'For security, please sign out and sign in again before deleting your account.')
          : (e.message ?? (isTr ? 'Hesap silinemedi.' : 'Could not delete account.'));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isTr ? 'Hesap silme hatası: $e' : 'Account deletion error: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _showGiftFeedbackDialog(BuildContext context, bool isTr) async {
    final TextEditingController controller = TextEditingController();
    final String? message = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF131B26),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: const Color(0xFF10B981).withValues(alpha: 0.45)),
          ),
          title: Text(
            isTr
                ? '${GiftEditionConfig.senderName}\'e Geri Bildirim 💬'
                : 'Feedback for ${GiftEditionConfig.senderName} 💬',
            style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w800),
          ),
          content: TextField(
            controller: controller,
            maxLines: 4,
            style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 13.5),
            decoration: InputDecoration(
              hintText: isTr
                  ? 'Neleri beğendin? Neleri geliştirelim?'
                  : 'What did you love? What should we improve?',
              hintStyle: GoogleFonts.plusJakartaSans(color: Colors.white38),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(isTr ? 'Vazgeç' : 'Cancel', style: GoogleFonts.plusJakartaSans(color: Colors.white70)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(controller.text.trim()),
              child: Text(isTr ? 'Gönder' : 'Send', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800)),
            ),
          ],
        );
      },
    );
    controller.dispose();

    if (message == null || message.isEmpty || !context.mounted) return;

    try {
      await FirebaseFirestore.instance.collection('gift_feedback').add(<String, dynamic>{
        'message': message,
        'platform': 'mobile_gift_apk',
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isTr ? 'Teşekkürler! Geri bildirimin iletildi 💚' : 'Thanks! Your feedback was sent 💚'),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isTr ? 'Bağlantı yok, lütfen tekrar deneyin.' : 'Offline — please try again.'),
          backgroundColor: Colors.orangeAccent,
        ),
      );
    }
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

class _FontSelectionSheetContent extends StatefulWidget {
  final String currentFont;
  final bool isEn;
  final ValueChanged<String> onFontSelected;

  const _FontSelectionSheetContent({
    required this.currentFont,
    required this.isEn,
    required this.onFontSelected,
  });

  @override
  State<_FontSelectionSheetContent> createState() => _FontSelectionSheetContentState();
}

class _FontSelectionSheetContentState extends State<_FontSelectionSheetContent> {
  late String _selectedFont;

  @override
  void initState() {
    super.initState();
    _selectedFont = widget.currentFont;
  }

  TextStyle _getPreviewStyle({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? letterSpacing,
    double? height,
  }) {
    try {
      return GoogleFonts.getFont(
        _selectedFont,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );
    } catch (_) {
      return GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEn = widget.isEn;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.82,
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          decoration: BoxDecoration(
            color: const Color(0xFF0B0E14).withValues(alpha: 0.92),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Top Drag Handle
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
              const SizedBox(height: 14),

              // Title Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.font_download_rounded, color: Color(0xFF00D4FF), size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isEn ? "TYPOGRAPHY FONT" : "YAZI TİPİ SEÇİMİ",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00D4FF).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF00D4FF).withValues(alpha: 0.35)),
                    ),
                    child: Text(
                      isEn ? "10 Fonts" : "10 Yazı Tipi",
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF00D4FF),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // SUGGESTION #1: LIVE TYPOGRAPHY PREVIEW CARD
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF00D4FF).withValues(alpha: 0.14),
                      const Color(0xFF0F172A).withValues(alpha: 0.85),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF00D4FF).withValues(alpha: 0.45),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00D4FF).withValues(alpha: 0.18),
                      blurRadius: 16,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.remove_red_eye_rounded, size: 14, color: Color(0xFF00D4FF)),
                            const SizedBox(width: 6),
                            Text(
                              isEn ? "LIVE PREVIEW" : "CANLI ÖNİZLEME",
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF00D4FF),
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _selectedFont,
                            style: _getPreviewStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Sample Heading
                    Text(
                      isEn ? "EFSANEVİ ŞAMPİYON" : "EFSANEVİ ŞAMPİYON",
                      style: _getPreviewStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFFFFD700),
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Sample Subtitle
                    Text(
                      isEn ? "12 Days Clean • 100% Victory Progress" : "12. Gün Temiz • %100 Zafer İlerlemesi",
                      style: _getPreviewStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Sample Quote
                    Text(
                      isEn
                          ? "\"Every smoke-free day is a newly earned victory.\""
                          : "\"Her sigarasız gün, kazanılmış yeni bir zaferdir.\"",
                      style: _getPreviewStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.88),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Font List Header
              Text(
                isEn ? "SELECT FONT (TAP TO PREVIEW & APPLY):" : "YAZI TİPİ SEÇİNİZ (DOKUNUN & UYGULAYIN):",
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.white54,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),

              // Scrollable Font List
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _SettingsScreenState.availableFonts.length,
                  itemBuilder: (context, index) {
                    final String font = _SettingsScreenState.availableFonts[index];
                    final bool isSelected = font == _selectedFont;

                    TextStyle fontStyle;
                    try {
                      fontStyle = GoogleFonts.getFont(font);
                    } catch (_) {
                      fontStyle = const TextStyle();
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GestureDetector(
                        onTap: () {
                          // SUGGESTION #3: Tactile Haptic Feedback
                          HapticFeedback.mediumImpact();
                          setState(() {
                            _selectedFont = font;
                          });
                          widget.onFontSelected(font);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF00D4FF).withValues(alpha: 0.15)
                                : Colors.white.withValues(alpha: 0.03),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected ? const Color(0xFF00D4FF) : Colors.white.withValues(alpha: 0.08),
                              width: isSelected ? 1.5 : 1.0,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFF00D4FF).withValues(alpha: 0.18),
                                      blurRadius: 10,
                                      spreadRadius: 1,
                                    ),
                                  ]
                                : [],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      font,
                                      style: fontStyle.copyWith(
                                        fontSize: 14,
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                        color: isSelected ? const Color(0xFF00D4FF) : Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "Nefes+ • 123 • ABC",
                                      style: fontStyle.copyWith(
                                        fontSize: 11,
                                        color: isSelected ? const Color(0xFF00D4FF).withValues(alpha: 0.8) : const Color(0xFF8E9EB5),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Icon(Icons.check_circle_rounded, color: Color(0xFF00D4FF), size: 22)
                              else
                                Icon(Icons.radio_button_unchecked_rounded, color: Colors.white.withValues(alpha: 0.20), size: 20),
                            ],
                          ),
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
