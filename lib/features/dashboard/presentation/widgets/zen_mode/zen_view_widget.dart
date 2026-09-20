import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'breathing_text_widget.dart';

/// The complete Zen Recovery Mode View widget.
///
/// Single unified 3D transparent frosted glass container featuring:
/// - App Logo
/// - Breathing Primary Slogan ("DUMANI BIRAK, ÖZGÜRCE NEFES AL.")
/// - Sleek Glass Divider Line
/// - Wall Stencil Poster style random quote from `tactical_quotes.json`
/// - Minimalist Dashboard Return Orb Button at bottom.
class ZenViewWidget extends StatefulWidget {
  final Color accentColor;
  final VoidCallback? onReturnToDashboard;

  const ZenViewWidget({
    super.key,
    this.accentColor = const Color(0xFF00E5FF),
    this.onReturnToDashboard,
  });

  @override
  State<ZenViewWidget> createState() => _ZenViewWidgetState();
}

class _ZenViewWidgetState extends State<ZenViewWidget> {
  String _randomQuote =
      "DİSİPLİN, HEDEFLER İLE BAŞARI ARASINDAKİ KÖPRÜDÜR.";

  @override
  void initState() {
    super.initState();
    _loadRandomQuote();
  }

  /// Asynchronously loads a random motivational quote from `assets/tactical_quotes.json`
  Future<void> _loadRandomQuote() async {
    try {
      final String jsonString =
          await rootBundle.loadString('assets/tactical_quotes.json');
      final dynamic decoded = json.decode(jsonString);
      if (decoded is List && decoded.isNotEmpty) {
        final math.Random random = math.Random();
        final dynamic item = decoded[random.nextInt(decoded.length)];
        if (item is Map) {
          final String quote =
              (item['text'] ?? item['tr'] ?? item['en'] ?? '').toString().trim();
          if (quote.isNotEmpty && mounted) {
            setState(() {
              _randomQuote = quote;
            });
          }
        }
      }
    } catch (e) {
      debugPrint("ZenViewWidget: Error loading quotes: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              decoration: BoxDecoration(
                // 3D Glass Specular Reflection Gradient
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    Colors.white.withOpacity(0.20),
                    Colors.white.withOpacity(0.04),
                    const Color(0xFF0F172A).withOpacity(0.40),
                  ],
                  stops: const <double>[0.0, 0.45, 1.0],
                ),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: Colors.white.withOpacity(0.25),
                  width: 1.5,
                ),
                boxShadow: <BoxShadow>[
                  // Deep 3D Drop Shadow
                  BoxShadow(
                    color: Colors.black.withOpacity(0.45),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                  // Outer Ambient Accent Glow
                  BoxShadow(
                    color: widget.accentColor.withOpacity(0.20),
                    blurRadius: 32,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  // 1. App Logo Icon Badge with Glass Border & Glow
                  Container(
                    width: 52,
                    height: 52,
                    padding: const EdgeInsets.all(3.0),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withOpacity(0.35),
                      border: Border.all(
                        color: widget.accentColor.withOpacity(0.6),
                        width: 1.5,
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: widget.accentColor.withOpacity(0.3),
                          blurRadius: 14,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/app_icon.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Image.asset(
                          'assets/icon.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Icon(
                            Icons.spa_rounded,
                            color: widget.accentColor,
                            size: 26,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 2. Main Breathing Primary Slogan Component
                  BreathingTextWidget(
                    accentColor: widget.accentColor,
                  ),

                  const SizedBox(height: 20),

                  // 3. Sleek Glass Divider Line
                  Container(
                    width: 80,
                    height: 1.5,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 4. Wall Stencil Poster Quote Component
                  WallStencilQuoteWidget(
                    quote: _randomQuote,
                  ),

                  const SizedBox(height: 28),

                  // 5. Minimalist Modern Return Orb Button
                  if (widget.onReturnToDashboard != null)
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          widget.onReturnToDashboard!();
                        },
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.08),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.20),
                              width: 1.2,
                            ),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.dashboard_rounded,
                              size: 20,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Renders a motivational quote in a Wall Stencil / Poster style with UPPERCASE text
/// and key words highlighted in different vibrant neon colors.
class WallStencilQuoteWidget extends StatelessWidget {
  final String quote;

  const WallStencilQuoteWidget({
    super.key,
    required this.quote,
  });

  static const List<Color> _neonAccentColors = <Color>[
    Color(0xFF00E5FF), // Neon Cyan
    Color(0xFFFF007F), // Neon Magenta
    Color(0xFF00FF66), // Neon Green
    Color(0xFFFFD200), // Neon Gold
    Color(0xFF9D4EDD), // Neon Purple
  ];

  @override
  Widget build(BuildContext context) {
    final String uppercaseQuote = quote.trim().toUpperCase();
    final List<String> words = uppercaseQuote.split(RegExp(r'\s+'));

    int colorIndex = 0;
    final List<InlineSpan> spans = <InlineSpan>[];

    for (int i = 0; i < words.length; i++) {
      final String word = words[i];
      final String cleanWord = word.replaceAll(RegExp(r'[^\wÇĞİÖŞÜçğıöşü]'), '');

      // Highlight key words (length >= 4 and not short connector words)
      final bool isKeyWord = cleanWord.length >= 4 &&
          !const <String>['VEYA', 'VEBA', 'GİBİ', 'İÇİN', 'İLE', 'HER', 'BİR']
              .contains(cleanWord);

      if (isKeyWord) {
        final Color highlightColor =
            _neonAccentColors[colorIndex % _neonAccentColors.length];
        colorIndex++;

        spans.add(
          TextSpan(
            text: '$word ',
            style: GoogleFonts.montserrat(
              color: highlightColor,
              fontSize: 19,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
              shadows: <Shadow>[
                Shadow(
                  color: highlightColor.withOpacity(0.65),
                  blurRadius: 10,
                ),
              ],
            ),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: '$word ',
            style: GoogleFonts.montserrat(
              color: const Color(0xFFF1F5F9),
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
        );
      }
    }

    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(children: spans),
    );
  }
}
