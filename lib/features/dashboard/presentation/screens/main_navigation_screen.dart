import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/widgets/glass_divider.dart';
import '../../../../core/security/biometric_auth_service.dart';
import '../../../../core/services/auth_cleanup_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../achievements/presentation/screens/certificates_screen.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../auth/providers/avatar_provider.dart';
import '../../../recovery/presentation/screens/relapse_autopsy_screen.dart';
import '../../../settings/presentation/screens/about_screen.dart';
import '../../../settings/presentation/screens/profile_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../spotter/presentation/screens/spotter_screen.dart';
import '../providers/breathing_provider.dart';
import '../providers/drawer_badge_providers.dart';
import '../providers/focus_provider.dart';
import '../providers/stats_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/breathing_exercise_overlay.dart';
import '../widgets/modern_bottom_bar.dart';
import 'dashboard_screen.dart';
import 'dream_chest_screen.dart';
import 'health_gains_screen.dart';
import 'stats_detail_screen.dart';

class MainNavigationScreen extends ConsumerStatefulWidget {
  const MainNavigationScreen({super.key});

  static final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  ConsumerState<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends ConsumerState<MainNavigationScreen> {
  int _selectedIndex = 0;
  bool _isDrawerOpen = false;

  late final List<HeroController> _heroControllers;

  static const List<Widget> _screens = <Widget>[
    DashboardScreen(),
    HealthGainsScreen(),
    StatsDetailScreen(),
    DreamChestScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _heroControllers = List<HeroController>.generate(
      _screens.length,
      (_) => HeroController(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final isFocusMode = ref.watch(isFocusModeProvider);
    final isMaster = ref.watch(isMasterThemeEnabledProvider);

    return Scaffold(
      key: MainNavigationScreen.scaffoldKey,
      backgroundColor: AppThemeTokens.obsidian,
      onEndDrawerChanged: (bool isOpen) {
        setState(() {
          _isDrawerOpen = isOpen;
        });
      },
      endDrawer: _buildEndDrawer(context, theme, l10n, _selectedIndex, isMaster),
      body: Stack(
        children: <Widget>[
          AnimatedScale(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            scale: _isDrawerOpen ? 0.95 : 1.0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                borderRadius: _isDrawerOpen ? BorderRadius.circular(28) : BorderRadius.zero,
                boxShadow: _isDrawerOpen
                    ? <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.6),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: ClipRRect(
                borderRadius: _isDrawerOpen ? BorderRadius.circular(28) : BorderRadius.zero,
                child: IndexedStack(
                  index: _selectedIndex,
                  children: List<Widget>.generate(_screens.length, (int index) {
                    final bool isSelected = index == _selectedIndex;
                    return TickerMode(
                      enabled: isSelected,
                      child: HeroControllerScope(
                        controller: _heroControllers[index],
                        child: _KeepAliveTabWrapper(
                          child: _screens[index],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
          if (ref.watch(breathingProvider).isBreathing)
            const BreathingExerciseOverlay(),
        ],
      ),
      bottomNavigationBar: isFocusMode
          ? null
          : ModernBottomBar(
              selectedIndex: _selectedIndex,
              primaryColor: isMaster ? AppThemeTokens.metallicGold : const Color(0xFFB5C92B),
              isMaster: isMaster,
              onItemSelected: (int index) {
                HapticFeedback.selectionClick();
                setState(() {
                  _selectedIndex = index;
                });
              },
            ),
    );
  }

  Widget _buildEndDrawer(BuildContext context, ThemeData theme, AppLocalizations l10n, int selectedIndex, bool isMaster) {
    return RepaintBoundary(
      child: Drawer(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: Colors.transparent,
        width: MediaQuery.sizeOf(context).width.clamp(280.0, 360.0),
        child: SafeArea(
          child: RepaintBoundary(
            child: Container(
              margin: const EdgeInsets.fromLTRB(0, 16, 12, 16),
            decoration: BoxDecoration(
              color: AppThemeTokens.obsidian,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(28),
                right: Radius.circular(16),
              ),
              border: Border.all(
                color: AppThemeTokens.borderSubtleWhite,
                width: 0.5,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.65),
                  blurRadius: 30,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(28),
                right: Radius.circular(16),
              ),
              child: Column(
                children: <Widget>[
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                      physics: const BouncingScrollPhysics(),
                      itemCount: _menuItems.length + 1,
                      itemBuilder: (BuildContext context, int index) {
                        if (index == 0) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 18),
                            child: _buildCleanProfileAndAccountHeader(
                              context: context,
                              ref: ref,
                            ),
                          );
                        }
                        final item = _menuItems[index - 1];
                        final Widget drawerItemWidget = _buildEliteDrawerItem(
                          context,
                          item: item,
                          selectedIndex: selectedIndex,
                          theme: theme,
                          isMaster: isMaster,
                        );

                        if (item.routeKey == 'profile') {
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const GlassDivider(height: 20),
                              drawerItemWidget,
                            ],
                          );
                        }

                        return drawerItemWidget;
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

  static const List<_DrawerMenuItem> _menuItems = <_DrawerMenuItem>[
    _DrawerMenuItem(
      icon: Icons.workspace_premium_rounded,
      label: "Sertifikalarım",
      routeKey: "certificates",
    ),
    _DrawerMenuItem(
      icon: Icons.psychology_rounded,
      label: "Relapse Otopsisi",
      routeKey: "autopsy",
    ),
    _DrawerMenuItem(
      icon: Icons.support_agent_rounded,
      label: "Nefes Yoldaşı (Spotter)",
      routeKey: "spotter",
      badgeCountKey: "spotter",
    ),
    _DrawerMenuItem(
      icon: Icons.tune_rounded,
      label: "Uygulama Ayarları",
      routeKey: "settings",
    ),
    _DrawerMenuItem(
      icon: Icons.person_rounded,
      label: "Profil Bilgileri",
      routeKey: "profile",
    ),
    _DrawerMenuItem(
      icon: Icons.info_outline_rounded,
      label: "Hakkında",
      routeKey: "about",
    ),
  ];

  Widget _buildEliteDrawerItem(
    BuildContext context, {
    required _DrawerMenuItem item,
    required int selectedIndex,
    required ThemeData theme,
    required bool isMaster,
  }) {
    final bool isSelected = (item.routeKey == 'profile' && selectedIndex == 4);
    final Color activeColor = isMaster ? Colors.amberAccent : AppThemeTokens.neonCyan;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          Navigator.pop(context);

          switch (item.routeKey) {
            case 'certificates':
              CertificatesScreen.navigateTo(context);
              break;
            case 'autopsy':
              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const RelapseAutopsyScreen()),
              );
              break;
            case 'spotter':
              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const SpotterScreen()),
              );
              break;
            case 'settings':
              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              );
              break;
            case 'profile':
              setState(() {
                _selectedIndex = 4;
              });
              break;
            case 'about':
              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
              );
              break;
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? activeColor.withValues(alpha: 0.15)
                : Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? activeColor.withValues(alpha: 0.40)
                  : AppThemeTokens.borderSubtleWhite,
              width: 0.8,
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                item.icon,
                size: 20,
                color: isSelected ? activeColor : Colors.white70,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected ? activeColor : Colors.white,
                  ),
                ),
              ),
              if (item.badgeCountKey != null)
                _DrawerItemBadgeConsumer(badgeKey: item.badgeCountKey!),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: Colors.white38,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCleanProfileAndAccountHeader({
    required BuildContext context,
    required WidgetRef ref,
  }) {
    final user = ref.watch(currentUserProvider);
    final stats = ref.watch(quitStatsProvider).value;
    final int cleanDays = stats?.duration.inDays ?? 0;
    final String displayName = (user?.displayName != null && user!.displayName!.trim().isNotEmpty)
        ? user.displayName!
        : "Kadir Can Saray";

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppThemeTokens.darkSlate,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppThemeTokens.borderSubtleWhite, width: 0.8),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              _buildAvatarWithCameraOverlay(context, ref, user, displayName),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.local_fire_department_rounded,
                          size: 13,
                          color: Color(0xFFFF6D00),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            "$cleanDays Günlük Temiz Seri",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppThemeTokens.emerald,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          Container(
            height: 1.0,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  Color(0x00D4AF37),
                  Color(0xFFF5D77F),
                  Color(0x00D4AF37),
                ],
                stops: <double>[0.0, 0.5, 1.0],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Accessible Account Actions Row (Minimum 48dp Touch Targets)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              // Şifre Değiştir
              Expanded(
                child: InkWell(
                  onTap: () => _handleChangePassword(context, ref, user),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 48,
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Icon(Icons.key_rounded, size: 16, color: AppThemeTokens.neonCyan),
                        const SizedBox(width: 4),
                        Text(
                          "Şifre",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Container(width: 1, height: 18, color: Colors.white12),

              // Güvenli Çıkış
              _SignOutActionTile(
                onTap: () => _handleSignOut(context, ref),
              ),

              Container(width: 1, height: 18, color: Colors.white12),

              // Hesabı Sil
              Expanded(
                child: InkWell(
                  onTap: () => _handleDeleteAccountDoubleConfirmation(context, ref),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 48,
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Icon(Icons.delete_forever_rounded, size: 16, color: Color(0xFFFF5252)),
                        const SizedBox(width: 4),
                        Text(
                          "Sil",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFFF5252),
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
    );
  }

  Widget _buildAvatarWithCameraOverlay(
    BuildContext context,
    WidgetRef ref,
    User? user,
    String displayName,
  ) {
    final avatarPath = ref.watch(userAvatarProvider);
    final String initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : "K";

    return GestureDetector(
      onTap: () async {
        HapticFeedback.mediumImpact();
        await ref.read(userAvatarProvider.notifier).pickAndSaveAvatar(ImageSource.gallery);
      },
      child: Stack(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppThemeTokens.metallicGold.withValues(alpha: 0.20),
              border: Border.all(color: AppThemeTokens.metallicGold, width: 1.2),
            ),
            child: ClipOval(
              child: avatarPath != null && avatarPath.isNotEmpty && File(avatarPath).existsSync()
                  ? Image.file(File(avatarPath), fit: BoxFit.cover, errorBuilder: (_, __, ___) => _buildInitialAvatar(initial))
                  : _buildInitialAvatar(initial),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: AppThemeTokens.metallicGold,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.camera_alt_rounded, size: 10, color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInitialAvatar(String initial) {
    return Center(
      child: Text(
        initial,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          color: AppThemeTokens.metallicGold,
        ),
      ),
    );
  }

  Future<void> _handleDeleteAccountDoubleConfirmation(BuildContext context, WidgetRef ref) async {
    HapticFeedback.mediumImpact();

    final bool authenticated = await BiometricAuthService.authenticateForSensitiveAction(
      context: context,
      reason: 'Hesabınızı silmek için lütfen kimliğinizi doğrulayın',
    );
    if (!authenticated || !context.mounted) return;

    final bool? firstConfirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppThemeTokens.darkSlate,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            "Hesabımı Sil",
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w900,
              color: const Color(0xFFFF5252),
            ),
          ),
          content: Text(
            "Hesabınızı ve tüm ilerlemenizi silmek istediğinizden emin misiniz? Bu işlem geri alınamaz.",
            style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 13),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text("İptal", style: TextStyle(color: Colors.white60)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF5252),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Evet, Devam Et", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );

    if (firstConfirm != true || !context.mounted) return;

    final bool? secondConfirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E0F12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFFF5252), width: 1.2),
          ),
          title: Row(
            children: <Widget>[
              const Icon(Icons.warning_amber_rounded, color: Color(0xFFFF5252), size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "DİKKAT: Kalıcı Silme",
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFFFF5252),
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            "DİKKAT: Hesabınız ve tüm sigarasızlık geçmişiniz KALICI OLARAK Silinecek! Son kararınız mı?",
            style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text("Vazgeç", style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF1744),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                "HESABIMI KALICI OLARAK SİL",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11),
              ),
            ),
          ],
        );
      },
    );

    if (secondConfirm == true && context.mounted) {
      try {
        await ref.read(authServiceProvider).deleteAccount();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Hesabınız ve tüm verileriniz başarıyla silindi."),
              backgroundColor: Color(0xFFFF5252),
            ),
          );
          Navigator.of(context).pushNamedAndRemoveUntil('/', (Route<dynamic> r) => false);
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Hesap silme hatası: $e"),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    }
  }

  Future<void> _handleSignOut(BuildContext context, WidgetRef ref) async {
    HapticFeedback.mediumImpact();
    await AuthCleanupService.performFullSignOut(ref: ref, context: context);
  }

  Future<void> _handleChangePassword(BuildContext context, WidgetRef ref, User? user) async {
    HapticFeedback.mediumImpact();

    final bool authenticated = await BiometricAuthService.authenticateForSensitiveAction(
      context: context,
      reason: 'Şifrenizi değiştirmek için lütfen kimliğinizi doğrulayın',
    );
    if (!authenticated || !context.mounted) return;

    final String? email = user?.email;

    if (email == null || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Geçerli bir e-posta adresi bulunamadı.")),
      );
      return;
    }

    final TextEditingController newPasswordController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppThemeTokens.darkSlate,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppThemeTokens.neonCyan, width: 0.8),
          ),
          title: Text(
            "Şifre Değiştir",
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w900,
              color: Colors.white,
              fontSize: 16,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                "$email adresi için yeni şifre belirleyin veya e-postanıza sıfırlama bağlantısı gönderin.",
                style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: newPasswordController,
                obscureText: true,
                style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Yeni Şifre (En az 6 karakter)",
                  hintStyle: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.white38),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                try {
                  await ref.read(authServiceProvider).sendPasswordReset(email);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("$email adresine şifre sıfırlama bağlantısı gönderildi!"),
                        backgroundColor: AppThemeTokens.neonCyan,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("E-posta gönderme hatası: $e")),
                    );
                  }
                }
              },
              child: const Text("E-posta Gönder", style: TextStyle(color: AppThemeTokens.neonCyan)),
            ),
            ElevatedButton(
              onPressed: () async {
                final newPass = newPasswordController.text.trim();
                if (newPass.length < 6) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Şifre en az 6 karakter olmalıdır.")),
                  );
                  return;
                }
                Navigator.pop(dialogContext);
                try {
                  await ref.read(authServiceProvider).updatePassword(newPass);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Şifreniz başarıyla güncellendi!"),
                        backgroundColor: Color(0xFF10B981),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Şifre güncelleme hatası: $e")),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppThemeTokens.neonCyan,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Güncelle", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}

class _DrawerMenuItem {
  final IconData icon;
  final String label;
  final String? routeKey;
  final String? badgeCountKey;

  const _DrawerMenuItem({
    required this.icon,
    required this.label,
    this.routeKey,
    this.badgeCountKey,
  });
}

class _DrawerItemBadgeConsumer extends ConsumerWidget {
  final String badgeKey;

  const _DrawerItemBadgeConsumer({
    required this.badgeKey,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (badgeKey == 'spotter') {
      final int count = ref.watch(spotterBadgeCountProvider);
      if (count <= 0) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFFF5252),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          "$count",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _KeepAliveTabWrapper extends StatefulWidget {
  final Widget child;
  const _KeepAliveTabWrapper({required this.child});

  @override
  State<_KeepAliveTabWrapper> createState() => _KeepAliveTabWrapperState();
}

class _KeepAliveTabWrapperState extends State<_KeepAliveTabWrapper>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

class _SignOutActionTile extends StatefulWidget {
  final VoidCallback onTap;

  const _SignOutActionTile({
    required this.onTap,
  });

  @override
  State<_SignOutActionTile> createState() => _SignOutActionTileState();
}

class _SignOutActionTileState extends State<_SignOutActionTile> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTapDown: (_) {
          HapticFeedback.mediumImpact();
          setState(() {
            _isPressed = true;
          });
        },
        onTapUp: (_) {
          setState(() {
            _isPressed = false;
          });
          widget.onTap();
        },
        onTapCancel: () {
          setState(() {
            _isPressed = false;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: _isPressed
                ? LinearGradient(
                    colors: <Color>[
                      const Color(0xFFFF5252).withValues(alpha: 0.08),
                      Colors.transparent,
                      const Color(0xFFFF5252).withValues(alpha: 0.08),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(Icons.logout_rounded, size: 16, color: Colors.orangeAccent),
              const SizedBox(width: 4),
              Text(
                "Çıkış",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


