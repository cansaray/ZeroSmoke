import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import 'dart:async';
import 'package:zero_smoke/l10n/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/font_provider.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../dashboard/presentation/providers/theme_provider.dart';
import '../../../../core/performance/performance_provider.dart';
import 'edit_settings_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../wallpaper/presentation/screens/wallpaper_studio_screen.dart';
import 'package:sensors_plus/sensors_plus.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final ScrollController _scrollController = ScrollController();
  double _blurPower = 10.0;
  double _gyroX = 0, _gyroY = 0;
  StreamSubscription? _gyroSubscription;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _gyroSubscription = gyroscopeEvents.listen((event) {
      if (mounted) {
        setState(() {
          _gyroX = (_gyroX + event.y * 2).clamp(-15.0, 15.0);
          _gyroY = (_gyroY + event.x * 2).clamp(-15.0, 15.0);
        });
      }
    });
  }

  void _onScroll() {
    final offset = _scrollController.offset;
    // Kaydırdıkça blur miktarını artır (interaktif derinlik)
    setState(() {
      _blurPower = (10.0 + (offset / 20)).clamp(10.0, 30.0);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _gyroSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final Locale currentLocale = ref.watch(localeProvider);
    final String currentFont = ref.watch(fontProvider);
    final isMaster = ref.watch(isMasterThemeEnabledProvider);
    final themeState = ref.watch(themeProvider);
    final activeColor = isMaster ? Colors.amber : Theme.of(context).colorScheme.primary;
    final perfState = ref.watch(performanceProvider);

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
      body: Stack(
        children: [
          // 1. Gelişmiş Arka Plan Katmanları
          if (!perfState.isLiteMode) ...[
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: _blurPower, sigmaY: _blurPower),
                child: Container(color: Colors.black.withOpacity(0.4)),
              ),
            ),
            // Parallax Glow Elements
            AnimatedPositioned(
              duration: const Duration(milliseconds: 100),
              top: 50 + _gyroY,
              right: -80 + _gyroX,
              child: _buildGlowOrb(activeColor, 400),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 100),
              bottom: 100 - _gyroY,
              left: -50 - _gyroX,
              child: _buildGlowOrb(activeColor.withOpacity(0.5), 300),
            ),
          ],

          // 2. Ana Ayarlar Listesi
          AnimationLimiter(
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
              physics: const BouncingScrollPhysics(),
              children: AnimationConfiguration.toStaggeredList(
                duration: const Duration(milliseconds: 600),
                childAnimationBuilder: (widget) => FadeInAnimation(
                  child: SlideAnimation(verticalOffset: 40, curve: Curves.easeOutQuart, child: widget),
                ),
                children: [
                  _buildPremiumProfileSection(activeColor, isMaster),
                  const SizedBox(height: 32),
                  
                  _buildSectionHeader("KONTROL PANELİ", isMaster, activeColor),
                  _buildModernTile(
                    title: "Bırakma Bilgilerim",
                    subtitle: "Hedef ve alışkanlık güncellemeleri",
                    icon: Icons.auto_awesome_outlined,
                    activeColor: activeColor,
                    onTap: () => _navigateTo(const EditSettingsScreen()),
                  ),
                  _buildModernTile(
                    title: "Wallpaper Studio",
                    subtitle: "Motivasyonel görsel üretici",
                    icon: Icons.brush_outlined,
                    activeColor: activeColor,
                    onTap: () => _navigateTo(const WallpaperStudioScreen()),
                  ),

                  const SizedBox(height: 32),
                  _buildSectionHeader("ETKİLEŞİM", isMaster, activeColor),
                  _buildModernTile(
                    title: "Bildirim Ayarları",
                    subtitle: "Akıllı hatırlatıcı yönetimi",
                    icon: Icons.notifications_none_rounded,
                    activeColor: activeColor,
                    onTap: () => _navigateTo(const NotificationsScreen()),
                  ),
                  _buildPerformanceCard(perfState, activeColor),

                  const SizedBox(height: 32),
                  _buildSectionHeader("ÖZELLEŞTİRME", isMaster, activeColor),
                  _buildExpansionCard(
                    icon: Icons.translate_rounded,
                    title: "Uygulama Dili",
                    value: languages[currentLocale.languageCode] ?? "Türkçe",
                    activeColor: activeColor,
                    children: languages.entries.map((e) => _buildSelectionItem(e.value, currentLocale.languageCode == e.key, activeColor, () {
                      ref.read(localeProvider.notifier).setLocale(Locale(e.key));
                    })).toList(),
                  ),
                  const SizedBox(height: 12),
                  _buildExpansionCard(
                    icon: Icons.font_download_outlined,
                    title: "Yazı Tipi",
                    value: currentFont,
                    activeColor: activeColor,
                    children: availableFonts.map((f) => _buildSelectionItem(f, currentFont == f, activeColor, () {
                      ref.read(fontProvider.notifier).setFont(f);
                    }, font: f)).toList(),
                  ),
                  const SizedBox(height: 12),
                  _buildExpansionCard(
                    icon: Icons.palette_outlined,
                    title: "Görsel Tema",
                    value: themeState.currentTheme.name,
                    activeColor: activeColor,
                    children: AppTheme.themes.values.where((t) => t.id != 'crisis').map((t) => _buildThemeItem(t, themeState.currentTheme.id == t.id, activeColor, () {
                      ref.read(themeProvider.notifier).setTheme(t.id);
                    })).toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlowOrb(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withOpacity(0.15), Colors.transparent],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isMaster, Color activeColor) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 12),
      child: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w900,
          letterSpacing: 2.0,
          color: activeColor.withOpacity(0.6),
        ),
      ),
    );
  }

  Widget _buildPremiumProfileSection(Color activeColor, bool isMaster) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            activeColor.withOpacity(0.15),
            activeColor.withOpacity(0.05),
          ],
        ),
        border: Border.all(color: activeColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: activeColor, width: 2),
            ),
            child: CircleAvatar(
              radius: 30,
              backgroundColor: activeColor.withOpacity(0.1),
              child: Icon(Icons.person_outline_rounded, color: activeColor, size: 30),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "PROFİL BİLGİLERİM",
                  style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2, color: activeColor),
                ),
                Text(
                  "Hesap ve Güvenlik",
                  style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _navigateTo(const ProfileScreen()),
            icon: Icon(Icons.arrow_forward_ios_rounded, color: activeColor, size: 18),
            style: IconButton.styleFrom(backgroundColor: activeColor.withOpacity(0.1)),
          ),
        ],
      ),
    );
  }

  Widget _buildModernTile({required String title, required String subtitle, required IconData icon, required Color activeColor, required VoidCallback onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: activeColor.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                    child: Icon(icon, color: activeColor, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 15, color: Colors.white)),
                        Text(subtitle, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.white54)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Colors.white24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPerformanceCard(PerformanceState state, Color activeColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: SwitchListTile(
        value: state.isLiteMode,
        onChanged: (_) => ref.read(performanceProvider.notifier).toggleLiteMode(),
        activeColor: activeColor,
        secondary: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: activeColor.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(Icons.bolt_rounded, color: activeColor, size: 20),
        ),
        title: Text("Lite Mode", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 14, color: Colors.white)),
        subtitle: const Text("Efektleri kapatır, pil tasarrufu sağlar", style: TextStyle(fontSize: 11, color: Colors.white38)),
      ),
    );
  }

  Widget _buildExpansionCard({required IconData icon, required String title, required String value, required Color activeColor, required List<Widget> children}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              leading: Icon(icon, color: activeColor, size: 22),
              title: Text(title, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 14, color: Colors.white)),
              trailing: Text(value, style: GoogleFonts.plusJakartaSans(color: activeColor, fontWeight: FontWeight.w700, fontSize: 12)),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: children,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionItem(String label, bool isSelected, Color activeColor, VoidCallback onTap, {String? font}) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      title: Text(label, style: font != null ? GoogleFonts.getFont(font, color: isSelected ? activeColor : Colors.white70) : GoogleFonts.plusJakartaSans(color: isSelected ? activeColor : Colors.white70)),
      trailing: isSelected ? Icon(Icons.check_circle_rounded, color: activeColor, size: 18) : null,
    );
  }

  Widget _buildThemeItem(AppThemeModel theme, bool isSelected, Color activeColor, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 32, height: 32,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          image: theme.backgroundImageUrl != null ? DecorationImage(image: NetworkImage(theme.backgroundImageUrl!), fit: BoxFit.cover) : null,
          color: theme.primaryColor,
          border: Border.all(color: isSelected ? activeColor : Colors.white10),
        ),
      ),
      title: Text(theme.name, style: GoogleFonts.plusJakartaSans(color: isSelected ? activeColor : Colors.white70)),
      trailing: isSelected ? Icon(Icons.check_circle_rounded, color: activeColor, size: 18) : null,
    );
  }

  void _navigateTo(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  static const Map<String, String> languages = {
    'en': 'English', 'tr': 'Türkçe', 'de': 'Deutsch',
    'es': 'Español', 'zh': '中文', 'fr': 'Français',
  };
}

