import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/font_provider.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/widgets/day_cycle_scaffold.dart';
import '../../../dashboard/presentation/providers/theme_provider.dart';
import '../providers/notification_provider.dart';
import '../widgets/custom_notification_schedule_sheet.dart';

enum AppearanceThemeMode { automatic, night, day }

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  static const Map<String, String> languages = <String, String>{
    'en': 'English',
    'tr': 'Türkçe',
  };

  static const List<String> availableFonts = <String>[
    'Plus Jakarta Sans',
    'JetBrains Mono',
    'Outfit',
    'Montserrat',
    'Cinzel',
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

  void _showCustomThemeBuilderModal(BuildContext context, Color activeColor) {
    HapticFeedback.mediumImpact();

    final TextEditingController nameController = TextEditingController();
    Color selectedBg = const Color(0xFF0F172A);
    Color selectedAccent = const Color(0xFF38BDF8);

    const List<Color> bgPresets = <Color>[
      Color(0xFF0D0F12),
      Color(0xFF0F172A),
      Color(0xFF022C22),
      Color(0xFF2A0800),
      Color(0xFF1B1B2F),
      Color(0xFF1A0923),
    ];

    const List<Color> accentPresets = <Color>[
      Color(0xFFD4AF37),
      Color(0xFF38BDF8),
      Color(0xFF10B981),
      Color(0xFFF59E0B),
      Color(0xFF00E5FF),
      Color(0xFFFF4081),
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setModalState) {
            final double ratio = AppTheme.calculateContrastRatio(selectedAccent, selectedBg);
            final bool isCompliant = ratio >= 4.5;

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D0F12),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                      border: Border.all(color: Colors.white12, width: 0.8),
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
                        Text(
                          "ÖZEL TEMA OLUŞTUR",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 16),

                        TextField(
                          controller: nameController,
                          style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.white),
                          decoration: InputDecoration(
                            hintText: "Tema Adı (ör. Mavi Gece)",
                            hintStyle: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.white38),
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.05),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                        ),
                        const SizedBox(height: 16),

                        Text(
                          "Arka Plan Rengi:",
                          style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white70),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: bgPresets.map((Color c) {
                            final bool isSel = selectedBg == c;
                            return GestureDetector(
                              onTap: () => setModalState(() => selectedBg = c),
                              child: Container(
                                margin: const EdgeInsets.only(right: 10),
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: c,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSel ? Colors.white : Colors.white24,
                                    width: isSel ? 2.5 : 1.0,
                                  ),
                                ),
                                child: isSel ? const Icon(Icons.check, size: 18, color: Colors.white) : null,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),

                        Text(
                          "Vurgu Rengi:",
                          style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white70),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: accentPresets.map((Color c) {
                            final bool isSel = selectedAccent == c;
                            return GestureDetector(
                              onTap: () => setModalState(() => selectedAccent = c),
                              child: Container(
                                margin: const EdgeInsets.only(right: 10),
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: c,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSel ? Colors.white : Colors.white24,
                                    width: isSel ? 2.5 : 1.0,
                                  ),
                                ),
                                child: isSel ? const Icon(Icons.check, size: 18, color: Colors.black) : null,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isCompliant
                                ? const Color(0xFF10B981).withValues(alpha: 0.15)
                                : Colors.orangeAccent.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isCompliant ? const Color(0xFF10B981) : Colors.orangeAccent,
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                isCompliant ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
                                color: isCompliant ? const Color(0xFF10B981) : Colors.orangeAccent,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      isCompliant
                                          ? "WCAG 2.1 Yüksek Kontrast (${ratio.toStringAsFixed(1)}:1) ✓"
                                          : "WCAG 2.1 Düşük Kontrast (${ratio.toStringAsFixed(1)}:1) ⚠️",
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: isCompliant ? const Color(0xFF10B981) : Colors.orangeAccent,
                                      ),
                                    ),
                                    Text(
                                      isCompliant ? "Metin Okunabilirliği Mükemmel" : "Yazıların okunması zor olabilir",
                                      style: GoogleFonts.plusJakartaSans(fontSize: 10, color: Colors.white70),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final String name = nameController.text.trim().isNotEmpty
                                  ? nameController.text.trim()
                                  : "Özel Tema";
                              final String id = "custom_${DateTime.now().millisecondsSinceEpoch}";

                              final newCustomTheme = AppThemeModel(
                                id: id,
                                name: name,
                                primaryColor: selectedAccent,
                                accentColor: selectedAccent.withValues(alpha: 0.8),
                                backgroundColor: selectedBg,
                                gradientColors: <Color>[selectedBg, selectedBg.withValues(alpha: 0.8)],
                                isDark: true,
                                isCustom: true,
                              );

                              await ref.read(themeProvider.notifier).addCustomTheme(newCustomTheme);
                              if (ctx.mounted) {
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("'$name' teması kaydedildi ve uygulandı!")),
                                );
                              }
                            },
                            icon: const Icon(Icons.palette_rounded, color: Colors.black),
                            label: Text(
                              "Kaydet ve Uygula",
                              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, color: Colors.black),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: selectedAccent,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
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
    final bool isMaster = ref.watch(isMasterThemeEnabledProvider);
    final notificationSettings = ref.watch(notificationProvider);
    final themeState = ref.watch(themeProvider);

    final DayCycleTheme theme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.night;

    final dayCycleController = ref.watch(dayCycleControllerProvider);
    final TimeOfDay? simTime = dayCycleController.simulatedTime;

    AppearanceThemeMode currentAppearanceMode = AppearanceThemeMode.automatic;
    if (simTime != null) {
      if (simTime.hour >= 11 && simTime.hour <= 16) {
        currentAppearanceMode = AppearanceThemeMode.day;
      } else {
        currentAppearanceMode = AppearanceThemeMode.night;
      }
    }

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
                            // Appearance & Theme Selector (Dynamic Cycle Controller)
                            Text(
                              "GÖRÜNÜM VE TEMA MODU",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: theme.accentColor,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 8),

                            _buildThemeModeTile(
                              title: "Otomatik (Günün Saatine Göre Dinamik Döngü)",
                              subtitle: "Sistem saatine göre otomatik değişir",
                              emoji: "🌅",
                              isSelected: currentAppearanceMode == AppearanceThemeMode.automatic,
                              theme: theme,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                ref.read(dayCycleControllerProvider).clearSimulatedTime();
                                ref.read(themeProvider.notifier).setTheme('night');
                              },
                            ),
                            const SizedBox(height: 6),
                            _buildThemeModeTile(
                              title: "Sabit Gece Modu (Koyu)",
                              subtitle: "Koyu obsidyen gece teması",
                              emoji: "🌙",
                              isSelected: currentAppearanceMode == AppearanceThemeMode.night,
                              theme: theme,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                ref.read(dayCycleControllerProvider).setSimulatedTime(const TimeOfDay(hour: 1, minute: 0));
                                ref.read(themeProvider.notifier).setTheme('night');
                              },
                            ),
                            const SizedBox(height: 6),
                            _buildThemeModeTile(
                              title: "Sabit Gündüz Modu (Açık)",
                              subtitle: "Aydınlık ferah gökyüzü teması",
                              emoji: "☀️",
                              isSelected: currentAppearanceMode == AppearanceThemeMode.day,
                              theme: theme,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                ref.read(dayCycleControllerProvider).setSimulatedTime(const TimeOfDay(hour: 12, minute: 0));
                                ref.read(themeProvider.notifier).setTheme('noon');
                              },
                            ),

                            const SizedBox(height: 16),

                            // Dinamik 24 Saatlik Gökyüzü Döngüsü Simülatörü
                            Text(
                              "DİNAMİK GÖKYÜZÜ SİMÜLATÖRÜ",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: theme.accentColor,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () => Navigator.pushNamed(context, AppRouter.dayCycleDemo),
                                icon: const Icon(Icons.wb_twilight_rounded, size: 18),
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    "Dinamik Gökyüzü Ekranını Aç (DayCycleScaffold)",
                                    style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 12),
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: theme.accentColor,
                                  side: BorderSide(color: theme.accentColor.withValues(alpha: 0.4)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const DayCycleTimeControlCard(),
                            const SizedBox(height: 16),

                            // Custom Theme Builder Button
                            OutlinedButton.icon(
                              onPressed: () => _showCustomThemeBuilderModal(context, theme.accentColor),
                              icon: const Icon(Icons.add_reaction_rounded, size: 18),
                              label: Text(
                                "Özel Tema Oluştur (Custom Builder)",
                                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 12),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: theme.accentColor,
                                side: BorderSide(color: theme.accentColor.withValues(alpha: 0.4)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                            ),

                            if (themeState.customThemes.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 10),
                              Text(
                                "ÖZEL TEMALARINIZ",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: theme.accentColor,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              ...themeState.customThemes.map(
                                (AppThemeModel t) => _buildSelectionItem(
                                  t.name,
                                  themeState.currentTheme.id == t.id,
                                  theme,
                                  () => ref.read(themeProvider.notifier).setTheme(t.id),
                                ),
                              ),
                            ],

                            const SizedBox(height: 12),
                            Divider(color: Colors.white.withValues(alpha: 0.05), height: 16),

                            _buildGlassSwitchCard(
                              title: "Ustalık Teması",
                              subtitle: "Altın varaklı premium tasarım",
                              icon: Icons.auto_awesome,
                              value: isMaster,
                              theme: theme,
                              onChanged: (bool value) {
                                ref.read(themeProvider.notifier).toggleMasterTheme();
                              },
                            ),
                            const SizedBox(height: 10),
                            _buildGlassExpansionCard(
                              icon: Icons.font_download_outlined,
                              title: "Tipografi Fontu",
                              value: currentFont,
                              theme: theme,
                              children: availableFonts
                                  .map(
                                    (String font) => _buildSelectionItem(
                                      font,
                                      currentFont == font,
                                      theme,
                                      () => ref.read(fontProvider.notifier).setFont(font),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),

                        Divider(
                          color: Colors.white.withValues(alpha: 0.05),
                          height: 1,
                          thickness: 0.8,
                        ),

                        // Group 2: Notifications and Alerts with Modern Toggle Switch on the right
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
                            _buildGlassSwitchCard(
                              title: "Anlık Bildirimler",
                              subtitle: "Önemli kilometre taşlarında bildirim al",
                              icon: Icons.emoji_events_outlined,
                              value: notificationSettings.isEnabled,
                              theme: theme,
                              onChanged: (bool value) {
                                ref.read(notificationProvider.notifier).toggleNotifications(value);
                              },
                            ),
                            const SizedBox(height: 10),
                            _buildGlassTile(
                              icon: Icons.schedule_rounded,
                              title: "Özel Bildirim Takvimi",
                              subtitle: "Günün özel saatlerinde destek mesajı al",
                              theme: theme,
                              onTap: () => _openCustomScheduleSheet(context),
                            ),
                          ],
                        ),

                        Divider(
                          color: Colors.white.withValues(alpha: 0.05),
                          height: 1,
                          thickness: 0.8,
                        ),

                        // Group 3: Language and Region with Minimal Badge & Right Arrow on the right
                        _buildAccordionRow(
                          categoryId: 'language',
                          title: "Language and Region",
                          subtitle: "Uygulama dil ayarları",
                          icon: Icons.language_rounded,
                          theme: theme,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.white12, width: 0.8),
                                ),
                                child: Text(
                                  currentLocale.languageCode.toUpperCase(),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: theme.textSecondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: theme.textSecondary,
                                size: 20,
                              ),
                            ],
                          ),
                          children: languages.entries.map((MapEntry<String, String> entry) {
                            final bool isSelected = currentLocale.languageCode == entry.key;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? theme.accentColor.withValues(alpha: 0.12)
                                      : Colors.white.withValues(alpha: 0.04),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSelected
                                        ? theme.accentColor.withValues(alpha: 0.50)
                                        : Colors.white12,
                                    width: 0.8,
                                  ),
                                ),
                                child: ListTile(
                                  dense: true,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                                  leading: Icon(
                                    Icons.translate_rounded,
                                    size: 20,
                                    color: isSelected ? theme.accentColor : theme.textSecondary,
                                  ),
                                  title: Text(
                                    entry.value,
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
                                    HapticFeedback.lightImpact();
                                    ref.read(localeProvider.notifier).setLocale(Locale(entry.key));
                                  },
                                ),
                              ),
                            );
                          }).toList(),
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

  Widget _buildThemeModeTile({
    required String title,
    required String subtitle,
    required String emoji,
    required bool isSelected,
    required DayCycleTheme theme,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isSelected ? theme.accentColor.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? theme.accentColor : Colors.white12,
          width: isSelected ? 1.2 : 0.8,
        ),
      ),
      child: ListTile(
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        leading: Text(
          emoji,
          style: const TextStyle(fontSize: 20),
        ),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? theme.accentColor : theme.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10,
            color: isSelected ? theme.accentColor.withValues(alpha: 0.8) : theme.textSecondary,
          ),
        ),
        trailing: Icon(
          isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
          color: isSelected ? theme.accentColor : theme.textSecondary,
          size: 20,
        ),
        onTap: onTap,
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

  Widget _buildGlassSwitchCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required DayCycleTheme theme,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white12,
          width: 0.8,
        ),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 18, color: value ? theme.accentColor : theme.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: theme.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeColor: theme.accentColor,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildGlassExpansionCard({
    required IconData icon,
    required String title,
    required String value,
    required DayCycleTheme theme,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white12,
          width: 0.8,
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Icon(icon, size: 18, color: theme.accentColor),
          title: Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: theme.textPrimary,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: theme.accentColor,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, color: theme.textSecondary, size: 18),
            ],
          ),
          children: children,
        ),
      ),
    );
  }

  Widget _buildGlassTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required DayCycleTheme theme,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white12, width: 0.8),
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 18, color: theme.accentColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: theme.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      color: theme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: theme.textSecondary, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionItem(
    String title,
    bool isSelected,
    DayCycleTheme theme,
    VoidCallback onTap,
  ) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      title: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
          color: isSelected ? theme.accentColor : theme.textPrimary,
        ),
      ),
      trailing: isSelected ? Icon(Icons.check_circle_rounded, color: theme.accentColor, size: 18) : null,
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
    );
  }
}
