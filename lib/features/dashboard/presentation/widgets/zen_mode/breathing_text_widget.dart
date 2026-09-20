import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// A custom animated widget that renders a static top line and a dynamic
/// breathing slogan below it.
///
/// Features a continuous 4-second rhythm (scale up by ~5% & glow pulsation)
/// to simulate a calm breathing pattern.
class BreathingTextWidget extends StatefulWidget {
  final String staticText;
  final String breathingText;
  final Color accentColor;
  final double staticFontSize;
  final double breathingFontSize;

  const BreathingTextWidget({
    super.key,
    this.staticText = "DUMANI BIRAK,",
    this.breathingText = "ÖZGÜRCE NEFES AL.",
    this.accentColor = const Color(0xFF00E5FF),
    this.staticFontSize = 16.0,
    this.breathingFontSize = 20.0,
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Static Slogan Top Line
        Text(
          widget.staticText,
          textAlign: TextAlign.center,
          style: GoogleFonts.montserrat(
            color: const Color(0xFFE2E8F0),
            fontSize: widget.staticFontSize,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 8),

        // Continuous Breathing Dynamic Slogan
        AnimatedBuilder(
          animation: _breathingController,
          builder: (BuildContext context, Widget? child) {
            final double scale = _scaleAnimation.value;
            final double glowRadius = _glowAnimation.value;

            return Transform.scale(
              scale: scale,
              child: Text(
                widget.breathingText,
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  color: widget.accentColor,
                  fontSize: widget.breathingFontSize,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                  height: 1.2,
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
            );
          },
        ),
      ],
    );
  }
}
