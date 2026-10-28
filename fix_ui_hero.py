import re

with open('lib/features/dashboard/presentation/widgets/hero_timer_card.dart', 'r') as f:
    content = f.read()

content = content.replace("currentRank.title,", "currentRank.getLocalizedTitle(ref.watch(localeProvider).languageCode),")
content = content.replace("currentRank.title", "currentRank.getLocalizedTitle(ref.watch(localeProvider).languageCode)")
content = content.replace("currentRank.phaseName", "currentRank.getLocalizedPhaseName(ref.watch(localeProvider).languageCode)")

content = content.replace("widget.milestone.title", "widget.milestone.getLocalizedTitle(ref.watch(localeProvider).languageCode)")
content = content.replace("widget.milestone.description", "widget.milestone.getLocalizedDescription(ref.watch(localeProvider).languageCode)")
content = content.replace("widget.milestone.timeText", "DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'target_duration', params: {'timeText': widget.milestone.timeText})")
content = content.replace('"Hedef Süre: ${widget.milestone.timeText}"', "DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'target_duration', params: {'timeText': widget.milestone.timeText})")

content = content.replace("import 'package:google_fonts/google_fonts.dart';", "import 'package:google_fonts/google_fonts.dart';\nimport 'package:zero_smoke/core/localization/dynamic_translations.dart';\nimport 'package:zero_smoke/core/localization/locale_provider.dart';")

with open('lib/features/dashboard/presentation/widgets/hero_timer_card.dart', 'w') as f:
    f.write(content)

