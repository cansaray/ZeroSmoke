import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// A reusable, highly-responsive animated water tracking button featuring:
/// 1. Touch: HapticFeedback.mediumImpact() on touch down.
/// 2. Sight: Animated neon glow border and high blur/spread shadow box upon touch.
/// 3. Sound: Triggering audio callback on successful activation.
class CustomAnimatedWaterButton extends StatefulWidget {
  final String label;
  final String? subtitle;
  final IconData? icon;
  final Color accentColor;
  final VoidCallback onTap;
  final EdgeInsetsGeometry? padding;
  final bool isExpanded;

  const CustomAnimatedWaterButton({
    super.key,
    required this.label,
    this.subtitle,
    this.icon,
    required this.accentColor,
    required this.onTap,
    this.padding,
    this.isExpanded = true,
  });

  @override
  State<CustomAnimatedWaterButton> createState() =>
      _CustomAnimatedWaterButtonState();
}

class _CustomAnimatedWaterButtonState extends State<CustomAnimatedWaterButton> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails details) {
    HapticFeedback.mediumImpact();
    setState(() {
      _isPressed = true;
    });
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() {
      _isPressed = false;
    });
    widget.onTap();
  }

  void _handleTapCancel() {
    setState(() {
      _isPressed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Widget buttonContent = GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        padding: widget.padding ??
            const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: widget.accentColor.withOpacity(_isPressed ? 0.22 : 0.10),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isPressed
                ? widget.accentColor
                : widget.accentColor.withOpacity(0.40),
            width: _isPressed ? 1.8 : 1.0,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: widget.accentColor.withOpacity(_isPressed ? 0.65 : 0.0),
              blurRadius: _isPressed ? 20.0 : 0.0,
              spreadRadius: _isPressed ? 3.5 : 0.0,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (widget.icon != null) ...<Widget>[
              Icon(widget.icon, color: widget.accentColor, size: 26),
              const SizedBox(height: 6),
            ],
            Text(
              widget.label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
            if (widget.subtitle != null) ...<Widget>[
              const SizedBox(height: 2),
              Text(
                widget.subtitle!,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Colors.white54,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    if (widget.isExpanded) {
      return Expanded(child: buttonContent);
    }
    return buttonContent;
  }
}
