import re

with open('lib/features/dashboard/presentation/screens/dashboard_screen.dart', 'r') as f:
    content = f.read()

content = content.replace("currentRank.title,", "currentRank.getLocalizedTitle(ref.watch(localeProvider).languageCode),")
content = content.replace("currentRank.title", "currentRank.getLocalizedTitle(ref.watch(localeProvider).languageCode)")

with open('lib/features/dashboard/presentation/screens/dashboard_screen.dart', 'w') as f:
    f.write(content)
