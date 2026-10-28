import re

with open('lib/features/dashboard/presentation/widgets/app_bar_greeting_banner.dart', 'r') as f:
    content = f.read()

# Replace Naber, İyi Günler, vs with DynamicTranslations.
content = content.replace("import 'package:google_fonts/google_fonts.dart';", "import 'package:google_fonts/google_fonts.dart';\nimport '../../../../core/localization/dynamic_translations.dart';\nimport '../../../../core/localization/locale_provider.dart';")

content = content.replace('if (hour < 5 || hour > 21) {', "final String lang = ref.watch(localeProvider).languageCode;\n    if (hour < 5 || hour >= 21) {")
content = content.replace('greeting = "İyi Geceler";', "greeting = DynamicTranslations.get(lang, 'greeting_night');")
content = content.replace('greeting = "Günaydın";', "greeting = DynamicTranslations.get(lang, 'greeting_morning');")
content = content.replace('greeting = "İyi Günler";', "greeting = DynamicTranslations.get(lang, 'greeting_afternoon');")
content = content.replace('greeting = "İyi Akşamlar";', "greeting = DynamicTranslations.get(lang, 'greeting_evening');")
content = content.replace('if (hour < 5 || hour >= 21) {', "if (hour < 5 || hour > 21) {")

with open('lib/features/dashboard/presentation/widgets/app_bar_greeting_banner.dart', 'w') as f:
    f.write(content)
