import 'package:flutter/material.dart';

class Certificate {
  final String id;
  final String title;
  final String description;
  final int requiredDays;
  final IconData icon;

  Certificate({
    required this.id,
    required this.title,
    required this.description,
    required this.requiredDays,
    this.icon = Icons.workspace_premium_rounded,
  });

  bool isUnlocked(int currentDays) => currentDays >= requiredDays;
}

final List<Certificate> allCertificates = [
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
  ),
  Certificate(
    id: 'cert_365',
    title: 'ALTIN YIL SERTİFİKASI',
    description: 'Dumanı dağıtarak geçen tam 1 yılın muazzam başarısı ve renkli yaşamı.',
    requiredDays: 365,
  ),
  Certificate(
    id: 'cert_730',
    title: 'ÇELİK İRADE SERTİFİKASI',
    description: '2 yıllık sarsılmaz irade ve tertemiz nefesle elde edilen üstün yaşam başarısı.',
    requiredDays: 730,
  ),
  Certificate(
    id: 'cert_1095',
    title: 'YAŞAM USTASI SERTİFİKASI',
    description: '3 yıldır dumansız ve iradelisin. Yaşamın canlı renkleriyle ustalık mertebesindesin.',
    requiredDays: 1095,
  ),
  Certificate(
    id: 'cert_1825',
    title: 'EBEDİ ÖZGÜRLÜK SERTİFİKASI',
    description: '5 yıl! Duman mazi oldu, tertemiz bir nefesle ebedi özgürlüğe ulaştın.',
    requiredDays: 1825,
  ),
];
