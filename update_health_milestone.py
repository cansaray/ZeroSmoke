import re

with open('lib/features/dashboard/models/health_milestone.dart', 'r') as f:
    content = f.read()

content = content.replace("class HealthMilestone {", "import '../../../../core/localization/dynamic_translations.dart';\n\nclass HealthMilestone {")

content = content.replace("  final String title;\n  final String description;", "  final String _title;\n  final String _description;")

content = content.replace("""  HealthMilestone({
    required this.duration,
    required this.title,
    required this.description,
    required this.timeText,
    required this.icon,
    this.progress,
    this.isUnlocked,
  });""", """  String getLocalizedTitle(String langCode) {
    int idx = defaultMilestones.indexOf(this);
    if (idx != -1) return DynamicTranslations.get(langCode, 'milestone_${idx + 1}_t');
    return _title;
  }

  String getLocalizedDescription(String langCode) {
    int idx = defaultMilestones.indexOf(this);
    if (idx != -1) return DynamicTranslations.get(langCode, 'milestone_${idx + 1}_d');
    return _description;
  }

  HealthMilestone({
    required this.duration,
    required String title,
    required String description,
    required this.timeText,
    required this.icon,
    this.progress,
    this.isUnlocked,
  }) : _title = title, _description = description;""")

content = content.replace("title: title ?? this.title,", "title: title ?? this._title,")
content = content.replace("description: description ?? this.description,", "description: description ?? this._description,")

with open('lib/features/dashboard/models/health_milestone.dart', 'w') as f:
    f.write(content)

