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
    description: '100 günlük disiplinli yolculuğun sonunda bu onuru hak ettin.',
    requiredDays: 100,
  ),
  Certificate(
    id: 'cert_180',
    title: 'KARARLILIK SERTİFİKASI',
    description: '6 aylık (180 gün) tertemiz bir yaşamın resmi kanıtı.',
    requiredDays: 180,
  ),
  Certificate(
    id: 'cert_365',
    title: 'ALTIN YIL SERTİFİKASI',
    description: 'Sigarasız geçen tam 1 yılın muazzam başarısı.',
    requiredDays: 365,
  ),
  Certificate(
    id: 'cert_730',
    title: 'ORMAN KORUYUCU SERTİFİKASI',
    description: '2 yıllık kararlılığınla dev bir ormanı kurtardın.',
    requiredDays: 730,
  ),
  Certificate(
    id: 'cert_1095',
    title: 'YAŞAM USTASI SERTİFİKASI',
    description: '3 yıldır özgürsün. Sen artık bir yaşam ustasısın.',
    requiredDays: 1095,
  ),
  Certificate(
    id: 'cert_1825',
    title: 'EBEDİ ÖZGÜRLÜK SERTİFİKASI',
    description: '5 yıl! Sigara senin için artık sadece çok uzak bir anı.',
    requiredDays: 1825,
  ),
];
