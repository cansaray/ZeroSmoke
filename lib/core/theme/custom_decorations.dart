import 'dart:ui';
import 'package:flutter/material.dart';

class CustomDecorations {
  /// Modern Glassmorphism efekti
  static BoxDecoration glass({
    required BuildContext context,
    Color? color,
    double opacity = 0.1,
    double blur = 15.0,
    double borderRadius = 24.0,
    Border? border,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      color: (color ?? (isDark ? Colors.black : Colors.white)).withOpacity(opacity),
      border: border ?? Border.all(
        color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
      ),
    );
  }

  /// Elite Glow (Işıma) efekti
  static List<BoxShadow> eliteGlow(Color color, {double opacity = 0.2, double blurRadius = 20.0}) {
    return [
      BoxShadow(
        color: color.withOpacity(opacity),
        blurRadius: blurRadius,
      ),
    ];
  }

  /// Glassmorphism için BackdropFilter wrapper
  static Widget glassWrapper({
    required Widget child,
    double blur = 15.0,
    double borderRadius = 24.0,
    BoxDecoration? decoration,
    double performanceFactor = 1.0, // 0.0 (kapalı) ile 1.0 (tam kalite) arası
  }) {
    final effectiveBlur = blur * performanceFactor;
    
    // GPU Optimization: Lite Mode (performanceFactor == 0) durumunda blur yerine 
    // daha opak bir statik renk katmanı kullan.
    final isLiteMode = performanceFactor <= 0;
    
    final content = Container(
      decoration: decoration?.copyWith(
        color: isLiteMode 
            ? (decoration.color?.withOpacity(0.85) ?? Colors.black87) 
            : decoration.color,
      ),
      child: child,
    );

    if (isLiteMode) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: content,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: effectiveBlur, sigmaY: effectiveBlur),
        child: content,
      ),
    );
  }
}
