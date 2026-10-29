import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'font_provider.dart';

final themeDataProvider = Provider<ThemeData>((ref) {
  final String activeFont = ref.watch(fontProvider);

  TextTheme baseTextTheme;
  try {
    baseTextTheme = GoogleFonts.getTextTheme(activeFont);
  } catch (_) {
    baseTextTheme = GoogleFonts.plusJakartaSansTextTheme();
  }

  String? targetFontFamily;
  try {
    targetFontFamily = GoogleFonts.getFont(activeFont).fontFamily;
  } catch (_) {
    targetFontFamily = GoogleFonts.plusJakartaSans().fontFamily;
  }

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: targetFontFamily,
    scaffoldBackgroundColor: const Color(0xFF0F1115),
    colorScheme: const ColorScheme.dark(
      surface: Color(0xFF0F1115),
      primary: Color(0xFF00E5FF),
      secondary: Color(0xFF00E5FF),
    ),
    textTheme: baseTextTheme.apply(
      bodyColor: Colors.white,
      displayColor: Colors.white,
    ),
  );
});
