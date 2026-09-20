import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../core/localization/locale_provider.dart';
import '../../../../../core/models/quote.dart';
import '../../../../../core/services/quote_service.dart';
import 'breathing_text_widget.dart';

/// Clean Zen Recovery Mode View widget.
///
/// Refined, frameless, clutter-free Zen interface featuring:
/// - Human-rhythm organic breathing App Logo (4-second pulse loop)
/// - Breathing Primary Slogan
/// - 0.5px Gradient Divider fading out at edges
/// - Clean white typography (height: 1.5, sentence case, zero neon noise)
/// - Minimalist Dashboard Return Orb Button
class ZenViewWidget extends ConsumerStatefulWidget {
  final Color accentColor;
  final VoidCallback? onReturnToDashboard;

  const ZenViewWidget({
    super.key,
    this.accentColor = const Color(0xFF00E5FF),
    this.onReturnToDashboard,
  });

  @override
  ConsumerState<ZenViewWidget> createState() => _ZenViewWidgetState();
}

class _ZenViewWidgetState extends ConsumerState<ZenViewWidget>
    with TickerProviderStateMixin {
  late final AnimationController _breathingIconController;
  late final Animation<double> _iconScaleAnimation;
  late final Animation<double> _iconGlowAnimation;

  String _quoteText = "Disiplin, hedefler ile başarı arasındaki köprüdür.";
  String? _quoteAuthor;

  @override
  void initState() {
    super.initState();

    // Organik İkonografi: 4 saniyelik insan nefes ritmi (2s genleşme + 2s daralma)
    _breathingIconController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _iconScaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(
        parent: _breathingIconController,
        curve: Curves.easeInOut,
      ),
    );

    _iconGlowAnimation = Tween<double>(begin: 8.0, end: 24.0).animate(
      CurvedAnimation(
        parent: _breathingIconController,
        curve: Curves.easeInOut,
      ),
    );

    _loadRandomQuote();
  }

  @override
  void dispose() {
    _breathingIconController.dispose();
    super.dispose();
  }

  /// Asynchronously loads a random localized quote via [QuoteService].
  Future<void> _loadRandomQuote() async {
    try {
      final QuoteService quoteService = ref.read(quoteServiceProvider);
      final Quote? quoteObj = await quoteService.getRandomQuote();
      if (quoteObj != null && mounted) {
        setState(() {
          _quoteText = _formatSentenceCase(quoteObj.text);
          _quoteAuthor = quoteObj.author.isNotEmpty ? quoteObj.author : null;
        });
      }
    } catch (e) {
      debugPrint("ZenViewWidget: Error loading localized quote: $e");
    }
  }

  /// Converts ALL-CAPS or raw text to clean sentence case.
  String _formatSentenceCase(String text) {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) return trimmed;
    if (trimmed == trimmed.toUpperCase()) {
      final String lower = trimmed.toLowerCase();
      return lower[0].toUpperCase() + lower.substring(1);
    }
    return trimmed[0].toUpperCase() + trimmed.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(localeProvider, (previous, next) {
      _loadRandomQuote();
    });

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // 1. Organik İkonografi: Dairesel çerçevesiz, 4 saniyelik nefes alan logo
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _breathingIconController,
                builder: (BuildContext context, Widget? child) {
                  final double scale = _iconScaleAnimation.value;
                  final double glowRadius = _iconGlowAnimation.value;

                  return Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: widget.accentColor.withOpacity(0.35),
                            blurRadius: glowRadius,
                            spreadRadius: 2,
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
                              size: 32,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            // 2. Slogan Metni (Nefes Alma Ritmi)
            BreathingTextWidget(
              accentColor: widget.accentColor,
            ),

            const SizedBox(height: 24),

            // 3. İnce Ayırıcı: 0.5px genişliğinde, merkezden uçlara şeffaflaşan çizgi
            Container(
              width: 140,
              height: 0.5,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    Colors.transparent,
                    Colors.white.withOpacity(0.35),
                    Colors.transparent,
                  ],
                  stops: const <double>[0.0, 0.5, 1.0],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 4. Temiz, Renk Disiplinli ve Nefes Alan Tipografi
            RepaintBoundary(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    _quoteText,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      height: 1.5, // Tipografik nefes alanı
                      letterSpacing: 0.3,
                    ),
                  ),
                  if (_quoteAuthor != null) ...<Widget>[
                    const SizedBox(height: 10),
                    Text(
                      "— $_quoteAuthor",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white54,
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        fontStyle: FontStyle.italic,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 32),

            // 5. Minimalist Return Orb Button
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
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.08),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.18),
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
    );
  }
}
