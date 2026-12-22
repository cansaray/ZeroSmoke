import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Static Bento Card for Dashboard Metrics with click handler
class BentoCard extends StatelessWidget {
  final String title;
  final String value;
  final Color accentColor;
  final IconData? icon;
  final String? subtitle;
  final VoidCallback? onTap;

  const BentoCard({
    super.key,
    required this.title,
    required this.value,
    required this.accentColor,
    this.icon,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: "$title: $value",
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF131B26).withValues(alpha: 0.86),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.30),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: 0.10),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        title,
                        maxLines: 1,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 9.0,
                          fontWeight: FontWeight.w700,
                          color: Colors.white54,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ),
                  if (icon != null) ...[
                    const SizedBox(width: 4),
                    Icon(
                      icon,
                      size: 13,
                      color: accentColor.withValues(alpha: 0.85),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.center,
                    child: Text(
                      value,
                      style: GoogleFonts.rajdhani(
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -0.2,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 1),
                Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      subtitle!,
                      maxLines: 1,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9.0,
                        fontWeight: FontWeight.w600,
                        color: accentColor.withValues(alpha: 0.82),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
