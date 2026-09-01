import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/widgets/custom_app_bar.dart';

class HealthGainsHeader extends SliverPersistentHeaderDelegate {
  final String imageUrl;
  final Map<String, dynamic> quote;
  final double parallaxOffset;
  final int completedCount;
  final double avgProgress;
  final VoidCallback onStatsTap;

  HealthGainsHeader({
    required this.imageUrl,
    required this.quote,
    required this.parallaxOffset,
    required this.completedCount,
    required this.avgProgress,
    required this.onStatsTap,
  });

  @override
  double get minExtent => kToolbarHeight + 195;
  @override
  double get maxExtent => kToolbarHeight + 195;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return ClipRect(
      child: Stack(
        children: [
          // Arka Plan Resmi
          Positioned.fill(
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey[900]),
            ),
          ),
          // Karartma ve Geçiş Efekti
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.4, 1.0],
                  colors: [
                    Colors.black.withOpacity(0.3),
                    Colors.black.withOpacity(0.1),
                    Colors.black,
                  ],
                ),
              ),
            ),
          ),
          // Slogan Metni
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(30, 0, 30, 30),
              child: Transform.translate(
                offset: Offset(parallaxOffset * 0.5, 0),
                child: _buildHighlightedText(quote, parallaxOffset),
              ),
            ),
          ),
          // AppBar (Subtitle Özelleştirildi)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: GestureDetector(
              onTap: onStatsTap,
              child: CustomAppBar(
                title: "BİYOLOJİK İYİLEŞME",
                subtitle: "$completedCount KAZANIM | %${(avgProgress * 100).toInt()} İYİLEŞME",
                subtitleStyle: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w900,
                  fontSize: 10,
                  letterSpacing: 1.2,
                  color: Colors.white,
                ),
                titleStyle: const TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  color: Colors.white,
                  fontSize: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightedText(Map<String, dynamic> quote, double parallax) {
    final String text = quote["text"] ?? "";
    final String styleKey = quote["style"] ?? "classic";
    final Color highlightColor = quote["highlightColor"] ?? Colors.greenAccent;
    
    final List<String> parts = text.split('*');

    final baseStyle = _getSloganBaseStyle(styleKey, parallax);

    return LayoutBuilder(
      builder: (context, constraints) {
        final double fontSizeMultiplier = text.length > 50 ? 0.75 : (text.length > 30 ? 0.85 : 1.0);
        final TextStyle responsiveBaseStyle = baseStyle.copyWith(
          fontSize: baseStyle.fontSize! * fontSizeMultiplier,
        );

        return RichText(
          textAlign: TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.visible,
          text: TextSpan(
            style: responsiveBaseStyle,
            children: parts.asMap().entries.map((entry) {
              final int i = entry.key;
              final String part = entry.value;
              if (i % 2 == 1) {
                return TextSpan(
                  text: part,
                  style: responsiveBaseStyle.copyWith(
                    color: highlightColor,
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(color: highlightColor.withOpacity(0.5), blurRadius: 15),
                      ...responsiveBaseStyle.shadows ?? [],
                    ],
                  ),
                );
              } else {
                return TextSpan(text: part);
              }
            }).toList(),
          ),
        );
      },
    );
  }

  TextStyle _getSloganBaseStyle(String style, double parallax) {
    switch (style) {
      case "modern":
        return GoogleFonts.plusJakartaSans(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          height: 1.2,
          shadows: [Shadow(color: Colors.black45, blurRadius: 8, offset: Offset(parallax, 2))],
        );
      case "bold":
        return GoogleFonts.montserrat(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          height: 1.1,
          shadows: [Shadow(blurRadius: 12, offset: Offset(parallax * 1.2, 4))],
        );
      default:
        return GoogleFonts.bebasNeue(
          fontSize: 26,
          letterSpacing: 1.2,
          color: Colors.white,
          shadows: [Shadow(color: Colors.black.withOpacity(0.8), blurRadius: 10, offset: Offset(parallax * 0.8, 4))],
        );
    }
  }

  @override
  bool shouldRebuild(covariant HealthGainsHeader oldDelegate) {
    return oldDelegate.imageUrl != imageUrl || 
           oldDelegate.quote != quote || 
           oldDelegate.parallaxOffset != parallaxOffset ||
           oldDelegate.completedCount != completedCount ||
           oldDelegate.avgProgress != avgProgress;
  }
}
