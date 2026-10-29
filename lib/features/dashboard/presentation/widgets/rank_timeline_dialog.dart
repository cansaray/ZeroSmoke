import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/dynamic_translations.dart';

class RankTimelineItem {
  final int level;
  final String _title;
  final String _phaseName;
  final int requiredDays;
  final String durationText;
  final IconData icon;
  final Color color;

  String getLocalizedTitle(String langCode) {
    return DynamicTranslations.get(langCode, 'rank_${level}_t');
  }

  String getLocalizedPhaseName(String langCode) {
    return DynamicTranslations.get(langCode, 'rank_${level}_p');
  }

  String getLocalizedDurationText(String langCode) {
    final bool isEn = langCode == 'en';
    switch (level) {
      case 1:
        return isEn ? "0 - 24 Hours" : "0 - 24 Saat";
      case 2:
        return isEn ? "1 - 3 Days" : "1 - 3 Gün";
      case 3:
        return isEn ? "3 - 7 Days" : "3 - 7 Gün";
      case 4:
        return isEn ? "7 - 14 Days" : "7 - 14 Gün";
      case 5:
        return isEn ? "14 - 30 Days" : "14 - 30 Gün";
      case 6:
        return isEn ? "30 - 90 Days" : "30 - 90 Gün";
      case 7:
        return isEn ? "90 - 180 Days" : "90 - 180 Gün";
      case 8:
        return isEn ? "180 - 270 Days" : "180 - 270 Gün";
      case 9:
        return isEn ? "270 - 365 Days" : "270 - 365 Gün";
      case 10:
        return isEn ? "1 - 2 Years" : "1 - 2 Yıl";
      case 11:
        return isEn ? "2+ Years" : "2+ Yıl";
      default:
        return durationText;
    }
  }

  const RankTimelineItem({
    required this.level,
    required String title,
    required String phaseName,
    required this.requiredDays,
    required this.durationText,
    required this.icon,
    required this.color,
  })  : _title = title,
        _phaseName = phaseName;
}

final List<RankTimelineItem> rankTimelineItems = <RankTimelineItem>[
  const RankTimelineItem(
    level: 1,
    title: "BAŞLANGIÇ",
    phaseName: "İlk Adım",
    requiredDays: 0,
    durationText: "0 - 24 Saat",
    icon: Icons.electric_bolt_rounded,
    color: Color(0xFF38BDF8),
  ),
  const RankTimelineItem(
    level: 2,
    title: "DİRENİŞ",
    phaseName: "Zorlu Mücadele",
    requiredDays: 1,
    durationText: "1 - 3 Gün",
    icon: Icons.bolt_rounded,
    color: Color(0xFF38BDF8),
  ),
  const RankTimelineItem(
    level: 3,
    title: "ARINMA",
    phaseName: "Fiziksel Temizlik",
    requiredDays: 3,
    durationText: "3 - 7 Gün",
    icon: Icons.water_drop_rounded,
    color: Color(0xFF06B6D4),
  ),
  const RankTimelineItem(
    level: 4,
    title: "SAVAŞÇI",
    phaseName: "İrade Sınavı",
    requiredDays: 7,
    durationText: "7 - 14 Gün",
    icon: Icons.shield_rounded,
    color: Color(0xFF14B8A6),
  ),
  const RankTimelineItem(
    level: 5,
    title: "DİRİLİŞ",
    phaseName: "Hücresel Yenilenme",
    requiredDays: 14,
    durationText: "14 - 30 Gün",
    icon: Icons.eco_rounded,
    color: Color(0xFF10B981),
  ),
  const RankTimelineItem(
    level: 6,
    title: "YÜKSELİŞ",
    phaseName: "Zihinsel Berraklık",
    requiredDays: 30,
    durationText: "30 - 90 Gün",
    icon: Icons.military_tech_rounded,
    color: Color(0xFF3B82F6),
  ),
  const RankTimelineItem(
    level: 7,
    title: "EGEMENLİK",
    phaseName: "Bedensel Hâkimiyet",
    requiredDays: 90,
    durationText: "90 - 180 Gün",
    icon: Icons.workspace_premium_rounded,
    color: Color(0xFF6366F1),
  ),
  const RankTimelineItem(
    level: 8,
    title: "SAF NEFES",
    phaseName: "Derin Ustalık",
    requiredDays: 180,
    durationText: "180 - 270 Gün",
    icon: Icons.diamond_rounded,
    color: Color(0xFFE2E8F0),
  ),
  const RankTimelineItem(
    level: 9,
    title: "KORUYUCU",
    phaseName: "Kalıcı Disiplin",
    requiredDays: 270,
    durationText: "270 - 365 Gün",
    icon: Icons.shield_moon_rounded,
    color: Color(0xFFF59E0B),
  ),
  const RankTimelineItem(
    level: 10,
    title: "ÇELİK İRADE",
    phaseName: "Sarsılmaz Karakter",
    requiredDays: 365,
    durationText: "1 - 2 Yıl",
    icon: Icons.local_fire_department_rounded,
    color: Color(0xFFEF4444),
  ),
  const RankTimelineItem(
    level: 11,
    title: "ÖZGÜR RUH",
    phaseName: "Sonsuz Özgürlük",
    requiredDays: 730,
    durationText: "2+ Yıl",
    icon: Icons.all_inclusive_rounded,
    color: Color(0xFF8B5CF6),
  ),
];

/// Triggers the Glassmorphism Rank Timeline Dialog
void showRankTimelineDialog(BuildContext context, DateTime quitDate, int currentDays) {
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
                  constraints: BoxConstraints(
                    maxWidth: 380,
                    maxHeight: MediaQuery.of(context).size.height * 0.80,
                  ),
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
                      // Pinned Header Row
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Builder(
                              builder: (context) {
                                final String langCode = Localizations.localeOf(context).languageCode;
                                return Row(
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
                                      DynamicTranslations.get(langCode, 'rank_history_title'),
                                      style: GoogleFonts.plusJakartaSans(
                                        color: const Color(0xFF8E9EB5),
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                        letterSpacing: 1.5,
                                      ),
                                    ),
                                  ],
                                );
                              },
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
                      ),

                      // Scrollable Timeline Items List
                      Flexible(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                          child: Builder(
                            builder: (context) {
                              final String langCode = Localizations.localeOf(context).languageCode;
                              return Column(
                                children: List<Widget>.generate(rankTimelineItems.length, (int index) {
                                  final RankTimelineItem item = rankTimelineItems[index];
                                  final bool isAchieved = currentDays >= item.requiredDays;
                                  final bool isLast = index == rankTimelineItems.length - 1;

                                  // Check if this is the current active rank
                                  bool isCurrentRank = false;
                                  DateTime? earnedDate;
                                  if (isAchieved) {
                                    earnedDate = quitDate.add(Duration(days: item.requiredDays));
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
                                    earnedDate: earnedDate,
                                    langCode: langCode,
                                  );
                                }),
                              );
                            },
                          ),
                        ),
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
  required String langCode,
  DateTime? earnedDate,
}) {
  final bool isEn = langCode == 'en';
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
                            item.getLocalizedTitle(langCode),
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
                                isEn ? "CURRENT" : "MEVCUT",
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
                        "${item.getLocalizedPhaseName(langCode)} • ${item.getLocalizedDurationText(langCode)}",
                        style: GoogleFonts.plusJakartaSans(
                          color: subtextColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                      if (earnedDate != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          isEn
                              ? "Unlocked: ${DateFormat('dd.MM.yyyy • HH:mm').format(earnedDate)}"
                              : "Kazanıldı: ${DateFormat('dd.MM.yyyy • HH:mm').format(earnedDate)}",
                          style: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFF00E676),
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w600,
                            fontSize: 10,
                          ),
                        ),
                      ],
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
