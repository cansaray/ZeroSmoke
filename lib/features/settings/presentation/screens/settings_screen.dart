import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/font_provider.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../dashboard/presentation/providers/theme_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/slogan_settings_provider.dart';
import 'edit_settings_screen.dart';
import 'profile_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  static const Map<String, String> languages = {
    'en': 'English',
    'tr': 'Türkçe',
    'de': 'Deutsch',
    'es': 'Español',
    'zh': '中文',
    'fr': 'Français',
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final Locale currentLocale = ref.watch(localeProvider);
    final String currentFont = ref.watch(fontProvider);
    final isMaster = ref.watch(isMasterThemeEnabledProvider);
    final activeColor = isMaster ? Colors.amberAccent : const Color(0xFF00E5FF);
    final sloganState = ref.watch(sloganSettingsProvider);
    final notificationSettings = ref.watch(notificationProvider);

    final int hour = DateTime.now().hour;
    final bool isLightGlobal = hour >= 6 && hour < 18;

    // Translucent fill based on global luminance condition
    final Color glassFill = isLightGlobal
        ? Colors.black.withOpacity(0.15)
        : Colors.white.withOpacity(0.08);

    final Color glassBorderColor = Colors.white.withOpacity(0.12);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomAppBar(
        title: l10n.settingsTitle,
        titleStyle: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w900,
          fontSize: 18,
          letterSpacing: 1.2,
          color: Colors.white,
        ),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // 1. Profile / Account Section
                _buildGlassProfileSection(
                  activeColor: activeColor,
                  glassFill: glassFill,
                  glassBorderColor: glassBorderColor,
                ),
                const SizedBox(height: 28),

                // 2. Control Panel Section
                _buildSectionHeader("KONTROL PANELİ", activeColor),
                _buildGlassTile(
                  title: "Bırakma Bilgilerim",
                  subtitle: "Hedef ve alışkanlık güncellemeleri",
                  icon: Icons.auto_awesome_outlined,
                  activeColor: activeColor,
                  glassFill: glassFill,
                  glassBorderColor: glassBorderColor,
                  onTap: () => _navigateTo(const EditSettingsScreen()),
                ),

                const SizedBox(height: 28),

                // 3. Interaction Section
                _buildSectionHeader("ETKİLEŞİM", activeColor),
                _buildGlassSloganSwitchCard(
                  isSloganEnabled: sloganState.isSloganEnabled,
                  activeColor: activeColor,
                  glassFill: glassFill,
                  glassBorderColor: glassBorderColor,
                  onChanged: (value) {
                    ref.read(sloganSettingsProvider.notifier).toggleSlogan(value);
                  },
                ),

                const SizedBox(height: 28),

                // 4. Customization Section
                _buildSectionHeader("ÖZELLEŞTİRME", activeColor),
                _buildGlassExpansionCard(
                  icon: Icons.translate_rounded,
                  title: "Uygulama Dili",
                  value: languages[currentLocale.languageCode] ?? "Türkçe",
                  activeColor: activeColor,
                  glassFill: glassFill,
                  glassBorderColor: glassBorderColor,
                  children: languages.entries
                      .map((e) => _buildSelectionItem(
                            e.value,
                            currentLocale.languageCode == e.key,
                            activeColor,
                            () {
                              ref
                                  .read(localeProvider.notifier)
                                  .setLocale(Locale(e.key));
                            },
                          ))
                      .toList(),
                ),
                const SizedBox(height: 12),
                _buildGlassExpansionCard(
                  icon: Icons.font_download_outlined,
                  title: "Yazı Tipi",
                  value: currentFont,
                  activeColor: activeColor,
                  glassFill: glassFill,
                  glassBorderColor: glassBorderColor,
                  children: availableFonts
                      .map((f) => _buildSelectionItem(
                            f,
                            currentFont == f,
                            activeColor,
                            () {
                              ref.read(fontProvider.notifier).setFont(f);
                            },
                            font: f,
                          ))
                      .toList(),
                ),
                const SizedBox(height: 12),
                _buildGlassSwitchCard(
                  title: "Başarı Bildirimleri",
                  subtitle: "Önemli kilometre taşlarında bildirim al",
                  icon: Icons.emoji_events_outlined,
                  value: notificationSettings.milestonesEnabled,
                  activeColor: activeColor,
                  glassFill: glassFill,
                  glassBorderColor: glassBorderColor,
                  onChanged: (value) {
                    ref
                        .read(notificationProvider.notifier)
                        .toggleMilestones(value);
                  },
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color activeColor) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 12),
      child: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w900,
          letterSpacing: 2.0,
          color: activeColor.withOpacity(0.7),
        ),
      ),
    );
  }

  Widget _buildGlassProfileSection({
    required Color activeColor,
    required Color glassFill,
    required Color glassBorderColor,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: glassFill,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: glassBorderColor, width: 0.8),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: activeColor, width: 1.5),
                ),
                child: CircleAvatar(
                  radius: 28,
                  backgroundColor: activeColor.withOpacity(0.12),
                  child: Icon(Icons.person_outline_rounded,
                      color: activeColor, size: 28),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "PROFİL BİLGİLERİM",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                        color: activeColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Hesap ve Güvenlik",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _navigateTo(const ProfileScreen()),
                icon: Icon(Icons.arrow_forward_ios_rounded,
                    color: activeColor, size: 16),
                style: IconButton.styleFrom(
                  backgroundColor: activeColor.withOpacity(0.12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color activeColor,
    required Color glassFill,
    required Color glassBorderColor,
    required VoidCallback onTap,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: glassFill,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: glassBorderColor, width: 0.8),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: activeColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: activeColor, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: Colors.white,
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
                const Icon(Icons.chevron_right_rounded, color: Colors.white38),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassSloganSwitchCard({
    required bool isSloganEnabled,
    required Color activeColor,
    required Color glassFill,
    required Color glassBorderColor,
    required ValueChanged<bool> onChanged,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: glassFill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: glassBorderColor, width: 0.8),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: activeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.auto_awesome_rounded,
                    color: activeColor, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Kazanım Başlığı",
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Ana ekranda motivasyon sloganını göster",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: isSloganEnabled,
                onChanged: onChanged,
                activeColor: activeColor,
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
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: glassFill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: glassBorderColor, width: 0.8),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: activeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: activeColor, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: Colors.white,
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
              Switch.adaptive(
                value: value,
                onChanged: onChanged,
                activeColor: activeColor,
              ),
            ],
          ),
        ),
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
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          decoration: BoxDecoration(
            color: glassFill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: glassBorderColor, width: 0.8),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              leading: Icon(icon, color: activeColor, size: 22),
              title: Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
              trailing: Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  color: activeColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: children,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionItem(
    String label,
    bool isSelected,
    Color activeColor,
    VoidCallback onTap, {
    String? font,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      title: Text(
        label,
        style: font != null
            ? GoogleFonts.getFont(font,
                color: isSelected ? activeColor : Colors.white70)
            : GoogleFonts.plusJakartaSans(
                color: isSelected ? activeColor : Colors.white70),
      ),
      trailing: isSelected
          ? Icon(Icons.check_circle_rounded, color: activeColor, size: 18)
          : null,
    );
  }

  void _navigateTo(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}
