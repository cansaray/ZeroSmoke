import re

with open('lib/core/localization/dynamic_translations.dart', 'r') as f:
    content = f.read()

def add_units(lang_code, units):
    global content
    pattern = re.compile(r"'" + lang_code + r"':\s*\{")
    replacement = f"'{lang_code}': {{\n"
    for k, v in units.items():
        replacement += f"      '{k}': '{v}',\n"
    content = pattern.sub(replacement, content)

tr_units = {
    'unit_year': 'YIL',
    'unit_month': 'AY',
    'unit_week': 'HAFTA',
    'unit_day': 'GÜN',
    'unit_hour': 'SAAT',
    'unit_minute': 'DAKİKA',
    'unit_second': 'SANİYE',
    'time_analysis_title': 'ZAMAN ANALİZİ',
    'time_analysis_subtitle': 'Canlı Sigarasızlık Süresi & Biyolojik Zaman',
}

en_units = {
    'unit_year': 'YEAR',
    'unit_month': 'MONTH',
    'unit_week': 'WEEK',
    'unit_day': 'DAY',
    'unit_hour': 'HOUR',
    'unit_minute': 'MINUTE',
    'unit_second': 'SECOND',
    'time_analysis_title': 'TIME ANALYSIS',
    'time_analysis_subtitle': 'Live Smoke-Free Duration & Biological Time',
}

de_units = {
    'unit_year': 'JAHR',
    'unit_month': 'MONAT',
    'unit_week': 'WOCHE',
    'unit_day': 'TAG',
    'unit_hour': 'STUNDE',
    'unit_minute': 'MINUTE',
    'unit_second': 'SEKUNDE',
    'time_analysis_title': 'ZEITANALYSE',
    'time_analysis_subtitle': 'Rauchfreie Zeit & Biologische Zeit',
}

es_units = {
    'unit_year': 'AÑO',
    'unit_month': 'MES',
    'unit_week': 'SEMANA',
    'unit_day': 'DÍA',
    'unit_hour': 'HORA',
    'unit_minute': 'MINUTO',
    'unit_second': 'SEGUNDO',
    'time_analysis_title': 'ANÁLISIS DE TIEMPO',
    'time_analysis_subtitle': 'Tiempo sin Fumar y Tiempo Biológico',
}

fr_units = {
    'unit_year': 'AN',
    'unit_month': 'MOIS',
    'unit_week': 'SEMAINE',
    'unit_day': 'JOUR',
    'unit_hour': 'HEURE',
    'unit_minute': 'MINUTE',
    'unit_second': 'SECONDE',
    'time_analysis_title': 'ANALYSE DU TEMPS',
    'time_analysis_subtitle': 'Durée sans Fumée et Temps Biologique',
}

it_units = {
    'unit_year': 'ANNO',
    'unit_month': 'MESE',
    'unit_week': 'SETTIMANA',
    'unit_day': 'GIORNO',
    'unit_hour': 'ORA',
    'unit_minute': 'MINUTO',
    'unit_second': 'SECONDO',
    'time_analysis_title': 'ANALISI DEL TEMPO',
    'time_analysis_subtitle': 'Tempo senza Fumo e Tempo Biologico',
}

ru_units = {
    'unit_year': 'ГОД',
    'unit_month': 'МЕСЯЦ',
    'unit_week': 'НЕДЕЛЯ',
    'unit_day': 'ДЕНЬ',
    'unit_hour': 'ЧАС',
    'unit_minute': 'МИНУТА',
    'unit_second': 'СЕКУНДА',
    'time_analysis_title': 'АНАЛИЗ ВРЕМЕНИ',
    'time_analysis_subtitle': 'Время без курения и биологическое время',
}

ja_units = {
    'unit_year': '年',
    'unit_month': '月',
    'unit_week': '週',
    'unit_day': '日',
    'unit_hour': '時間',
    'unit_minute': '分',
    'unit_second': '秒',
    'time_analysis_title': '時間分析',
    'time_analysis_subtitle': '禁煙時間と生物学的時間',
}

add_units('tr', tr_units)
add_units('en', en_units)
add_units('de', de_units)
add_units('es', es_units)
add_units('fr', fr_units)
add_units('it', it_units)
add_units('ru', ru_units)
add_units('ja', ja_units)

with open('lib/core/localization/dynamic_translations.dart', 'w') as f:
    f.write(content)

