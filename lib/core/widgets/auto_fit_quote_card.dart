import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import '../models/quote.dart';
import '../theme/quote_category_theme.dart';
import 'quote_readability_mask.dart';

/// A dynamic, responsive quote card widget that formats and scales text automatically
/// based on category typography and background readability constraints.
class AutoFitQuoteCard extends StatelessWidget {
  final String text;
  final String author;
  final QuoteCategory category;
  final VoidCallback? onTap;
  final VoidCallback? onShareTap;
  final double minFontSize;
  final double maxFontSize;
  final int maxLines;
  final EdgeInsetsGeometry padding;

  const AutoFitQuoteCard({
    super.key,
    required this.text,
    required this.author,
    required this.category,
    this.onTap,
    this.onShareTap,
    this.minFontSize = 14,
    this.maxFontSize = 26,
    this.maxLines = 5,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  });

  /// Factory constructor to directly construct from a [Quote] model.
  factory AutoFitQuoteCard.fromQuote({
    Key? key,
    required Quote quote,
    VoidCallback? onTap,
    VoidCallback? onShareTap,
    double minFontSize = 14,
    double maxFontSize = 26,
    int maxLines = 5,
  }) {
    return AutoFitQuoteCard(
      key: key,
      text: quote.text,
      author: quote.author,
      category: QuoteCategory.fromString(quote.category),
      onTap: onTap,
      onShareTap: onShareTap,
      minFontSize: minFontSize,
      maxFontSize: maxFontSize,
      maxLines: maxLines,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Resolve Category-Driven Typography and Color Palette
    final QuoteCategoryTheme categoryTheme = QuoteCategoryTheme.of(context);
    final QuoteCategoryThemeData styleData = categoryTheme.resolve(category);

    return Semantics(
      label: 'Motivasyon Sözü: $text - $author',
      button: onTap != null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          splashColor: styleData.accentColor.withValues(alpha: 0.15),
          highlightColor: styleData.accentColor.withValues(alpha: 0.08),
          child: QuoteReadabilityMask(
            gradientColors: styleData.maskGradientColors,
            overlayDecoration: styleData.cardDecoration,
            padding: padding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Header: Category Badge & Optional Action Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    _CategoryBadge(
                      categoryName: category.name.toUpperCase(),
                      badgeStyle: styleData.badgeStyle,
                      accentColor: styleData.accentColor,
                    ),
                    if (onShareTap != null)
                      IconButton(
                        icon: Icon(
                          Icons.ios_share_rounded,
                          size: 18,
                          color: styleData.accentColor,
                        ),
                        onPressed: onShareTap,
                        tooltip: 'Paylaş',
                        constraints: const BoxConstraints(),
                        padding: const EdgeInsets.all(6),
                      ),
                  ],
                ),
                const SizedBox(height: 14),

                // Core Feature 1: Dynamic Auto-Fitting Text with Accessibility Scalability
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    return Flexible(
                      child: AutoSizeText(
                        '"$text"',
                        style: styleData.textStyle,
                        minFontSize: minFontSize,
                        maxFontSize: maxFontSize,
                        maxLines: maxLines,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    );
                  },
                ),

                const SizedBox(height: 16),

                // Author Attribution with Category Accent Styling
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      width: 20,
                      height: 1.5,
                      color: styleData.accentColor.withValues(alpha: 0.6),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      author.isNotEmpty ? author : 'Anonim',
                      style: styleData.authorStyle,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 20,
                      height: 1.5,
                      color: styleData.accentColor.withValues(alpha: 0.6),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  final String categoryName;
  final TextStyle badgeStyle;
  final Color accentColor;

  const _CategoryBadge({
    required this.categoryName,
    required this.badgeStyle,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        categoryName,
        style: badgeStyle,
      ),
    );
  }
}
