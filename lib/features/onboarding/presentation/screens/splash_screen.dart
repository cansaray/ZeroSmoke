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

  /// Returns time-based slogan based on hour of day:
  /// - Morning (06:00-12:00): "Temiz Bir Nefes, Canlı Renkler."
  /// - Afternoon (12:00-18:00): "Dumanı Dağıt, Renkleri Yaşa."
  /// - Evening/Night (18:00-06:00): "Griyi Arkada Bırak, Kendi Renkleri Bul."
  static String getDynamicSlogan([DateTime? dateTime]) {
    final int hour = (dateTime ?? DateTime.now()).hour;
    if (hour >= 6 && hour < 12) {
      return "Temiz Bir Nefes, Canlı Renkler.";
    } else if (hour >= 12 && hour < 18) {
      return "Dumanı Dağıt, Renkleri Yaşa.";
    } else {
      return "Griyi Arkada Bırak, Kendi Renkleri Bul.";
    }
  }

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  late final String _sloganText;
  late final List<Color> _targetGradientColors;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    _sloganText = SplashScreen.getDynamicSlogan(now);
    _targetGradientColors = _getGradientColorsForHour(now.hour);
    _initialize();
  }

  List<Color> _getGradientColorsForHour(int hour) {
    if (hour >= 6 && hour < 12) {
      // Morning: Energetic Slate & Deep Teal Gradient
      return const <Color>[
        Color(0xFF08121D),
        Color(0xFF0F2636),
        Color(0xFF173842),
      ];
    } else if (hour >= 12 && hour < 18) {
      // Afternoon: Vibrant Emerald & Deep Cyan Gradient
      return const <Color>[
        Color(0xFF07141C),
        Color(0xFF0C2C38),
        Color(0xFF11423D),
      ];
    } else {
      // Evening / Night: Deep Midnight & Purple Slate Gradient
      return const <Color>[
        Color(0xFF050811),
        Color(0xFF0D1728),
        Color(0xFF161528),
      ];
    }
  }

  Future<void> _initialize() async {
    // Shader Warm-up: Ağır grafikleri önbelleğe al
    _warmUpShaders();

    await Future.delayed(const Duration(milliseconds: 2200));

    try {
      final PreferencesService prefs = ref.read(preferencesServiceProvider);
      final bool isLanguageSelected = prefs.isLanguageSelected;

      if (!mounted) return;

      if (!isLanguageSelected) {
        // Language is now auto-detected, mark as selected and proceed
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
    // Heavy CustomPainter'ları GPU'ya önceden tanıt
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
        duration: const Duration(milliseconds: 2000),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double value, Widget? child) {
          final double scale = 0.85 + (value * 0.15);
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
          children: <Widget>[
            ShaderMask(
              shaderCallback: (Rect bounds) => const LinearGradient(
                colors: <Color>[
                  Colors.white,
                  Color(0xFFB5C92B),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ).createShader(bounds),
              child: const Icon(
                Icons.air_rounded,
                size: 104,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 36),
            Text(
              "ZeroSmoke",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 36,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.5,
                color: Colors.white,
                shadows: <Shadow>[
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    offset: const Offset(0, 2),
                    blurRadius: 10,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                _sloganText,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                  height: 1.3,
                  color: const Color(0xFFB5C92B),
                  shadows: <Shadow>[
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      offset: const Offset(0, 1),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
