import re

with open('lib/core/localization/dynamic_translations.dart', 'r') as f:
    content = f.read()

def add_bento_keys(lang_code, keys):
    global content
    pattern = re.compile(r"'" + lang_code + r"':\s*\{")
    replacement = f"'{lang_code}': {{\n"
    for k, v in keys.items():
        v_escaped = v.replace("'", "\\'")
        replacement += f"      '{k}': '{v_escaped}',\n"
    content = pattern.sub(replacement, content)

tr_keys = {
    'pieces_suffix': 'Adet',
    'unit_hour_singular': 'Saat',
    'unit_hour_plural': 'Saat',
    'day_plural': 'Gün',
    'preset_coffee_dessert': 'Kahve & Çikolata',
    'preset_daily_pleasure': 'Kitap & Dergi',
    'preset_cinema': 'Sinema Bilet & Mısır',
    'preset_entertainment': 'Akşam Yemeği',
    'preset_headphones': 'Kablosuz Kulaklık',
    'preset_health_sports': 'Masaj & Spa Seansı',
    'preset_sneakers': 'Spor Ayakkabı',
    'preset_smartwatch': 'Akıllı Saat / Bileklik',
    'preset_lifestyle': 'Şık Mont / Ceket',
    'preset_getaway': 'Hafta Sonu Doğa Kampı',
    'preset_smartphone': 'Yeni Akıllı Telefon',
    'preset_transport': 'Elektrikli Scooter / Motor',
    'preset_car_downpayment': 'Araç Peşinatı',
    'preset_big_dream': 'Ev Peşinatı / Yatırım',
}

en_keys = {
    'pieces_suffix': 'Cigs',
    'unit_hour_singular': 'Hour',
    'unit_hour_plural': 'Hours',
    'day_plural': 'Days',
    'preset_coffee_dessert': 'Coffee & Chocolate',
    'preset_daily_pleasure': 'Books & Magazines',
    'preset_cinema': 'Cinema & Popcorn',
    'preset_entertainment': 'Fine Dining',
    'preset_headphones': 'Wireless Earbuds',
    'preset_health_sports': 'Massage & Spa',
    'preset_sneakers': 'Sneakers',
    'preset_smartwatch': 'Smartwatch / Band',
    'preset_lifestyle': 'Stylish Jacket',
    'preset_getaway': 'Weekend Camping',
    'preset_smartphone': 'New Smartphone',
    'preset_transport': 'Electric Scooter / Bike',
    'preset_car_downpayment': 'Car Downpayment',
    'preset_big_dream': 'Home Downpayment',
}

de_keys = {
    'pieces_suffix': 'Stk',
    'unit_hour_singular': 'Stunde',
    'unit_hour_plural': 'Stunden',
    'day_plural': 'Tage',
    'preset_coffee_dessert': 'Kaffee & Schokolade',
    'preset_daily_pleasure': 'Bücher & Zeitschriften',
    'preset_cinema': 'Kino & Popcorn',
    'preset_entertainment': 'Gutes Abendessen',
    'preset_headphones': 'Kabellose Kopfhörer',
    'preset_health_sports': 'Massage & Spa',
    'preset_sneakers': 'Sportschuhe',
    'preset_smartwatch': 'Smartwatch',
    'preset_lifestyle': 'Schicke Jacke',
    'preset_getaway': 'Wochenend-Camping',
    'preset_smartphone': 'Neues Smartphone',
    'preset_transport': 'E-Scooter / Roller',
    'preset_car_downpayment': 'Auto-Anzahlung',
    'preset_big_dream': 'Haus-Anzahlung',
}

es_keys = {
    'pieces_suffix': 'Unid',
    'unit_hour_singular': 'Hora',
    'unit_hour_plural': 'Horas',
    'day_plural': 'Días',
    'preset_coffee_dessert': 'Café y Chocolate',
    'preset_daily_pleasure': 'Libros y Revistas',
    'preset_cinema': 'Cine y Palomitas',
    'preset_entertainment': 'Cena Especial',
    'preset_headphones': 'Auriculares Inalámbricos',
    'preset_health_sports': 'Masaje y Spa',
    'preset_sneakers': 'Zapatillas Deportivas',
    'preset_smartwatch': 'Reloj Inteligente',
    'preset_lifestyle': 'Chaqueta Elegante',
    'preset_getaway': 'Camping de Fin de Semana',
    'preset_smartphone': 'Nuevo Teléfono',
    'preset_transport': 'Patinete Eléctrico',
    'preset_car_downpayment': 'Entrada para Coche',
    'preset_big_dream': 'Entrada para Casa',
}

fr_keys = {
    'pieces_suffix': 'Cig',
    'unit_hour_singular': 'Heure',
    'unit_hour_plural': 'Heures',
    'day_plural': 'Jours',
    'preset_coffee_dessert': 'Café & Chocolat',
    'preset_daily_pleasure': 'Livres & Magazines',
    'preset_cinema': 'Cinéma & Popcorn',
    'preset_entertainment': 'Dîner Gastronomique',
    'preset_headphones': 'Écouteurs Sans Fil',
    'preset_health_sports': 'Massage & Spa',
    'preset_sneakers': 'Baskets',
    'preset_smartwatch': 'Montre Connectée',
    'preset_lifestyle': 'Veste Élégante',
    'preset_getaway': 'Camping de Week-end',
    'preset_smartphone': 'Nouveau Smartphone',
    'preset_transport': 'Trottinette Électrique',
    'preset_car_downpayment': 'Acompte Voiture',
    'preset_big_dream': 'Acompte Maison',
}

it_keys = {
    'pieces_suffix': 'Pezzi',
    'unit_hour_singular': 'Ora',
    'unit_hour_plural': 'Ore',
    'day_plural': 'Giorni',
    'preset_coffee_dessert': 'Caffè e Cioccolato',
    'preset_daily_pleasure': 'Libri e Riviste',
    'preset_cinema': 'Cinema e Popcorn',
    'preset_entertainment': 'Cena Elegante',
    'preset_headphones': 'Cuffie Bluetooth',
    'preset_health_sports': 'Massaggio e Spa',
    'preset_sneakers': 'Scarpe da Ginnastica',
    'preset_smartwatch': 'Smartwatch',
    'preset_lifestyle': 'Giacca Elegante',
    'preset_getaway': 'Campeggio Nel Weekend',
    'preset_smartphone': 'Nuovo Smartphone',
    'preset_transport': 'Monopattino Elettrico',
    'preset_car_downpayment': 'Anticipo Auto',
    'preset_big_dream': 'Anticipo Casa',
}

ru_keys = {
    'pieces_suffix': 'Штук',
    'unit_hour_singular': 'Час',
    'unit_hour_plural': 'Часов',
    'day_plural': 'Дней',
    'preset_coffee_dessert': 'Кофе и Шоколад',
    'preset_daily_pleasure': 'Книги и Журналы',
    'preset_cinema': 'Кино и Попкорн',
    'preset_entertainment': 'Вкусный Ужин',
    'preset_headphones': 'Беспроводные Наушники',
    'preset_health_sports': 'Массаж и СПА',
    'preset_sneakers': 'Кроссовки',
    'preset_smartwatch': 'Смарт-часы',
    'preset_lifestyle': 'Стильная Куртка',
    'preset_getaway': 'Кемпинг на Выходных',
    'preset_smartphone': 'Новый Смартфон',
    'preset_transport': 'Электросамокат',
    'preset_car_downpayment': 'Первый Взнос за Авто',
    'preset_big_dream': 'Первый Взнос за Дом',
}

ja_keys = {
    'pieces_suffix': '本',
    'unit_hour_singular': '時間',
    'unit_hour_plural': '時間',
    'day_plural': '日',
    'preset_coffee_dessert': 'コーヒー＆スイーツ',
    'preset_daily_pleasure': '本＆雑誌',
    'preset_cinema': '映画＆ポップコーン',
    'preset_entertainment': 'ディナー',
    'preset_headphones': 'ワイヤレスイヤホン',
    'preset_health_sports': 'マッサージ＆スパ',
    'preset_sneakers': 'スニーカー',
    'preset_smartwatch': 'スマートウォッチ',
    'preset_lifestyle': 'ジャケット',
    'preset_getaway': '週末キャンプ',
    'preset_smartphone': '新しいスマホ',
    'preset_transport': '電動スクーター',
    'preset_car_downpayment': '車の頭金',
    'preset_big_dream': 'マイホームの頭金',
}

add_bento_keys('tr', tr_keys)
add_bento_keys('en', en_keys)
add_bento_keys('de', de_keys)
add_bento_keys('es', es_keys)
add_bento_keys('fr', fr_keys)
add_bento_keys('it', it_keys)
add_bento_keys('ru', ru_keys)
add_bento_keys('ja', ja_keys)

with open('lib/core/localization/dynamic_translations.dart', 'w') as f:
    f.write(content)

