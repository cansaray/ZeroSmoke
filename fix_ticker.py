import re

with open('lib/features/dashboard/presentation/widgets/full_precision_ticker_dialog.dart', 'r') as f:
    content = f.read()

# Replace unit strings
content = content.replace('unit: "YIL"', 'unit: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_year\')')
content = content.replace('unit: "AY"', 'unit: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_month\')')
content = content.replace('unit: "HAFTA"', 'unit: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_week\')')
content = content.replace('unit: "GÜN"', 'unit: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_day\')')
content = content.replace('unit: "SAAT"', 'unit: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_hour\')')
content = content.replace('unit: "DAKİKA"', 'unit: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_minute\')')
content = content.replace('unit: "SANİYE"', 'unit: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_second\')')

content = content.replace('title: "YIL"', 'title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_year\')')
content = content.replace('title: "AY"', 'title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_month\')')
content = content.replace('title: "HAFTA"', 'title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_week\')')
content = content.replace('title: "GÜN"', 'title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_day\')')
content = content.replace('title: "SAAT"', 'title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_hour\')')
content = content.replace('title: "DAKİKA"', 'title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_minute\')')
content = content.replace('title: "SANİYE"', 'title: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_second\')')

content = content.replace('unitSuffix: "Yıl"', 'unitSuffix: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_year\')')
content = content.replace('unitSuffix: "Ay"', 'unitSuffix: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_month\')')
content = content.replace('unitSuffix: "Hft"', 'unitSuffix: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_week\')')
content = content.replace('unitSuffix: "Gün"', 'unitSuffix: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_day\')')
content = content.replace('unitSuffix: "Saat"', 'unitSuffix: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_hour\')')
content = content.replace('unitSuffix: "Dk"', 'unitSuffix: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_minute\')')
content = content.replace('unitSuffix: "Sn"', 'unitSuffix: DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'unit_second\')')

with open('lib/features/dashboard/presentation/widgets/full_precision_ticker_dialog.dart', 'w') as f:
    f.write(content)

