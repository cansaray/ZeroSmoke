import re

with open('lib/features/dashboard/presentation/screens/dashboard_screen.dart', 'r') as f:
    content = f.read()

content = content.replace('greeting = "İyi Geceler";', "greeting = DynamicTranslations.get(langCode, 'greeting_night');")
content = content.replace('greeting = "Günaydın";', "greeting = DynamicTranslations.get(langCode, 'greeting_morning');")
content = content.replace('greeting = "İyi Günler";', "greeting = DynamicTranslations.get(langCode, 'greeting_afternoon');")
content = content.replace('greeting = "İyi Akşamlar";', "greeting = DynamicTranslations.get(langCode, 'greeting_evening');")
content = content.replace('String _getGreetingText(WidgetRef ref) {', "String _getGreetingText(WidgetRef ref) {\n    final String langCode = ref.read(localeProvider).languageCode;")

with open('lib/features/dashboard/presentation/screens/dashboard_screen.dart', 'w') as f:
    f.write(content)
