import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../domain/models/zen_slogan.dart';

/// A custom animated slogan widget rendering dynamic JSON-based Zen slogans
/// using RichText, continuous 4-second breathing scale rhythm, and smooth
/// fade transitions (AnimatedSwitcher).
class BreathingTextWidget extends StatefulWidget {
  final ZenSlogan? slogan;
  final Color accentColor;
  final VoidCallback? onRefresh;

  const BreathingTextWidget({
    super.key,
    this.slogan,
    this.accentColor = const Color(0xFF00E5FF),
    this.onRefresh,
  });

  @override
  State<BreathingTextWidget> createState() => _BreathingTextWidgetState();
}

class _BreathingTextWidgetState extends State<BreathingTextWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breathingController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    // 4-second full cycle (2s expand + 2s contract)
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(
        parent: _breathingController,
        curve: Curves.easeInOut,
      ),
    );

    _glowAnimation = Tween<double>(begin: 8.0, end: 22.0).animate(
      CurvedAnimation(
        parent: _breathingController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _breathingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ZenSlogan slogan = widget.slogan ??
        const ZenSlogan(
          id: 1,
          prefix: "ZİHNİNİ TEMİZLE,",
          highlight: "KONTROLÜ ELE AL.",
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // AnimatedSwitcher for smooth fade transitions when slogan changes
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          switchInCurve: Curves.easeIn,
          switchOutCurve: Curves.easeOut,
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.95, end: 1.0).animate(animation),
                child: child,
              ),
            );
          },
          child: AnimatedBuilder(
            key: ValueKey<int>(slogan.id),
            animation: _breathingController,
            builder: (BuildContext context, Widget? child) {
              final double scale = _scaleAnimation.value;
              final double glowRadius = _glowAnimation.value;

              return Transform.scale(
                scale: scale,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: Text.rich(
                    TextSpan(
                      children: <InlineSpan>[
                        // Prefix: Düz beyaz (Colors.white), standart/ince font
                        TextSpan(
                          text: "${slogan.prefix}\n",
                          style: GoogleFonts.montserrat(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                            height: 1.4,
                          ),
                        ),
                        // Highlight: Tema rengi (accentColor), kalın (Bold) font & parlaklık
                        TextSpan(
                          text: slogan.highlight,
                          style: GoogleFonts.montserrat(
                            color: widget.accentColor,
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.4,
                            height: 1.4,
                            shadows: <Shadow>[
                              Shadow(
                                color: widget.accentColor.withOpacity(0.65),
                                blurRadius: glowRadius,
                              ),
                              Shadow(
                                color: Colors.black.withOpacity(0.8),
                                offset: const Offset(1, 2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
