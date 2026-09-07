import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/navigation/navigation_provider.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/security/biometric_auth_service.dart';
import '../../../../core/services/auth_cleanup_service.dart';
import '../../../achievements/presentation/screens/certificates_screen.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../auth/providers/avatar_provider.dart';
import '../../../settings/presentation/screens/about_screen.dart';
import '../../../settings/presentation/screens/edit_settings_screen.dart';
import '../../../settings/presentation/screens/profile_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../providers/breathing_provider.dart';
import '../providers/focus_provider.dart';
import '../providers/stats_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/breathing_exercise_overlay.dart';
import '../widgets/modern_bottom_bar.dart';
import 'dashboard_screen.dart';
import 'dream_chest_screen.dart';
import 'health_gains_screen.dart';
import 'stats_detail_screen.dart';

/// Triggers top-to-bottom slide-down navigation menu sheet
Future<void> showTopDownNavigationMenu(BuildContext context, WidgetRef ref) async {
  HapticFeedback.mediumImpact();
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'TopDownMenu',
    barrierColor: Colors.black.withValues(alpha: 0.65),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (BuildContext context, Animation<double> anim1, Animation<double> anim2) {
      return const TopDownMenuSheet();
    },
    transitionBuilder: (BuildContext context, Animation<double> anim1, Animation<double> anim2, Widget child) {
      final CurvedAnimation curvedAnimation = CurvedAnimation(
        parent: anim1,
        curve: Curves.easeOutCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.0, -1.0), // Top-to-bottom slide animation
          end: Offset.zero,
        ).animate(curvedAnimation),
        child: child,
      );
    },
  );
}

class MainNavigationScreen extends ConsumerStatefulWidget {
  const MainNavigationScreen({super.key});

  static final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  ConsumerState<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends ConsumerState<MainNavigationScreen> {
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
    final isFocusMode = ref.watch(isFocusModeProvider);
    final isMaster = ref.watch(isMasterThemeEnabledProvider);
    final rawIndex = ref.watch(navigationIndexProvider);
    final selectedIndex = rawIndex.clamp(0, _screens.length - 1);

    final DayCycleTheme dayTheme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider);

    final Widget currentBodyWidget = Stack(
      children: <Widget>[
        IndexedStack(
          index: selectedIndex,
          children: List<Widget>.generate(_screens.length, (int index) {
            final bool isSelected = index == selectedIndex;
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
        if (ref.watch(breathingProvider).isBreathing)
          const BreathingExerciseOverlay(),
      ],
    );

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            dayTheme.topSkyColor,
            dayTheme.horizonColor,
          ],
        ),
      ),
      child: Scaffold(
        key: MainNavigationScreen.scaffoldKey,
        backgroundColor: Colors.transparent, // KRİTİK: Zemin şeffaf olmalı
        body: currentBodyWidget,
        bottomNavigationBar: isFocusMode
            ? null
            : ModernBottomBar(
                selectedIndex: selectedIndex,
                primaryColor: isMaster ? AppThemeTokens.metallicGold : const Color(0xFFB5C92B),
                isMaster: isMaster,
                onItemSelected: (int index) {
                  HapticFeedback.selectionClick();
                  ref.read(navigationIndexProvider.notifier).state = index;
                },
              ),
      ),
    );
  }
}

/// Top-to-bottom slide-down menu sheet containing profile account header and navigation items
class TopDownMenuSheet extends ConsumerWidget {
  const TopDownMenuSheet({super.key});

  static const List<_DrawerMenuItem> _menuItems = <_DrawerMenuItem>[
    _DrawerMenuItem(
      icon: Icons.wb_twilight_rounded,
      label: "Dinamik Gökyüzü Teması",
      routeKey: "day_cycle_demo",
    ),
    _DrawerMenuItem(
      icon: Icons.edit_note_rounded,
      label: "Bilgilerimi Düzenle",
      routeKey: "edit_settings",
    ),
    _DrawerMenuItem(
      icon: Icons.workspace_premium_rounded,
      label: "Sertifikalarım",
      routeKey: "certificates",
    ),
    _DrawerMenuItem(
      icon: Icons.tune_rounded,
      label: "Uygulama Ayarları",
      routeKey: "settings",
    ),
    _DrawerMenuItem(
      icon: Icons.info_outline_rounded,
      label: "Hakkında",
      routeKey: "about",
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isMaster = ref.watch(isMasterThemeEnabledProvider);

    return Align(
      alignment: Alignment.topCenter,
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.82,
          ),
          decoration: BoxDecoration(
            color: AppThemeTokens.obsidian,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(32),
            ),
            border: Border.all(
              color: isMaster
                  ? AppThemeTokens.metallicGold.withValues(alpha: 0.5)
                  : AppThemeTokens.borderSubtleWhite,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.80),
                blurRadius: 32,
                spreadRadius: 4,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Header Bar with Title & Close Icon
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.tune_rounded,
                            size: 20,
                            color: isMaster ? AppThemeTokens.metallicGold : AppThemeTokens.neonCyan,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "MENÜ",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.keyboard_arrow_up_rounded, color: Colors.white70, size: 28),
                        tooltip: "Kapat",
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white10, height: 1, thickness: 0.8),

                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        // Profile Header with Avatar, Name, Streak, and Actions
                        _buildCleanProfileAndAccountHeader(
                          context: context,
                          ref: ref,
                        ),
                        const SizedBox(height: 16),

                        // Menu Items List (Sertifikalarım, Uygulama Ayarları, Hakkında)
                        ..._menuItems.map((item) => _buildEliteMenuItem(
                              context,
                              item: item,
                              isMaster: isMaster,
                            )),
                      ],
                    ),
                  ),
                ),

                // Drag Indicator Line
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12, top: 4),
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _buildEliteMenuItem(
    BuildContext context, {
    required _DrawerMenuItem item,
    required bool isMaster,
  }) {
    final Color activeColor = isMaster ? AppThemeTokens.metallicGold : AppThemeTokens.neonCyan;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          Navigator.pop(context);

          switch (item.routeKey) {
            case 'day_cycle_demo':
              Navigator.pushNamed(context, AppRouter.dayCycleDemo);
              break;
            case 'edit_settings':
              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const EditSettingsScreen()),
              );
              break;
            case 'certificates':
              CertificatesScreen.navigateTo(context);
              break;
            case 'settings':
              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              );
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppThemeTokens.borderSubtleWhite,
              width: 0.8,
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                item.icon,
                size: 20,
                color: activeColor,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  item.label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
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

  static Widget _buildCleanProfileAndAccountHeader({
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

  static Widget _buildAvatarWithCameraOverlay(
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

  static Widget _buildInitialAvatar(String initial) {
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

  static Future<void> _handleDeleteAccountDoubleConfirmation(BuildContext context, WidgetRef ref) async {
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

  static Future<void> _handleSignOut(BuildContext context, WidgetRef ref) async {
    HapticFeedback.mediumImpact();
    await AuthCleanupService.performFullSignOut(ref: ref, context: context);
  }

  static Future<void> _handleChangePassword(BuildContext context, WidgetRef ref, User? user) async {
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

  const _DrawerMenuItem({
    required this.icon,
    required this.label,
    this.routeKey,
  });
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
