import 'package:flutter/material.dart';

class Certificate {
  final String id;
  final String title;
  final String description;
  final int requiredDays;
  final int requiredHours;
  final IconData icon;

  Certificate({
    required this.id,
    required this.title,
    required this.description,
    required this.requiredDays,
    this.requiredHours = 0,
    this.icon = Icons.workspace_premium_rounded,
  });

  bool isUnlocked(Duration currentDuration) {
    if (requiredHours > 0 && requiredDays == 0) {
      return currentDuration.inHours >= requiredHours;
    }
    return currentDuration.inDays >= requiredDays;
  }
}

final List<Certificate> allCertificates = <Certificate>[
  Certificate(
    id: 'cert_1h',
    title: 'İLK NEFES SERTİFİKASI',
    description: '1 saatlik kararlılıkla dumanı geride bıraktın, özgürlüğe ilk adımı attın.',
    requiredDays: 0,
    requiredHours: 1,
    icon: Icons.timer_rounded,
  ),
  Certificate(
    id: 'cert_1d',
    title: 'İLK GÜN ZAFERİ SERTİFİKASI',
    description: '24 saatlik dumansız mücadeleyi başarıyla tamamladın, ilk günü zaferle geride bıraktın.',
    requiredDays: 1,
    icon: Icons.today_rounded,
  ),
  Certificate(
    id: 'cert_30d',
    title: '1. AY BAŞARI SERTİFİKASI',
    description: 'Tam 30 günlük kararlı duruşunla ciğerlerine taze nefes ve bedenine can kattın.',
    requiredDays: 30,
    icon: Icons.calendar_month_rounded,
  ),
  Certificate(
    id: 'cert_50d',
    title: 'YARI YOL DİSİPLİN SERTİFİKASI',
    description: '50 günlük sarsılmaz disiplinle 100 günlük ustalık hedefine yarı yarıya ulaştın.',
    requiredDays: 50,
    icon: Icons.flag_rounded,
  ),
  Certificate(
    id: 'cert_100',
    title: 'USTALIK SERTİFİKASI',
    description: '100 günlük disiplinli yolculuk sonunda dumanı dağıtıp canlı renkleri kucakladın.',
    requiredDays: 100,
  ),
  Certificate(
    id: 'cert_180',
    title: 'KARARLILIK SERTİFİKASI',
    description: '6 aylık (180 gün) tertemiz bir yaşam, çelik gibi bir disiplin ve sağlık dolu günler.',
    requiredDays: 180,
    icon: Icons.shield_rounded,
  ),
  Certificate(
    id: 'cert_365',
    title: 'ALTIN YIL SERTİFİKASI',
    description: 'Dumanı dağıtarak geçen tam 1 yılın muazzam başarısı ve renkli yaşamı.',
    requiredDays: 365,
    icon: Icons.military_tech_rounded,
  ),
  Certificate(
    id: 'cert_730',
    title: 'ÇELİK İRADE SERTİFİKASI',
    description: '2 yıllık sarsılmaz irade ve tertemiz nefesle elde edilen üstün yaşam başarısı.',
    requiredDays: 730,
    icon: Icons.auto_awesome_rounded,
  ),
  Certificate(
    id: 'cert_1095',
    title: 'YAŞAM USTASI SERTİFİKASI',
    description: '3 yıldır dumansız ve iradelisin. Yaşamın canlı renkleriyle ustalık mertebesindesin.',
    requiredDays: 1095,
    icon: Icons.star_rounded,
  ),
  Certificate(
    id: 'cert_1825',
    title: 'EBEDİ ÖZGÜRLÜK SERTİFİKASI',
    description: '5 yıl! Duman mazi oldu, tertemiz bir nefesle ebedi özgürlüğe ulaştın.',
    requiredDays: 1825,
    icon: Icons.emoji_events_rounded,
  ),
];
