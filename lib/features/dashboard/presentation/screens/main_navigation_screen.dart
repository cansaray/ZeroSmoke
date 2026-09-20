import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/navigation/navigation_provider.dart';
import '../../../../core/services/auth_cleanup_service.dart';
import '../../../achievements/presentation/screens/certificates_screen.dart';
import '../../../clock_theme/clock_theme.dart';
import '../../../settings/presentation/screens/about_screen.dart';
import '../../../settings/presentation/screens/edit_settings_screen.dart';
import '../../../settings/presentation/screens/profile_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../debug/debug_menu_widget.dart';
import '../providers/breathing_provider.dart';
import '../widgets/breathing_exercise_overlay.dart';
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

                  // Header Bar with Title & Close Icon
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const Icon(
                            Icons.tune_rounded,
                            size: 20,
                            color: Color(0xFF00D4FF),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "MENÜ",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white54,
                          size: 22,
                        ),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Scrollable Content
                  Flexible(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          // 1. HESAP & PROFİL
                          _buildCategoryHeader("HESAP & PROFİL"),
                          _buildGlassGroup(
                            children: <Widget>[
                              _buildMenuItem(
                                context,
                                ref,
                                icon: Icons.person_outline_rounded,
                                iconColor: const Color(0xFF00D4FF),
                                title: "Profilim",
                                routeKey: 'profile',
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
                                icon: Icons.edit_note_rounded,
                                iconColor: const Color(0xFF00D4FF),
                                title: "Bilgilerimi Düzenle",
                                routeKey: 'edit_settings',
                                isFirst: false,
                                isLast: true,
                              ),
                            ],
                          ),

                          // 2. BAŞARI
                          _buildCategoryHeader("BAŞARI"),
                          _buildGlassGroup(
                            children: <Widget>[
                              _buildMenuItem(
                                context,
                                ref,
                                icon: Icons.workspace_premium_rounded,
                                iconColor: const Color(0xFFFF9F1C),
                                title: "Sertifikalarım",
                                routeKey: 'certificates',
                                isFirst: true,
                                isLast: true,
                              ),
                            ],
                          ),

                          // 3. UYGULAMA & SİSTEM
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
                          const DebugMenuWidget(),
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
      case 'profile':
        Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
        );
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
      case 'clock_theme':
        showClockThemeBottomSheet(context, ref);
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
