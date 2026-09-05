import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

import 'adaptive_color_cache_manager.dart';

/// WCAG 2.1 Matematiksel Renk ve Kontrast Algoritması
class AdaptiveColorAlgorithm {
  AdaptiveColorAlgorithm._();

  /// sRGB kanal değerinden Gamma Düzeltmeli Linear Değer hesaplar
  static double _toLinear(double channel) {
    return channel <= 0.04045
        ? channel / 12.92
        : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  }

  /// WCAG 2.1 Göreli Parlaklık (Relative Luminance) Hesabı
  /// L = 0.2126 * R + 0.7152 * G + 0.0722 * B
  static double calculateLuminance(Color color) {
    final double r = _toLinear(color.r);
    final double g = _toLinear(color.g);
    final double b = _toLinear(color.b);
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }

  /// İki renk arasındaki Kontrast Oranını (CR) hesaplar (1:1 ile 21:1 arası)
  static double calculateContrastRatio(Color color1, Color color2) {
    final double l1 = calculateLuminance(color1);
    final double l2 = calculateLuminance(color2);
    final double lighter = math.max(l1, l2);
    final double darker = math.min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Yüzey rengine göre WCAG AA (4.5:1) veya AAA (7:1) uyumlu yüksek kontrastlı metin rengini döner
  static Color getAccessibleTextColor({
    required Color surfaceColor,
    required Color preferredColor,
    double minContrastRatio = 4.5,
  }) {
    final double currentRatio = calculateContrastRatio(preferredColor, surfaceColor);
    if (currentRatio >= minContrastRatio) {
      return preferredColor;
    }

    const Color darkFallback = Color(0xFF0F172A); // High-contrast dark slate
    const Color lightFallback = Color(0xFFFFFFFF); // High-contrast light white

    final double darkRatio = calculateContrastRatio(darkFallback, surfaceColor);
    final double lightRatio = calculateContrastRatio(lightFallback, surfaceColor);

    return darkRatio >= lightRatio ? darkFallback : lightFallback;
  }

  /// Arka plan rengine göre zıt/adaptif Vurgu (Accent) Rengi türetir
  static Color deriveAccentColor(Color backgroundColor) {
    final HSLColor hsl = HSLColor.fromColor(backgroundColor);
    final double complementHue = (hsl.hue + 180) % 360;
    final double newLightness = hsl.lightness > 0.5 ? 0.35 : 0.65;
    final double newSaturation = math.max(0.6, hsl.saturation);

    return HSLColor.fromAHSL(1.0, complementHue, newSaturation, newLightness).toColor();
  }
}

/// Akıllı Tema Veri Modeli
class DynamicThemeData {
  final Color primaryTextColor;
  final Color secondaryTextColor;
  final Color surfaceColor;
  final Color accentColor;
  final Color borderColor;
  final double cardOpacity;
  final bool useBlur;

  const DynamicThemeData({
    required this.primaryTextColor,
    required this.secondaryTextColor,
    required this.surfaceColor,
    required this.accentColor,
    required this.borderColor,
    required this.cardOpacity,
    required this.useBlur,
  });
}

/// Dynamic Theme Derivation Helper / Service & CardColorProvider with LRU Cache Integration
class CardColorProvider {
  static DynamicThemeData deriveTheme(Color dynamicBackgroundColor) {
    final AdaptiveColorPalette palette =
        AdaptiveColorCacheManager.instance.getOrCreate(dynamicBackgroundColor);

    return DynamicThemeData(
      primaryTextColor: palette.primaryTextColor,
      secondaryTextColor: palette.secondaryTextColor,
      surfaceColor: palette.primarySurfaceTint,
      accentColor: palette.accentColor,
      borderColor: palette.borderColor,
      cardOpacity: palette.cardOpacity,
      useBlur: palette.useBlur,
    );
  }
}

/// Adaptif Kart UI Bileşeni
class AdaptiveSmartCard extends StatelessWidget {
  final Color dynamicBackgroundColor;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  const AdaptiveSmartCard({
    super.key,
    required this.dynamicBackgroundColor,
    required this.child,
    this.padding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final DynamicThemeData theme = CardColorProvider.deriveTheme(dynamicBackgroundColor);

    Widget cardContent = Container(
      padding: padding ?? const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: theme.borderColor, width: 1.2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: DefaultTextStyle(
        style: TextStyle(color: theme.primaryTextColor),
        child: IconTheme(
          data: IconThemeData(color: theme.accentColor),
          child: child,
        ),
      ),
    );

    if (theme.useBlur) {
      cardContent = ClipRRect(
        borderRadius: BorderRadius.circular(16.0),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
          child: cardContent,
        ),
      );
    }

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: cardContent);
    }

    return cardContent;
  }
}

/// Global helper functions for adaptive text and glass colors based on background color
Color getAdaptiveTextColor(Color bgColor) {
  return CardColorProvider.deriveTheme(bgColor).primaryTextColor;
}

Color getAdaptiveGlassColor(Color bgColor) {
  return CardColorProvider.deriveTheme(bgColor).surfaceColor;
}
