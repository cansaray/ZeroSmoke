import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Immutable model representing extracted wallpaper colors, including complementary accents.
@immutable
class WallpaperPaletteData {
  final Color dominantColor;
  final Color accentColor;
  final Color complementaryAccentColor;
  final Color pastelGlassTint;

  const WallpaperPaletteData({
    required this.dominantColor,
    required this.accentColor,
    required this.complementaryAccentColor,
    required this.pastelGlassTint,
  });

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'dominantColor': dominantColor.value,
      'accentColor': accentColor.value,
      'complementaryAccentColor': complementaryAccentColor.value,
      'pastelGlassTint': pastelGlassTint.value,
    };
  }

  factory WallpaperPaletteData.fromJson(Map<String, dynamic> json) {
    return WallpaperPaletteData(
      dominantColor: Color(json['dominantColor'] as int),
      accentColor: Color(json['accentColor'] as int),
      complementaryAccentColor: Color(json['complementaryAccentColor'] as int),
      pastelGlassTint: Color(json['pastelGlassTint'] as int),
    );
  }

  static const WallpaperPaletteData defaultFallback = WallpaperPaletteData(
    dominantColor: Color(0xFF0D1B2A),
    accentColor: Color(0xFF00E5FF),
    complementaryAccentColor: Color(0xFFFFB300),
    pastelGlassTint: Color(0xFFE2F1F8),
  );

  /// Asynchronously extracts dominant, accent, and complementary hue `(hue + 180) % 360`
  static Future<WallpaperPaletteData> extractFromImage(ImageProvider imageProvider) async {
    try {
      final PaletteGenerator generator = await PaletteGenerator.fromImageProvider(
        imageProvider,
      ).timeout(const Duration(seconds: 2));

      final Color dominant = generator.dominantColor?.color ?? const Color(0xFF0D1B2A);
      final Color accent = generator.vibrantColor?.color ??
          generator.lightVibrantColor?.color ??
          const Color(0xFF00E5FF);

      // Complementary Accent Calculation: (hslColor.hue + 180) % 360
      final HSLColor hslDominant = HSLColor.fromColor(dominant);
      final double complementaryHue = (hslDominant.hue + 180.0) % 360.0;
      final Color complementaryAccent = hslDominant
          .withHue(complementaryHue)
          .withSaturation(0.85)
          .withLightness(0.55)
          .toColor();

      final Color pastelTint = hslDominant.withLightness(0.88).withSaturation(0.25).toColor();

      return WallpaperPaletteData(
        dominantColor: dominant,
        accentColor: accent,
        complementaryAccentColor: complementaryAccent,
        pastelGlassTint: pastelTint,
      );
    } catch (e) {
      return WallpaperPaletteData.defaultFallback;
    }
  }
}

/// Asynchronous, thread-safe palette extraction & caching service.
class PaletteExtractionService {
  static final Map<String, WallpaperPaletteData> _inMemoryCache = <String, WallpaperPaletteData>{};
  static const String _kPaletteCachePrefix = 'wallpaper_palette_cache_';

  /// Asynchronously extracts palette data with in-memory & persistent SharedPreferences caching
  static Future<WallpaperPaletteData> getPalette({
    required String imageKey,
    required ImageProvider imageProvider,
  }) async {
    // 1. Check thread-safe in-memory cache
    if (_inMemoryCache.containsKey(imageKey)) {
      return _inMemoryCache[imageKey]!;
    }

    // 2. Check persistent SharedPreferences cache
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? cachedJson = prefs.getString('$_kPaletteCachePrefix$imageKey');
      if (cachedJson != null && cachedJson.isNotEmpty) {
        final WallpaperPaletteData data =
            WallpaperPaletteData.fromJson(json.decode(cachedJson) as Map<String, dynamic>);
        _inMemoryCache[imageKey] = data;
        return data;
      }
    } catch (e) {
      debugPrint('Persistent palette cache read error: $e');
    }

    // 3. Dispatch palette extraction
    try {
      final WallpaperPaletteData extracted = await WallpaperPaletteData.extractFromImage(imageProvider);
      _inMemoryCache[imageKey] = extracted;

      // Save to SharedPreferences asynchronously
      unawaited(() async {
        try {
          final SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString('$_kPaletteCachePrefix$imageKey', json.encode(extracted.toJson()));
        } catch (_) {}
      }());

      return extracted;
    } catch (e) {
      debugPrint('Palette extraction error: $e');
      return WallpaperPaletteData.defaultFallback;
    }
  }
}
