import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:zero_smoke/l10n/app_localizations.dart';
import '../../../../core/security/biometric_auth_service.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/navigation/navigation_provider.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/services/auth_cleanup_service.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../clock_theme/clock_theme.dart';
import '../../../settings/presentation/screens/about_screen.dart';
import '../../../settings/presentation/screens/edit_settings_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../providers/breathing_provider.dart';
import '../providers/stats_provider.dart';
import '../widgets/breathing_exercise_overlay.dart';
import '../widgets/rank_timeline_dialog.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'dashboard_screen.dart';
import 'dream_chest_screen.dart';
import 'health_gains_screen.dart';
import 'stats_detail_screen.dart';

/// Triggers main menu bottom sheet with Tactical HUD / Dark Glassmorphism design system
Future<void> showTopDownNavigationMenu(
    BuildContext context, WidgetRef ref) async {
  HapticFeedback.mediumImpact();
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (BuildContext sheetContext) {
      return const TopDownMenuSheet();
    },
  );
}

class MainNavigationScreen extends ConsumerStatefulWidget {
  const MainNavigationScreen({super.key});

  static final GlobalKey<ScaffoldState> scaffoldKey =
      GlobalKey<ScaffoldState>();

  @override
  ConsumerState<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState extends ConsumerState<MainNavigationScreen> {
  late final List<HeroController> _heroControllers;

  static const List<Widget> _screens = <Widget>[
    DashboardScreen(),
    HealthGainsScreen(),
    StatsDetailScreen(),
    DreamChestScreen(),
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
    final rawIndex = ref.watch(navigationIndexProvider);
    final selectedIndex = rawIndex.clamp(0, _screens.length - 1);

    final DayCycleTheme dayTheme =
        DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider);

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
        backgroundColor: const Color(0xFF0F1115),
        body: SafeArea(
          child: currentBodyWidget,
        ),
      ),
    );
  }
}

/// Main Menu Bottom Sheet styled with Dark Glassmorphism / Tactical HUD aesthetics
class TopDownMenuSheet extends ConsumerWidget {
  const TopDownMenuSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(28),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0B0E14).withOpacity(0.75),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
            border: Border(
              top: BorderSide(
                color: Colors.white.withOpacity(0.12),
                width: 1,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Drag Handle
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header Profile Area
                  const _MenuHeaderProfileWidget(),
                  const SizedBox(height: 16),
                  
                  const Divider(color: Colors.white10, height: 1),
                  const SizedBox(height: 8),

                  // Scrollable Content
                  Flexible(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          // 1. HESAP YÖNETİMİ
                          _buildCategoryHeader("HESAP YÖNETİMİ"),
                          _buildGlassGroup(
                            children: <Widget>[
                              _buildMenuItem(
                                context,
                                ref,
                                icon: Icons.edit_note_rounded,
                                iconColor: const Color(0xFF00D4FF),
                                title: "Bilgilerimi Düzenle",
                                routeKey: 'edit_settings',
                                isFirst: true,
                                isLast: false,
                              ),
                              const Divider(
                                color: Colors.white10,
                                height: 1,
                                indent: 16,
                                endIndent: 16,
                              ),
                              _buildMenuItem(
                                context,
                                ref,
                                icon: Icons.lock_reset_rounded,
                                iconColor: const Color(0xFF00D4FF),
                                title: "Şifre Değiştir",
                                routeKey: 'change_password',
                                isFirst: false,
                                isLast: false,
                              ),
                              const Divider(
                                color: Colors.white10,
                                height: 1,
                                indent: 16,
                                endIndent: 16,
                              ),
                              _buildMenuItem(
                                context,
                                ref,
                                icon: Icons.person_remove_rounded,
                                iconColor: Colors.redAccent,
                                title: "Hesabımı Sil",
                                routeKey: 'delete_account',
                                isFirst: false,
                                isLast: true,
                              ),
                            ],
                          ),

                          // 2. UYGULAMA & SİSTEM
                          _buildCategoryHeader("UYGULAMA & SİSTEM"),
                          _buildGlassGroup(
                            children: <Widget>[
                              _buildMenuItem(
                                context,
                                ref,
                                icon: Icons.tune_rounded,
                                iconColor: const Color(0xFF00D4FF),
                                title: "Uygulama Ayarları",
                                routeKey: 'settings',
                                isFirst: true,
                                isLast: false,
                              ),
                              const Divider(
                                color: Colors.white10,
                                height: 1,
                                indent: 16,
                                endIndent: 16,
                              ),
                              _buildMenuItem(
                                context,
                                ref,
                                icon: Icons.blur_circular,
                                iconColor: const Color(0xFF00E5FF),
                                title: "Sayaç Temasını Değiştir",
                                routeKey: 'clock_theme',
                                isFirst: false,
                                isLast: false,
                              ),
                              const Divider(
                                color: Colors.white10,
                                height: 1,
                                indent: 16,
                                endIndent: 16,
                              ),
                              _buildMenuItem(
                                context,
                                ref,
                                icon: Icons.nightlight_round_rounded,
                                iconColor: const Color(0xFFFFB703),
                                title: "Masa Saati / AOD Modu",
                                routeKey: 'aod_mode',
                                isFirst: false,
                                isLast: false,
                              ),
                              const Divider(
                                color: Colors.white10,
                                height: 1,
                                indent: 16,
                                endIndent: 16,
                              ),
                              _buildMenuItem(
                                context,
                                ref,
                                icon: Icons.info_outline_rounded,
                                iconColor: const Color(0xFF8E9EB5),
                                title: "Hakkında",
                                routeKey: 'about',
                                isFirst: false,
                                isLast: true,
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // 4. Standalone Logout Button (Güvenli Çıkış)
                          _buildLogoutButton(context, ref),

                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 16, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF8E9EB5),
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildGlassGroup({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    WidgetRef ref, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String routeKey,
    required bool isFirst,
    required bool isLast,
  }) {
    final BorderRadius borderRadius = BorderRadius.vertical(
      top: isFirst ? const Radius.circular(16) : Radius.zero,
      bottom: isLast ? const Radius.circular(16) : Radius.zero,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: borderRadius,
        onTap: () {
          HapticFeedback.lightImpact();
          Navigator.pop(context);
          _navigateToRoute(context, ref, routeKey);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: <Widget>[
              Icon(
                icon,
                size: 20,
                color: iconColor,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: Colors.white24,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(0.05),
        border: Border.all(color: Colors.redAccent.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            HapticFeedback.lightImpact();
            Navigator.pop(context);
            _handleSignOut(context, ref);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(
                  Icons.logout,
                  color: Colors.redAccent,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  "Güvenli Çıkış",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.redAccent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToRoute(BuildContext context, WidgetRef ref, String routeKey) {
    switch (routeKey) {
      case 'edit_settings':
        Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const EditSettingsScreen()),
        );
        break;
      case 'change_password':
        _handlePasswordChange(context, ref);
        break;
      case 'delete_account':
        _handleDeleteAccount(context, ref);
        break;
      case 'settings':
        Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
        );
        break;
      case 'clock_theme':
        showClockThemeBottomSheet(context, ref);
        break;
      case 'aod_mode':
        Navigator.pushNamed(context, AppRouter.aodScreen);
        break;
      case 'about':
        Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
        );
        break;
    }
  }

  static Future<void> _handleSignOut(
      BuildContext context, WidgetRef ref) async {
    HapticFeedback.mediumImpact();
    await AuthCleanupService.performFullSignOut(ref: ref, context: context);
  }

  Future<void> _handlePasswordChange(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final bool authenticated = await BiometricAuthService.authenticateForSensitiveAction(
      context: context,
      reason: l10n.authReasonChangePassword,
    );
    if (!authenticated || !context.mounted) return;

    final TextEditingController controller = TextEditingController();
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF0B0E14).withValues(alpha: 0.90),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.changePasswordTitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    obscureText: true,
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                    cursorColor: const Color(0xFF00D4FF),
                    decoration: InputDecoration(
                      filled: false,
                      hintText: l10n.newPasswordHint,
                      hintStyle: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF475569),
                        fontSize: 13,
                      ),
                      enabledBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white24),
                      ),
                      focusedBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Color(0xFF00D4FF), width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(
                          l10n.cancel,
                          style: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFF8E9EB5),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00D4FF).withValues(alpha: 0.15),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(color: Color(0xFF00D4FF)),
                          ),
                        ),
                        child: Text(
                          l10n.update,
                          style: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFF00D4FF),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (confirmed == true && controller.text.length >= 6) {
      try {
        await ref.read(authServiceProvider).updatePassword(controller.text);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.passwordUpdateSuccess)),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("${l10n.errorPrefix}: $e")),
          );
        }
      }
    }
  }

  Future<void> _handleDeleteAccount(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final bool authenticated = await BiometricAuthService.authenticateForSensitiveAction(
      context: context,
      reason: l10n.authReasonDeleteAccount,
    );
    if (!authenticated || !context.mounted) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF0B0E14).withValues(alpha: 0.90),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.deleteAccountTitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.redAccent,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.deleteAccountConfirmation,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: const Color(0xFF8E9EB5),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(
                          l10n.cancel,
                          style: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFF8E9EB5),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent.withValues(alpha: 0.15),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(color: Colors.redAccent),
                          ),
                        ),
                        child: Text(
                          l10n.deleteAccountConfirmButton,
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (confirmed == true) {
      try {
        await AuthCleanupService.performFullSignOut(ref: ref, context: context, isAccountDeletion: true);
        await ref.read(authServiceProvider).deleteAccount();
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("${l10n.errorPrefix}: $e")),
          );
        }
      }
    }
  }
}

class _MenuHeaderProfileWidget extends ConsumerStatefulWidget {
  const _MenuHeaderProfileWidget();
  @override
  ConsumerState<_MenuHeaderProfileWidget> createState() => _MenuHeaderProfileWidgetState();
}

class _MenuHeaderProfileWidgetState extends ConsumerState<_MenuHeaderProfileWidget> {
  String? _avatarPath;

  @override
  void initState() {
    super.initState();
    _loadAvatarPath();
  }

  Future<void> _loadAvatarPath() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _avatarPath = prefs.getString('user_avatar_path');
    });
  }

  Future<void> _pickAvatar(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image != null) {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_avatar_path', image.path);
        setState(() {
          _avatarPath = image.path;
        });
      }
    } catch (e) {
      debugPrint('Error picking avatar: $e');
    }
  }

  void _showAvatarPickerModal() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF0F1115).withValues(alpha: 0.95),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              "Profil Fotoğrafı Seç",
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF00D4FF)),
              title: Text(
                "Kameradan Çek",
                style: GoogleFonts.plusJakartaSans(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickAvatar(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF00D4FF)),
              title: Text(
                "Galeriden Seç",
                style: GoogleFonts.plusJakartaSans(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickAvatar(ImageSource.gallery);
              },
            ),
            if (_avatarPath != null)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
                title: Text(
                  "Fotoğrafı Kaldır",
                  style: GoogleFonts.plusJakartaSans(color: Colors.redAccent),
                ),
                onTap: () async {
                  final SharedPreferences prefs = await SharedPreferences.getInstance();
                  await prefs.remove('user_avatar_path');
                  setState(() {
                    _avatarPath = null;
                  });
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final String? rawName = user?.displayName;
    String userName = "Kadir";
    if (rawName != null && rawName.trim().isNotEmpty) {
      final first = rawName.trim().split(' ').first;
      userName = first[0].toUpperCase() + first.substring(1).toLowerCase();
    }

    final QuitStats? stats = ref.watch(quitStatsProvider).value;
    final GamificationRank rank = GamificationRank.fromDuration(
        stats?.duration ?? Duration.zero);

    return Column(
      children: <Widget>[
        // Avatar
        GestureDetector(
          onTap: _showAvatarPickerModal,
          child: Stack(
            alignment: Alignment.bottomRight,
            children: <Widget>[
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF00D4FF).withValues(alpha: 0.5),
                    width: 2,
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: const Color(0xFF00D4FF).withValues(alpha: 0.2),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: _avatarPath != null && File(_avatarPath!).existsSync()
                      ? Image.file(
                          File(_avatarPath!),
                          fit: BoxFit.cover,
                        )
                      : Image.asset(
                          'assets/images/app_icon.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.person,
                            size: 40,
                            color: Colors.white54,
                          ),
                        ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Color(0xFF0B0E14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.edit,
                  size: 14,
                  color: Color(0xFF00D4FF),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Name
        Text(
          userName,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        // Badges Row (Premium & Rank)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // Premium Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD700).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFFFD700).withValues(alpha: 0.4),
                  width: 1,
                ),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.workspace_premium_rounded,
                    size: 14,
                    color: Color(0xFFFFD700),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    "Premium Üye",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFFFD700),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Rank Badge (Clickable)
            GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                Navigator.pop(context); // Close the menu sheet
                if (stats != null) {
                  showRankTimelineDialog(context, stats.startDate, stats.duration.inDays);
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: rank.primaryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: rank.primaryColor.withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      rank.icon,
                      size: 14,
                      color: rank.primaryColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      rank.title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: rank.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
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
