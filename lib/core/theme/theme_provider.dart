import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final themeDataProvider = Provider<ThemeData>((ref) {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0F1115),
    colorScheme: const ColorScheme.dark(
      surface: Color(0xFF0F1115),
      primary: Color(0xFF00E5FF),
      secondary: Color(0xFF00E5FF),
    ),
  );
});
