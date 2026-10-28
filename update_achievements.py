import re

with open('lib/features/achievements/domain/models/achievement_model.dart', 'r') as f:
    content = f.read()

# I will replace the hardcoded strings in the achievements array with DynamicTranslations calls.
# I need to add import 'package:zero_smoke/core/localization/dynamic_translations.dart';
# However, this doesn't accept a context directly in the static list.
# A better way is to make titles getters, or have a getTitle(String langCode) method in Achievement.

