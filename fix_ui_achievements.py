import re

with open('lib/features/achievements/presentation/screens/achievements_screen.dart', 'r') as f:
    content = f.read()

content = content.replace("achievement.title", "achievement.getLocalizedTitle(ref.watch(localeProvider).languageCode)")
content = content.replace("achievement.description", "achievement.getLocalizedDescription(ref.watch(localeProvider).languageCode)")

with open('lib/features/achievements/presentation/screens/achievements_screen.dart', 'w') as f:
    f.write(content)
