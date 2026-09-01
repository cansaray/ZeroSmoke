import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/font_provider.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/custom_decorations.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../dashboard/presentation/providers/theme_provider.dart';
import '../../../../core/performance/performance_provider.dart';
import 'edit_settings_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../wallpaper/presentation/screens/wallpaper_studio_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final Locale currentLocale = ref.watch(localeProvider);
    final String currentFont = ref.watch(fontProvider);
    final isMaster = ref.watch(isMasterThemeEnabledProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomAppBar(title: l10n.settingsTitle),
      body: AnimationLimiter(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          physics: const BouncingScrollPhysics(),
          children: AnimationConfiguration.toStaggeredList(
            duration: const Duration(milliseconds: 400),
            childAnimationBuilder: (widget) => FadeInAnimation(
              child: SlideAnimation(verticalOffset: 20, child: widget),
            ),
            children: <Widget>[
              _buildSectionTitle("HESAP YÖNETİMİ", isMaster),
              _buildMenuTile(
                context: context,
                ref: ref,
                title: "Profil Bilgilerim",
                subtitle: "E-posta, şifre ve güvenlik ayarları",
                icon: AppAssets.navProfile,
                isMaster: isMaster,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (BuildContext context) => const ProfileScreen()),
                ),
              ),
              const SizedBox(height: 20),
              
              _buildSectionTitle("DASHBOARD & HEDEFLER", isMaster),
              _buildMenuTile(
                context: context,
                ref: ref,
                title: "Bırakma Bilgilerim",
                subtitle: "Sigara alışkanlıklarını ve tarihi düzenle",
                icon: Icons.edit_note_rounded,
                isMaster: isMaster,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (BuildContext context) => const EditSettingsScreen()),
                ),
              ),
              
              _buildMenuTile(
                context: context,
                ref: ref,
                title: "Procedural Art (Wallpaper Studio)",
                subtitle: "Sana özel üretilen motivasyonel duvar kağıtları",
                icon: AppAssets.navWallpaper,
                isMaster: isMaster,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (BuildContext context) => const WallpaperStudioScreen()),
                ),
              ),
              
              const SizedBox(height: 20),
              _buildSectionTitle("BİLDİRİMLER", isMaster),
              _buildMenuTile(
                context: context,
                ref: ref,
                title: "Bildirim Ayarları",
                subtitle: "Motivasyon ve hatırlatıcı ayarları",
                icon: Icons.notifications_active_outlined,
                isMaster: isMaster,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (BuildContext context) => const NotificationsScreen()),
                ),
              ),
              
              const SizedBox(height: 20),
              _buildSectionTitle("PERFORMANS", isMaster),
              _buildPerformanceToggle(context, ref, isMaster),

              const SizedBox(height: 20),
              _buildSectionTitle("GÖRÜNÜM & DİL", isMaster),
              _buildLanguageSelector(context, ref, currentLocale, isMaster),
              const SizedBox(height: 12),
              _buildFontSelector(context, ref, currentFont, isMaster),
              const SizedBox(height: 12),
              _buildThemeSelector(context, ref, isMaster),
              
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPerformanceToggle(BuildContext context, WidgetRef ref, bool isMaster) {
    final blurFactor = ref.watch(performanceProvider.select((s) => s.blurFactor));
    final isLiteMode = ref.watch(performanceProvider.select((s) => s.isLiteMode));
    final activeColor = isMaster ? Colors.amber : Theme.of(context).colorScheme.primary;

    return CustomDecorations.glassWrapper(
      borderRadius: 20,
      performanceFactor: blurFactor,
      decoration: BoxDecoration(
        color: activeColor.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: SwitchListTile(
        secondary: Icon(Icons.speed_rounded, color: activeColor),
        title: Text("Lite Mode (Düşük Performans)", style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600)),
        subtitle: Text("Efektleri azaltarak pil ömrünü korur", style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.white54)),
        value: isLiteMode,
        activeColor: activeColor,
        onChanged: (val) => ref.read(performanceProvider.notifier).toggleLiteMode(),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isMaster) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 8, top: 8),
      child: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12, 
          fontWeight: FontWeight.w900, 
          color: isMaster ? Colors.amber.withOpacity(0.8) : const Color(0xFF38B273),
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildMenuTile({
    required BuildContext context,
    required WidgetRef ref,
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    bool isMaster = false,
  }) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final activeColor = isMaster ? Colors.amber : colorScheme.primary;
    final blurFactor = ref.watch(performanceProvider.select((s) => s.blurFactor));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: CustomDecorations.glassWrapper(
        borderRadius: 20,
        performanceFactor: blurFactor,
        decoration: BoxDecoration(
          color: activeColor.withOpacity(0.03),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white10),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: activeColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: activeColor, size: 24),
          ),
          title: Text(title, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
          subtitle: Text(subtitle, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.white54)),
          trailing: const Icon(Icons.chevron_right_rounded, size: 22, color: Colors.white24),
          onTap: onTap,
        ),
      ),
    );
  }

  Widget _buildLanguageSelector(BuildContext context, WidgetRef ref, Locale currentLocale, bool isMaster) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final activeColor = isMaster ? Colors.amber : colorScheme.primary;
    final perfFactor = ref.watch(performanceProvider).blurFactor;
    
    final Map<String, String> languages = <String, String>{
      'en': 'English',
      'tr': 'Türkçe',
      'de': 'Deutsch',
      'es': 'Español',
      'zh': '中文',
      'fr': 'Français',
    };

    return CustomDecorations.glassWrapper(
      borderRadius: 20,
      performanceFactor: perfFactor,
      decoration: BoxDecoration(
        color: activeColor.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: ExpansionTile(
        shape: const RoundedRectangleBorder(),
        collapsedShape: const RoundedRectangleBorder(),
        leading: Icon(Icons.translate_rounded, color: activeColor),
        title: Text("Dil: ${languages[currentLocale.languageCode] ?? 'English'}", style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600)),
        children: languages.entries.map((MapEntry<String, String> entry) {
          final bool isSelected = currentLocale.languageCode == entry.key;
          return ListTile(
            title: Text(entry.value, style: GoogleFonts.plusJakartaSans(color: isSelected ? activeColor : Colors.white70)),
            trailing: isSelected ? Icon(Icons.check_circle_rounded, color: activeColor, size: 20) : null,
            onTap: () {
              ref.read(localeProvider.notifier).setLocale(Locale(entry.key));
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFontSelector(BuildContext context, WidgetRef ref, String currentFont, bool isMaster) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final activeColor = isMaster ? Colors.amber : colorScheme.primary;
    final blurFactor = ref.watch(performanceProvider.select((s) => s.blurFactor));
    return CustomDecorations.glassWrapper(
      borderRadius: 20,
      performanceFactor: blurFactor,
      decoration: BoxDecoration(
        color: activeColor.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: ExpansionTile(
        shape: const RoundedRectangleBorder(),
        collapsedShape: const RoundedRectangleBorder(),
        leading: Icon(Icons.font_download_outlined, color: activeColor),
        title: Text("Yazı Tipi: $currentFont", style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600)),
        children: availableFonts.map((String font) {
          final bool isSelected = currentFont == font;
          return ListTile(
            title: Text(font, style: GoogleFonts.getFont(font, color: isSelected ? activeColor : Colors.white70)),
            trailing: isSelected ? Icon(Icons.check_circle_rounded, color: activeColor, size: 20) : null,
            onTap: () {
              ref.read(fontProvider.notifier).setFont(font);
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildThemeSelector(BuildContext context, WidgetRef ref, bool isMaster) {
    final ThemeState themeState = ref.watch(themeProvider);
    final ThemeNotifier themeNotifier = ref.read(themeProvider.notifier);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final activeColor = isMaster ? Colors.amber : colorScheme.primary;
    final blurFactor = ref.watch(performanceProvider.select((s) => s.blurFactor));
    return CustomDecorations.glassWrapper(
      borderRadius: 20,
      performanceFactor: blurFactor,
      decoration: BoxDecoration(
        color: activeColor.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: ExpansionTile(
        shape: const RoundedRectangleBorder(),
        collapsedShape: const RoundedRectangleBorder(),
        leading: Icon(Icons.palette_outlined, color: activeColor),
        title: Text("Renk Teması: ${themeState.currentTheme.name}", style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600)),
        children: AppTheme.themes.values.where((AppThemeModel t) => t.id != 'crisis').map((AppThemeModel theme) {
          final bool isSelected = themeState.currentTheme.id == theme.id;
          return ListTile(
            leading: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: isSelected ? activeColor : Colors.white10, width: 2),
                image: theme.backgroundImageUrl != null 
                    ? DecorationImage(image: NetworkImage(theme.backgroundImageUrl!), fit: BoxFit.cover)
                    : null,
                color: theme.backgroundImageUrl == null ? theme.primaryColor : null,
              ),
            ),
            title: Text(theme.name, style: GoogleFonts.plusJakartaSans(color: isSelected ? activeColor : Colors.white70)),
            trailing: isSelected ? Icon(Icons.check_circle_rounded, color: activeColor, size: 20) : null,
            onTap: () => themeNotifier.setTheme(theme.id),
          );
        }).toList(),
      ),
    );
  }

}

