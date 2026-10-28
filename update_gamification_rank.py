import re

with open('lib/features/dashboard/domain/models/gamification_rank.dart', 'r') as f:
    content = f.read()

content = content.replace("class GamificationRank {", "import '../../../../core/localization/dynamic_translations.dart';\n\nclass GamificationRank {")
content = content.replace("  final String title;", "  final String _title;")
content = content.replace("  final String phaseName;", "  final String _phaseName;")

content = content.replace("""  const GamificationRank({
    required this.title,
    required this.phaseName,
    required this.primaryColor,
    required this.secondaryColor,
    required this.icon,
    required this.level,
  });""", """  String getLocalizedTitle(String langCode) {
    return DynamicTranslations.get(langCode, 'rank_${level}_t');
  }

  String getLocalizedPhaseName(String langCode) {
    return DynamicTranslations.get(langCode, 'rank_${level}_p');
  }

  const GamificationRank({
    required String title,
    required String phaseName,
    required this.primaryColor,
    required this.secondaryColor,
    required this.icon,
    required this.level,
  }) : _title = title, _phaseName = phaseName;""")

with open('lib/features/dashboard/domain/models/gamification_rank.dart', 'w') as f:
    f.write(content)

