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
import '../../../settings/presentation/screens/about_screen.dart';
import '../../../settings/presentation/screens/edit_settings_screen.dart';
import '../../../settings/presentation/screens/profile_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../spotter/presentation/screens/spotter_screen.dart';
import '../providers/breathing_provider.dart';
import '../providers/focus_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/breathing_exercise_overlay.dart';
import '../widgets/modern_bottom_bar.dart';
import '../widgets/urge_log_dialog.dart';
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
    barrierColor: Colors.black.withValues(alpha: 0.50),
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
          begin: const Offset(0.0, -1.0),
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

    final bool isBreathing = ref.watch(breathingProvider).isBreathing;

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
        backgroundColor: Colors.transparent,
        body: currentBodyWidget,
        bottomNavigationBar: (isFocusMode || isBreathing)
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

/// Top-to-bottom slide-down menu sheet containing quick action chips and menu navigation options
class TopDownMenuSheet extends ConsumerWidget {
  const TopDownMenuSheet({super.key});

  static const List<_DrawerMenuItem> _menuItems = <_DrawerMenuItem>[
    _DrawerMenuItem(
      icon: Icons.person_rounded,
      label: "Profilim",
      routeKey: "profile",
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
      icon: Icons.people_alt_rounded,
      label: "Spotter (Partner Sistemi)",
      routeKey: "spotter",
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
    final dayCycleTheme = DayCycleTheme.of(context) ?? ref.watch(dayCycleThemeProvider) ?? DayCycleTheme.night;

    return Align(
      alignment: Alignment.topCenter,
      child: Material(
        color: Colors.transparent,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(28),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.82,
              ),
              decoration: BoxDecoration(
                color: dayCycleTheme.glassCardColor,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
                border: Border.all(
                  color: dayCycleTheme.glassBorderColor,
                  width: 0.8,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: dayCycleTheme.isLightPhase ? 0.10 : 0.35),
                    blurRadius: 32,
                    spreadRadius: 4,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // Standard Drag Handle at Top
                    Center(
                      child: Container(
                        margin: const EdgeInsets.only(top: 10, bottom: 6),
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: dayCycleTheme.textSecondary.withValues(alpha: 0.30),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),

                    // Header Bar with Title & Close Icon
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Icon(
                                Icons.tune_rounded,
                                size: 20,
                                color: isMaster ? AppThemeTokens.metallicGold : dayCycleTheme.accentText,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "MENÜ",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: dayCycleTheme.textPrimary,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: Icon(Icons.keyboard_arrow_up_rounded, color: dayCycleTheme.textSecondary, size: 28),
                            tooltip: "Kapat",
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                    ),
                    Divider(color: dayCycleTheme.glassBorderColor, height: 1, thickness: 0.8),

                    // Quick Action Chips
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: _buildQuickActionChip(
                              context: context,
                              ref: ref,
                              emoji: "💧",
                              icon: Icons.water_drop_rounded,
                              label: "Su Kaydı",
                              dayCycleTheme: dayCycleTheme,
                              onTap: () {
                                Navigator.pop(context);
                                showDialog<void>(
                                  context: context,
                                  builder: (_) => const UrgeLogDialog(),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildQuickActionChip(
                              context: context,
                              ref: ref,
                              emoji: "🧘",
                              icon: Icons.self_improvement_rounded,
                              label: "Nefes Egzersizi",
                              dayCycleTheme: dayCycleTheme,
                              onTap: () {
                                Navigator.pop(context);
                                ref.read(breathingProvider.notifier).startExercise();
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildQuickActionChip(
                              context: context,
                              ref: ref,
                              emoji: "📝",
                              icon: Icons.edit_note_rounded,
                              label: "Hızlı Not",
                              dayCycleTheme: dayCycleTheme,
                              onTap: () {
                                Navigator.pop(context);
                                showDialog<void>(
                                  context: context,
                                  builder: (_) => const UrgeLogDialog(),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(color: dayCycleTheme.glassBorderColor, height: 1, thickness: 0.8),

                    // Navigation Menu Rows
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _buildSectionHeader("HESAP & PROFİL", dayCycleTheme),
                            _buildEliteMenuItem(context, item: _menuItems[0], isMaster: isMaster, dayCycleTheme: dayCycleTheme, isLast: false),
                            _buildEliteMenuItem(context, item: _menuItems[1], isMaster: isMaster, dayCycleTheme: dayCycleTheme, isLast: true),

                            const SizedBox(height: 6),
                            _buildSectionHeader("BAŞARI & SOSYAL", dayCycleTheme),
                            _buildEliteMenuItem(context, item: _menuItems[2], isMaster: isMaster, dayCycleTheme: dayCycleTheme, isLast: false),
                            _buildEliteMenuItem(context, item: _menuItems[3], isMaster: isMaster, dayCycleTheme: dayCycleTheme, isLast: true),

                            const SizedBox(height: 6),
                            _buildSectionHeader("UYGULAMA & SİSTEM", dayCycleTheme),
                            _buildEliteMenuItem(context, item: _menuItems[4], isMaster: isMaster, dayCycleTheme: dayCycleTheme, isLast: false),
                            _buildEliteMenuItem(context, item: _menuItems[5], isMaster: isMaster, dayCycleTheme: dayCycleTheme, isLast: true),
                          ],
                        ),
                      ),
                    ),

                    // Bottom Action: Minimalist Log Out action using TextButton
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                        child: Center(
                          child: TextButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              _handleSignOut(context, ref);
                            },
                            icon: Icon(
                              Icons.logout_rounded,
                              size: 16,
                              color: dayCycleTheme.textSecondary,
                            ),
                            label: Text(
                              "Güvenli Çıkış",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: dayCycleTheme.textSecondary,
                              ),
                            ),
                          ),
                        ),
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

  static Widget _buildSectionHeader(String title, DayCycleTheme theme) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, top: 10, bottom: 4),
      child: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: theme.accentText,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  static Widget _buildQuickActionChip({
    required BuildContext context,
    required WidgetRef ref,
    required String emoji,
    required IconData icon,
    required String label,
    required DayCycleTheme dayCycleTheme,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: dayCycleTheme.glassCardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: dayCycleTheme.glassBorderColor,
              width: 0.8,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    emoji,
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    icon,
                    size: 16,
                    color: dayCycleTheme.accentText,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: dayCycleTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _buildEliteMenuItem(
    BuildContext context, {
    required _DrawerMenuItem item,
    required bool isMaster,
    required DayCycleTheme dayCycleTheme,
    required bool isLast,
  }) {
    final Color activeColor = isMaster ? AppThemeTokens.metallicGold : dayCycleTheme.accentText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            Navigator.pop(context);

            switch (item.routeKey) {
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
              case 'about':
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
                );
                break;
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Row(
              children: <Widget>[
                item.routeKey == 'profile'
                    ? Hero(
                        tag: 'profile_avatar_hero',
                        child: Material(
                          color: Colors.transparent,
                          child: Icon(
                            item.icon,
                            size: 20,
                            color: activeColor,
                          ),
                        ),
                      )
                    : Icon(
                        item.icon,
                        size: 20,
                        color: activeColor,
                      ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    item.label,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: dayCycleTheme.textPrimary,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: dayCycleTheme.textSecondary,
                ),
              ],
            ),
          ),
        ),
        if (!isLast)
          Divider(
            color: dayCycleTheme.glassBorderColor,
            height: 1,
            thickness: 0.8,
          ),
      ],
    );
  }

  static Future<void> _handleSignOut(BuildContext context, WidgetRef ref) async {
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

class _KeepAliveTabWrapperState extends State<_KeepAliveTabWrapper> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
