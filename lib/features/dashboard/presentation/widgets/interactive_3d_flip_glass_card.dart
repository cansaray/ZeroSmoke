import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// A 3D flip glassmorphism card component with frosted glass backdrop,
/// accent-colored glow border, and interactive flip transition.
class Interactive3DFlipGlassCard extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color accentColor;
  final double? height;
  final double? fillProgress;
  final Color? fillColor;
  final Widget? backWidget;
  final VoidCallback? onLongPress;

  const Interactive3DFlipGlassCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.accentColor,
    this.height,
    this.fillProgress,
    this.fillColor,
    this.backWidget,
    this.onLongPress,
  });

  @override
  State<Interactive3DFlipGlassCard> createState() =>
      _Interactive3DFlipGlassCardState();
}

class _Interactive3DFlipGlassCardState extends State<Interactive3DFlipGlassCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flipController;
  bool _showFront = true;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    HapticFeedback.mediumImpact();
    if (_showFront) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
    setState(() {
      _showFront = !_showFront;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleFlip,
      onLongPress: widget.onLongPress,
      child: AnimatedBuilder(
        animation: _flipController,
        builder: (context, child) {
          final double angle = _flipController.value * math.pi;
          final bool isBack = _flipController.value >= 0.5;

          return SizedBox(
            height: widget.height ?? 115.0,
            child: Transform(
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001) // perspective
                ..rotateY(angle),
              alignment: Alignment.center,
              child: isBack
                  ? Transform(
                      transform: Matrix4.identity()..rotateY(math.pi),
                      alignment: Alignment.center,
                      child: _buildGlassContainer(
                        child: widget.backWidget ?? _buildDefaultBackSide(),
                      ),
                    )
                  : _buildGlassContainer(
                      child: _buildFrontSide(),
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGlassContainer({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: widget.accentColor.withOpacity(0.3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.accentColor.withOpacity(0.12),
                blurRadius: 18,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Stack(
            children: [
              if (_showFront &&
                  widget.fillProgress != null &&
                  widget.fillProgress! > 0.0)
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: FractionallySizedBox(
                      widthFactor: 1.0,
                      heightFactor: widget.fillProgress!.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              (widget.fillColor ?? widget.accentColor)
                                  .withOpacity(0.35),
                              (widget.fillColor ?? widget.accentColor)
                                  .withOpacity(0.08),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFrontSide() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(
              widget.icon,
              size: 18,
              color: widget.accentColor,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const Icon(
              Icons.flip_camera_android_rounded,
              size: 14,
              color: Colors.white38,
            ),
          ],
        ),
        const SizedBox(height: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            widget.value,
            maxLines: 1,
            softWrap: false,
            style: GoogleFonts.jetBrainsMono(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w900,
              fontFeatures: const [ui.FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDefaultBackSide() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(Icons.analytics_rounded, size: 16, color: widget.accentColor),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                "${widget.title} MİKRO-ANALİZ",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  color: widget.accentColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const Icon(Icons.flip_camera_android_rounded,
                size: 14, color: Colors.white38),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          "Dokunarak ön yüze dönün.",
          style:
              GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 11),
        ),
      ],
    );
  }
}
