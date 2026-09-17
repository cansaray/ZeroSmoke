import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Daily-limited, borderless "Motivational Wallpaper" widget that temporarily
/// replaces the main circular timer on app launch.
class MotivationalPosterWidget extends StatefulWidget {
  final String quoteText;
  final String? author;
  final Color accentColor;
  final VoidCallback onDismiss;

  const MotivationalPosterWidget({
    super.key,
    required this.quoteText,
    this.author,
    required this.accentColor,
    required this.onDismiss,
  });

  @override
  State<MotivationalPosterWidget> createState() => _MotivationalPosterWidgetState();
}

class _MotivationalPosterWidgetState extends State<MotivationalPosterWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _countdownController;

  @override
  void initState() {
    super.initState();
    _countdownController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..forward();
  }

  @override
  void dispose() {
    _countdownController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        widget.onDismiss();
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 280,
        height: 280,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.transparent, // Completely borderless & transparent background
          gradient: RadialGradient(
            colors: <Color>[
              widget.accentColor.withValues(alpha: 0.15),
              Colors.transparent,
            ],
            radius: 0.85,
          ),
        ),
        child: Column(
          children: <Widget>[
            const SizedBox(height: 6),
            Icon(
              Icons.format_quote_rounded,
              color: widget.accentColor.withValues(alpha: 0.7),
              size: 26,
            ),
            const SizedBox(height: 6),

            // Highlighted embedded quote text
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _buildHighlightedText(widget.quoteText, widget.accentColor),
                      if (widget.author != null &&
                          widget.author!.isNotEmpty &&
                          widget.author != 'ZeroSmoke' &&
                          widget.author != 'Unknown') ...<Widget>[
                        const SizedBox(height: 8),
                        Text(
                          "— ${widget.author}",
                          style: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFF94A3B8),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Subtle Footer with countdown
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(
                  Icons.touch_app_rounded,
                  size: 13,
                  color: Color(0xFF64748B),
                ),
                const SizedBox(width: 4),
                AnimatedBuilder(
                  animation: _countdownController,
                  builder: (BuildContext context, Widget? child) {
                    final int secondsLeft = (8 * (1.0 - _countdownController.value)).ceil().clamp(0, 8);
                    return Text(
                      "Sayaca geçmek için dokun... (${secondsLeft}s)",
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF64748B),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  /// Splits quote text into words and applies accent color + heavy weight to key words
  Widget _buildHighlightedText(String text, Color accent) {
    final List<String> words = text.split(RegExp(r'\s+'));
    final Set<String> stopWords = <String>{
      've', 'ile', 'bir', 'bu', 'de', 'da', 'her', 'için', 'gibi',
      'olan', 'ne', 'mi', 'mu', 'mı', 'mü', 'ama', 'fakat', 'veya',
      'ise', 'ya', 'en', 'tek', 'çok', 'daha', 'ki', 'sen', 'ben',
      'biz', 'siz', 'o', 'sonra', 'kadar', 'bile'
    };

    final List<InlineSpan> spans = <InlineSpan>[];

    for (int i = 0; i < words.length; i++) {
      final String word = words[i];
      final String cleanWord = word.replaceAll(RegExp(r'[^\w\sğüşıöçĞÜŞİÖÇ]', unicode: true), '').toLowerCase();

      final bool isHighlight = cleanWord.length >= 4 && !stopWords.contains(cleanWord);

      spans.add(
        TextSpan(
          text: word + (i < words.length - 1 ? ' ' : ''),
          style: isHighlight
              ? GoogleFonts.plusJakartaSans(
                  color: accent,
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                  height: 1.45,
                  shadows: <Shadow>[
                    Shadow(
                      color: accent.withValues(alpha: 0.45),
                      blurRadius: 10,
                    ),
                  ],
                )
              : GoogleFonts.plusJakartaSans(
                  color: const Color(0xFF94A3B8), // Steel Grey
                  fontWeight: FontWeight.w600,
                  fontSize: 17,
                  height: 1.45,
                ),
        ),
      );
    }

    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(children: spans),
    );
  }
}
