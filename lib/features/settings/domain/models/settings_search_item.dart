import 'package:flutter/material.dart';

class SettingsSearchItem {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String categoryId;
  final List<String> keywords;

  const SettingsSearchItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.categoryId,
    this.keywords = const <String>[],
  });

  bool matches(String query) => matchesQuery(query);

  bool matchesQuery(String query) {
    if (query.isEmpty) return true;
    final String q = query.trim().toLowerCase();
    if (title.toLowerCase().contains(q)) return true;
    if (subtitle.toLowerCase().contains(q)) return true;
    for (final String kw in keywords) {
      if (kw.toLowerCase().contains(q)) return true;
    }
    return false;
  }
}

class SettingsCategoryGroup {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<SettingsSearchItem> items;

  const SettingsCategoryGroup({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.items,
  });

  bool matches(String query) => matchesQuery(query);

  bool matchesQuery(String query) {
    if (query.isEmpty) return true;
    final String q = query.trim().toLowerCase();
    if (title.toLowerCase().contains(q)) return true;
    if (subtitle.toLowerCase().contains(q)) return true;
    return items.any((item) => item.matchesQuery(query));
  }
}
