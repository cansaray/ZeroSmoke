import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Categories for quotes in the application.
enum QuoteCategory {
  discipline,
  motivation,
  victory,
  health,
  focus,
  resilience,
  other;

  /// Safely resolves enum from raw string value.
  static QuoteCategory fromString(String? rawCategory) {
    if (rawCategory == null || rawCategory.trim().isEmpty) {
      return QuoteCategory.other;
    }
    final String normalized = rawCategory.trim().toLowerCase();
    return QuoteCategory.values.firstWhere(
      (QuoteCategory cat) => cat.name.toLowerCase() == normalized,
      orElse: () => QuoteCategory.other,
    );
  }
}

/// Immutable styling configuration for a specific [QuoteCategory].
@immutable
class QuoteCategoryThemeData {
  final TextStyle textStyle;
  final TextStyle authorStyle;
  final TextStyle badgeStyle;
  final Color accentColor;
  final Color glowColor;
  final List<Color> maskGradientColors;
  final List<Shadow> textShadows;
  final BoxDecoration cardDecoration;

  const QuoteCategoryThemeData({
    required this.textStyle,
    required this.authorStyle,
    required this.badgeStyle,
    required this.accentColor,
    required this.glowColor,
    required this.maskGradientColors,
    required this.textShadows,
    required this.cardDecoration,
  });

  QuoteCategoryThemeData copyWith({
    TextStyle? textStyle,
    TextStyle? authorStyle,
    TextStyle? badgeStyle,
    Color? accentColor,
    Color? glowColor,
    List<Color>? maskGradientColors,
    List<Shadow>? textShadows,
    BoxDecoration? cardDecoration,
  }) {
    return QuoteCategoryThemeData(
      textStyle: textStyle ?? this.textStyle,
      authorStyle: authorStyle ?? this.authorStyle,
      badgeStyle: badgeStyle ?? this.badgeStyle,
      accentColor: accentColor ?? this.accentColor,
      glowColor: glowColor ?? this.glowColor,
      maskGradientColors: maskGradientColors ?? this.maskGradientColors,
      textShadows: textShadows ?? this.textShadows,
      cardDecoration: cardDecoration ?? this.cardDecoration,
    );
  }

  static QuoteCategoryThemeData lerp(
    QuoteCategoryThemeData a,
    QuoteCategoryThemeData b,
    double t,
  ) {
    return QuoteCategoryThemeData(
      textStyle: TextStyle.lerp(a.textStyle, b.textStyle, t)!,
      authorStyle: TextStyle.lerp(a.authorStyle, b.authorStyle, t)!,
      badgeStyle: TextStyle.lerp(a.badgeStyle, b.badgeStyle, t)!,
      accentColor: Color.lerp(a.accentColor, b.accentColor, t)!,
      glowColor: Color.lerp(a.glowColor, b.glowColor, t)!,
      maskGradientColors: List<Color>.generate(
        a.maskGradientColors.length,
        (int index) => Color.lerp(
          a.maskGradientColors[index],
          b.maskGradientColors[index],
          t,
        )!,
      ),
      textShadows: t < 0.5 ? a.textShadows : b.textShadows,
      cardDecoration: BoxDecoration.lerp(a.cardDecoration, b.cardDecoration, t)!,
    );
  }
}

/// [ThemeExtension] mapping each [QuoteCategory] to its category-driven theme configuration.
@immutable
class QuoteCategoryTheme extends ThemeExtension<QuoteCategoryTheme> {
  final Map<QuoteCategory, QuoteCategoryThemeData> categoryStyles;

  const QuoteCategoryTheme({
    required this.categoryStyles,
  });

  /// Resolves the theme for a given [category].
  QuoteCategoryThemeData resolve(QuoteCategory category) {
    return categoryStyles[category] ?? categoryStyles[QuoteCategory.other]!;
  }

  /// Convenience accessor from [BuildContext].
  static QuoteCategoryTheme of(BuildContext context) {
    final QuoteCategoryTheme? theme = Theme.of(context).extension<QuoteCategoryTheme>();
    return theme ?? QuoteCategoryTheme.fallback(Theme.of(context));
  }

  /// Creates default, production-ready theme values integrated with current [ThemeData].
  factory QuoteCategoryTheme.fallback(ThemeData baseTheme) {
    final ColorScheme scheme = baseTheme.colorScheme;
    final bool isDark = baseTheme.brightness == Brightness.dark;

    final Color surfaceMask = isDark ? Colors.black : Colors.black;

    QuoteCategoryThemeData buildCategoryTheme({
      required TextStyle fontStyle,
      required Color accent,
      required Color glow,
      double letterSpacing = 0.0,
      FontWeight fontWeight = FontWeight.w600,
    }) {
      final List<Shadow> shadows = <Shadow>[
        Shadow(
          color: glow.withValues(alpha: isDark ? 0.4 : 0.2),
          blurRadius: 12,
        ),
        Shadow(
          color: surfaceMask.withValues(alpha: 0.8),
          offset: const Offset(0, 2),
          blurRadius: 4,
        ),
      ];

      return QuoteCategoryThemeData(
        textStyle: fontStyle.copyWith(
          color: Colors.white,
          fontWeight: fontWeight,
          letterSpacing: letterSpacing,
          shadows: shadows,
        ),
        authorStyle: GoogleFonts.plusJakartaSans(
          color: accent,
          fontWeight: FontWeight.w700,
          fontSize: 14,
          letterSpacing: 0.8,
          shadows: <Shadow>[
            Shadow(
              color: Colors.black.withValues(alpha: 0.6),
              offset: const Offset(0, 1),
              blurRadius: 2,
            ),
          ],
        ),
        badgeStyle: GoogleFonts.jetBrainsMono(
          color: accent,
          fontWeight: FontWeight.bold,
          fontSize: 11,
          letterSpacing: 1.2,
        ),
        accentColor: accent,
        glowColor: glow,
        maskGradientColors: <Color>[
          surfaceMask.withValues(alpha: 0.85),
          surfaceMask.withValues(alpha: 0.60),
          surfaceMask.withValues(alpha: 0.0),
        ],
        textShadows: shadows,
        cardDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: accent.withValues(alpha: 0.35),
            width: 1.5,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: accent.withValues(alpha: 0.15),
              blurRadius: 20,
              spreadRadius: -2,
            ),
          ],
        ),
      );
    }

    return QuoteCategoryTheme(
      categoryStyles: <QuoteCategory, QuoteCategoryThemeData>{
        QuoteCategory.discipline: buildCategoryTheme(
          fontStyle: GoogleFonts.cinzel(fontSize: 22, height: 1.35),
          accent: const Color(0xFF38B273),
          glow: const Color(0xFF10B981),
          letterSpacing: 0.3,
          fontWeight: FontWeight.w700,
        ),
        QuoteCategory.motivation: buildCategoryTheme(
          fontStyle: GoogleFonts.plusJakartaSans(fontSize: 22, height: 1.35),
          accent: const Color(0xFF38BDF8),
          glow: const Color(0xFF0284C7),
          fontWeight: FontWeight.w700,
        ),
        QuoteCategory.victory: buildCategoryTheme(
          fontStyle: GoogleFonts.playfairDisplay(fontSize: 22, height: 1.35),
          accent: const Color(0xFFF59E0B),
          glow: const Color(0xFFD97706),
          fontWeight: FontWeight.w800,
        ),
        QuoteCategory.health: buildCategoryTheme(
          fontStyle: GoogleFonts.outfit(fontSize: 22, height: 1.35),
          accent: const Color(0xFF10B981),
          glow: const Color(0xFF059669),
        ),
        QuoteCategory.focus: buildCategoryTheme(
          fontStyle: GoogleFonts.jetBrainsMono(fontSize: 20, height: 1.4),
          accent: const Color(0xFFA855F7),
          glow: const Color(0xFF7C3AED),
          letterSpacing: -0.2,
        ),
        QuoteCategory.resilience: buildCategoryTheme(
          fontStyle: GoogleFonts.syne(fontSize: 22, height: 1.35),
          accent: const Color(0xFFEC4899),
          glow: const Color(0xFFDB2777),
          fontWeight: FontWeight.w700,
        ),
        QuoteCategory.other: buildCategoryTheme(
          fontStyle: GoogleFonts.plusJakartaSans(fontSize: 22, height: 1.35),
          accent: scheme.primary,
          glow: scheme.secondary,
        ),
      },
    );
  }

  @override
  QuoteCategoryTheme copyWith({
    Map<QuoteCategory, QuoteCategoryThemeData>? categoryStyles,
  }) {
    return QuoteCategoryTheme(
      categoryStyles: categoryStyles ?? this.categoryStyles,
    );
  }

  @override
  QuoteCategoryTheme lerp(
    covariant ThemeExtension<QuoteCategoryTheme>? other,
    double t,
  ) {
    if (other is! QuoteCategoryTheme) return this;

    final Map<QuoteCategory, QuoteCategoryThemeData> lerped = <QuoteCategory, QuoteCategoryThemeData>{};
    for (final QuoteCategory category in QuoteCategory.values) {
      final QuoteCategoryThemeData a = resolve(category);
      final QuoteCategoryThemeData b = other.resolve(category);
      lerped[category] = QuoteCategoryThemeData.lerp(a, b, t);
    }
    return QuoteCategoryTheme(categoryStyles: lerped);
  }
}
