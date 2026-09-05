import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:vibration/vibration.dart';
import 'dashboard_screen.dart';
import 'health_gains_screen.dart';
import 'stats_detail_screen.dart';
import '../../../achievements/presentation/screens/achievements_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../settings/presentation/screens/profile_screen.dart';
import '../../../settings/presentation/screens/edit_settings_screen.dart';
import '../../../settings/presentation/screens/about_screen.dart' deferred as about;
import '../../../../core/navigation/navigation_provider.dart';
import '../../../../core/widgets/dynamic_background_wrapper.dart';
import '../providers/theme_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/custom_error_boundary.dart';
import '../../../achievements/domain/models/certificate_model.dart';
import '../../../achievements/presentation/screens/certificate_viewer_screen.dart';
import '../../../../core/services/certificate_service.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../auth/providers/avatar_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/modern_bottom_bar.dart';
import '../widgets/breathing_exercise_overlay.dart';
import '../widgets/urge_log_dialog.dart';
import '../providers/stats_provider.dart';
import 'package:animations/animations.dart';
import '../providers/drawer_badge_providers.dart';
import '../../../../core/widgets/animated_badge.dart';
import '../../../../core/widgets/glass_divider.dart';

class MainNavigationScreen extends ConsumerStatefulWidget {
  const MainNavigationScreen({super.key});

  static final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  ConsumerState<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends ConsumerState<MainNavigationScreen> with TickerProviderStateMixin {
  late AnimationController _hideController;
  late AnimationController _indicatorController;
  bool _isVisible = true;
  bool _isDrawerOpen = false;
  int _previousIndex = 0;
  
  StreamSubscription? _gyroscopeSubscription;
  StreamSubscription? _accelerometerSubscription;
  // ignore: unused_field
  double _reflectionX = 0.0;
  // ignore: unused_field
  double _reflectionY = 0.0;

  @override
  void initState() {
    super.initState();
    _hideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _hideController.forward();

    _indicatorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _indicatorController.forward();

    _gyroscopeSubscription = gyroscopeEventStream().listen((GyroscopeEvent event) {
      if (!mounted) return;
      setState(() {
        _reflectionX = (_reflectionX + event.y * 5).clamp(-30.0, 30.0);
        _reflectionY = (_reflectionY + event.x * 5).clamp(-15.0, 15.0);
      });
    });

    _accelerometerSubscription = accelerometerEventStream().listen((AccelerometerEvent event) {
      if (!mounted) return;
      final double acceleration = event.x.abs() + event.y.abs() + event.z.abs();
      if (acceleration > 30) {
        HapticFeedback.heavyImpact();
      }
    });
  }

  @override
  void dispose() {
    _gyroscopeSubscription?.cancel();
    _accelerometerSubscription?.cancel();
    _hideController.dispose();
    _indicatorController.dispose();
    super.dispose();
  }

  static final List<Widget> _screens = <Widget>[
    const CustomErrorBoundary(debugLabel: 'Dashboard', child: DashboardScreen()),
    const CustomErrorBoundary(debugLabel: 'Health', child: HealthGainsScreen()),
    const SizedBox.shrink(), // SOS Center Placeholder
    const CustomErrorBoundary(debugLabel: 'Achievements', child: AchievementsScreen()),
    const CustomErrorBoundary(debugLabel: 'Stats', child: StatsDetailScreen()),
    const CustomErrorBoundary(debugLabel: 'Settings', child: SettingsScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    final int selectedIndex = ref.watch(navigationIndexProvider);
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool isMaster = ref.watch(isMasterThemeEnabledProvider);
    final Color primaryColor = isMaster ? const Color(0xFFFFD700) : const Color(0xFFB5C92B);

    if (selectedIndex != _previousIndex) {
      _indicatorController.reset();
      _indicatorController.forward();
      _previousIndex = selectedIndex;
      HapticFeedback.selectionClick();
    }

    final bool isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;
    if (isKeyboardVisible && _isVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _isVisible = false);
          _hideController.reverse();
        }
      });
    }

    return DynamicBackgroundWrapper(
      child: Scaffold(
        key: MainNavigationScreen.scaffoldKey,
        backgroundColor: Colors.transparent,
        extendBody: true, 
        onEndDrawerChanged: (isOpen) {
          setState(() {
            _isDrawerOpen = isOpen;
          });
        },
        endDrawer: _buildEndDrawer(context, theme, l10n, selectedIndex, isMaster),
        body: NotificationListener<ScrollNotification>(
          onNotification: (ScrollNotification notification) {
            if (notification is ScrollUpdateNotification) {
              if (notification.scrollDelta! > 10 && _isVisible) {
                setState(() => _isVisible = false);
                _hideController.reverse();
                HapticFeedback.mediumImpact();
              } else if (notification.scrollDelta! < -10 && !_isVisible) {
                setState(() => _isVisible = true);
                _hideController.forward();
                _playPremiumHaptic();
              }
            } 
            return false;
          },
          child: Stack(
            children: <Widget>[
              IndexedStack(
                index: selectedIndex.clamp(0, _screens.length - 1),
                children: _screens.map((screen) => AnimatedScale(
                  scale: _isDrawerOpen ? 1.08 : 1.0,
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutQuart,
                  child: screen,
                )).toList(),
              ),

              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: SizeTransition(
                    sizeFactor: _hideController,
                    alignment: Alignment.bottomCenter,
                    child: FadeTransition(
                      opacity: _hideController,
                      child: Container(
                        height: 100,
                        padding: const EdgeInsets.fromLTRB(24, 48, 24, 0),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[
                              Colors.black.withOpacity(0.3),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: RepaintBoundary(
          child: ModernBottomBar(
            selectedIndex: selectedIndex,
            primaryColor: primaryColor,
            isMaster: isMaster,
            hideAnimation: _hideController,
          ),
        ),
        floatingActionButton: const BreathingExerciseOverlay(),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      ),
    );
  }

  void _playPremiumHaptic() async {
    if (await Vibration.hasVibrator()) {
      Vibration.vibrate(pattern: [0, 10, 50, 10]);
    } else {
      HapticFeedback.selectionClick();
    }
  }

  Future<void> _handleAboutTap(BuildContext context) async {
    Navigator.pop(context);
    await about.loadLibrary();
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => about.AboutScreen()),
    );
  }

  void _handleCertificatesTap(BuildContext context) {
    Navigator.pop(context);
    _showCertificatesModal(context);
  }

  static const List<_DrawerMenuItem> _menuItems = <_DrawerMenuItem>[
    _DrawerMenuItem(
      icon: Icons.card_membership_rounded,
      label: "SERTİFİKALARIM",
      index: -1,
      routeKey: "certificates",
    ),
    _DrawerMenuItem(
      icon: Icons.cloud_sync_rounded,
      label: "VERİ & YEDEKLEME",
      index: -1,
      routeKey: "backup",
    ),
    _DrawerMenuItem(
      icon: Icons.palette_rounded,
      label: "TEMA & GÖRÜNÜM",
      index: -1,
      routeKey: "theme",
    ),
    _DrawerMenuItem(
      icon: Icons.auto_awesome_rounded,
      label: "BIRAKMA BİLGİLERİM",
      index: -1,
      routeKey: "quit_details",
    ),
    _DrawerMenuItem(
      icon: Icons.settings_rounded,
      label: "AYARLAR",
      index: 5,
    ),
  ];

  Widget _buildEndDrawer(BuildContext context, ThemeData theme, AppLocalizations l10n, int selectedIndex, bool isMaster) {
    const Color obsidianBg = Color(0xFF0D0F12);
    final Color metallicBorderColor = Colors.white.withValues(alpha: 0.08);
    const Color textColor = Colors.white;

    return RepaintBoundary(
      child: Drawer(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: Colors.transparent,
        width: MediaQuery.of(context).size.width * 0.78,
        child: SafeArea(
          child: Container(
            margin: const EdgeInsets.fromLTRB(0, 16, 12, 16),
            decoration: BoxDecoration(
              color: obsidianBg,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(28),
                right: Radius.circular(16),
              ),
              border: Border.all(
                color: metallicBorderColor,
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
                      addAutomaticKeepAlives: false,
                      itemCount: _menuItems.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 18),
                            child: _buildCleanProfileAndAccountHeader(
                              context: context,
                              ref: ref,
                              textColor: textColor,
                              glassBorderColor: metallicBorderColor,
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
                          textColor: textColor,
                          glassBorderColor: metallicBorderColor,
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
                  // Permanently Pinned About Menu at Bottom with Metallic Sheen Glow
                  const GlassDivider(height: 12),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.08),
                            blurRadius: 14,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: _buildEliteDrawerItem(
                        context,
                        item: const _DrawerMenuItem(
                          icon: Icons.info_rounded,
                          label: "HAKKINDA",
                          index: -1,
                          routeKey: "about",
                        ),
                        selectedIndex: selectedIndex,
                        theme: theme,
                        isMaster: isMaster,
                        textColor: textColor,
                        glassBorderColor: Colors.white.withValues(alpha: 0.20),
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

  Widget _buildEliteDrawerItem(
    BuildContext context, {
    required _DrawerMenuItem item,
    required int selectedIndex,
    required ThemeData theme,
    required bool isMaster,
    required Color textColor,
    required Color glassBorderColor,
  }) {
    final bool isSelected = item.index >= 0 && item.index == selectedIndex;
    final Color activeColor = isMaster ? Colors.amberAccent : const Color(0xFF00E5FF);
    const Color itemTileBg = Color(0xFF161920);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: isSelected ? const Color(0xFF1E222D) : itemTileBg,
        border: Border.all(
          color: isSelected ? activeColor.withValues(alpha: 0.6) : glassBorderColor,
          width: isSelected ? 0.8 : 0.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Row(
          children: <Widget>[
            // 3px Vertical Left Accent Pulse Engine for selected states
            isSelected
                ? _PulseAccentIndicator(activeColor: activeColor)
                : const SizedBox(width: 3, height: 48),
            Expanded(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                leading: Icon(
                  item.icon,
                  color: isSelected ? activeColor : textColor.withValues(alpha: 0.70),
                  size: 20,
                ),
                title: Text(
                  item.label,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected ? Colors.white : textColor.withValues(alpha: 0.85),
                    fontSize: 12.5,
                    letterSpacing: 0.4,
                  ),
                ),
                trailing: item.routeKey != null
                    ? _DrawerItemBadgeConsumer(
                        routeKey: item.routeKey!,
                        badgeColor: activeColor,
                      )
                    : null,
                onTap: () async {
          HapticFeedback.mediumImpact();
          Navigator.pop(context);

          if (item.index >= 0) {
            ref.read(navigationIndexProvider.notifier).state = item.index;
          } else if (item.routeKey != null) {
            switch (item.routeKey) {
              case 'about':
                await _handleAboutTap(context);
                break;
              case 'certificates':
                ref.read(unreadCertificatesCountProvider.notifier).state = 0;
                _handleCertificatesTap(context);
                break;
              case 'sos':
                ref.read(unreadNotificationsCountProvider.notifier).markAllAsRead();
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const UrgeLogDialog(),
                );
                break;
              case 'backup':
              case 'theme':
                ref.read(navigationIndexProvider.notifier).state = 5;
                break;
              case 'profile':
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) => const ProfileScreen(),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      return SharedAxisTransition(
                        animation: animation,
                        secondaryAnimation: secondaryAnimation,
                        transitionType: SharedAxisTransitionType.horizontal,
                        child: child,
                      );
                    },
                  ),
                );
                break;
              case 'quit_details':
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) => const EditSettingsScreen(),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      return SharedAxisTransition(
                        animation: animation,
                        secondaryAnimation: secondaryAnimation,
                        transitionType: SharedAxisTransitionType.horizontal,
                        child: child,
                      );
                    },
                  ),
                );
                break;
            }
          }
        },
      ),
    ),
  ],
        ),
      ),
    );
  }
  Widget _buildAvatarWithCameraOverlay(
    BuildContext context,
    WidgetRef ref,
    User? user,
    String displayName,
  ) {
    final String? localAvatarPath = ref.watch(userAvatarProvider);
    final bool hasCustomPhoto = localAvatarPath != null || user?.photoURL != null;

    final ImageProvider? avatarImageProvider = localAvatarPath != null
        ? FileImage(File(localAvatarPath)) as ImageProvider
        : (user?.photoURL != null ? NetworkImage(user!.photoURL!) as ImageProvider : null);

    return GestureDetector(
      onTap: () => _showQuickPhotoPickerModal(context, ref, hasCustomPhoto),
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          // Main Avatar Circle
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF00E5FF).withValues(alpha: 0.8),
                width: 1.5,
              ),
            ),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFF00E5FF).withValues(alpha: 0.15),
              backgroundImage: avatarImageProvider,
              child: avatarImageProvider == null
                  ? Text(
                      displayName.isNotEmpty ? displayName[0].toUpperCase() : "Z",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF00E5FF),
                      ),
                    )
                  : null,
            ),
          ),

          // Camera Badge Overlay Anchored to Bottom-Right
          Positioned(
            bottom: -2,
            right: -2,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFF161A20),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF00E5FF).withValues(alpha: 0.8),
                  width: 1.5,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                size: 11,
                color: Color(0xFF00E5FF),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showQuickPhotoPickerModal(
    BuildContext context,
    WidgetRef ref,
    bool hasCustomPhoto,
  ) {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF0D0F12),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 0.8),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                  const SizedBox(height: 20),
                  Text(
                    "Profil Fotoğrafı Seç",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Camera Option
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00E5FF).withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt_rounded, color: Color(0xFF00E5FF), size: 20),
                    ),
                    title: Text(
                      "Fotoğraf Çek",
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    onTap: () async {
                      Navigator.pop(context);
                      final bool success = await ref
                          .read(userAvatarProvider.notifier)
                          .pickAndSaveAvatar(ImageSource.camera);
                      if (success && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Profil fotoğrafınız güncellendi! 🎉"),
                            backgroundColor: Color(0xFF10B981),
                          ),
                        );
                      }
                    },
                  ),

                  // Gallery Option
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.amberAccent.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.photo_library_rounded, color: Colors.amberAccent, size: 20),
                    ),
                    title: Text(
                      "Galeriden Seç",
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    onTap: () async {
                      Navigator.pop(context);
                      final bool success = await ref
                          .read(userAvatarProvider.notifier)
                          .pickAndSaveAvatar(ImageSource.gallery);
                      if (success && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Profil fotoğrafınız güncellendi! 🎉"),
                            backgroundColor: Color(0xFF10B981),
                          ),
                        );
                      }
                    },
                  ),

                  // Remove Photo Option (Visible if custom photo exists)
                  if (hasCustomPhoto)
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF5252).withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFFF5252), size: 20),
                      ),
                      title: Text(
                        "Fotoğrafı Kaldır",
                        style: GoogleFonts.plusJakartaSans(color: const Color(0xFFFF5252), fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      onTap: () async {
                        Navigator.pop(context);
                        await ref.read(userAvatarProvider.notifier).removeAvatar();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Profil fotoğrafı kaldırıldı."),
                              backgroundColor: Color(0xFFFF5252),
                            ),
                          );
                        }
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCleanProfileAndAccountHeader({
    required BuildContext context,
    required WidgetRef ref,
    required Color textColor,
    required Color glassBorderColor,
  }) {
    final User? user = ref.watch(currentUserProvider);
    final QuitStats? stats = ref.watch(quitStatsProvider).value;
    final int cleanDays = stats?.duration.inDays ?? 0;

    final String displayName = (user?.displayName != null && user!.displayName!.trim().isNotEmpty)
        ? user.displayName!
        : "Kadir Can Saray";

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: glassBorderColor, width: 0.8),
      ),
      child: Column(
        children: <Widget>[
          // 1. User Avatar with Camera Overlay + Name + Daily Clean Series Subtitle
          Row(
            children: <Widget>[
              _buildAvatarWithCameraOverlay(context, ref, user, displayName),

              const SizedBox(width: 12),

              // Full Name & Daily Clean Series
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
                              color: const Color(0xFF69F0AE),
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
          Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
          const SizedBox(height: 8),

          // 2. Integrated Compact Account Actions Section
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                // Şifre Değiştir
                InkWell(
                  onTap: () => _handleChangePassword(context, ref, user),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(Icons.key_rounded, size: 14, color: Color(0xFF00E5FF)),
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

                Container(width: 1, height: 14, color: Colors.white12),

                // Güvenli Çıkış
                InkWell(
                  onTap: () => _handleSignOut(context, ref),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(Icons.logout_rounded, size: 14, color: Colors.orangeAccent),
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

                Container(width: 1, height: 14, color: Colors.white12),

                // Hesabımı Sil (Destructive Warning Accents)
                InkWell(
                  onTap: () => _handleDeleteAccountDoubleConfirmation(context, ref),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(Icons.delete_forever_rounded, size: 14, color: Color(0xFFFF5252)),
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleDeleteAccountDoubleConfirmation(BuildContext context, WidgetRef ref) async {
    HapticFeedback.mediumImpact();

    // Dialog 1: Initial Warning Confirmation
    final bool? firstConfirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF161A20),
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
            style: GoogleFonts.plusJakartaSans(color: Colors.white.withValues(alpha: 0.87), fontSize: 13),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("İptal", style: TextStyle(color: Colors.white60)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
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

    // Dialog 2: Explicit Second Confirmation
    final bool? secondConfirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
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
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Vazgeç", style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF1744),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                "HESABIMI KALIÇI OLARAK SİL",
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
    HapticFeedback.lightImpact();
    await ref.read(authServiceProvider).signOut();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Güvenli çıkış yapıldı."),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    }
  }

  Future<void> _handleChangePassword(BuildContext context, WidgetRef ref, User? user) async {
    HapticFeedback.lightImpact();
    if (user?.email != null && user!.email!.isNotEmpty) {
      try {
        await ref.read(authServiceProvider).sendPasswordReset(user.email!);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("${user.email} adresine şifre sıfırlama bağlantısı gönderildi."),
              backgroundColor: const Color(0xFF00E5FF),
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Şifre sıfırlama hatası: $e")),
          );
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Geçerli bir e-posta adresi bulunamadı.")),
      );
    }
  }



  void _showCertificatesModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const _CertificatesModal(),
    );
  }

}

class _CertificatesModal extends ConsumerWidget {
  const _CertificatesModal();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(quitStatsProvider).value;
    final currentDays = stats?.days ?? 0;

    final int hour = DateTime.now().hour;
    final bool isLightGlobal = hour >= 6 && hour < 18;

    final Color glassModalBg = isLightGlobal
        ? Colors.black.withOpacity(0.35)
        : Colors.black.withOpacity(0.45);

    final Color glassCardBg = isLightGlobal
        ? Colors.black.withOpacity(0.20)
        : Colors.white.withOpacity(0.08);

    final Color glassBorderColor = Colors.white.withOpacity(0.15);
    const Color textColor = Colors.white;
    final Color subtextColor = Colors.white.withOpacity(0.70);

    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      decoration: const BoxDecoration(
        color: Colors.transparent,
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
          child: Container(
            decoration: BoxDecoration(
              color: glassModalBg,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
              border: Border.all(
                color: glassBorderColor,
                width: 0.8,
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.30),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.military_tech_rounded, color: Colors.amberAccent, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      "SERTİFİKALARIM",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: textColor,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    physics: const BouncingScrollPhysics(),
                    addAutomaticKeepAlives: false,
                    itemCount: allCertificates.length,
                    itemBuilder: (context, index) {
                      final cert = allCertificates[index];
                      final bool isUnlocked = cert.isUnlocked(currentDays);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _buildGlassCertificateCard(
                          context: context,
                          ref: ref,
                          cert: cert,
                          isUnlocked: isUnlocked,
                          stats: stats,
                          glassCardBg: glassCardBg,
                          glassBorderColor: glassBorderColor,
                          textColor: textColor,
                          subtextColor: subtextColor,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openCertificateViewer(BuildContext context, WidgetRef ref, Certificate cert, QuitStats? stats) {
    HapticFeedback.mediumImpact();
    final user = ref.read(currentUserProvider);
    final String userName = (user?.displayName != null && user!.displayName!.trim().isNotEmpty)
        ? user.displayName!
        : "Kadir Can Saray";

    final params = CertificateParams(
      userName: userName,
      startDate: stats?.startDate ?? DateTime.now().subtract(Duration(days: cert.requiredDays)),
      daysReached: cert.requiredDays,
      certificateTitle: cert.title,
      certificateDescription: cert.description,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CertificateViewerScreen(params: params),
      ),
    );
  }

  Widget _buildGlassCertificateCard({
    required BuildContext context,
    required WidgetRef ref,
    required Certificate cert,
    required bool isUnlocked,
    required QuitStats? stats,
    required Color glassCardBg,
    required Color glassBorderColor,
    required Color textColor,
    required Color subtextColor,
  }) {
    final double contentOpacity = isUnlocked ? 1.0 : 0.4;
    final Color badgeColor = isUnlocked ? Colors.amberAccent : Colors.white38;

    final Widget cardFront = ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: InkWell(
          onTap: isUnlocked ? () => _openCertificateViewer(context, ref, cert, stats) : null,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isUnlocked ? glassCardBg : Colors.black.withOpacity(0.12),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isUnlocked
                    ? Colors.amberAccent.withOpacity(0.4)
                    : glassBorderColor.withOpacity(0.5),
                width: 0.8,
              ),
            ),
            child: Opacity(
              opacity: contentOpacity,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isUnlocked
                          ? Colors.amberAccent.withOpacity(0.15)
                          : Colors.white.withOpacity(0.05),
                      border: Border.all(
                        color: isUnlocked
                            ? Colors.amberAccent.withOpacity(0.4)
                            : Colors.white10,
                        width: 0.8,
                      ),
                    ),
                    child: Icon(
                      cert.icon,
                      size: 28,
                      color: badgeColor,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cert.title,
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: textColor,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          cert.description,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: subtextColor,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (isUnlocked)
                    IconButton(
                      icon: const Icon(Icons.remove_red_eye_rounded, color: Colors.amberAccent),
                      tooltip: "Görüntüle / İndir",
                      onPressed: () {
                        _openCertificateViewer(context, ref, cert, stats);
                      },
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.12),
                          width: 0.5,
                        ),
                      ),
                      child: Text(
                        "${cert.requiredDays} GÜN",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.amberAccent.withOpacity(0.70),
                          letterSpacing: 0.5,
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

    final Widget cardBack = Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0E14),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.amberAccent, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Icon(Icons.workspace_premium_rounded, color: Colors.amberAccent, size: 28),
          const SizedBox(width: 12),
          Text(
            "${cert.title} • 3D Varak Önizleme",
            style: GoogleFonts.plusJakartaSans(
              color: Colors.amberAccent,
              fontWeight: FontWeight.w900,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );

    return _CertificateFlipCard(
      front: cardFront,
      back: cardBack,
    );
  }
}

class _CertificateFlipCard extends StatefulWidget {
  final Widget front;
  final Widget back;

  const _CertificateFlipCard({
    required this.front,
    required this.back,
  });

  @override
  State<_CertificateFlipCard> createState() => _CertificateFlipCardState();
}

class _CertificateFlipCardState extends State<_CertificateFlipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _showFront = true;
  bool _hasFiredMidpointHaptic = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..addListener(() {
        final double val = _controller.value;

        // Dynamic 90-degree Midpoint Haptic Trigger (Heavy Impact lock-in sensation)
        if (val >= 0.48 && val <= 0.52 && !_hasFiredMidpointHaptic) {
          _hasFiredMidpointHaptic = true;
          HapticFeedback.heavyImpact();
        } else if (val < 0.2 || val > 0.8) {
          _hasFiredMidpointHaptic = false;
        }

        if (val >= 0.5 && _showFront) {
          setState(() => _showFront = false);
        } else if (val < 0.5 && !_showFront) {
          setState(() => _showFront = true);
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    HapticFeedback.mediumImpact();
    if (_controller.isAnimating) return;
    if (_controller.isCompleted) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: _toggleFlip,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          final double angle = _controller.value * math.pi;
          final Matrix4 transform = Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(angle);

          return Transform(
            transform: transform,
            alignment: Alignment.center,
            child: _showFront
                ? widget.front
                : Transform(
                    transform: Matrix4.identity()..rotateY(math.pi),
                    alignment: Alignment.center,
                    child: widget.back,
                  ),
          );
        },
      ),
    );
  }
}

class _DrawerMenuItem {
  final IconData icon;
  final String label;
  final int index;
  final String? routeKey;

  const _DrawerMenuItem({
    required this.icon,
    required this.label,
    required this.index,
    this.routeKey,
  });
}

class _DrawerItemBadgeConsumer extends ConsumerWidget {
  final String routeKey;
  final Color badgeColor;

  const _DrawerItemBadgeConsumer({
    required this.routeKey,
    required this.badgeColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int count = switch (routeKey) {
      'certificates' => ref.watch(unreadCertificatesCountProvider),
      'sos' => ref.watch(unreadNotificationsCountProvider),
      _ => 0,
    };

    return AnimatedBadge(
      count: count,
      backgroundColor: badgeColor,
    );
  }
}

class _PulseAccentIndicator extends StatefulWidget {
  final Color activeColor;

  const _PulseAccentIndicator({required this.activeColor});

  @override
  State<_PulseAccentIndicator> createState() => _PulseAccentIndicatorState();
}

class _PulseAccentIndicatorState extends State<_PulseAccentIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 3.0, end: 9.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (BuildContext context, Widget? child) {
          return Container(
            width: 3,
            height: 48,
            decoration: BoxDecoration(
              color: widget.activeColor,
              borderRadius: const BorderRadius.horizontal(right: Radius.circular(2)),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: widget.activeColor.withValues(alpha: 0.65),
                  blurRadius: _pulseAnimation.value,
                  spreadRadius: _pulseAnimation.value * 0.25,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

