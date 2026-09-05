import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static final Map<String, AppThemeModel> themes = <String, AppThemeModel>{
    'freedom': AppThemeModel(
      id: 'freedom',
      name: 'Özgürlük (Gün Doğumu)',
      primaryColor: const Color(0xFF38B273),
      accentColor: const Color(0xFFB5C92B),
      backgroundColor: const Color(0xFF0D1B2A),
      isDark: true,
      backgroundImageUrl: 'https://images.unsplash.com/photo-1490730141103-6cac27aaab94?q=80&w=1920&auto=format&fit=crop',
    ),
    'zenith': AppThemeModel(
      id: 'zenith',
      name: 'Zirve (Motivasyon)',
      primaryColor: const Color(0xFF34D399),
      accentColor: const Color(0xFF818CF8),
      backgroundColor: const Color(0xFF0F172A),
      isDark: true,
      backgroundImageUrl: 'https://images.unsplash.com/photo-1491555103944-7c647fd857e6?q=80&w=1920&auto=format&fit=crop',
    ),
    'crisis': AppThemeModel(
      id: 'crisis',
      name: 'Crisis Mode',
      primaryColor: const Color(0xFFEF4444),
      accentColor: const Color(0xFF000000),
      backgroundColor: const Color(0xFF050505),
      isDark: true,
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

class AppThemeModel {
  final String id;
  final String name;
  final Color primaryColor;
  final Color accentColor;
  final Color backgroundColor;
  final bool isDark;
  final String? assetUrl;
  final String? backgroundImageUrl;
  final bool isPremiumOnly;

  AppThemeModel({
    required this.id,
    required this.name,
    required this.primaryColor,
    required this.accentColor,
    required this.backgroundColor,
    required this.isDark,
    this.assetUrl,
    this.backgroundImageUrl,
    this.isPremiumOnly = false,
  });
}
