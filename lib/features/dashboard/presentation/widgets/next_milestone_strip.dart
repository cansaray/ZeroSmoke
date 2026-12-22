import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/features/dashboard/models/health_milestone.dart';

/// Compact live progress strip displaying the next unachieved health milestone
/// with remaining time and percentage.
class NextMilestoneStrip extends StatelessWidget {
  final Duration duration;
  final Color accentColor;
  final String langCode;
  final void Function(HealthMilestone milestone, int percentage) onTapMilestone;

  const NextMilestoneStrip({
    super.key,
    required this.duration,
    required this.accentColor,
    required this.langCode,
    required this.onTapMilestone,
  });

  String _formatRemainingDuration(Duration remaining, bool isTr) {
    if (remaining <= Duration.zero) return isTr ? 'Tamamlandı' : 'Completed';
    if (remaining.inDays >= 365) {
      final int years = remaining.inDays ~/ 365;
      return isTr ? '$years yıl kaldı' : '${years}y left';
    }
    if (remaining.inDays >= 30) {
      final int months = remaining.inDays ~/ 30;
      return isTr ? '$months ay kaldı' : '${months}mo left';
    }
    if (remaining.inDays >= 1) {
      return isTr ? '${remaining.inDays} gün kaldı' : '${remaining.inDays}d left';
    }
    if (remaining.inHours >= 1) {
      final int h = remaining.inHours;
      final int m = remaining.inMinutes % 60;
      return isTr ? '${h}s ${m}dk kaldı' : '${h}h ${m}m left';
    }
    if (remaining.inMinutes >= 1) {
      return isTr ? '${remaining.inMinutes} dk kaldı' : '${remaining.inMinutes}m left';
    }
    return isTr ? '${remaining.inSeconds} sn kaldı' : '${remaining.inSeconds}s left';
  }

  @override
  Widget build(BuildContext context) {
    final bool isTr = langCode == 'tr';
    HealthMilestone? nextMilestone;
    double progress = 1.0;

    for (final HealthMilestone m in milestones) {
      final double p = m.getProgress(duration);
      if (p < 1.0) {
        nextMilestone = m;
        progress = p;
        break;
      }
    }

    if (nextMilestone == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFF10B981).withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.35)),
        ),
        child: Row(
          children: <Widget>[
            const Icon(Icons.verified_rounded, size: 16, color: Color(0xFF10B981)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isTr ? 'Tüm sağlık hedefleri tamamlandı!' : 'All health milestones achieved!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final HealthMilestone target = nextMilestone;
    final int pctInt = (progress * 100).clamp(0, 99).toInt();
    final Duration remaining = target.duration - duration;
    final String remainingText = _formatRemainingDuration(remaining, isTr);

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTapMilestone(target, pctInt);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFF131B26).withValues(alpha: 0.84),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accentColor.withValues(alpha: 0.30)),
        ),
        child: Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(target.icon, size: 14, color: accentColor),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          target.getLocalizedTitle(langCode),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white.withValues(alpha: 0.92),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        remainingText,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: accentColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.03, 1.0),
                      minHeight: 3.5,
                      backgroundColor: Colors.white.withValues(alpha: 0.10),
                      valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              isTr ? '%$pctInt' : '$pctInt%',
              style: GoogleFonts.rajdhani(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: accentColor,
                fontFeatures: const <ui.FontFeature>[
                  ui.FontFeature.tabularFigures(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
