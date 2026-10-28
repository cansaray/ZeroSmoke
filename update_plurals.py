import re

with open('lib/core/localization/dynamic_translations.dart', 'r') as f:
    content = f.read()

def add_plurals(lang_code, plurals):
    global content
    pattern = re.compile(r"'" + lang_code + r"':\s*\{")
    replacement = f"'{lang_code}': {{\n"
    for k, v in plurals.items():
        replacement += f"      '{k}': '{v}',\n"
    content = pattern.sub(replacement, content)

tr_plurals = {
    'unit_minute_plural': 'DAKİKA',
    'unit_hour_plural': 'SAAT',
    'unit_day_plural': 'GÜN',
    'unit_week_plural': 'HAFTA',
    'unit_month_plural': 'AY',
    'unit_year_plural': 'YIL',
}

en_plurals = {
    'unit_minute_plural': 'MINUTES',
    'unit_hour_plural': 'HOURS',
    'unit_day_plural': 'DAYS',
    'unit_week_plural': 'WEEKS',
    'unit_month_plural': 'MONTHS',
    'unit_year_plural': 'YEARS',
}

de_plurals = {
    'unit_minute_plural': 'MINUTEN',
    'unit_hour_plural': 'STUNDEN',
    'unit_day_plural': 'TAGE',
    'unit_week_plural': 'WOCHEN',
    'unit_month_plural': 'MONATE',
    'unit_year_plural': 'JAHRE',
}

es_plurals = {
    'unit_minute_plural': 'MINUTOS',
    'unit_hour_plural': 'HORAS',
    'unit_day_plural': 'DÍAS',
    'unit_week_plural': 'SEMANAS',
    'unit_month_plural': 'MESES',
    'unit_year_plural': 'AÑOS',
}

fr_plurals = {
    'unit_minute_plural': 'MINUTES',
    'unit_hour_plural': 'HEURES',
    'unit_day_plural': 'JOURS',
    'unit_week_plural': 'SEMAINES',
    'unit_month_plural': 'MOIS',
    'unit_year_plural': 'ANS',
}

it_plurals = {
    'unit_minute_plural': 'MINUTI',
    'unit_hour_plural': 'ORE',
    'unit_day_plural': 'GIORNI',
    'unit_week_plural': 'SETTIMANE',
    'unit_month_plural': 'MESI',
    'unit_year_plural': 'ANNI',
}

ru_plurals = {
    'unit_minute_plural': 'МИНУТ',
    'unit_hour_plural': 'ЧАСОВ',
    'unit_day_plural': 'ДНЕЙ',
    'unit_week_plural': 'НЕДЕЛЬ',
    'unit_month_plural': 'МЕСЯЦЕВ',
    'unit_year_plural': 'ЛЕТ',
}

ja_plurals = {
    'unit_minute_plural': '分',
    'unit_hour_plural': '時間',
    'unit_day_plural': '日',
    'unit_week_plural': '週',
    'unit_month_plural': 'ヶ月',
    'unit_year_plural': '年',
}

add_plurals('tr', tr_plurals)
add_plurals('en', en_plurals)
add_plurals('de', de_plurals)
add_plurals('es', es_plurals)
add_plurals('fr', fr_plurals)
add_plurals('it', it_plurals)
add_plurals('ru', ru_plurals)
add_plurals('ja', ja_plurals)

with open('lib/core/localization/dynamic_translations.dart', 'w') as f:
    f.write(content)

