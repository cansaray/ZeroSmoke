import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/localization/dynamic_translations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/services/new_year_2027_service.dart';
import '../../../../core/theme/new_year_theme_provider.dart';
import '../../../../core/widgets/santa_hat_badge.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../auth/providers/avatar_provider.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/navigation/navigation_provider.dart';
import '../../../../core/services/auth_cleanup_service.dart';
import '../../../settings/presentation/screens/about_screen.dart';
import '../../../settings/presentation/screens/app_guide_screen.dart';
import '../../../settings/presentation/screens/edit_settings_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../providers/breathing_provider.dart';
import '../providers/stats_provider.dart';
import '../widgets/breathing_exercise_overlay.dart';
import '../widgets/rank_timeline_dialog.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:zero_smoke/features/dashboard/domain/models/gamification_rank.dart';
import '../../../achievements/presentation/screens/achievements_screen.dart';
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
    AchievementsScreen(),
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
    ref.watch(newYearThemeModeProvider);
    final bool isNewYear = NewYear2027Service.isNewYearWindow();
    final Color menuAccent = isNewYear ? NewYear2027Service.champagneGold : const Color(0xFF00D4FF);

    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 16),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            gradient: isNewYear
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      const Color(0xFF141929).withValues(alpha: 0.92),
                      const Color(0xFF080C16).withValues(alpha: 0.96),
                    ],
                  )
                : null,
            color: isNewYear ? null : const Color(0xFF0B0E14).withValues(alpha: 0.75),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
            border: Border(
              top: BorderSide(
                color: isNewYear
                    ? NewYear2027Service.champagneGold.withValues(alpha: 0.48)
                    : Colors.white.withValues(alpha: 0.12),
                width: isNewYear ? 1.3 : 1,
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
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isNewYear
                            ? NewYear2027Service.champagneGold.withValues(alpha: 0.65)
                            : Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Header Profile Area
                  const _MenuHeaderProfileWidget(),
                  const SizedBox(height: 12),

                  Divider(
                    color: isNewYear
                        ? NewYear2027Service.champagneGold.withValues(alpha: 0.16)
                        : Colors.white10,
                    height: 1,
                  ),
                  const SizedBox(height: 8),

                  // Scrollable Content
                  Flexible(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          // 1. SAYFALAR & GEZİNTİ
                          _buildCategoryHeader(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'menu_pages')),
                          _buildGlassGroup(
                            children: <Widget>[
                              _buildMenuItem(
                                context,
                                ref,
                                icon: Icons.space_dashboard_rounded,
                                iconColor: menuAccent,
                                title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'nav_dashboard'),
                                routeKey: 'nav_0',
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
                                icon: Icons.monitor_heart_rounded,
                                iconColor: const Color(0xFF10B981),
                                title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'nav_health'),
                                routeKey: 'nav_1',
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
                                icon: Icons.analytics_rounded,
                                iconColor: const Color(0xFF8B5CF6),
                                title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'nav_analytics'),
                                routeKey: 'nav_2',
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
                                icon: Icons.workspace_premium_rounded,
                                iconColor: const Color(0xFFFFB703),
                                title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'nav_achievements'),
                                routeKey: 'nav_3',
                                isFirst: false,
                                isLast: true,
                              ),
                            ],
                          ),

                          // 2. HESAP YÖNETİMİ
                          _buildCategoryHeader(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'menu_account_management')),
                          _buildGlassGroup(
                            children: <Widget>[
                              _buildMenuItem(
                                context,
                                ref,
                                icon: Icons.edit_note_rounded,
                                iconColor: const Color(0xFF00D4FF),
                                title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'menu_edit_info'),
                                routeKey: 'edit_settings',
                                isFirst: true,
                                isLast: true,
                              ),
                            ],
                          ),

                          // 3. UYGULAMA & SİSTEM
                          _buildCategoryHeader(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'menu_app_system')),
                          _buildGlassGroup(
                            children: <Widget>[
                              _buildMenuItem(
                                context,
                                ref,
                                icon: Icons.tune_rounded,
                                iconColor: const Color(0xFF00D4FF),
                                title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'menu_app_settings'),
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
                                icon: Icons.auto_stories_rounded,
                                iconColor: const Color(0xFF10B981),
                                title: ref.watch(localeProvider).languageCode == 'tr'
                                    ? 'Uygulama Rehberi & İpuçları'
                                    : 'App Guide & Pro Tips',
                                routeKey: 'app_guide',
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
                                title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'menu_about'),
                                routeKey: 'about',
                                isFirst: false,
                                isLast: true,
                              ),
                            ],
                          ),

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
    ),
    );
  }

  Widget _buildCategoryHeader(String title) {
    final bool isNewYear = NewYear2027Service.isNewYearWindow();
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 16, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: isNewYear
              ? NewYear2027Service.champagneGold.withValues(alpha: 0.85)
              : const Color(0xFF8E9EB5),
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildGlassGroup({required List<Widget> children}) {
    final bool isNewYear = NewYear2027Service.isNewYearWindow();
    return Container(
      decoration: BoxDecoration(
        color: isNewYear
            ? NewYear2027Service.champagneGold.withValues(alpha: 0.045)
            : Colors.white.withValues(alpha: 0.03),
        border: Border.all(
          color: isNewYear
              ? NewYear2027Service.champagneGold.withValues(alpha: 0.24)
              : Colors.white.withValues(alpha: 0.08),
        ),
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
        color: Colors.redAccent.withValues(alpha: 0.05),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.2)),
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
                  DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'menu_logout'),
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
    if (routeKey.startsWith('nav_')) {
      final int targetIndex = int.tryParse(routeKey.substring(4)) ?? 0;
      ref.read(navigationIndexProvider.notifier).state = targetIndex;
      return;
    }

    switch (routeKey) {
      case 'edit_settings':
        Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const EditSettingsScreen()),
        );
        break;
      case 'settings':
        Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
        );
        break;
      case 'app_guide':
        Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const AppGuideScreen()),
        );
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
    await AuthCleanupService.resetLocalData(ref: ref, context: context);
  }
}

class _MenuHeaderProfileWidget extends ConsumerWidget {
  const _MenuHeaderProfileWidget();

  void _showAvatarPickerModal(BuildContext context, WidgetRef ref) {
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
                ref.read(userAvatarProvider.notifier).pickAndSaveAvatar(ImageSource.camera);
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
                ref.read(userAvatarProvider.notifier).pickAndSaveAvatar(ImageSource.gallery);
              },
            ),
            if (ref.read(userAvatarProvider) != null)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
                title: Text(
                  "Fotoğrafı Kaldır",
                  style: GoogleFonts.plusJakartaSans(color: Colors.redAccent),
                ),
                onTap: () async {
                  await ref.read(userAvatarProvider.notifier).removeAvatar();
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String userName = ref.watch(currentUserProvider)?.displayName ?? "Kullanıcı";
    final String? avatarPath = ref.watch(userAvatarProvider);

    final QuitStats? stats = ref.watch(quitStatsProvider).value;
    final GamificationRank rank = GamificationRank.fromDuration(
        stats?.duration ?? Duration.zero);

    final bool isNewYear = NewYear2027Service.isNewYearWindow();
    final Color profileAccent =
        isNewYear ? NewYear2027Service.champagneGold : const Color(0xFF00D4FF);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isNewYear
              ? <Color>[
                  NewYear2027Service.champagneGold.withValues(alpha: 0.14),
                  Colors.white.withValues(alpha: 0.04),
                ]
              : <Color>[
                  Colors.white.withValues(alpha: 0.07),
                  Colors.white.withValues(alpha: 0.03),
                ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isNewYear
              ? NewYear2027Service.champagneGold.withValues(alpha: 0.32)
              : Colors.white.withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        children: <Widget>[
          // Compact Avatar with Edit Badge + Festive Santa Hat
          GestureDetector(
            onTap: () => _showAvatarPickerModal(context, ref),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomRight,
              children: <Widget>[
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: profileAccent.withValues(alpha: 0.72),
                      width: 2,
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: profileAccent.withValues(alpha: 0.25),
                        blurRadius: 14,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: !kIsWeb && avatarPath != null && File(avatarPath).existsSync()
                        ? Image.file(
                            File(avatarPath),
                            fit: BoxFit.cover,
                          )
                        : Image.asset(
                            'assets/images/app_icon.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.person,
                              size: 32,
                              color: Colors.white54,
                            ),
                          ),
                  ),
                ),
                if (isNewYear)
                  const Positioned(
                    top: -11,
                    right: -6,
                    child: SantaHatBadge(size: 26, rotationRadians: 0.30),
                  ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B0E14),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: profileAccent.withValues(alpha: 0.45),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Icons.edit,
                    size: 11,
                    color: profileAccent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),

          // Name & Rank Pill
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  userName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 5),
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
                      color: (isNewYear ? profileAccent : rank.primaryColor).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (isNewYear ? profileAccent : rank.primaryColor).withValues(alpha: 0.45),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          rank.icon,
                          size: 13,
                          color: isNewYear ? profileAccent : rank.primaryColor,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            rank.getLocalizedTitle(ref.watch(localeProvider).languageCode),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isNewYear ? profileAccent : rank.primaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 14,
                          color: (isNewYear ? profileAccent : rank.primaryColor).withValues(alpha: 0.8),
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
