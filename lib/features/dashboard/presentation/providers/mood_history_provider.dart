import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Represents a single recorded daily mood entry
@immutable
class MoodEntry {
  final DateTime timestamp;
  final String label;
  final String emoji;
  final int level; // 4: Güçlü, 3: Kararlı, 2: Zor, 1: Zayıf

  const MoodEntry({
    required this.timestamp,
    required this.label,
    required this.emoji,
    required this.level,
  });

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'timestamp': timestamp.toIso8601String(),
      'label': label,
      'emoji': emoji,
      'level': level,
    };
  }

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    return MoodEntry(
      timestamp: DateTime.parse(json['timestamp'] as String),
      label: json['label'] as String,
      emoji: json['emoji'] as String,
      level: json['level'] as int,
    );
  }
}

class MoodHistoryNotifier extends StateNotifier<List<MoodEntry>> {
  MoodHistoryNotifier() : super(<MoodEntry>[]) {
    _loadHistory();
  }

  static const String _keyMoodHistory = 'user_mood_history_v1';

  Future<void> _loadHistory() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String>? rawList = prefs.getStringList(_keyMoodHistory);
    if (rawList != null && rawList.isNotEmpty) {
      final List<MoodEntry> entries = rawList
          .map((String jsonStr) => MoodEntry.fromJson(json.decode(jsonStr) as Map<String, dynamic>))
          .toList();
      state = entries;
    } else {
      // Seed default 7-day initial data for immediate chart rendering
      final DateTime now = DateTime.now();
      final List<MoodEntry> mockSeed = List<MoodEntry>.generate(7, (int i) {
        final DateTime date = now.subtract(Duration(days: 6 - i));
        final int level = (i % 2 == 0) ? 4 : 3;
        final String label = (level == 4) ? "Güçlü" : "Kararlı";
        final String emoji = (level == 4) ? "😎" : "😤";
        return MoodEntry(timestamp: date, label: label, emoji: emoji, level: level);
      });
      state = mockSeed;
    }
  }

  Future<void> recordMood({
    required String label,
    required String emoji,
    required int level,
  }) async {
    final MoodEntry entry = MoodEntry(
      timestamp: DateTime.now(),
      label: label,
      emoji: emoji,
      level: level,
    );

    final List<MoodEntry> updated = List<MoodEntry>.from(state)..add(entry);
    state = updated;

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> encoded = updated.map((MoodEntry e) => json.encode(e.toJson())).toList();
    await prefs.setStringList(_keyMoodHistory, encoded);
  }
}

final StateNotifierProvider<MoodHistoryNotifier, List<MoodEntry>> moodHistoryProvider =
    StateNotifierProvider<MoodHistoryNotifier, List<MoodEntry>>((Ref ref) {
  return MoodHistoryNotifier();
});
