import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MoodOption {
  final String label;
  final String emoji;
  final IconData icon;
  final int level;
  final Color color;
  final String coachingSubtext;

  const MoodOption({
    required this.label,
    required this.emoji,
    required this.icon,
    required this.level,
    required this.color,
    required this.coachingSubtext,
  });
  String getLocalizedLabel(String langCode) {
    if (langCode == 'tr') return label;
    switch (label) {
      case "Güçlü":
        return "Strong";
      case "Kararlı":
        return "Determined";
      case "Zor":
        return "Struggling";
      case "Zayıf":
        return "Weak";
      default:
        return label;
    }
  }

  String getLocalizedSubtext(String langCode) {
    if (langCode == 'tr') return coachingSubtext;
    switch (label) {
      case "Güçlü":
        return "You're doing great! Keep up this energy. 🔥";
      case "Kararlı":
        return "Your determination will bring victory! Stay strong. 💪";
      case "Zor":
        return "Tough moments are temporary. Press SOS if you need help! 🆘";
      case "Zayıf":
        return "It's okay to feel weak. Don't give up, breathe and re-focus. 🛡️";
      default:
        return coachingSubtext;
    }
  }
}

const List<MoodOption> kMoodOptions = <MoodOption>[
  MoodOption(
    label: "Güçlü",
    emoji: "😎",
    icon: Icons.bolt_rounded,
    level: 4,
    color: Color(0xFFFFB300), // Neon Orange/Gold
    coachingSubtext: "Harika gidiyorsun! Bu gücü koru ve devam et.",
  ),
  MoodOption(
    label: "Kararlı",
    emoji: "😤",
    icon: Icons.shield_rounded,
    level: 3,
    color: Color(0xFF00BFA5), // Deep Turquoise
    coachingSubtext: "Kararlılığın sana zafer getirecek! İradene sahip çık.",
  ),
  MoodOption(
    label: "Zor",
    emoji: "😰",
    icon: Icons.waves_rounded,
    level: 2,
    color: Color(0xFFFF6D00), // Amber / Soft Red
    coachingSubtext: "Zor anlar geçicidir. İhtiyaç duyarsan SOS butonuna bas!",
  ),
  MoodOption(
    label: "Zayıf",
    emoji: "😔",
    icon: Icons.self_improvement_rounded,
    level: 1,
    color: Color(0xFFAB47BC), // Soft Purple
    coachingSubtext: "Kendine yüklenme, derin bir nefes al ve sakince bekle.",
  ),
];

final selectedMoodProvider = StateProvider<MoodOption>((ref) {
  return kMoodOptions[0];
});
