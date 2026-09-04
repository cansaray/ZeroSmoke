import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/features/dashboard/domain/models/user_stats.dart';
import '../../../../core/database/isar_service.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../dashboard/presentation/screens/main_navigation_screen.dart';
import '../../../dashboard/presentation/widgets/modern_bottom_bar.dart';
import 'onboarding_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  static String getDynamicSlogan([DateTime? dateTime]) {
    final int hour = (dateTime ?? DateTime.now()).hour;
    if (hour >= 6 && hour < 12) {
      return "Temiz Bir Nefes, Canlı Renkler.";
    } else if (hour >= 12 && hour < 18) {
      return "Dumanı Dağıt, Renkleri Yaşa.";
    } else {
      return "Dumanı geride bırak ,kendi renklerini bul !!! ";
    }
  }

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with TickerProviderStateMixin {
  late final String _sloganText;
  late final List<Color> _targetGradientColors;
  late final AnimationController _prismController;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    _sloganText = SplashScreen.getDynamicSlogan(now);
    _targetGradientColors = _getGradientColorsForHour(now.hour);

    _prismController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _initialize();
  }

  @override
  void dispose() {
    _prismController.dispose();
    super.dispose();
  }

  List<Color> _getGradientColorsForHour(int hour) {
    if (hour >= 6 && hour < 12) {
      return const <Color>[
        Color(0xFF08121D),
        Color(0xFF0F2636),
        Color(0xFF173842),
      ];
    } else if (hour >= 12 && hour < 18) {
      return const <Color>[
        Color(0xFF07141C),
        Color(0xFF0C2C38),
        Color(0xFF11423D),
      ];
    } else {
      return const <Color>[
        Color(0xFF050811),
        Color(0xFF0D1728),
        Color(0xFF161528),
      ];
    }
  }

  Future<void> _initialize() async {
    _warmUpShaders();

    await Future.delayed(const Duration(milliseconds: 2500));

    try {
      final PreferencesService prefs = ref.read(preferencesServiceProvider);
      final bool isLanguageSelected = prefs.isLanguageSelected;

      if (!mounted) return;

      if (!isLanguageSelected) {
        await prefs.setLanguageSelected();
        if (!mounted) return;
        unawaited(_proceedAfterLanguage());
      } else {
        unawaited(_proceedAfterLanguage());
      }
    } catch (e) {
      debugPrint("Splash Init Error: $e");
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        );
      }
    }
  }

  void _warmUpShaders() {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final ui.Canvas canvas = ui.Canvas(recorder);
    final GlassmorphismPainter painter = GlassmorphismPainter(
      primaryColor: Colors.amber,
      hasNotch: true,
    );
    painter.paint(canvas, const ui.Size(400, 80));
    recorder.endRecording();
  }

  Future<void> _proceedAfterLanguage() async {
    final IsarService isarService = ref.read(isarServiceProvider);
    final PreferencesService prefs = ref.read(preferencesServiceProvider);
    final UserStats? stats = await isarService.getUserStats();
    final bool isFirstLaunch = prefs.isFirstLaunch;

    if (!mounted) return;

    if (stats == null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    } else {
      if (isFirstLaunch) {
        await prefs.setFirstLaunchComplete();
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color baseDark = Color(0xFF050810);

    return Scaffold(
      backgroundColor: baseDark,
      body: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 1800),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double value, Widget? child) {
          final double scale = 0.88 + (value * 0.12);
          final double opacity = value.clamp(0.0, 1.0);
          final List<Color> currentGradient = _targetGradientColors
              .map((Color c) => Color.lerp(baseDark, c, value)!)
              .toList();

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: currentGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: RepaintBoundary(
                child: Opacity(
                  opacity: opacity,
                  child: Transform.scale(
                    scale: scale,
                    child: child,
                  ),
                ),
              ),
            ),
          );
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // 2. İkon ve Kinetik Gökkuşağı Cam Efekti
            AnimatedBuilder(
              animation: _prismController,
              builder: (BuildContext context, Widget? child) {
                final double v = _prismController.value;
                return ShaderMask(
                  shaderCallback: (Rect bounds) => LinearGradient(
                    colors: const <Color>[
                      Colors.white,
                      Color(0xFFFFD700),
                      Color(0xFF00E5FF),
                      Color(0xFF69F0AE),
                      Colors.white,
                    ],
                    stops: const <double>[0.0, 0.25, 0.5, 0.75, 1.0],
                    begin: Alignment(-2.0 + (v * 4.0), -1.0),
                    end: Alignment(-1.0 + (v * 4.0), 1.0),
                  ).createShader(bounds),
                  child: child,
                );
              },
              child: const Icon(
                Icons.air_rounded,
                size: 104,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 36),
            // 1. Kinetik Gökkuşağı Efektli Uygulama Başlığı ("ZeroSmoke")
            AnimatedBuilder(
              animation: _prismController,
              builder: (BuildContext context, Widget? child) {
                final double v = _prismController.value;
                return ShaderMask(
                  shaderCallback: (Rect bounds) => LinearGradient(
                    colors: const <Color>[
                      Colors.white,
                      Color(0xFFFFD700),
                      Color(0xFF00E5FF),
                      Color(0xFF69F0AE),
                      Colors.white,
                    ],
                    stops: const <double>[0.0, 0.25, 0.5, 0.75, 1.0],
                    begin: Alignment(-2.0 + (v * 4.0), -1.0),
                    end: Alignment(-1.0 + (v * 4.0), 1.0),
                  ).createShader(bounds),
                  child: child,
                );
              },
              child: Text(
                "ZeroSmoke",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.5,
                  color: Colors.white,
                  shadows: <Shadow>[
                    Shadow(
                      color: Colors.black.withOpacity(0.7),
                      offset: const Offset(0, 4),
                      blurRadius: 12,
                    ),
                    Shadow(
                      color: Colors.white.withOpacity(0.4),
                      offset: const Offset(0, -1),
                      blurRadius: 2,
                    ),
                    Shadow(
                      color: Colors.cyanAccent.withOpacity(0.3),
                      offset: const Offset(0, 3),
                      blurRadius: 16,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Slogan (Sürekli görünür, kinetik gökkuşağı shader efektli, daktilo animasyonusuz)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: AnimatedBuilder(
                animation: _prismController,
                builder: (BuildContext context, Widget? child) {
                  final double pVal = _prismController.value;

                  return ShaderMask(
                    shaderCallback: (Rect bounds) => LinearGradient(
                      colors: const <Color>[
                        Color(0xFFB5C92B),
                        Color(0xFF69F0AE),
                        Color(0xFF00E5FF),
                        Color(0xFFFFD700),
                        Color(0xFFB5C92B),
                      ],
                      stops: const <double>[0.0, 0.25, 0.5, 0.75, 1.0],
                      begin: Alignment(-2.0 + (pVal * 4.0), -1.0),
                      end: Alignment(-1.0 + (pVal * 4.0), 1.0),
                    ).createShader(bounds),
                    child: Text(
                      _sloganText,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        height: 1.3,
                        color: Colors.white,
                        shadows: <Shadow>[
                          Shadow(
                            color: Colors.black.withOpacity(0.6),
                            offset: const Offset(0, 2),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
