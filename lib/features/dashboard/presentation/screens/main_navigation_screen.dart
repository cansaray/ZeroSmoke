import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import '../../../achievements/presentation/providers/certificate_provider.dart';
import '../../../auth/providers/auth_provider.dart';
import '../widgets/modern_bottom_bar.dart';
import '../widgets/breathing_exercise_overlay.dart';
import '../widgets/urge_log_dialog.dart';
import '../providers/stats_provider.dart';
import 'package:animations/animations.dart';
import '../providers/drawer_badge_providers.dart';
import '../../../../core/widgets/animated_badge.dart';
import '../../../../core/widgets/glass_divider.dart';

import '../providers/willpower_provider.dart';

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
      icon: Icons.person_rounded,
      label: "PROFİL BİLGİLERİM",
      index: -1,
      routeKey: "profile",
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
    final Color subtextColor = Colors.white.withValues(alpha: 0.60);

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
                            child: _buildProfileAndRankHeader(
                              context: context,
                              theme: theme,
                              isMaster: isMaster,
                              ref: ref,
                              textColor: textColor,
                              subtextColor: subtextColor,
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

  Widget _buildProfileAndRankHeader({
    required BuildContext context,
    required ThemeData theme,
    required bool isMaster,
    required WidgetRef ref,
    required Color textColor,
    required Color subtextColor,
    required Color glassBorderColor,
  }) {
    final points = ref.watch(willpowerPointsNotifierProvider);
    final String levelName = _getWillpowerLevel(points);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: glassBorderColor, width: 0.8),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isMaster ? Colors.amberAccent : theme.colorScheme.primary,
                width: 1.2,
              ),
            ),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white.withValues(alpha: 0.08),
              child: Icon(
                isMaster ? Icons.workspace_premium_rounded : Icons.person_rounded,
                color: isMaster ? Colors.amberAccent : theme.colorScheme.primary,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isMaster ? "Özgürlüğün Ustası" : "ZeroSmoke",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: isMaster ? Colors.amberAccent : textColor,
                    letterSpacing: 0.3,
                  ),
                ),
                Text(
                  isMaster ? "Efsanevi Yolculuk" : "Sigarasız Yaşam",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    color: subtextColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.amberAccent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.amberAccent.withValues(alpha: 0.35),
                width: 0.8,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, size: 12, color: Colors.amberAccent),
                const SizedBox(width: 4),
                Text(
                  "$levelName • ${points}p",
                  style: GoogleFonts.jetBrainsMono(
                    color: Colors.amberAccent,
                    fontWeight: FontWeight.w800,
                    fontSize: 10,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getWillpowerLevel(int points) {
    if (points >= 1000) return "Efsane";
    if (points >= 500) return "Usta";
    if (points >= 250) return "Sadık";
    if (points >= 100) return "Savaşçı";
    return "Çırak";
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

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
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
                    icon: const Icon(Icons.download_rounded, color: Colors.amberAccent),
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      if (stats != null) {
                        final user = ref.read(currentUserProvider);
                        ref.read(certificateNotifierProvider.notifier).generate(
                              userName: user?.displayName ?? "Özgür Ruh",
                              startDate: stats.startDate,
                              daysReached: cert.requiredDays,
                            );
                      }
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

