import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/font_provider.dart';
import '../../../../core/theme/debug_time_provider.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/dynamic_background_wrapper.dart';
import '../../../dashboard/presentation/providers/theme_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_layout_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/watermark_settings_provider.dart';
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

  String _getDebugTimeLabel(DebugTimeTheme theme) {
    switch (theme) {
      case DebugTimeTheme.realTime:
        return "Gerçek Zamanlı (Cihaz)";
      case DebugTimeTheme.morning:
        return "Sabah (Light)";
      case DebugTimeTheme.afternoon:
        return "Öğle (Light)";
      case DebugTimeTheme.evening:
        return "Akşam (Dark)";
      case DebugTimeTheme.night:
        return "Gece (Dark)";
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final Locale currentLocale = ref.watch(localeProvider);
    final String currentFont = ref.watch(fontProvider);
    final isMaster = ref.watch(isMasterThemeEnabledProvider);
    final activeColor = isMaster ? Colors.amberAccent : const Color(0xFF00E5FF);
    final notificationSettings = ref.watch(notificationProvider);
    final watermarkSettings = ref.watch(watermarkSettingsProvider);
    final dashboardLayout = ref.watch(dashboardLayoutProvider);
    final debugTimeTheme = ref.watch(debugTimeProvider);

    final bgScope = DynamicBackgroundScope.of(context);
    final Color bgColor = bgScope?.primaryColor ?? Colors.black;
    final Color glassFill = getAdaptiveGlassColor(bgColor);

    final Color glassBorderColor = Colors.white.withOpacity(0.12);

    final double bottomInset = MediaQuery.of(context).padding.bottom;
    final double scrollBottomMargin = bottomInset + 145.0;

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
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 10, 20, scrollBottomMargin),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // TODO: Remove before production
                // Debug Time Controller
                _buildSectionHeader("ZAMAN TEMASI (DEBUG)", activeColor),
                _buildGlassExpansionCard(
                  icon: Icons.access_time_rounded,
                  title: "Zaman Modu (Debug)",
                  value: _getDebugTimeLabel(debugTimeTheme),
                  activeColor: activeColor,
                  glassFill: glassFill,
                  glassBorderColor: glassBorderColor,
                  children: DebugTimeTheme.values
                      .map((t) => _buildSelectionItem(
                            _getDebugTimeLabel(t),
                            debugTimeTheme == t,
                            activeColor,
                            () {
                              ref.read(debugTimeProvider.notifier).state = t;
                            },
                          ))
                      .toList(),
                ),
                const SizedBox(height: 28),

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

                // 3. Customization Section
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

                const SizedBox(height: 28),

                // 4. Filigran Ayarları (Kategori)
                _buildSectionHeader("FİLİGRAN AYARLARI", activeColor),
                _buildGlassSwitchCard(
                  title: "Arka Plan Filigranı",
                  subtitle: "Rüzgar ve vizyon sembolü desenlerini göster",
                  icon: Icons.grain_rounded,
                  value: watermarkSettings.isWatermarkEnabled,
                  activeColor: activeColor,
                  glassFill: glassFill,
                  glassBorderColor: glassBorderColor,
                  onChanged: (value) {
                    ref.read(watermarkSettingsProvider.notifier).toggleWatermark(value);
                  },
                ),
                if (watermarkSettings.isWatermarkEnabled) ...[
                  const SizedBox(height: 12),
                  _buildGlassExpansionCard(
                    icon: Icons.opacity_rounded,
                    title: "Filigran Modu",
                    value: watermarkSettings.intensity == WatermarkIntensity.light
                        ? "Hafif"
                        : watermarkSettings.intensity == WatermarkIntensity.distinct
                            ? "Belirgin"
                            : watermarkSettings.intensity == WatermarkIntensity.custom
                                ? "Özel"
                                : "Kapalı",
                    activeColor: activeColor,
                    glassFill: glassFill,
                    glassBorderColor: glassBorderColor,
                    children: [
                      _buildSelectionItem(
                        "Hafif (%4.5)",
                        watermarkSettings.intensity == WatermarkIntensity.light,
                        activeColor,
                        () => ref.read(watermarkSettingsProvider.notifier).setIntensity(WatermarkIntensity.light),
                      ),
                      _buildSelectionItem(
                        "Belirgin (%9.5)",
                        watermarkSettings.intensity == WatermarkIntensity.distinct,
                        activeColor,
                        () => ref.read(watermarkSettingsProvider.notifier).setIntensity(WatermarkIntensity.distinct),
                      ),
                      _buildSelectionItem(
                        "Özel (Manuel Slider)",
                        watermarkSettings.intensity == WatermarkIntensity.custom,
                        activeColor,
                        () => ref.read(watermarkSettingsProvider.notifier).setIntensity(WatermarkIntensity.custom),
                      ),
                      _buildSelectionItem(
                        "Kapalı",
                        watermarkSettings.intensity == WatermarkIntensity.off,
                        activeColor,
                        () => ref.read(watermarkSettingsProvider.notifier).setIntensity(WatermarkIntensity.off),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildGlassSliderCard(
                    title: "Filigran Boyutu",
                    valueLabel: "${watermarkSettings.size.toInt()} px",
                    icon: Icons.photo_size_select_large_rounded,
                    value: watermarkSettings.size,
                    min: 16.0,
                    max: 40.0,
                    divisions: 24,
                    activeColor: activeColor,
                    glassFill: glassFill,
                    glassBorderColor: glassBorderColor,
                    onChanged: (val) {
                      ref.read(watermarkSettingsProvider.notifier).setSize(val);
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildGlassSliderCard(
                    title: "Filigran Şeffaflığı (Opacity)",
                    valueLabel: "%${(watermarkSettings.opacity * 100).toInt()}",
                    icon: Icons.tune_rounded,
                    value: watermarkSettings.opacity,
                    min: 0.01,
                    max: 0.20,
                    divisions: 19,
                    activeColor: activeColor,
                    glassFill: glassFill,
                    glassBorderColor: glassBorderColor,
                    onChanged: (val) {
                      ref.read(watermarkSettingsProvider.notifier).setCustomOpacity(val);
                    },
                  ),
                ],

                const SizedBox(height: 28),

                // 5. Ana Sayfa Düzeni (Kategori)
                _buildSectionHeader("ANA SAYFA DÜZENİ", activeColor),
                _buildGlassSwitchCard(
                  title: "Finansal Tasarruf Kartı",
                  subtitle: "Cepte Kalan Para (₺)",
                  icon: Icons.account_balance_wallet_rounded,
                  value: dashboardLayout.showFinancialSummary,
                  activeColor: activeColor,
                  glassFill: glassFill,
                  glassBorderColor: glassBorderColor,
                  onChanged: (val) {
                    ref.read(dashboardLayoutProvider.notifier).toggleFinancial(val);
                  },
                ),
                const SizedBox(height: 12),
                _buildGlassSwitchCard(
                  title: "İçilmeyen Sigara Kartı",
                  subtitle: "İçilmeyen Sigara (Adet)",
                  icon: Icons.smoke_free_rounded,
                  value: dashboardLayout.showCigarettesSummary,
                  activeColor: activeColor,
                  glassFill: glassFill,
                  glassBorderColor: glassBorderColor,
                  onChanged: (val) {
                    ref.read(dashboardLayoutProvider.notifier).toggleCigarettes(val);
                  },
                ),
                const SizedBox(height: 12),
                _buildGlassSwitchCard(
                  title: "Yaklaşan Biyolojik Hedef",
                  subtitle: "Sıradaki sağlık iyileşmesi ilerleme kartı",
                  icon: Icons.favorite_rounded,
                  value: dashboardLayout.showNextMilestone,
                  activeColor: activeColor,
                  glassFill: glassFill,
                  glassBorderColor: glassBorderColor,
                  onChanged: (val) {
                    ref.read(dashboardLayoutProvider.notifier).toggleNextMilestone(val);
                  },
                ),
                const SizedBox(height: 12),
                _buildGlassSwitchCard(
                  title: "Aşırı İstek / Nefes Egzersizi",
                  subtitle: "Kriz anında hızlı rahatlama kısayolu",
                  icon: Icons.air_rounded,
                  value: dashboardLayout.showQuickRelief,
                  activeColor: activeColor,
                  glassFill: glassFill,
                  glassBorderColor: glassBorderColor,
                  onChanged: (val) {
                    ref.read(dashboardLayoutProvider.notifier).toggleQuickRelief(val);
                  },
                ),
                const SizedBox(height: 12),
                _buildGlassSwitchCard(
                  title: "Hayal Sandığı İlerlemesi",
                  subtitle: "Hedeflenen hayalin tasarruf durumu",
                  icon: Icons.inventory_2_rounded,
                  value: dashboardLayout.showDreamChest,
                  activeColor: activeColor,
                  glassFill: glassFill,
                  glassBorderColor: glassBorderColor,
                  onChanged: (val) {
                    ref.read(dashboardLayoutProvider.notifier).toggleDreamChest(val);
                  },
                ),
                const SizedBox(height: 12),
                _buildGlassSwitchCard(
                  title: "Günlük İrade ve Mod Takibi",
                  subtitle: "Günün irade seviyesini kaydetme kartı",
                  icon: Icons.psychology_rounded,
                  value: dashboardLayout.showWillpowerTracker,
                  activeColor: activeColor,
                  glassFill: glassFill,
                  glassBorderColor: glassBorderColor,
                  onChanged: (val) {
                    ref.read(dashboardLayoutProvider.notifier).toggleWillpowerTracker(val);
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

  Widget _buildGlassSliderCard({
    required String title,
    required String valueLabel,
    required IconData icon,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required Color activeColor,
    required Color glassFill,
    required Color glassBorderColor,
    required ValueChanged<double> onChanged,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: glassFill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: glassBorderColor, width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: activeColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: activeColor, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: activeColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: activeColor.withOpacity(0.3), width: 0.5),
                    ),
                    child: Text(
                      valueLabel,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: activeColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: activeColor,
                  inactiveTrackColor: Colors.white24,
                  thumbColor: activeColor,
                  overlayColor: activeColor.withOpacity(0.2),
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                ),
                child: Slider(
                  value: value.clamp(min, max),
                  min: min,
                  max: max,
                  divisions: divisions,
                  onChanged: onChanged,
                ),
              ),
            ],
          ),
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
