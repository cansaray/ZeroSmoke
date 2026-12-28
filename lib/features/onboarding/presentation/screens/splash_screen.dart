import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/constants.dart';
import 'package:zero_smoke/features/dashboard/domain/models/user_stats.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';
import '../../../../core/localization/dynamic_translations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/database/isar_service.dart';
import '../../../../core/services/new_year_2027_service.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/smoke_free_color_engine.dart';
import '../../../dashboard/presentation/providers/stats_provider.dart';
import '../../../dashboard/presentation/screens/main_navigation_screen.dart';
import 'language_selection_screen.dart';
import 'new_year_2027_intro_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _continuousController;
  
  late final Animation<double> _iconScale;
  late final Animation<double> _titleOpacity;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _sloganScale;

  final List<_Particle> _particles = [];
  final math.Random _rnd = math.Random();

  @override
  void initState() {
    super.initState();
    
    // Staggered giriş animasyonları
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _iconScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack)),
    );
    
    _titleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: const Interval(0.3, 0.8, curve: Curves.easeOut)),
    );
    
    _titleSlide = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
      CurvedAnimation(parent: _entranceController, curve: const Interval(0.3, 0.8, curve: Curves.easeOutCubic)),
    );

    _sloganScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: const Interval(0.5, 1.0, curve: Curves.elasticOut)),
    );

    // Döngüsel efektler (Parçacıklar, Aura ve Dalgalanmalar için)
    _continuousController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();

    // Parçacıkları oluştur
    for (int i = 0; i < 15; i++) {
      _particles.add(_Particle(_rnd));
    }

    _entranceController.forward();
    _initialize();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _continuousController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    final minimumDelay = Future.delayed(const Duration(milliseconds: 2500));

    try {
      final prefs = ref.read(preferencesServiceProvider);
      final isarService = ref.read(isarServiceProvider);

      bool isLanguageSelected = prefs.isLanguageSelected;
      if (GiftEditionConfig.isGiftEdition) {
        // Gift Edition is Turkish-only: force 'tr' and skip language selection screen
        await ref.read(localeProvider.notifier).setLanguageCode('tr');
        if (!isLanguageSelected) {
          await prefs.setLanguageSelected();
          isLanguageSelected = true;
        }
      }

      UserStats? stats;
      bool isFirstLaunch = false;

      if (isLanguageSelected) {
        stats = await isarService.getUserStats();
        isFirstLaunch = prefs.isFirstLaunch;
      }

      await minimumDelay;

      if (!mounted) return;

      late final Widget destination;
      if (!isLanguageSelected) {
        destination = const LanguageSelectionScreen();
      } else if (stats == null) {
        destination = const OnboardingScreen();
      } else {
        if (isFirstLaunch) {
          await prefs.setFirstLaunchComplete();
        }
        destination = const MainNavigationScreen();
      }

      if (!mounted) return;

      final bool showNewYearIntro =
          NewYear2027Service.isNewYearWindow() && !(await NewYear2027Service.hasSeenIntro());
      if (!mounted) return;

      if (showNewYearIntro) {
        _navigateToScreen(
          NewYear2027IntroScreen(
            onComplete: (BuildContext introContext) {
              Navigator.of(introContext).pushReplacement(
                MaterialPageRoute<void>(builder: (_) => destination),
              );
            },
          ),
        );
      } else {
        _navigateToScreen(destination);
      }
    } catch (e) {
      debugPrint("Splash Init Error: $e");
      await minimumDelay;
      if (mounted) {
        _navigateToScreen(const LanguageSelectionScreen());
      }
    }
  }

  void _navigateToScreen(Widget targetScreen) {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 450),
        reverseTransitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (context, animation, secondaryAnimation) => targetScreen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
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

    final QuitStats? stats = ref.watch(quitStatsProvider).value;
    final DateTime? savedQuitDate = ref.read(preferencesServiceProvider).savedQuitDate;
    final Color accentColor = stats != null
        ? SmokeFreeColorEngine.getColorForDuration(stats.duration)
        : SmokeFreeColorEngine.getColorFromQuitDate(savedQuitDate);

    final AppLocalizations? l10n = AppLocalizations.of(context);
    final String langCode = ref.watch(localeProvider).languageCode;
    final String sloganMain = (l10n?.appSlogan ?? "DUMANI BIRAK").replaceAll(',', '').replaceAll('.', '');
    final String sloganSub = (l10n?.appSloganSub ?? "ÖZGÜRCE NEFES AL").replaceAll(',', '').replaceAll('.', '');
    final String brandName = DynamicTranslations.get(langCode, 'app_name');

    return Scaffold(
      body: Stack(
        children: [
          // Arka Plan
          Container(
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
          ),
          
          // Uçuşan Parçacıklar (Oksijen/Temiz Hava)
          AnimatedBuilder(
            animation: _continuousController,
            builder: (context, child) {
              return CustomPaint(
                painter: _ParticlePainter(_particles, _continuousController.value, accentColor),
                size: Size.infinite,
              );
            },
          ),

          // İçerik
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // İkon Girişi
                AnimatedBuilder(
                  animation: Listenable.merge([_iconScale, _continuousController]),
                  builder: (BuildContext context, Widget? child) {
                    final double scale = _iconScale.value;
                    final double contValue = _continuousController.value;
                    final double p = (math.sin(contValue * math.pi * 2) + 1) / 2; // 0..1 Pulse
                    
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 130 + (p * 15),
                        height: 130 + (p * 15),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accentColor.withValues(alpha: 0.08 + (p * 0.05)),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: accentColor.withValues(alpha: 0.20 + (p * 0.15)),
                              blurRadius: 40 + (p * 20),
                              spreadRadius: 2 + (p * 8),
                            ),
                          ],
                        ),
                        child: Center(
                          child: ShaderMask(
                            shaderCallback: (Rect bounds) {
                              // Sıvı dolar gibi alttan üste akan parlak bir efekt (Liquid Sweep)
                              return LinearGradient(
                                begin: Alignment.bottomLeft,
                                end: Alignment.topRight,
                                colors: [
                                  accentColor,
                                  Colors.white,
                                  accentColor,
                                ],
                                stops: [
                                  contValue - 0.2,
                                  contValue,
                                  contValue + 0.2,
                                ],
                              ).createShader(bounds);
                            },
                            child: const Icon(
                              Icons.air_rounded,
                              size: 78,
                              color: Colors.white, // Gradienti alabilmesi için beyaz olmalı
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 48),

                // Başlık Girişi ve Shimmer
                FadeTransition(
                  opacity: _titleOpacity,
                  child: SlideTransition(
                    position: _titleSlide,
                    child: AnimatedBuilder(
                      animation: _continuousController,
                      builder: (context, child) {
                        return ShaderMask(
                          shaderCallback: (bounds) {
                            final val = _continuousController.value;
                            return LinearGradient(
                              begin: Alignment(-2.0 + (val * 4.0), -0.5),
                              end: Alignment(-1.0 + (val * 4.0), 0.5),
                              colors: [
                                Colors.white,
                                Colors.white,
                                accentColor.withValues(alpha: 0.5),
                                Colors.white,
                                Colors.white,
                              ],
                              stops: const [0.0, 0.4, 0.5, 0.6, 1.0],
                            ).createShader(bounds);
                          },
                          child: Text(
                            brandName,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 42,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1.0,
                              color: Colors.white,
                              shadows: <Shadow>[
                                Shadow(
                                  color: accentColor.withValues(alpha: 0.4),
                                  offset: const Offset(0, 4),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Slogan Girişi
                ScaleTransition(
                  scale: _sloganScale,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          sloganMain.toUpperCase(),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 4.0,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          sloganSub.toUpperCase(),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.0,
                            color: accentColor,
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
}

class _Particle {
  double x, y, speed, size, opacity;
  _Particle(math.Random rnd) 
    : x = rnd.nextDouble(), 
      y = rnd.nextDouble(), 
      speed = 0.05 + rnd.nextDouble() * 0.1, 
      size = 2 + rnd.nextDouble() * 4, 
      opacity = 0.1 + rnd.nextDouble() * 0.4;
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double time;
  final Color color;

  _ParticlePainter(this.particles, this.time, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);
    for (var p in particles) {
      double currentY = (p.y - (time * p.speed * 10)) % 1.0;
      if (currentY < 0) currentY += 1.0;
      double currentX = p.x + math.sin(time * math.pi * 4 + p.y * 10) * 0.02;
      
      paint.color = color.withValues(alpha: p.opacity * math.sin(currentY * math.pi));
      canvas.drawCircle(Offset(currentX * size.width, currentY * size.height), p.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => true;
}
