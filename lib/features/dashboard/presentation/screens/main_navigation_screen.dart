import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:vibration/vibration.dart';
import 'dashboard_screen.dart';
import 'health_gains_screen.dart';
import 'stats_detail_screen.dart';
import '../../../achievements/presentation/screens/achievements_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../settings/presentation/screens/about_screen.dart' deferred as about;
import '../../../../core/navigation/navigation_provider.dart';
import '../../../../core/theme/theme_provider.dart' as core_theme;
import '../providers/theme_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/custom_error_boundary.dart';
import '../../../achievements/domain/models/certificate_model.dart';
import '../widgets/modern_bottom_bar.dart';
import '../widgets/breathing_exercise_overlay.dart';
import '../providers/stats_provider.dart';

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

    return Scaffold(
      key: MainNavigationScreen.scaffoldKey,
      backgroundColor: Colors.black,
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
            RepaintBoundary(
              child: AnimatedPositioned(
                duration: const Duration(milliseconds: 1200),
                curve: Curves.easeOutCubic,
                left: -40.0 - (selectedIndex * 20.0),
                right: -40.0 + (selectedIndex * 20.0),
                top: 0,
                bottom: 0,
                child: ref.watch(core_theme.themeProvider).currentTheme.backgroundImageUrl != null
                    ? Image.network(
                        ref.watch(core_theme.themeProvider).currentTheme.backgroundImageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(color: theme.scaffoldBackgroundColor),
                      )
                    : Container(color: theme.scaffoldBackgroundColor),
              ),
            ),
            
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      Colors.black.withValues(alpha: 0.5),
                      Colors.transparent,
                      isMaster ? const Color(0xFF1A1A0D).withOpacity(0.8) : Colors.black.withValues(alpha: 0.85),
                    ],
                  ),
                ),
              ),
            ),
            
            // Glassmorphism Netliği için Vignette Efekti
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 1.2,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.3),
                    ],
                  ),
                ),
              ),
            ),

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
                            Colors.black.withValues(alpha: 0.7),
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
    );
  }

  void _playPremiumHaptic() async {
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(pattern: [0, 10, 50, 10]);
    } else {
      HapticFeedback.selectionClick();
    }
  }

  Widget _buildEndDrawer(BuildContext context, ThemeData theme, AppLocalizations l10n, int selectedIndex, bool isMaster) {
    return Container(
      margin: const EdgeInsets.fromLTRB(0, 40, 16, 40),
      width: MediaQuery.of(context).size.width * 0.78, // Slightly narrower for elegance
        child: TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutExpo, // More fluid and premium feel
          tween: Tween(begin: 0.0, end: 1.0),
          builder: (context, value, child) {
            return Transform.translate(
              offset: Offset(40 * (1 - value), 0), // Subtle slide from right
              child: Opacity(
                opacity: value,
                child: ClipRRect(
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(40)),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: 20, 
                      sigmaY: 20,
                    ),
                    child: child!,
                  ),
                ),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(0.08),
                  Colors.white.withOpacity(0.02),
                ],
              ),
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(40)),
              border: Border.all(
                color: Colors.white.withOpacity(0.12),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: AnimationLimiter(
                child: Column(
                  children: <Widget>[
                    _buildEliteHeader(theme, isMaster),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        physics: const BouncingScrollPhysics(),
                        children: AnimationConfiguration.toStaggeredList(
                          duration: const Duration(milliseconds: 400),
                          childAnimationBuilder: (widget) => FadeInAnimation(
                            child: SlideAnimation(
                              horizontalOffset: 30.0,
                              curve: Curves.easeOutCubic,
                              child: widget,
                            ),
                          ),
                          children: [
                            const SizedBox(height: 10), // Small top padding
                            _buildWillpowerBadge(ref),
                            const SizedBox(height: 16),
                            _buildEliteDrawerItem(
                              context,
                              icon: Icons.grid_view_rounded,
                              label: "DASHBOARD",
                              index: 0,
                              selectedIndex: selectedIndex,
                              theme: theme,
                              isMaster: isMaster,
                            ),
                            _buildEliteDrawerItem(
                              context,
                              icon: Icons.info_rounded,
                              label: "UYGULAMA HAKKINDA",
                              index: -1,
                              selectedIndex: selectedIndex,
                              theme: theme,
                              isMaster: isMaster,
                              onTap: () async {
                                Navigator.pop(context);
                                await about.loadLibrary();
                                if (!context.mounted) return;
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => about.AboutScreen()),
                                );
                              },
                            ),
                            _buildEliteDrawerItem(
                              context,
                              icon: Icons.favorite_rounded,
                              label: "BİYOLOJİK VERİ",
                              index: 1,
                              selectedIndex: selectedIndex,
                              theme: theme,
                              isMaster: isMaster,
                            ),
                            _buildEliteDrawerItem(
                              context,
                              icon: Icons.military_tech_rounded,
                              label: "BAŞARILARIM",
                              index: 3,
                              selectedIndex: selectedIndex,
                              theme: theme,
                              isMaster: isMaster,
                            ),
                            _buildEliteDrawerItem(
                              context,
                              icon: Icons.insights_rounded,
                              label: "İSTATİSTİKLER",
                              index: 4,
                              selectedIndex: selectedIndex,
                              theme: theme,
                              isMaster: isMaster,
                            ),
                            _buildEliteDrawerItem(
                              context,
                              icon: Icons.card_membership_rounded,
                              label: "SERTİFİKALAR",
                              index: -1,
                              selectedIndex: selectedIndex,
                              theme: theme,
                              isMaster: isMaster,
                              onTap: () {
                                Navigator.pop(context);
                                _showCertificatesModal(context);
                              },
                            ),
                            _buildEliteDrawerItem(
                              context,
                              icon: Icons.settings_rounded,
                              label: "AYARLAR",
                              index: 5,
                              selectedIndex: selectedIndex,
                              theme: theme,
                              isMaster: isMaster,
                            ),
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

  Widget _buildEliteDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required int index,
    required int selectedIndex,
    required ThemeData theme,
    bool isMaster = false,
    VoidCallback? onTap,
  }) {
    final bool isSelected = index == selectedIndex;
    final activeColor = isMaster ? Colors.amberAccent : const Color(0xFF00E5FF);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: isSelected ? LinearGradient(
          colors: [
            activeColor.withOpacity(0.2),
            activeColor.withOpacity(0.05),
          ],
        ) : null,
        color: isSelected ? null : Colors.white.withOpacity(0.02),
        border: Border.all(
          color: isSelected ? activeColor.withOpacity(0.3) : Colors.white.withOpacity(0.05),
          width: 0.8,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        leading: Icon(
          icon,
          color: isSelected ? activeColor : Colors.white.withOpacity(0.4),
          size: 22,
        ),
        title: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
            color: isSelected ? Colors.white : Colors.white.withOpacity(0.5),
            fontSize: 13,
            letterSpacing: 0.3,
          ),
        ),
        onTap: () {
          HapticFeedback.mediumImpact(); // Stronger feedback for selection
          if (onTap != null) {
            onTap();
          } else {
            ref.read(navigationIndexProvider.notifier).state = index;
            Navigator.pop(context);
          }
        },
      ),
    );
  }

  Widget _buildEliteHeader(ThemeData theme, bool isMaster) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isMaster ? Colors.amber.withOpacity(0.5) : theme.colorScheme.primary.withOpacity(0.3),
              ),
            ),
            child: CircleAvatar(
              radius: 28,
              backgroundColor: Colors.white.withOpacity(0.05),
              child: Icon(
                isMaster ? Icons.workspace_premium_rounded : Icons.air_rounded,
                color: isMaster ? Colors.amberAccent : theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isMaster ? "Özgürlüğün Ustası" : "ZeroSmoke",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: isMaster ? Colors.amberAccent : Colors.white,
              letterSpacing: 0.5,
            ),
          ),
          if (!isMaster)
            Text(
              "Yolculuğun Başladı",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                color: Colors.white38,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWillpowerBadge(WidgetRef ref) {
    final points = ref.watch(willpowerPointsNotifierProvider);
    final String levelName = _getWillpowerLevel(points);
    final double progress = (points % 100) / 100;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                levelName.toUpperCase(),
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.amberAccent,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  letterSpacing: 1,
                ),
              ),
              Text(
                "$points P",
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white10,
              color: Colors.amberAccent,
              minHeight: 6,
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
    final theme = Theme.of(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            "SERTİFİKALARIM",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: allCertificates.length,
              itemBuilder: (context, index) {
                final cert = allCertificates[index];
                final bool isUnlocked = cert.isUnlocked(currentDays);
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isUnlocked ? theme.colorScheme.primary.withValues(alpha: 0.05) : Colors.black12,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isUnlocked ? theme.colorScheme.primary.withValues(alpha: 0.3) : Colors.white10,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        cert.icon,
                        size: 32,
                        color: isUnlocked ? theme.colorScheme.primary : Colors.white24,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cert.title,
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.bold,
                                color: isUnlocked ? theme.colorScheme.onSurface : Colors.white24,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              cert.description,
                              style: TextStyle(
                                fontSize: 12,
                                color: isUnlocked ? theme.colorScheme.onSurface.withValues(alpha: 0.6) : Colors.white10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isUnlocked)
                        IconButton(
                          icon: const Icon(Icons.download_rounded),
                          onPressed: () {
                            HapticFeedback.mediumImpact();
                          },
                        )
                      else
                        Text(
                          "${cert.requiredDays} GÜN",
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.orangeAccent.withValues(alpha: 0.5)),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
