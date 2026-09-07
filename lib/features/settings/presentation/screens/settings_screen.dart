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
import '../../../../core/widgets/day_cycle_scaffold.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/adaptive_color_service.dart';
import '../../../dashboard/presentation/providers/theme_provider.dart';
import '../../domain/models/settings_search_item.dart';
import '../providers/notification_provider.dart';
import '../widgets/custom_notification_schedule_sheet.dart';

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

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _searchQuery = '';
  final Set<String> _expandedCategoryIds = <String>{};

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.trim().toLowerCase();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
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
    final Color activeColor = isMaster ? Colors.amberAccent : const Color(0xFF00E5FF);
    final notificationSettings = ref.watch(notificationProvider);
    final themeState = ref.watch(themeProvider);

    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;
    final Color bgColor = dayCycleTheme.topSkyColor;
    final Color glassFill = getAdaptiveGlassColor(bgColor);
    final Color glassBorderColor = Colors.white.withValues(alpha: 0.12);

    final double bottomInset = MediaQuery.of(context).padding.bottom;

    final List<SettingsCategoryGroup> categories = <SettingsCategoryGroup>[
      const SettingsCategoryGroup(
        id: 'appearance',
        title: "GÖRÜNÜM VE TEMA",
        subtitle: "Arayüz rengi, font, blend modları",
        icon: Icons.palette_outlined,
        items: <SettingsSearchItem>[
          SettingsSearchItem(
            id: 'theme_master',
            title: "Ustalık Teması",
            subtitle: "Altın varaklı premium tasarım",
            icon: Icons.auto_awesome,
            categoryId: 'appearance',
            keywords: <String>['tema', 'ustalık', 'altın', 'gold', 'renk'],
          ),
          SettingsSearchItem(
            id: 'font_selection',
            title: "Tipografi Fontu",
            subtitle: "Yazı tipi ailesini değiştirin",
            icon: Icons.font_download_outlined,
            categoryId: 'appearance',
            keywords: <String>['font', 'yazı tipi', 'tipografi', 'plus jakarta'],
          ),
        ],
      ),
      const SettingsCategoryGroup(
        id: 'notifications',
        title: "BİLDİRİMLER VE UYARILAR",
        subtitle: "Hatırlatıcılar ve motivasyon mesajları",
        icon: Icons.notifications_none_rounded,
        items: <SettingsSearchItem>[
          SettingsSearchItem(
            id: 'notifications_toggle',
            title: "Anlık Bildirimler",
            subtitle: "Önemli kilometre taşlarında bildirim al",
            icon: Icons.emoji_events_outlined,
            categoryId: 'appearance',
            keywords: <String>['bildirim', 'notification', 'başarı', 'uyarı'],
          ),
        ],
      ),
    ];

    final bool isSearching = _searchQuery.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomAppBar(
        title: l10n.settingsTitle,
        titleStyle: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w900,
          fontSize: 18,
          letterSpacing: 1.2,
          color: getAdaptiveTextColor(bgColor),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: _buildSearchBox(activeColor),
            ),
            const Divider(color: Colors.white10, height: 1, thickness: 0.8),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 120 + bottomInset),
                physics: const BouncingScrollPhysics(),
                children: <Widget>[
                  if (categories[0].matches(_searchQuery))
                    _buildAccordionCategoryCard(
                      categoryId: 'appearance',
                      title: "GÖRÜNÜM VE TEMA",
                      subtitle: "Arayüz rengi, font, blend modları",
                      icon: Icons.palette_outlined,
                      activeColor: activeColor,
                      glassFill: glassFill,
                      glassBorderColor: glassBorderColor,
                      isForceExpanded: isSearching,
                      children: <Widget>[
                        // Dinamik 24 Saatlik Gökyüzü Döngüsü & Simülatör
                        Text(
                          "DİNAMİK 24 SAATLİK GÖKYÜZÜ DÖNGÜSÜ",
                          style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w800, color: activeColor, letterSpacing: 1.0),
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
                              foregroundColor: activeColor,
                              side: BorderSide(color: activeColor.withValues(alpha: 0.4)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const DayCycleTimeControlCard(),
                        const SizedBox(height: 20),

                        // 4 Dedicated Diurnal Slots Section
                        Text(
                          "ZAMAN DİLİMİ TEMA PRESETLERİ",
                          style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w800, color: activeColor, letterSpacing: 1.0),
                        ),
                        const SizedBox(height: 8),
                        _buildSelectionItem(
                          "Sabah (Ferah Gökyüzü MAVİ)",
                          themeState.currentTheme.id == 'morning',
                          activeColor,
                          () => ref.read(themeProvider.notifier).setTheme('morning'),
                        ),
                        _buildSelectionItem(
                          "Öğlen (Taze Zümrüt YEŞİL)",
                          themeState.currentTheme.id == 'noon',
                          activeColor,
                          () => ref.read(themeProvider.notifier).setTheme('noon'),
                        ),
                        _buildSelectionItem(
                          "Akşam (Sıcak Kehribar SARI)",
                          themeState.currentTheme.id == 'evening',
                          activeColor,
                          () => ref.read(themeProvider.notifier).setTheme('evening'),
                        ),
                        _buildSelectionItem(
                          "Gece (Obsidyen Altın GECE)",
                          themeState.currentTheme.id == 'night',
                          activeColor,
                          () => ref.read(themeProvider.notifier).setTheme('night'),
                        ),
                        const SizedBox(height: 12),

                        // Custom Theme Builder Button
                        OutlinedButton.icon(
                          onPressed: () => _showCustomThemeBuilderModal(context, activeColor),
                          icon: const Icon(Icons.add_reaction_rounded, size: 18),
                          label: Text(
                            "Özel Tema Oluştur (Custom Builder)",
                            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 12),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: activeColor,
                            side: BorderSide(color: activeColor.withValues(alpha: 0.4)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                        ),

                        // Render user custom themes if available
                        if (themeState.customThemes.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 10),
                          Text(
                            "ÖZEL TEMALARINIZ",
                            style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w800, color: activeColor, letterSpacing: 1.0),
                          ),
                          ...themeState.customThemes.map((AppThemeModel t) => _buildSelectionItem(
                                t.name,
                                themeState.currentTheme.id == t.id,
                                activeColor,
                                () => ref.read(themeProvider.notifier).setTheme(t.id),
                              )),
                        ],

                        const SizedBox(height: 12),
                        const Divider(color: Colors.white10, height: 16),

                        _buildGlassSwitchCard(
                          title: "Ustalık Teması",
                          subtitle: "Altın varaklı premium tasarım",
                          icon: Icons.auto_awesome,
                          value: isMaster,
                          activeColor: Colors.amberAccent,
                          glassFill: glassFill,
                          glassBorderColor: glassBorderColor,
                          isHighlighted: isSearching && 'ustalık altın tema'.contains(_searchQuery),
                          onChanged: (bool value) {
                            ref.read(themeProvider.notifier).toggleMasterTheme();
                          },
                        ),
                        const SizedBox(height: 10),
                        _buildGlassExpansionCard(
                          icon: Icons.font_download_outlined,
                          title: "Tipografi Fontu",
                          value: currentFont,
                          activeColor: activeColor,
                          glassFill: glassFill,
                          glassBorderColor: glassBorderColor,
                          children: availableFonts
                              .map((String font) => _buildSelectionItem(
                                    font,
                                    currentFont == font,
                                    activeColor,
                                    () => ref.read(fontProvider.notifier).setFont(font),
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                  const SizedBox(height: 16),

                  if (categories[1].matches(_searchQuery))
                    _buildAccordionCategoryCard(
                      categoryId: 'notifications',
                      title: "BİLDİRİMLER VE UYARILAR",
                      subtitle: "Hatırlatıcılar ve motivasyon mesajları",
                      icon: Icons.notifications_none_rounded,
                      activeColor: activeColor,
                      glassFill: glassFill,
                      glassBorderColor: glassBorderColor,
                      isForceExpanded: isSearching,
                      children: <Widget>[
                        _buildGlassSwitchCard(
                          title: "Anlık Bildirimler",
                          subtitle: "Önemli kilometre taşlarında bildirim al",
                          icon: Icons.emoji_events_outlined,
                          value: notificationSettings.isEnabled,
                          activeColor: activeColor,
                          glassFill: glassFill,
                          glassBorderColor: glassBorderColor,
                          onChanged: (bool value) {
                            ref.read(notificationProvider.notifier).toggleNotifications(value);
                          },
                        ),
                        const SizedBox(height: 10),
                        _buildGlassTile(
                          icon: Icons.schedule_rounded,
                          title: "Özel Bildirim Takvimi",
                          subtitle: "Günün özel saatlerinde destek mesajı al",
                          activeColor: activeColor,
                          glassFill: glassFill,
                          glassBorderColor: glassBorderColor,
                          onTap: () => _openCustomScheduleSheet(context),
                        ),
                      ],
                    ),
                  const SizedBox(height: 16),

                  _buildAccordionCategoryCard(
                    categoryId: 'language',
                    title: "DİL VE BÖLGE",
                    subtitle: "Uygulama dil ayarları",
                    icon: Icons.language_rounded,
                    activeColor: activeColor,
                    glassFill: glassFill,
                    glassBorderColor: glassBorderColor,
                    isForceExpanded: isSearching,
                    children: languages.entries.map((MapEntry<String, String> entry) {
                      final bool isSelected = currentLocale.languageCode == entry.key;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected ? activeColor.withValues(alpha: 0.12) : Colors.white.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? activeColor.withValues(alpha: 0.50) : Colors.white12,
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
                              color: isSelected ? activeColor : Colors.white54,
                            ),
                            title: Text(
                              entry.value,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                color: isSelected ? activeColor : Colors.white70,
                              ),
                            ),
                            trailing: isSelected
                                ? Icon(Icons.check_circle_rounded, color: activeColor, size: 20)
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
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBox(Color activeColor) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFF12161F),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _searchFocusNode.hasFocus ? activeColor.withValues(alpha: 0.5) : Colors.white12,
          width: 0.8,
        ),
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w500),
        cursorColor: activeColor,
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          hintText: "Ayar veya özellik ara...",
          hintStyle: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.white38),
          prefixIcon: Icon(Icons.search_rounded, color: activeColor, size: 20),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 18),
                  onPressed: () => _searchController.clear(),
                )
              : null,
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildAccordionCategoryCard({
    required String categoryId,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color activeColor,
    required Color glassFill,
    required Color glassBorderColor,
    required List<Widget> children,
    bool isForceExpanded = false,
  }) {
    final bool isExpanded = isForceExpanded || _expandedCategoryIds.contains(categoryId);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            color: glassFill,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isExpanded ? activeColor.withValues(alpha: 0.35) : glassBorderColor,
              width: 0.8,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              InkWell(
                onTap: isForceExpanded ? null : () => _toggleCategory(categoryId),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: activeColor.withValues(alpha: 0.15),
                        ),
                        child: Icon(icon, size: 20, color: activeColor),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!isForceExpanded)
                        AnimatedRotation(
                          turns: isExpanded ? 0.5 : 0.0,
                          duration: const Duration(milliseconds: 250),
                          child: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white60, size: 20),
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
                      const Divider(color: Colors.white10, height: 16, thickness: 0.8),
                      ...children,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassSwitchCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required Color activeColor,
    required Color glassFill,
    required Color glassBorderColor,
    required ValueChanged<bool> onChanged,
    bool isHighlighted = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isHighlighted ? activeColor.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isHighlighted ? activeColor.withValues(alpha: 0.5) : Colors.white12,
          width: 0.8,
        ),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 18, color: value ? activeColor : Colors.white54),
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
                    color: Colors.white,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeColor: activeColor,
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
    required Color activeColor,
    required Color glassFill,
    required Color glassBorderColor,
    required List<Widget> children,
    bool isHighlighted = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isHighlighted ? activeColor.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isHighlighted ? activeColor.withValues(alpha: 0.5) : Colors.white12,
          width: 0.8,
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Icon(icon, size: 18, color: activeColor),
          title: Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: Colors.white,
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
                  color: activeColor,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: Colors.white54, size: 18),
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
    required Color activeColor,
    required Color glassFill,
    required Color glassBorderColor,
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
            Icon(icon, size: 18, color: activeColor),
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
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white54, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionItem(
    String title,
    bool isSelected,
    Color activeColor,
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
          color: isSelected ? activeColor : Colors.white70,
        ),
      ),
      trailing: isSelected ? Icon(Icons.check_circle_rounded, color: activeColor, size: 18) : null,
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
    );
  }
}
