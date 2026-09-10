import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/font_provider.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/services/sun_cycle_service.dart';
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

class ThemePreviewPill {
  final String id;
  final String emoji;
  final String name;
  final Color topColor;
  final Color horizonColor;
  final TimeOfDay time;

  const ThemePreviewPill({
    required this.id,
    required this.emoji,
    required this.name,
    required this.topColor,
    required this.horizonColor,
    required this.time,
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

  static const List<ThemePreviewPill> previewPills = <ThemePreviewPill>[
    ThemePreviewPill(
      id: 'morning',
      emoji: '🌅',
      name: 'Morning',
      topColor: Color(0xFF4B90E2),
      horizonColor: Color(0xFFBDE0FE),
      time: TimeOfDay(hour: 8, minute: 0),
    ),
    ThemePreviewPill(
      id: 'noon',
      emoji: '☀️',
      name: 'Noon',
      topColor: Color(0xFF1E70BF),
      horizonColor: Color(0xFF87CEEB),
      time: TimeOfDay(hour: 12, minute: 0),
    ),
    ThemePreviewPill(
      id: 'sunset',
      emoji: '🌇',
      name: 'Sunset',
      topColor: Color(0xFF2C3E50),
      horizonColor: Color(0xFFE65C00),
      time: TimeOfDay(hour: 18, minute: 30),
    ),
    ThemePreviewPill(
      id: 'night',
      emoji: '🌙',
      name: 'Night',
      topColor: Color(0xFF0B1026),
      horizonColor: Color(0xFF1B2735),
      time: TimeOfDay(hour: 1, minute: 0),
    ),
  ];

  static const List<String> availableFonts = <String>[
    'Plus Jakarta Sans',
    'JetBrains Mono',
    'Outfit',
    'Montserrat',
    'Cinzel',
  ];

  final Set<String> _expandedCategoryIds = <String>{};
  bool _isRealTimeSkyEnabled = false;
  bool _isLoadingLocation = false;

  @override
  void initState() {
    super.initState();
    _loadRealTimeSkyState();
  }

  Future<void> _loadRealTimeSkyState() async {
    final enabled = await SunCycleService.isRealTimeSkyEnabled();
    if (mounted) {
      setState(() {
        _isRealTimeSkyEnabled = enabled;
      });
    }
  }

  Future<void> _handleRealTimeSkyToggle(bool value) async {
    HapticFeedback.lightImpact();
    if (value) {
      setState(() {
        _isLoadingLocation = true;
      });
      final success = await SunCycleService.requestLocationPermissionAndSync();
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
          _isRealTimeSkyEnabled = success;
        });

        if (success) {
          ref.read(dayCycleControllerProvider).syncSunTimes(forceRefresh: true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Gerçek Zamanlı Gökyüzü aktifleştirildi. Güneş saatleri senkronize edildi."),
              duration: Duration(seconds: 3),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Konum izni alınamadı. Gerçek Zamanlı Gökyüzü için konum izni gereklidir."),
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
    } else {
      await SunCycleService.setRealTimeSkyEnabled(false);
      if (mounted) {
        setState(() {
          _isRealTimeSkyEnabled = false;
        });
        ref.read(dayCycleControllerProvider).syncSunTimes();
      }
    }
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
    DayCycleTheme theme,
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
                color: theme.ambientColor.withValues(alpha: 0.85),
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
                        color: theme.textSecondary.withValues(alpha: 0.30),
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
                      color: theme.textPrimary,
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
                              ? theme.accentColor.withValues(alpha: 0.15)
                              : Colors.white.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? theme.accentColor : Colors.white12,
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
                              color: isSelected ? theme.accentColor : theme.textPrimary,
                            ),
                          ),
                          trailing: isSelected
                              ? Icon(Icons.check_circle_rounded, color: theme.accentColor, size: 20)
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
    DayCycleTheme theme,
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
                color: theme.ambientColor.withValues(alpha: 0.85),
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
                        color: theme.textSecondary.withValues(alpha: 0.30),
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
                      color: theme.textPrimary,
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
                              ? theme.accentColor.withValues(alpha: 0.15)
                              : Colors.white.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? theme.accentColor : Colors.white12,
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
                              color: isSelected ? theme.accentColor : theme.textPrimary,
                            ),
                          ),
                          trailing: isSelected
                              ? Icon(Icons.check_circle_rounded, color: theme.accentColor, size: 20)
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

    final DayCycleTheme theme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.night;

    final dayCycleController = ref.watch(dayCycleControllerProvider);
    final TimeOfDay? simTime = dayCycleController.simulatedTime;
    final bool isAutomatic = simTime == null;

    final LanguageOption currentLang = supportedLanguages.firstWhere(
      (LanguageOption l) => l.code == currentLocale.languageCode,
      orElse: () => supportedLanguages[0],
    );

    final double bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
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
          title: l10n.settingsTitle,
          titleStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w900,
            fontSize: 18,
            letterSpacing: 1.2,
            color: theme.textPrimary,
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
                      color: theme.ambientColor.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                        width: 0.8,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        // Group 1: Appearance and Theme
                        _buildAccordionRow(
                          categoryId: 'appearance',
                          title: "Appearance and Theme",
                          subtitle: "Arayüz rengi, font, blend modları",
                          icon: Icons.palette_outlined,
                          theme: theme,
                          children: <Widget>[
                            // 1. Automatic Day Cycle Switch
                            ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                "Automatic Day Cycle (24-Hour Simulation)",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: theme.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                "Sistem saatine göre otomatik lerp geçişi",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: theme.textSecondary,
                                ),
                              ),
                              trailing: Switch.adaptive(
                                value: isAutomatic,
                                activeColor: theme.accentColor,
                                onChanged: (bool value) {
                                  HapticFeedback.lightImpact();
                                  if (value) {
                                    ref.read(dayCycleControllerProvider).clearSimulatedTime();
                                  } else {
                                    ref.read(dayCycleControllerProvider).setSimulatedTime(const TimeOfDay(hour: 12, minute: 0));
                                  }
                                },
                              ),
                            ),

                            // 2. Real-Time Sky Switch (Requires Location)
                            ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                "Real-Time Sky (Requires Location)",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: theme.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                "Synchronizes sky colors with your current city.",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: theme.textSecondary,
                                ),
                              ),
                              trailing: _isLoadingLocation
                                  ? SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: theme.accentColor,
                                      ),
                                    )
                                  : Switch.adaptive(
                                      value: _isRealTimeSkyEnabled,
                                      activeColor: theme.accentColor,
                                      onChanged: (bool value) => _handleRealTimeSkyToggle(value),
                                    ),
                            ),

                            // 2. Horizontal Color Preview Pills (Only when Automatic is OFF)
                            if (!isAutomatic) ...<Widget>[
                              const SizedBox(height: 12),
                              Text(
                                "TEMA PRESETLERİ (MANUEL)",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: theme.accentColor,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              const SizedBox(height: 8),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                child: Row(
                                  children: previewPills.map((ThemePreviewPill pill) {
                                    final bool isSelected = simTime.hour == pill.time.hour;
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: InkWell(
                                        onTap: () {
                                          HapticFeedback.lightImpact();
                                          ref.read(dayCycleControllerProvider).setSimulatedTime(pill.time);
                                        },
                                        borderRadius: BorderRadius.circular(16),
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 200),
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? theme.accentColor.withValues(alpha: 0.15)
                                                : Colors.white.withValues(alpha: 0.04),
                                            borderRadius: BorderRadius.circular(16),
                                            border: Border.all(
                                              color: isSelected ? theme.accentColor : Colors.white12,
                                              width: isSelected ? 1.5 : 0.8,
                                            ),
                                            boxShadow: isSelected
                                                ? <BoxShadow>[
                                                    BoxShadow(
                                                      color: theme.accentColor.withValues(alpha: 0.25),
                                                      blurRadius: 8,
                                                      spreadRadius: 1,
                                                    ),
                                                  ]
                                                : null,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              Text(
                                                pill.emoji,
                                                style: const TextStyle(fontSize: 16),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                pill.name,
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 12,
                                                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                                  color: isSelected ? theme.accentColor : theme.textPrimary,
                                                ),
                                              ),
                                              const SizedBox(width: 8),

                                              // 14dp Dual-Colored Circle
                                              Container(
                                                width: 14,
                                                height: 14,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  gradient: LinearGradient(
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                    colors: <Color>[
                                                      pill.topColor,
                                                      pill.horizonColor,
                                                    ],
                                                  ),
                                                  border: Border.all(
                                                    color: Colors.white.withValues(alpha: 0.30),
                                                    width: 0.8,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],

                            const SizedBox(height: 12),
                            Divider(color: Colors.white.withValues(alpha: 0.05), height: 16),

                            // 3. Compact Typography Font Row
                            ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(
                                Icons.font_download_outlined,
                                size: 20,
                                color: theme.accentColor,
                              ),
                              title: Text(
                                "Typography Font",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: theme.textPrimary,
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
                                      color: theme.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: theme.textSecondary,
                                    size: 20,
                                  ),
                                ],
                              ),
                              onTap: () => _showFontSelectionModal(context, ref, theme, currentFont),
                            ),
                          ],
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
                          theme: theme,
                          trailing: Switch.adaptive(
                            value: notificationSettings.isEnabled,
                            activeColor: theme.accentColor,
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
                                color: notificationSettings.isEnabled ? theme.accentColor : theme.textSecondary,
                              ),
                              title: Text(
                                "Anlık Bildirimler",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: theme.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                "Önemli kilometre taşlarında bildirim al",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: theme.textSecondary,
                                ),
                              ),
                              trailing: Switch.adaptive(
                                value: notificationSettings.isEnabled,
                                activeColor: theme.accentColor,
                                onChanged: (bool value) {
                                  ref.read(notificationProvider.notifier).toggleNotifications(value);
                                },
                              ),
                            ),
                            Divider(color: Colors.white.withValues(alpha: 0.05), height: 12),
                            ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(
                                Icons.schedule_rounded,
                                size: 20,
                                color: theme.accentColor,
                              ),
                              title: Text(
                                "Özel Bildirim Takvimi",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: theme.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                "Günün özel saatlerinde destek mesajı al",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: theme.textSecondary,
                                ),
                              ),
                              trailing: Icon(
                                Icons.chevron_right_rounded,
                                color: theme.textSecondary,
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
                            theme,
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
                                    color: theme.accentColor.withValues(alpha: 0.15),
                                  ),
                                  child: Icon(
                                    Icons.language_rounded,
                                    size: 20,
                                    color: theme.accentColor,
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
                                          color: theme.textPrimary,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        "${currentLang.flag} ${currentLang.name}",
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: theme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Trailing Right Arrow Icon
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: theme.textSecondary,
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
    required DayCycleTheme theme,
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
                    color: theme.accentColor.withValues(alpha: 0.15),
                  ),
                  child: Icon(icon, size: 20, color: theme.accentColor),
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
                          color: theme.textPrimary,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: theme.textSecondary,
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
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: theme.textSecondary,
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
