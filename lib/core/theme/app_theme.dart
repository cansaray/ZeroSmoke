import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppThemeModel {
  final String id;
  final String name;
  final Color primaryColor;
  final Color accentColor;
  final Color backgroundColor;
  final List<Color> gradientColors;
  final bool isDark;
  final String? assetUrl;
  final String? backgroundImageUrl;
  final bool isPremiumOnly;
  final bool isCustom;

  AppThemeModel({
    required this.id,
    required this.name,
    required this.primaryColor,
    required this.accentColor,
    required this.backgroundColor,
    required this.gradientColors,
    required this.isDark,
    this.assetUrl,
    this.backgroundImageUrl,
    this.isPremiumOnly = false,
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'primaryColor': primaryColor.value,
      'accentColor': accentColor.value,
      'backgroundColor': backgroundColor.value,
      'gradientColors': gradientColors.map((Color c) => c.value).toList(),
      'isDark': isDark,
      'isCustom': isCustom,
    };
  }

  factory AppThemeModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawGradients = json['gradientColors'] as List<dynamic>? ?? <dynamic>[];
    final List<Color> gradients = rawGradients.map((dynamic v) => Color(v as int)).toList();

    final Color bg = Color(json['backgroundColor'] as int);
    final Color primary = Color(json['primaryColor'] as int);
    final Color accent = Color(json['accentColor'] as int);

    return AppThemeModel(
      id: json['id'] as String,
      name: json['name'] as String,
      primaryColor: primary,
      accentColor: accent,
      backgroundColor: bg,
      gradientColors: gradients.isNotEmpty ? gradients : <Color>[bg, primary],
      isDark: json['isDark'] as bool? ?? true,
      isCustom: json['isCustom'] as bool? ?? true,
    );
  }
}

class AppTheme {
  // WCAG 2.1 Contrast Calculation Utilities
  static double calculateLuminance(Color color) {
    final double r = color.red / 255.0;
    final double g = color.green / 255.0;
    final double b = color.blue / 255.0;
    final double R = r <= 0.03928 ? r / 12.92 : math.pow((r + 0.055) / 1.055, 2.4).toDouble();
    final double G = g <= 0.03928 ? g / 12.92 : math.pow((g + 0.055) / 1.055, 2.4).toDouble();
    final double B = b <= 0.03928 ? b / 12.92 : math.pow((b + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * R + 0.7152 * G + 0.0722 * B;
  }

  static double calculateContrastRatio(Color fg, Color bg) {
    final double l1 = calculateLuminance(fg);
    final double l2 = calculateLuminance(bg);
    final double lighter = math.max(l1, l2);
    final double darker = math.min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
  }

  static bool isWcagCompliant(Color fg, Color bg) {
    return calculateContrastRatio(fg, bg) >= 4.5;
  }

  static final Map<String, AppThemeModel> themes = <String, AppThemeModel>{
    // 4 Slot Dedicated Diurnal Presets
    'morning': AppThemeModel(
      id: 'morning',
      name: 'Sabah (Ferah Gökyüzü)',
      primaryColor: const Color(0xFF38BDF8),
      accentColor: const Color(0xFF7DD3FC),
      backgroundColor: const Color(0xFF0F172A),
      gradientColors: const <Color>[Color(0xFF0F172A), Color(0xFF1E293B)],
      isDark: true,
    ),
    'noon': AppThemeModel(
      id: 'noon',
      name: 'Öğlen (Taze Zümrüt)',
      primaryColor: const Color(0xFF10B981),
      accentColor: const Color(0xFF34D399),
      backgroundColor: const Color(0xFF022C22),
      gradientColors: const <Color>[Color(0xFF022C22), Color(0xFF064E3B)],
      isDark: true,
    ),
    'evening': AppThemeModel(
      id: 'evening',
      name: 'Akşam (Sıcak Kehribar)',
      primaryColor: const Color(0xFFF59E0B),
      accentColor: const Color(0xFFFBBF24),
      backgroundColor: const Color(0xFF2A0800),
      gradientColors: const <Color>[Color(0xFF2A0800), Color(0xFF451A03)],
      isDark: true,
    ),
    'night': AppThemeModel(
      id: 'night',
      name: 'Gece (Obsidyen Altın)',
      primaryColor: const Color(0xFFD4AF37),
      accentColor: const Color(0xFFF5D77F),
      backgroundColor: const Color(0xFF0D0F12),
      gradientColors: const <Color>[Color(0xFF0D0F12), Color(0xFF12161F)],
      isDark: true,
    ),

    // Additional Legacy Presets
    'freedom': AppThemeModel(
      id: 'freedom',
      name: 'Özgürlük',
      primaryColor: const Color(0xFF38B273),
      accentColor: const Color(0xFFB5C92B),
      backgroundColor: const Color(0xFF0D1B2A),
      gradientColors: const <Color>[Color(0xFF0D1B2A), Color(0xFF1B2A4A)],
      isDark: true,
    ),
    'zenith': AppThemeModel(
      id: 'zenith',
      name: 'Zirve',
      primaryColor: const Color(0xFF34D399),
      accentColor: const Color(0xFF818CF8),
      backgroundColor: const Color(0xFF0F172A),
      gradientColors: const <Color>[Color(0xFF0F172A), Color(0xFF1E1B4B)],
      isDark: true,
    ),
    'crisis': AppThemeModel(
      id: 'crisis',
      name: 'Crisis Mode',
      primaryColor: const Color(0xFFEF4444),
      accentColor: const Color(0xFF991B1B),
      backgroundColor: const Color(0xFF050505),
      gradientColors: const <Color>[Color(0xFF050505), Color(0xFF1F0000)],
      isDark: true,
    ),
    'master': AppThemeModel(
      id: 'master',
      name: 'Ustalık (Altın)',
      primaryColor: const Color(0xFFFFD700),
      accentColor: const Color(0xFFFFA500),
      backgroundColor: const Color(0xFF0F172A),
      gradientColors: const <Color>[Color(0xFF0F172A), Color(0xFF2A2000)],
      isDark: true,
      isPremiumOnly: true,
    ),
  };

  static ThemeData getThemeData(AppThemeModel model, String fontFamily) {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: model.primaryColor,
      brightness: model.isDark ? Brightness.dark : Brightness.light,
      primary: model.primaryColor,
      secondary: model.accentColor,
      surface: model.backgroundColor,
      surfaceContainerHighest: model.isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
    );

    const List<String> systemFontFallbacks = <String>[
      'PlusJakartaSans',
      'Noto Color Emoji',
      'Apple Color Emoji',
      'Segoe UI Emoji',
      'NotoColorEmoji',
      'sans-serif',
      'Roboto',
      'Arial',
    ];

    final TextTheme baseTextTheme = GoogleFonts.plusJakartaSansTextTheme();
    final TextTheme monospaceTheme = GoogleFonts.jetBrainsMonoTextTheme();

    final TextTheme configuredTextTheme = baseTextTheme.copyWith(
      displayLarge: monospaceTheme.displayLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1.5, fontFamilyFallback: systemFontFallbacks),
      displayMedium: monospaceTheme.displayMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1, fontFamilyFallback: systemFontFallbacks),
      displaySmall: monospaceTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800, fontFamilyFallback: systemFontFallbacks),
      headlineLarge: baseTextTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.5, fontFamilyFallback: systemFontFallbacks),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700, fontFamilyFallback: systemFontFallbacks),
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700, fontFamilyFallback: systemFontFallbacks),
      titleLarge: baseTextTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600, fontFamilyFallback: systemFontFallbacks),
      titleMedium: baseTextTheme.titleMedium?.copyWith(fontFamilyFallback: systemFontFallbacks),
      titleSmall: baseTextTheme.titleSmall?.copyWith(fontFamilyFallback: systemFontFallbacks),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(fontFamilyFallback: systemFontFallbacks),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(fontFamilyFallback: systemFontFallbacks),
      bodySmall: baseTextTheme.bodySmall?.copyWith(fontFamilyFallback: systemFontFallbacks),
      labelLarge: monospaceTheme.labelLarge?.copyWith(letterSpacing: 1.2, fontWeight: FontWeight.bold, fontFamilyFallback: systemFontFallbacks),
      labelMedium: monospaceTheme.labelMedium?.copyWith(fontFamilyFallback: systemFontFallbacks),
      labelSmall: monospaceTheme.labelSmall?.copyWith(fontFamilyFallback: systemFontFallbacks),
    ).apply(
      bodyColor: model.isDark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A),
      displayColor: model.isDark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: configuredTextTheme,
      scaffoldBackgroundColor: model.backgroundColor,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Color(0xFF8E9EB5)),
        titleTextStyle: GoogleFonts.plusJakartaSans(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 18,
          letterSpacing: 1.2,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: model.isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.08),
          ),
        ),
        color: model.isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: model.isDark ? Colors.white.withValues(alpha: 0.03) : Colors.black.withValues(alpha: 0.03),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: model.isDark ? Colors.white10 : Colors.black12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: model.primaryColor, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      iconTheme: IconThemeData(
        color: model.isDark ? Colors.white70 : const Color(0xFF475569),
      ),
    );
  }
}
