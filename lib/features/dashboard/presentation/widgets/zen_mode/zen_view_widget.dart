import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'breathing_text_widget.dart';
import 'reveal_text_widget.dart';

/// The complete Zen Recovery Mode View widget.
///
/// Features a 3D transparent frosted glass container, continuous breathing
/// animation on the primary slogan, a dynamic random sub-quote loaded from
/// `assets/tactical_quotes.json`, and a minimalist modern return orb button.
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
      "Her gün yeni bir başlangıçtır; dünkü hataların bugünkü kararlarını yönetmesine izin verme.";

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
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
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
                  // Zen Icon Badge
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.accentColor.withOpacity(0.15),
                      border: Border.all(
                        color: widget.accentColor.withOpacity(0.5),
                        width: 1.2,
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: widget.accentColor.withOpacity(0.25),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.spa_rounded,
                      color: widget.accentColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 1. Breathing Primary Slogan Component
                  BreathingTextWidget(
                    accentColor: widget.accentColor,
                  ),

                  const SizedBox(height: 24),

                  // Divider Line
                  Container(
                    width: 60,
                    height: 2,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 2. Reveal Sub-text Component (Random quote loaded from tactical_quotes.json)
                  RevealTextWidget(
                    key: ValueKey<String>(_randomQuote),
                    text: _randomQuote,
                  ),

                  const SizedBox(height: 32),

                  // 3. Minimalist Modern Return Orb Button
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
