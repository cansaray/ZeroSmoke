import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/features/dashboard/domain/models/user_stats.dart';
import '../../../../core/database/isar_service.dart';
import 'onboarding_screen.dart';
import '../../../dashboard/presentation/screens/main_navigation_screen.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../dashboard/presentation/widgets/modern_bottom_bar.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    // Shader Warm-up: Ağır grafikleri önbelleğe al
    _warmUpShaders();
    
    await Future.delayed(const Duration(seconds: 2)); // Logo animation duration
    
    try {
      // final isarService = ref.read(isarServiceProvider);
      final PreferencesService prefs = ref.read(preferencesServiceProvider);
      
      // final stats = await isarService.getUserStats();
      // final isFirstLaunch = prefs.isFirstLaunch;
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
        if (context.mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const OnboardingScreen()),
          );
        }
      }
    }
  }

  void _warmUpShaders() {
    // Heavy CustomPainter'ları GPU'ya önceden tanıt
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final painter = GlassmorphismPainter(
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
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(seconds: 2),
              builder: (BuildContext context, double value, Widget? child) {
                return Opacity(
                  opacity: value,
                  child: Transform.scale(
                    scale: 0.8 + (value * 0.2),
                    child: ShaderMask(
                      shaderCallback: (Rect bounds) => LinearGradient(
                        colors: <Color>[Colors.white, const Color(0xFFB5C92B).withValues(alpha: value)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ).createShader(bounds),
                      child: Text(
                        ":(:",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 100, // Increased from 80
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 4,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 48),
            Text(
              "ZeroSmoke",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Karar Senin...",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                fontStyle: FontStyle.italic,
                letterSpacing: 1.5,
                color: const Color(0xFFB5C92B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
