import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Daily-limited, borderless "Motivational Wallpaper" widget in a
/// Wall Stencil/Neon style with random color cycling and a breathing glow effect.
class MotivationalPosterWidget extends StatefulWidget {
  final Color accentColor;
  final VoidCallback onDismiss;

  const MotivationalPosterWidget({
    super.key,
    required this.accentColor,
    required this.onDismiss,
  });

  @override
  State<MotivationalPosterWidget> createState() => _MotivationalPosterWidgetState();
}

class _MotivationalPosterWidgetState extends State<MotivationalPosterWidget>
    with TickerProviderStateMixin {
  late AnimationController _breathingController;
  late Animation<double> _glowAnimation;

  String _dynamicQuote = "";

  @override
  void initState() {
    super.initState();
    _loadRandomQuote();

    // VFX: Breathing Neon Glow (2s grow, 2s shrink = 4s full cycle)
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 10.0, end: 25.0).animate(
      CurvedAnimation(
        parent: _breathingController,
        curve: Curves.easeInOut,
      ),
    );
  }

  Future<void> _loadRandomQuote() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/tactical_quotes.json');
      final dynamic decoded = json.decode(jsonString);
      if (decoded is List && decoded.isNotEmpty) {
        final Random random = Random();
        final dynamic item = decoded[random.nextInt(decoded.length)];
        if (item is Map) {
          if (mounted) {
            setState(() {
              _dynamicQuote = (item['text'] ?? item['tr'] ?? item['en'] ?? '').toString().trim();
            });
          }
        }
      }
    } catch (e) {
      debugPrint("Error loading quotes: $e");
    }
  }

  @override
  void dispose() {
    _breathingController.dispose();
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
        color: Colors.transparent, // Raw wall stencil style: no borders
        child: Column(
          children: <Widget>[
            // Wall Stencil / Neon Text Slogan
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        "DUMANI BIRAK,",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.montserrat(
                          color: const Color(0xFFE2E8F0),
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AnimatedBuilder(
                        animation: _glowAnimation,
                        builder: (BuildContext context, Widget? child) {
                          final double currentBlur = _glowAnimation.value;
                          return Text(
                            "ÖZGÜRCE NEFES AL.",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.montserrat(
                              color: const Color(0xFF00D4FF),
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                              height: 1.15,
                              shadows: <Shadow>[
                                Shadow(
                                  color: const Color(0xFF00D4FF).withOpacity(0.5),
                                  blurRadius: currentBlur,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      if (_dynamicQuote.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Text(
                          _dynamicQuote,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFFCBD5E1),
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Footer tap icon with pulsing animation
            AnimatedBuilder(
              animation: _breathingController,
              builder: (BuildContext context, Widget? child) {
                final double scale = 1.0 + (_breathingController.value * 0.15);
                return Transform.scale(
                  scale: scale,
                  child: const Icon(
                    Icons.touch_app_rounded,
                    color: Color(0xFF64748B),
                    size: 24,
                  ),
                );
              },
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}
