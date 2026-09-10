import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/features/dashboard/domain/models/user_stats.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import '../../../../core/database/isar_service.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../dashboard/presentation/screens/main_navigation_screen.dart';
import 'language_selection_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  static String getDynamicSlogan([DateTime? dateTime]) {
    return "Dumanı geride bırak, kendi rengini keşfet.";
  }

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with TickerProviderStateMixin {
  late final String _sloganText;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    _sloganText = SplashScreen.getDynamicSlogan(now);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );

    _initialize();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    await Future.delayed(const Duration(milliseconds: 2500));

    try {
      final PreferencesService prefs = ref.read(preferencesServiceProvider);
      final bool isLanguageSelected = prefs.isLanguageSelected;

      if (!mounted) return;

      if (!isLanguageSelected) {
        _navigateToScreen(const LanguageSelectionScreen());
      } else {
        unawaited(_proceedAfterLanguage());
      }
    } catch (e) {
      debugPrint("Splash Init Error: $e");
      if (mounted) {
        _navigateToScreen(const LanguageSelectionScreen());
      }
    }
  }

  Future<void> _proceedAfterLanguage() async {
    final IsarService isarService = ref.read(isarServiceProvider);
    final PreferencesService prefs = ref.read(preferencesServiceProvider);
    final UserStats? stats = await isarService.getUserStats();
    final bool isFirstLaunch = prefs.isFirstLaunch;

    if (!mounted) return;

    if (stats == null) {
      _navigateToScreen(const OnboardingScreen());
    } else {
      if (isFirstLaunch) {
        await prefs.setFirstLaunchComplete();
      }
      if (!mounted) return;
      _navigateToScreen(const MainNavigationScreen());
    }
  }

  /// Seamless fade transition to the target screen (450 ms duration)
  void _navigateToScreen(Widget targetScreen) {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 450),
        reverseTransitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
        ) {
          return targetScreen;
        },
        transitionsBuilder: (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget child,
        ) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            ),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final DayCycleTheme theme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.ofTime(dateTime: DateTime.now());

    final AppLocalizations? l10n = AppLocalizations.of(context);
    final String slogan = l10n?.appSlogan ?? _sloganText;
    final String brandName = l10n?.appBrandName ?? "ZeroSmoke";

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              theme.topSkyColor,
              theme.horizonColor,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Central wind/smoke logo with breathing pulse aura in theme.accentColor
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (BuildContext context, Widget? child) {
                  final double p = _pulseAnimation.value;
                  return Container(
                    width: 140 + (p * 20),
                    height: 140 + (p * 20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.accentColor.withValues(alpha: 0.12 + (p * 0.08)),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: theme.accentColor.withValues(alpha: 0.35 + (p * 0.25)),
                          blurRadius: 36 + (p * 24),
                          spreadRadius: 6 + (p * 12),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        Icons.air_rounded,
                        size: 92,
                        color: theme.accentColor,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 36),

              // Title "ZeroSmoke" bound to theme.textPrimary with subtle text shadow
              Text(
                brandName,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.5,
                  color: theme.textPrimary,
                  shadows: <Shadow>[
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      offset: const Offset(0, 3),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Dynamic localized slogan
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 36),
                child: Text(
                  slogan,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    height: 1.4,
                    color: theme.textSecondary,
                    shadows: <Shadow>[
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.20),
                        offset: const Offset(0, 2),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Minimal Slim Rounded LinearProgressIndicator (140 dp wide, 3 dp thick)
              ClipRRect(
                borderRadius: BorderRadius.circular(1.5),
                child: SizedBox(
                  width: 140,
                  height: 3,
                  child: LinearProgressIndicator(
                    color: theme.accentColor,
                    backgroundColor: theme.textSecondary.withValues(alpha: 0.2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
