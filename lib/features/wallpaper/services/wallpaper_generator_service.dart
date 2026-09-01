import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';

/// Service responsible for procedurally generating high-resolution wallpapers.
/// Supports multiple templates, adaptive layouts, and dynamic effects.
class WallpaperGeneratorService {
  static const double width = 1080;
  static const double height = 2400;

  /// Generates a PNG wallpaper based on the quote and current theme.
  /// This operation runs on the Root Isolate as required by dart:ui.
  Future<Uint8List> generateWallpaperBytes({
    required String quote,
    required AppThemeModel theme,
    required int templateIndex,
  }) async {
    // UI drawing operations (Canvas, TextPainter, PictureRecorder) MUST run on the main thread.
    // We use await with the async rendering methods to keep the app responsive.
    return await _renderWallpaper(quote: quote, theme: theme, templateIndex: templateIndex);
  }

  /// Core rendering logic running on the Root Isolate.
  static Future<Uint8List> _renderWallpaper({
    required String quote,
    required AppThemeModel theme,
    required int templateIndex,
  }) async {
    final math.Random random = math.Random();
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final ui.Canvas canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, width, height));

    // 2. Procedural Background Layer
    _drawProceduralBackground(canvas, theme, templateIndex, random);

    // 3. Template-Specific Graphical Elements
    _drawTemplateGraphics(canvas, theme, templateIndex, random);

    // 4. Adaptive Typography & Layout
    _drawAdaptiveQuote(canvas, quote, theme, templateIndex);

    // 5. Final Master Effects (Vignette, Noise, etc.)
    _drawMasterEffects(canvas, random);

    final ui.Picture picture = recorder.endRecording();
    
    // Convert the recording to an image object.
    final ui.Image image = await picture.toImage(width.toInt(), height.toInt());
    
    // Explicitly dispose of the Picture as it is no longer needed after image conversion.
    picture.dispose();

    try {
      // Encode the image to PNG format.
      final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw Exception("Failed to encode image to PNG");
      
      return byteData.buffer.asUint8List();
    } finally {
      // CRITICAL: Explicitly dispose of the ui.Image to free native memory immediately.
      // In a pipeline generating high-res wallpapers (1080x2400), this prevents memory spikes.
      image.dispose();
    }
  }

  static void _drawProceduralBackground(
    Canvas canvas, 
    AppThemeModel theme, 
    int templateIndex,
    math.Random random,
  ) {
    const ui.Rect rect = Rect.fromLTWH(0, 0, width, height);
    
    // Dynamic palette derivation
    final ui.Color baseColor = theme.backgroundColor;
    final ui.Color accentColor = theme.accentColor;
    final ui.Color primaryColor = theme.primaryColor;

    // Procedural Gradient
    final double angle = random.nextDouble() * math.pi * 2;
    final List<double> stops = <double>[0.0, 0.4 + random.nextDouble() * 0.2, 1.0];
    
    final List<Color> colors;
    if (templateIndex == 3) { // Fire/Orange Aggressive
      colors = <ui.Color>[
        const Color(0xFFFF4D00),
        const Color(0xFFFF9E00),
        baseColor,
      ];
    } else {
      colors = <ui.Color>[
        baseColor,
        Color.lerp(baseColor, accentColor, 0.15 + random.nextDouble() * 0.1)!,
        Color.lerp(baseColor, primaryColor, 0.1)!,
      ];
    }

    final ui.Paint paint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(width / 2 + math.cos(angle) * width, height / 2 + math.sin(angle) * height),
        Offset(width / 2 - math.cos(angle) * width, height / 2 - math.sin(angle) * height),
        colors,
        stops,
      );
    
    canvas.drawRect(rect, paint);

    // Light Streaks & Lens Flares
    for (int i = 0; i < 4; i++) {
      final ui.Paint streakPaint = Paint()
        ..color = accentColor.withValues(alpha: 0.05 + random.nextDouble() * 0.1)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 40 + random.nextDouble() * 60)
        ..blendMode = random.nextBool() ? ui.BlendMode.screen : ui.BlendMode.plus;

      final ui.Offset start = Offset(random.nextDouble() * width, random.nextDouble() * height);
      final ui.Offset end = Offset(random.nextDouble() * width, random.nextDouble() * height);
      
      canvas.drawLine(start, end, streakPaint..strokeWidth = 200 + random.nextDouble() * 300);
    }
  }

  static void _drawTemplateGraphics(
    Canvas canvas, 
    AppThemeModel theme, 
    int templateIndex,
    math.Random random,
  ) {
    switch (templateIndex) {
      case 0: // Cyberpunk/Neon Frame
        _drawCyberpunkElements(canvas, theme);
        break;
      case 1: // Monolithic Center
        _drawMonolithicElements(canvas, theme);
        break;
      case 2: // Minimal Industrial
        _drawIndustrialElements(canvas, theme);
        break;
      case 3: // Aggressive Gradient Shapes
        _drawAggressiveElements(canvas, theme, random);
        break;
    }
  }

  static void _drawCyberpunkElements(Canvas canvas, AppThemeModel theme) {
    const double margin = 80.0;
    const ui.Rect rect = Rect.fromLTWH(margin, margin, width - margin * 2, height - margin * 2);
    
    final ui.Paint framePaint = Paint()
      ..color = theme.accentColor.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 8);
    
    canvas.drawRect(rect, framePaint);

    // Tech corners
    final ui.Paint cornerPaint = Paint()
      ..color = theme.primaryColor
      ..strokeWidth = 12.0
      ..style = PaintingStyle.stroke;

    const double cornerLen = 120.0;
    // Top Left
    canvas.drawPath(Path()
      ..moveTo(margin, margin + cornerLen)
      ..lineTo(margin, margin)
      ..lineTo(margin + cornerLen, margin), cornerPaint);
    
    // Bottom Right
    canvas.drawPath(Path()
      ..moveTo(width - margin - cornerLen, height - margin)
      ..lineTo(width - margin, height - margin)
      ..lineTo(width - margin, height - margin - cornerLen), cornerPaint);
  }

  static void _drawMonolithicElements(Canvas canvas, AppThemeModel theme) {
    final ui.Paint goldPaint = Paint()
      ..color = const Color(0xFFFFD700).withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Symmetry lines
    canvas.drawLine(const Offset(width / 2, 100), const Offset(width / 2, 400), goldPaint);
    canvas.drawLine(const Offset(width / 2, height - 400), const Offset(width / 2, height - 100), goldPaint);
    
    // Large faded circle
    canvas.drawCircle(const Offset(width / 2, height / 2), 500, goldPaint..color = goldPaint.color.withValues(alpha: 0.05));
  }

  static void _drawIndustrialElements(Canvas canvas, AppThemeModel theme) {
    final ui.Paint gridPaint = Paint()
      ..color = theme.primaryColor.withValues(alpha: 0.15)
      ..strokeWidth = 1.0;

    for (double i = 0; i < height; i += 60) {
      canvas.drawLine(Offset(0, i), Offset(width, i), gridPaint);
    }

    final ui.Paint accentBar = Paint()..color = theme.accentColor;
    canvas.drawRect(const Rect.fromLTWH(0, 0, 40, height), accentBar);
  }

  static void _drawAggressiveElements(Canvas canvas, AppThemeModel theme, math.Random random) {
    final ui.Paint paint = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    final ui.Path path = Path();
    path.moveTo(0, height * 0.8);
    path.lineTo(width, height * 0.6);
    path.lineTo(width, height);
    path.lineTo(0, height);
    path.close();
    
    canvas.drawPath(path, paint);
    
    // Floating geometric shards
    for(int i=0; i<3; i++) {
       final ui.Paint shardPaint = Paint()..color = theme.primaryColor.withValues(alpha: 0.2);
       canvas.save();
       canvas.translate(random.nextDouble() * width, random.nextDouble() * height);
       canvas.rotate(random.nextDouble());
       canvas.drawRect(const Rect.fromLTWH(0, 0, 200, 10), shardPaint);
       canvas.restore();
    }
  }

  static void _drawAdaptiveQuote(Canvas canvas, String quote, AppThemeModel theme, int templateIndex) {
    // Smart text sizing based on quote length and target width
    const double maxTextWidth = width * 0.85;
    double fontSize = 110.0;
    
    if (quote.length > 40) fontSize = 90.0;
    if (quote.length > 80) fontSize = 75.0;
    if (quote.length > 150) fontSize = 55.0;
    if (quote.length > 250) fontSize = 40.0;

    final TextStyle textStyle = GoogleFonts.inter(
      color: theme.isDark ? Colors.white : const Color(0xFF1E293B),
      fontSize: fontSize,
      fontWeight: templateIndex == 1 ? FontWeight.w300 : FontWeight.w900,
      height: 1.2,
      letterSpacing: templateIndex == 2 ? 8.0 : 0.0,
    );

    final TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: quote.toUpperCase(),
        style: textStyle,
      ),
      textAlign: templateIndex == 1 ? TextAlign.center : TextAlign.left,
      textDirection: TextDirection.ltr,
      maxLines: 15,
      ellipsis: '...',
    );

    textPainter.layout(maxWidth: maxTextWidth);

    // Centering calculation
    final double x = (width - textPainter.width) / 2;
    final double y = (height - textPainter.height) / 2;

    // Glowing text effect for Cyberpunk
    if (templateIndex == 0) {
       final TextPainter glowPainter = TextPainter(
        text: TextSpan(
          text: quote.toUpperCase(),
          style: textStyle.copyWith(
            color: Colors.transparent,
            shadows: <ui.Shadow>[
              Shadow(color: theme.accentColor, blurRadius: 25),
            ],
          ),
        ),
        textAlign: TextAlign.left,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: maxTextWidth);
      glowPainter.paint(canvas, Offset(x, y));
    }

    textPainter.paint(canvas, Offset(x, y));
  }

  static void _drawMasterEffects(Canvas canvas, math.Random random) {
    const ui.Rect rect = Rect.fromLTWH(0, 0, width, height);
    
    // Vignette
    final ui.Paint vignettePaint = Paint()
      ..shader = ui.Gradient.radial(
        const Offset(width / 2, height / 2),
        height / 1.5,
        <ui.Color>[Colors.transparent, Colors.black.withValues(alpha: 0.5)],
        <double>[0.5, 1.0],
      );
    canvas.drawRect(rect, vignettePaint);

    // Film Grain / Noise Simulation
    final ui.Paint noisePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.02)
      ..blendMode = ui.BlendMode.overlay;
    
    for (int i = 0; i < 1000; i++) {
       canvas.drawCircle(
         Offset(random.nextDouble() * width, random.nextDouble() * height),
         random.nextDouble() * 2,
         noisePaint,
       );
    }
  }
}

