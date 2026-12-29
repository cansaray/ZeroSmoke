import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/constants.dart';
import 'package:zero_smoke/features/dashboard/domain/models/user_stats.dart';
import '../../../../core/localization/dynamic_translations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/database/isar_service.dart';
import '../../../../core/services/new_year_2027_service.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/theme/new_year_theme_provider.dart';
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
  late final Animation<double> _iconOpacity;
  late final Animation<double> _titleOpacity;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _sloganOpacity;
  late final Animation<Offset> _sloganSlide;

  final List<_Particle> _particles = <_Particle>[];
  final math.Random _rnd = math.Random();

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );

    _iconScale = Tween<double>(begin: 0.78, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
      ),
    );

    _iconOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.40, curve: Curves.easeOut),
      ),
    );

    _titleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.25, 0.72, curve: Curves.easeOut),
      ),
    );

    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.24),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.25, 0.75, curve: Curves.easeOutCubic),
      ),
    );

    _sloganOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.48, 0.95, curve: Curves.easeOut),
      ),
    );

    _sloganSlide = Tween<Offset>(
      begin: const Offset(0, 0.22),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.48, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _continuousController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();

    for (int i = 0; i < 22; i++) {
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
    final Future<void> minimumDelay = Future<void>.delayed(const Duration(milliseconds: 2500));

    try {
      final PreferencesService prefs = ref.read(preferencesServiceProvider);
      final IsarService isarService = ref.read(isarServiceProvider);

      bool isLanguageSelected = prefs.isLanguageSelected;
      if (GiftEditionConfig.isGiftEdition) {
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
        pageBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
            targetScreen,
        transitionsBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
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
    ref.watch(newYearThemeModeProvider);
    final bool isNewYear = NewYear2027Service.isNewYearWindow();

    final DayCycleTheme theme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.ofTime(dateTime: DateTime.now());

    final QuitStats? stats = ref.watch(quitStatsProvider).value;
    final DateTime? savedQuitDate = ref.read(preferencesServiceProvider).savedQuitDate;
    final Color baseAccent = stats != null
        ? SmokeFreeColorEngine.getColorForDuration(stats.duration)
        : SmokeFreeColorEngine.getColorFromQuitDate(savedQuitDate);
    final Color accentColor = isNewYear ? NewYear2027Service.champagneGold : baseAccent;

    final String langCode = ref.watch(localeProvider).languageCode;
    final String brandName = DynamicTranslations.get(langCode, 'app_name');
    final bool hasPlus = brandName.endsWith('+');
    final String brandRoot = hasPlus ? brandName.substring(0, brandName.length - 1) : brandName;

    // Luxury Editorial Slogan Copy:
    // Automatically festive during New Year window (31 Dec 08:00 - 2 Jan 00:00 or manual toggle),
    // and smoothly returns to refined normal editorial slogan afterwards.
    final String editorialTitle = isNewYear
        ? 'Yeni Yıl, Tertemiz Bir Nefes'
        : (langCode == 'tr' ? 'Özgürce Nefes Al' : 'Breathe Freely');
    final String editorialSubtitle = isNewYear
        ? 'Dumanı geride bırak · 2027\'ye özgür başla'
        : (langCode == 'tr'
            ? 'Her yeni gün, daha sağlıklı bir yaşam'
            : 'Every new day, a healthier life');

    return Scaffold(
      body: Stack(
        children: <Widget>[
          // Background Atmosphere
          Container(
            decoration: BoxDecoration(
              gradient: isNewYear
                  ? const RadialGradient(
                      center: Alignment(0.0, -0.30),
                      radius: 1.15,
                      colors: <Color>[
                        Color(0xFF152342),
                        Color(0xFF0A1020),
                        Color(0xFF05070E),
                      ],
                    )
                  : RadialGradient(
                      center: const Alignment(0.0, -0.25),
                      radius: 1.2,
                      colors: <Color>[
                        Color.lerp(theme.topSkyColor, accentColor, 0.10) ?? const Color(0xFF111827),
                        theme.horizonColor,
                        const Color(0xFF07090F),
                      ],
                    ),
            ),
          ),

          // Ambient Particles (Falling Crystal Snow in New Year mode / Rising Clean Air in Normal mode)
          AnimatedBuilder(
            animation: _continuousController,
            builder: (BuildContext context, Widget? child) {
              return CustomPaint(
                painter: _SplashAtmospherePainter(
                  particles: _particles,
                  time: _continuousController.value,
                  color: accentColor,
                  isNewYear: isNewYear,
                ),
                size: Size.infinite,
              );
            },
          ),

          // Main Centered Editorial Composition
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // 1. Luminous Orbital Glass Emblem
                    FadeTransition(
                      opacity: _iconOpacity,
                      child: ScaleTransition(
                        scale: _iconScale,
                        child: AnimatedBuilder(
                          animation: _continuousController,
                          builder: (BuildContext context, Widget? child) {
                            final double t = _continuousController.value;
                            final double pulse = (math.sin(t * math.pi * 2) + 1) / 2;

                            return SizedBox(
                              width: 156,
                              height: 156,
                              child: Stack(
                                alignment: Alignment.center,
                                children: <Widget>[
                                  // Rotating delicate orbital halo
                                  CustomPaint(
                                    size: const Size(156, 156),
                                    painter: _SplashOrbitRingPainter(
                                      progress: t,
                                      accentColor: accentColor,
                                      isNewYear: isNewYear,
                                    ),
                                  ),
                                  // Frosted Glass Medallion
                                  Container(
                                    width: 112 + (pulse * 4),
                                    height: 112 + (pulse * 4),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        center: const Alignment(-0.25, -0.30),
                                        radius: 0.95,
                                        colors: <Color>[
                                          accentColor.withValues(alpha: 0.24 + (pulse * 0.06)),
                                          accentColor.withValues(alpha: 0.06),
                                          const Color(0xFF0A0F1A).withValues(alpha: 0.85),
                                        ],
                                      ),
                                      border: Border.all(
                                        color: accentColor.withValues(alpha: 0.42),
                                        width: 1.2,
                                      ),
                                      boxShadow: <BoxShadow>[
                                        BoxShadow(
                                          color: accentColor.withValues(alpha: 0.22 + (pulse * 0.12)),
                                          blurRadius: 34 + (pulse * 12),
                                          spreadRadius: 1,
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: ShaderMask(
                                        blendMode: BlendMode.srcIn,
                                        shaderCallback: (Rect bounds) => LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: isNewYear
                                              ? const <Color>[
                                                  Color(0xFFFFFFFF),
                                                  Color(0xFFEAF6FF),
                                                  Color(0xFFF5C563),
                                                ]
                                              : <Color>[
                                                  Colors.white,
                                                  Color.lerp(Colors.white, accentColor, 0.55)!,
                                                ],
                                        ).createShader(bounds),
                                        child: const Icon(
                                          Icons.air_rounded,
                                          size: 58,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),

                    // 2. Refined Brand Wordmark (Clean white + luminous '+' accent — zero harsh dark stripe)
                    FadeTransition(
                      opacity: _titleOpacity,
                      child: SlideTransition(
                        position: _titleSlide,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: <Widget>[
                            Text(
                              brandRoot,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 42,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1.2,
                                color: Colors.white,
                                shadows: <Shadow>[
                                  Shadow(
                                    color: accentColor.withValues(alpha: 0.28),
                                    blurRadius: 20,
                                  ),
                                ],
                              ),
                            ),
                            if (hasPlus)
                              ShaderMask(
                                blendMode: BlendMode.srcIn,
                                shaderCallback: (Rect bounds) => LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: isNewYear
                                      ? const <Color>[
                                          Color(0xFFFFF7DC),
                                          Color(0xFFF5C563),
                                        ]
                                      : <Color>[
                                          Colors.white,
                                          accentColor,
                                        ],
                                ).createShader(bounds),
                                child: Text(
                                  '+',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 44,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // 3. Luxury Editorial Slogan Lockup
                    FadeTransition(
                      opacity: _sloganOpacity,
                      child: SlideTransition(
                        position: _sloganSlide,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            // Hairline Ornamental Divider
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Expanded(
                                  child: Container(
                                    height: 1,
                                    margin: const EdgeInsets.only(left: 24, right: 12),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: <Color>[
                                          Colors.transparent,
                                          accentColor.withValues(alpha: 0.55),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                if (isNewYear)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3.5),
                                    decoration: BoxDecoration(
                                      color: NewYear2027Service.champagneGold.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: NewYear2027Service.champagneGold.withValues(alpha: 0.45),
                                        width: 0.9,
                                      ),
                                    ),
                                    child: Text(
                                      '✦ 2027 ✦',
                                      style: GoogleFonts.rajdhani(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 2.2,
                                        color: const Color(0xFFFFE59E),
                                        height: 1.1,
                                      ),
                                    ),
                                  )
                                else
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: accentColor,
                                      boxShadow: <BoxShadow>[
                                        BoxShadow(
                                          color: accentColor.withValues(alpha: 0.75),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                  ),
                                Expanded(
                                  child: Container(
                                    height: 1,
                                    margin: const EdgeInsets.only(left: 12, right: 24),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: <Color>[
                                          accentColor.withValues(alpha: 0.55),
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Primary Editorial Slogan Line
                            ShaderMask(
                              blendMode: BlendMode.srcIn,
                              shaderCallback: (Rect bounds) => LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: isNewYear
                                    ? const <Color>[
                                        Color(0xFFFFFFFF),
                                        Color(0xFFFFE9B2),
                                        Color(0xFFF5C563),
                                      ]
                                    : <Color>[
                                        Colors.white,
                                        Color.lerp(Colors.white, accentColor, 0.28)!,
                                      ],
                              ).createShader(bounds),
                              child: Text(
                                editorialTitle,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                  color: Colors.white,
                                  height: 1.25,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Refined Supporting Line
                            Text(
                              editorialSubtitle,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.45,
                                color: isNewYear
                                    ? const Color(0xFFEAF6FF).withValues(alpha: 0.68)
                                    : Colors.white.withValues(alpha: 0.58),
                                height: 1.4,
                              ),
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
        ],
      ),
    );
  }
}

class _SplashOrbitRingPainter extends CustomPainter {
  final double progress;
  final Color accentColor;
  final bool isNewYear;

  const _SplashOrbitRingPainter({
    required this.progress,
    required this.accentColor,
    required this.isNewYear,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2 - 4;

    // Subtle outer hairline circle
    final Paint baseRing = Paint()
      ..color = accentColor.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, radius, baseRing);

    // Smooth rotating luminous comet arc
    final double startAngle = progress * math.pi * 2 - math.pi / 2;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    final Paint arcPaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 2,
        colors: <Color>[
          Colors.transparent,
          accentColor.withValues(alpha: 0.15),
          isNewYear ? const Color(0xFFFFE59E) : accentColor,
        ],
        stops: const <double>[0.0, 0.72, 1.0],
        transform: GradientRotation(startAngle),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, math.pi * 1.15, false, arcPaint);

    // Leading star dot on the orbital ring
    final double headAngle = startAngle + math.pi * 1.15;
    final Offset headPos = Offset(
      center.dx + radius * math.cos(headAngle),
      center.dy + radius * math.sin(headAngle),
    );
    canvas.drawCircle(
      headPos,
      2.6,
      Paint()..color = isNewYear ? const Color(0xFFFFF4D1) : Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _SplashOrbitRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.isNewYear != isNewYear;
}

class _Particle {
  final double x;
  final double y;
  final double speed;
  final double size;
  final double opacity;
  final bool isCrystal;

  _Particle(math.Random rnd)
      : x = rnd.nextDouble(),
        y = rnd.nextDouble(),
        speed = 0.04 + rnd.nextDouble() * 0.08,
        size = 1.6 + rnd.nextDouble() * 3.0,
        opacity = 0.14 + rnd.nextDouble() * 0.36,
        isCrystal = rnd.nextBool();
}

class _SplashAtmospherePainter extends CustomPainter {
  final List<_Particle> particles;
  final double time;
  final Color color;
  final bool isNewYear;

  const _SplashAtmospherePainter({
    required this.particles,
    required this.time,
    required this.color,
    required this.isNewYear,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint dotPaint = Paint();
    final Paint crystalPaint = Paint()
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round;

    for (final _Particle p in particles) {
      // Snow drifts gently downwards in New Year mode; clean air rises upwards in Normal mode
      double currentY = isNewYear
          ? (p.y + (time * p.speed * 4.5)) % 1.0
          : (p.y - (time * p.speed * 4.5)) % 1.0;
      if (currentY < 0) currentY += 1.0;

      final double currentX =
          p.x + math.sin(time * math.pi * 2 + p.y * 12) * 0.018;
      final double fade = math.sin(currentY * math.pi).clamp(0.0, 1.0);
      final double alpha = p.opacity * fade;
      final Offset pos = Offset(currentX * size.width, currentY * size.height);

      if (isNewYear && p.isCrystal) {
        crystalPaint.color = const Color(0xFFEAF6FF).withValues(alpha: alpha * 0.95);
        final double r = p.size * 1.15;
        for (int arm = 0; arm < 3; arm++) {
          final double angle = (arm * math.pi) / 3 + time * 0.8;
          final Offset d = Offset(math.cos(angle) * r, math.sin(angle) * r);
          canvas.drawLine(pos - d, pos + d, crystalPaint);
        }
      } else {
        dotPaint.color = (isNewYear ? const Color(0xFFFFE59E) : color)
            .withValues(alpha: alpha);
        canvas.drawCircle(pos, p.size * 0.75, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SplashAtmospherePainter oldDelegate) => true;
}
