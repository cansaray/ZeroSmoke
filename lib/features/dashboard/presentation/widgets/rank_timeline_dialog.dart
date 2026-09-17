import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class RankTimelineItem {
  final String title;
  final String phaseName;
  final int requiredDays;
  final String durationText;
  final IconData icon;
  final Color color;

  const RankTimelineItem({
    required this.title,
    required this.phaseName,
    required this.requiredDays,
    required this.durationText,
    required this.icon,
    required this.color,
  });
}

final List<RankTimelineItem> rankTimelineItems = <RankTimelineItem>[
  const RankTimelineItem(
    title: "BAŞLANGIÇ",
    phaseName: "İlk Adım & Kararlılık",
    requiredDays: 0,
    durationText: "0 - 24 Saat",
    icon: Icons.electric_bolt_rounded,
    color: Color(0xFF38BDF8),
  ),
  const RankTimelineItem(
    title: "DİRİLİŞ",
    phaseName: "Detoks & Biyolojik Yenilenme",
    requiredDays: 1,
    durationText: "1 - 30 Gün",
    icon: Icons.bolt_rounded,
    color: Color(0xFF10B981),
  ),
  const RankTimelineItem(
    title: "SAVAŞÇI",
    phaseName: "Hücresel Rejenerasyon",
    requiredDays: 30,
    durationText: "30 - 270 Gün",
    icon: Icons.shield_rounded,
    color: Color(0xFF6366F1),
  ),
  const RankTimelineItem(
    title: "USTA ZİHİN",
    phaseName: "Zihinsel Ustalık",
    requiredDays: 270,
    durationText: "270 - 1095 Gün",
    icon: Icons.workspace_premium_rounded,
    color: Color(0xFFE2E8F0),
  ),
  const RankTimelineItem(
    title: "YÜKSELİŞ",
    phaseName: "Kalıcı Özgürlük",
    requiredDays: 1095,
    durationText: "1095+ Gün (3+ Yıl)",
    icon: Icons.military_tech_rounded,
    color: Color(0xFFF59E0B),
  ),
];

/// Triggers the Glassmorphism Rank Timeline Dialog
void showRankTimelineDialog(BuildContext context, int currentDays) {
  HapticFeedback.lightImpact();
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: "Rank Timeline",
    barrierColor: Colors.black.withValues(alpha: 0.65),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (BuildContext context, Animation<double> anim1, Animation<double> anim2) {
      return const SizedBox.shrink();
    },
    transitionBuilder: (BuildContext context, Animation<double> anim, Animation<double> secondaryAnim, Widget child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(
            CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
          ),
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 380),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B0E14).withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFF2A3445),
                      width: 1.2,
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 25,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      // Header Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF00D4FF).withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.military_tech_rounded,
                                  color: Color(0xFF00D4FF),
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "RÜTBE GEÇMİŞİ",
                                style: GoogleFonts.plusJakartaSans(
                                  color: const Color(0xFF8E9EB5),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: Color(0xFF8E9EB5),
                              size: 20,
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Timeline Items List
                      Column(
                        children: List<Widget>.generate(rankTimelineItems.length, (int index) {
                          final RankTimelineItem item = rankTimelineItems[index];
                          final bool isAchieved = currentDays >= item.requiredDays;
                          final bool isLast = index == rankTimelineItems.length - 1;

                          // Check if this is the current active rank
                          bool isCurrentRank = false;
                          if (isAchieved) {
                            if (isLast) {
                              isCurrentRank = true;
                            } else {
                              isCurrentRank = currentDays < rankTimelineItems[index + 1].requiredDays;
                            }
                          }

                          return _buildTimelineRow(
                            item: item,
                            isAchieved: isAchieved,
                            isCurrentRank: isCurrentRank,
                            isLast: isLast,
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

Widget _buildTimelineRow({
  required RankTimelineItem item,
  required bool isAchieved,
  required bool isCurrentRank,
  required bool isLast,
}) {
  final Color statusColor = isAchieved ? (isCurrentRank ? const Color(0xFF00D4FF) : item.color) : const Color(0xFF334155);
  final Color textColor = isAchieved ? Colors.white : const Color(0xFF334155);
  final Color subtextColor = isAchieved ? const Color(0xFF8E9EB5) : const Color(0xFF334155);

  return IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // Left Column: Status Icon/Dot + Connecting Vertical Line
        Column(
          children: <Widget>[
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: statusColor.withValues(alpha: 0.15),
                border: Border.all(
                  color: statusColor.withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
              child: Icon(
                isAchieved ? Icons.check_circle_rounded : Icons.lock_outline_rounded,
                size: 16,
                color: statusColor,
              ),
            ),
            if (!isLast)
              Expanded(
                child: Container(
                  width: 2,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  color: isAchieved ? statusColor.withValues(alpha: 0.35) : const Color(0xFF1E293B),
                ),
              ),
          ],
        ),
        const SizedBox(width: 12),

        // Middle/Right Column: Rank Details & Current Badge
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Text(
                            item.title,
                            style: GoogleFonts.rajdhani(
                              color: textColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (isCurrentRank)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF00D4FF).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: const Color(0xFF00D4FF).withValues(alpha: 0.5),
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                "MEVCUT",
                                style: GoogleFonts.plusJakartaSans(
                                  color: const Color(0xFF00D4FF),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 9,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "${item.phaseName} • ${item.durationText}",
                        style: GoogleFonts.plusJakartaSans(
                          color: subtextColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
