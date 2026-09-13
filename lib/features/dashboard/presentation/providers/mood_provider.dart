import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MoodOption {
  final String label;
  final String emoji;
  final int level;
  final Color color;
  final String coachingSubtext;

  const MoodOption({
    required this.label,
    required this.emoji,
    required this.level,
    required this.color,
    required this.coachingSubtext,
  });
}

const List<MoodOption> kMoodOptions = <MoodOption>[
  MoodOption(
    label: "Güçlü",
    emoji: "😎",
    level: 4,
    color: Color(0xFFFFB300), // Neon Orange/Gold
    coachingSubtext: "Harika gidiyorsun! Bu gücü koru ve devam et. 🔥",
  ),
  MoodOption(
    label: "Kararlı",
    emoji: "😤",
    level: 3,
    color: Color(0xFF00BFA5), // Deep Turquoise
    coachingSubtext: "Kararlılığın sana zafer getirecek! İradesine sahip çık. 💪",
  ),
  MoodOption(
    label: "Zor",
    emoji: "😰",
    level: 2,
    color: Color(0xFFFF6D00), // Amber / Soft Red
    coachingSubtext: "Zor anlar geçicidir. İhtiyaç duyarsan SOS butonuna bas! 🆘",
  ),
  MoodOption(
    label: "Zayıf",
    emoji: "😔",
    level: 1,
    color: Color(0xFFAB47BC), // Soft Purple
    coachingSubtext: "Kendine yüklenme, derin bir nefes al ve sakince bekle. 🫁",
  ),
];

final selectedMoodProvider = StateProvider<MoodOption>((ref) {
  return kMoodOptions[0];
});
