import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// A custom animated text widget that performs a smooth fade-in-up reveal
/// animation over 800ms when mounted.
class RevealTextWidget extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final Duration duration;

  const RevealTextWidget({
    super.key,
    required this.text,
    this.style,
    this.duration = const Duration(milliseconds: 800),
  });

  @override
  State<RevealTextWidget> createState() => _RevealTextWidgetState();
}

class _RevealTextWidgetState extends State<RevealTextWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _revealController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _revealController,
        curve: Curves.easeOutCubic,
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.25), // Slides up from slightly below
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _revealController,
        curve: Curves.easeOutCubic,
      ),
    );

    // Trigger initial reveal sequence
    _revealController.forward();
  }

  @override
  void dispose() {
    _revealController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final defaultStyle = GoogleFonts.plusJakartaSans(
      color: const Color(0xFFCBD5E1),
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.5,
      letterSpacing: 0.4,
    );

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Text(
          widget.text,
          textAlign: TextAlign.center,
          style: widget.style ?? defaultStyle,
        ),
      ),
    );
  }
}
