import re

def process_file(path, replacements):
    with open(path, 'r') as f:
        content = f.read()
    
    for old, new in replacements.items():
        content = content.replace(old, new)
        
    with open(path, 'w') as f:
        f.write(content)


process_file('lib/features/dashboard/presentation/providers/milestone_provider.dart', {
    "milestone.title": "milestone.getLocalizedTitle(ref.read(localeProvider).languageCode)",
})

process_file('lib/features/dashboard/presentation/screens/main_navigation_screen.dart', {
    "rank.title": "rank.getLocalizedTitle(ref.watch(localeProvider).languageCode)",
})

process_file('lib/features/achievements/presentation/screens/achievements_screen.dart', {
    "achievement.getLocalizedTitle(ref.watch(localeProvider).languageCode).toUpperCase()": "achievement.getLocalizedTitle(ref.watch(localeProvider).languageCode).toUpperCase()",
})

process_file('lib/features/dashboard/presentation/screens/dashboard_screen.dart', {
    "milestone.title": "milestone.getLocalizedTitle(ref.watch(localeProvider).languageCode)",
    "milestone.description": "milestone.getLocalizedDescription(ref.watch(localeProvider).languageCode)",
})

process_file('lib/features/dashboard/presentation/screens/health_gains_screen.dart', {
    "nextMilestone.title": "nextMilestone.getLocalizedTitle(ref.watch(localeProvider).languageCode)",
})

process_file('lib/features/sharing/presentation/widgets/share_story_widget.dart', {
    "widget.achievement!.title.toUpperCase()": "widget.achievement!.getLocalizedTitle(ref.watch(localeProvider).languageCode).toUpperCase()",
    "widget.rank.title": "widget.rank.getLocalizedTitle(ref.watch(localeProvider).languageCode)",
})

process_file('lib/features/dashboard/presentation/widgets/medal_ceremony_overlay.dart', {
    "widget.medal.title.toUpperCase()": "widget.medal.getLocalizedTitle(ref.watch(localeProvider).languageCode).toUpperCase()",
    "widget.medal.description": "widget.medal.getLocalizedDescription(ref.watch(localeProvider).languageCode)",
})

process_file('lib/features/dashboard/presentation/widgets/bio_flip_card.dart', {
    "milestone.title": "milestone.getLocalizedTitle(ref.watch(localeProvider).languageCode)",
    "milestone.description": "milestone.getLocalizedDescription(ref.watch(localeProvider).languageCode)",
    "import 'package:google_fonts/google_fonts.dart';": "import 'package:google_fonts/google_fonts.dart';\nimport 'package:zero_smoke/core/localization/locale_provider.dart';\nimport 'package:flutter_riverpod/flutter_riverpod.dart';",
})

