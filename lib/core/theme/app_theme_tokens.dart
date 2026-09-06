import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Lightweight CustomPainter drawing gradient borders with zero ShaderMask/GPU cache overhead
class GradientBorderPainter extends CustomPainter {
  final LinearGradient gradient;
  final double strokeWidth;
  final double borderRadius;

  final Paint _paint = Paint();

  GradientBorderPainter({
    required this.gradient,
    this.strokeWidth = 1.0,
    this.borderRadius = 16.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final RRect rrect = RRect.fromRectAndRadius(
      rect.deflate(strokeWidth / 2),
      Radius.circular(borderRadius),
    );

    _paint
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawRRect(rrect, _paint);
  }

  @override
  bool shouldRepaint(covariant GradientBorderPainter oldDelegate) {
    return oldDelegate.gradient != gradient ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.borderRadius != borderRadius;
  }
}

/// Centralized, immutable Design System and Theme Tokens for ZeroSmoke
abstract class AppThemeTokens {
  // Brand Palette Colors
  static const Color obsidian = Color(0xFF0D0F12);
  static const Color darkSlate = Color(0xFF12161F);
  static const Color metallicGold = Color(0xFFD4AF37);
  static const Color goldBright = Color(0xFFF5D77F);
  static const Color goldDark = Color(0xFFAA771C);
  static const Color emerald = Color(0xFF69F0AE);
  static const Color neonCyan = Color(0xFF00E5FF);
  static const Color cardSurface = Color(0xFF12161F);
  static const Color cardSurfaceSubtle = Color(0x1A12161F);

  // Glassmorphic Alpha Values & Borders
  static const double blurSigma = 12.0;
  static const double borderWidthThin = 0.8;
  static const double borderWidthMedium = 1.2;
  static const double borderWidthThick = 2.0;

  static final Color borderSubtleWhite = Colors.white.withValues(alpha: 0.12);
  static final Color borderGoldSubtle = metallicGold.withValues(alpha: 0.20);
  static final Color borderGoldHighlight = metallicGold.withValues(alpha: 0.40);
  static final Color goldFillSubtle = metallicGold.withValues(alpha: 0.12);

  // Reusable 135-degree Linear Gradients
  static const LinearGradient obsidianSurfaceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[
      Color(0xFF12161F),
      Color(0xFF0D0F12),
    ],
  );

  static const LinearGradient goldFoilBorderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[
      metallicGold,
      goldBright,
    ],
  );

  static final LinearGradient goldGlowGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[
      metallicGold,
      metallicGold.withValues(alpha: 0.3),
    ],
  );

  // Reusable Standard Text Styles
  static TextStyle headerTitle({Color color = Colors.white}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w900,
        color: color,
        letterSpacing: 1.2,
      );

  static TextStyle cardTitle({Color color = Colors.white}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: color,
        letterSpacing: 0.5,
      );

  static TextStyle bodyText({Color color = Colors.white70}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: color,
        height: 1.45,
      );

  static TextStyle monospaceMetric({Color color = metallicGold, double fontSize = 24}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        color: color,
      );
}
