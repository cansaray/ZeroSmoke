import 'package:flutter/material.dart';

enum AchievementTier { bronze, silver, gold }

class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final int requiredDays;
  final AchievementTier tier;
  final bool isCelebrated;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.requiredDays,
    this.tier = AchievementTier.bronze,
    this.isCelebrated = false,
  });

  double getProgress(int currentDays) {
    return (currentDays / requiredDays).clamp(0.0, 1.0);
  }

  bool isUnlocked(int currentDays) => currentDays >= requiredDays;

  Achievement copyWith({
    bool? isCelebrated,
  }) {
    return Achievement(
      id: id,
      title: title,
      description: description,
      icon: icon,
      requiredDays: requiredDays,
      tier: tier,
      isCelebrated: isCelebrated ?? this.isCelebrated,
    );
  }

  String get assetPath {
    final int index = allAchievements.indexWhere((Achievement a) => a.id == id);
    final List<String> files = <String>[
      "medal_00_first_step.png",
      "medal_01_uyanis.png",
      "medal_02_rookie.png",
      "medal_03_resurrection.png",
      "medal_04_warrior.png",
      "medal_05_iron_will.png",
      "medal_06_bronze_breath.png",
      "medal_07_silver_blood.png",
      "medal_08_golden_capacity.png",
      "medal_09_platinum_mind.png",
      "medal_10_legend.png",
      "medal_11_titan.png",
      "medal_12_olympian.png",
      "medal_13_absolute.png",
      "medal_14_immortal.png",
    ];

    if (index >= 0 && index < files.length) {
      return "assets/images/medals/${files[index]}";
    }
    return "assets/images/medals/medal_00_first_step.png";
  }
}

final List<Achievement> allAchievements = <Achievement>[
  Achievement(
    id: 'first_day',
    title: 'İlk Adım',
    description: 'Sigarasız geçen ilk 24 saat!',
    icon: Icons.looks_one,
    requiredDays: 1,
  ),
  Achievement(
    id: 'three_days',
    title: 'Kararlı',
    description: '3 gündür temizsin. Vücudun oksijene alışıyor.',
    icon: Icons.timer_3,
    requiredDays: 3,
  ),
  Achievement(
    id: 'one_week',
    title: 'Filizlenme',
    description: 'Tam 1 hafta! Ağacın artık bir fidan.',
    icon: Icons.eco,
    requiredDays: 7,
  ),
  Achievement(
    id: 'one_month',
    title: 'Demir İrade',
    description: '1 aydır içmiyorsun. Tasarruf miktarın göz dolduruyor.',
    icon: Icons.shield,
    requiredDays: 30,
    tier: AchievementTier.silver,
  ),
  Achievement(
    id: 'two_months',
    title: 'Nefes Özgürlüğü',
    description: '2 ay! Akciğer kapasiten belirgin şekilde arttı.',
    icon: Icons.air,
    requiredDays: 60,
    tier: AchievementTier.silver,
  ),
  Achievement(
    id: 'three_months',
    title: 'Doğa Dostu',
    description: '3 ay! Çevreye katkın ve sağlığın harika bir noktada.',
    icon: Icons.park,
    requiredDays: 90,
    tier: AchievementTier.silver,
  ),
  Achievement(
    id: 'six_months',
    title: 'Yarı Yol',
    description: '6 ay! Artık sigara içmek senin için çok uzak bir anı.',
    icon: Icons.forest,
    requiredDays: 180,
    tier: AchievementTier.silver,
  ),
  Achievement(
    id: 'nine_months',
    title: 'Yenilenme',
    description: '9 ay! Vücudun kendini neredeyse tamamen yeniledi.',
    icon: Icons.auto_awesome,
    requiredDays: 270,
    tier: AchievementTier.silver,
  ),
  Achievement(
    id: 'one_year',
    title: 'Altın Yıl',
    description: 'Tam 1 yıl! Hayatında yepyeni bir sayfa açtın.',
    icon: Icons.workspace_premium,
    requiredDays: 365,
    tier: AchievementTier.gold,
  ),
  Achievement(
    id: 'two_years',
    title: 'Usta Ormancı',
    description: '2 yıl! Küçük bir orman yetiştirdin sayılır.',
    icon: Icons.nature_people,
    requiredDays: 730,
    tier: AchievementTier.gold,
  ),
  Achievement(
    id: 'three_years',
    title: 'Doğa Koruyucusu',
    description: '3 yıl! Nefesin hiç bu kadar taze olmamıştı.',
    icon: Icons.health_and_safety,
    requiredDays: 1095,
    tier: AchievementTier.gold,
  ),
  Achievement(
    id: 'five_years',
    title: 'Ömürlük Özgürlük',
    description: '5 yıl! Artık risklerin sigara içmeyenlerle neredeyse aynı.',
    icon: Icons.verified_user,
    requiredDays: 1825,
    tier: AchievementTier.gold,
  ),
  Achievement(
    id: 'ten_years',
    title: 'Efsane',
    description: '10 yıl! Sen artık bu mücadelenin efsanesisin.',
    icon: Icons.military_tech,
    requiredDays: 3650,
    tier: AchievementTier.gold,
  ),
  Achievement(
    id: 'fifteen_years',
    title: 'Ölümsüz Orman',
    description: '15 yıl! Yarattığın orman tüm nesillere örnek olacak.',
    icon: Icons.diamond,
    requiredDays: 5475,
    tier: AchievementTier.gold,
  ),
];
