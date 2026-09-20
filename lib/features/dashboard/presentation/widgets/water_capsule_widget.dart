import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// A premium 3D Glassmorphism vertical Stadium Capsule water tracking widget
/// designed for 1-tap direct controls and dynamic 3D liquid filling visualization.
class WaterCapsuleWidget extends StatelessWidget {
  final double currentLiters;
  final double targetLiters;
  final VoidCallback onAddPressed;
  final VoidCallback onRemovePressed;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double? width;
  final double? height;

  const WaterCapsuleWidget({
    super.key,
    required this.currentLiters,
    this.targetLiters = 3.0,
    required this.onAddPressed,
    required this.onRemovePressed,
    this.onTap,
    this.onLongPress,
    this.width,
    this.height = 230.0,
  });

  @override
  Widget build(BuildContext context) {
    final double safeTarget = targetLiters > 0 ? targetLiters : 3.0;
    final double fillRatio = (currentLiters / safeTarget).clamp(0.0, 1.0);
    final int percentage = (fillRatio * 100).round();

    const Color cyanAccent = Color(0xFF00E5FF);

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        width: width,
        height: height,
        constraints: const BoxConstraints(minHeight: 190, minWidth: 125),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(60), // Stadium Capsule Shape
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(60),
                // 3D Glass Specular Reflection Gradient
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withOpacity(0.18),
                    Colors.white.withOpacity(0.04),
                    const Color(0xFF0F172A).withOpacity(0.35),
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
                border: Border.all(
                  color: Colors.white.withOpacity(0.25),
                  width: 1.5,
                ),
                boxShadow: [
                  // Deep 3D Drop Shadow
                  BoxShadow(
                    color: Colors.black.withOpacity(0.45),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                  // Outer Ambient Neon Glow
                  BoxShadow(
                    color: cyanAccent.withOpacity(0.18),
                    blurRadius: 28,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // 1. 3D Liquid Tank Fill Level
                  if (fillRatio > 0)
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          widthFactor: 1.0,
                          heightFactor: fillRatio,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  const Color(0xFF0369A1), // Deep oceanic blue
                                  const Color(0xFF0284C7), // Vibrant water cyan
                                  const Color(0xFF38BDF8).withOpacity(0.85), // Surface liquid glow
                                ],
                              ),
                              borderRadius: BorderRadius.vertical(
                                bottom: const Radius.circular(58),
                                top: fillRatio >= 0.95
                                    ? const Radius.circular(58)
                                    : Radius.zero,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  // 2. Liquid Surface Meniscus Wave Line Highlight
                  if (fillRatio > 0 && fillRatio < 1.0)
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          widthFactor: 1.0,
                          heightFactor: fillRatio,
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: Container(
                              height: 2.5,
                              decoration: BoxDecoration(
                                color: const Color(0xFF7DD3FC),
                                boxShadow: [
                                  BoxShadow(
                                    color: cyanAccent.withOpacity(0.9),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  // 3. Top Specular Glass Shine Arc Overlay
                  Positioned(
                    top: 0,
                    left: 20,
                    right: 20,
                    child: Container(
                      height: 18,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withOpacity(0.35),
                            Colors.white.withOpacity(0.0),
                          ],
                        ),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(50),
                        ),
                      ),
                    ),
                  ),

                  // 4. Capsule Controls & Data Display
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // TOP CONTROL: 3D '+' Add Glass Button
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              onAddPressed();
                            },
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    cyanAccent.withOpacity(0.32),
                                    Colors.cyan.withOpacity(0.12),
                                  ],
                                ),
                                border: Border.all(
                                  color: cyanAccent.withOpacity(0.6),
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: cyanAccent.withOpacity(0.25),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.add_rounded,
                                color: cyanAccent,
                                size: 22,
                              ),
                            ),
                          ),
                        ),

                        // CENTER DISPLAY: Water Drop + Label + Value + % Badge
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.water_drop_rounded,
                              color: cyanAccent,
                              size: 22,
                              shadows: [
                                Shadow(
                                  color: cyanAccent,
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "SU TAKİBİ",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white70,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                "${currentLiters.toStringAsFixed(1)} / ${safeTarget.toStringAsFixed(1)} L",
                                style: GoogleFonts.jetBrainsMono(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  fontFeatures: const [
                                    ui.FontFeature.tabularFigures()
                                  ],
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withOpacity(0.6),
                                      offset: const Offset(1, 1),
                                      blurRadius: 3,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: cyanAccent.withOpacity(0.3),
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                "%$percentage",
                                style: GoogleFonts.plusJakartaSans(
                                  color: cyanAccent,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),

                        // BOTTOM CONTROL: 3D '-' Remove Glass Button
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              onRemovePressed();
                            },
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.redAccent.withOpacity(0.28),
                                    Colors.red.withOpacity(0.08),
                                  ],
                                ),
                                border: Border.all(
                                  color: Colors.redAccent.withOpacity(0.5),
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.redAccent.withOpacity(0.20),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.remove_rounded,
                                color: Colors.redAccent,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      ],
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
