import re

with open('lib/core/localization/dynamic_translations.dart', 'r') as f:
    content = f.read()

def inject_dict(lang_code, keys_dict):
    global content
    lang_pattern = re.compile(r"'" + lang_code + r"':\s*\{")
    replacement = f"'{lang_code}': {{\n"
    for k, v in keys_dict.items():
        v_escaped = v.replace("'", "\\'")
        replacement += f"      '{k}': '{v_escaped}',\n"
    content = lang_pattern.sub(replacement, content)

tr_additions = {
    'ach_first_day_t': 'İlk Adım', 'ach_first_day_d': 'Sigarasız geçen ilk 24 saat!',
    'ach_three_days_t': 'Kararlı', 'ach_three_days_d': '3 gündür temizsin. Vücudun oksijene alışıyor.',
    'ach_one_week_t': 'Kritik Eşik', 'ach_one_week_d': 'Tam 1 hafta! En zorlu fiziksel yoksunluk sürecini aştın.',
    'ach_one_month_t': 'Demir İrade', 'ach_one_month_d': '1 aydır içmiyorsun. Tasarruf miktarın göz dolduruyor.',
    'ach_two_months_t': 'Nefes Özgürlüğü', 'ach_two_months_d': '2 ay! Akciğer kapasiten belirgin şekilde arttı.',
    'ach_three_months_t': 'Kırılma Noktası', 'ach_three_months_d': '3 ay! Dolaşım sistemin güçlendi, kalp krizi riskin düşmeye başladı.',
    'ach_six_months_t': 'Yarı Yol', 'ach_six_months_d': '6 ay! Öksürük ve nefes darlığı şikayetlerin belirgin şekilde azaldı.',
    'ach_nine_months_t': 'Yenilenme', 'ach_nine_months_d': '9 ay! Vücudun kendini neredeyse tamamen yeniledi.',
    'ach_one_year_t': 'Altın Yıl', 'ach_one_year_d': 'Tam 1 yıl! Hayatında yepyeni bir sayfa açtın.',
    'ach_two_years_t': 'Çelik Zırh', 'ach_two_years_d': '2 yıl! Koroner kalp hastalığı riskin yarı yarıya düştü.',
    'ach_three_years_t': 'Efsanevi İrade', 'ach_three_years_d': '3 yıl! Dumansız yaşam artık senin kalıcı yaşam tarzın oldu.',
    'ach_five_years_t': 'Ömürlük Özgürlük', 'ach_five_years_d': '5 yıl! Artık risklerin sigara içmeyenlerle neredeyse aynı.',
    'ach_ten_years_t': 'Efsane', 'ach_ten_years_d': '10 yıl! Sen artık bu mücadelenin efsanesisin.',
    'ach_fifteen_years_t': 'Ebedi Zafer', 'ach_fifteen_years_d': '15 yıl! Kalp damar hastalığı riskin hiç sigara içmemiş biriyle aynı.',

    'rank_1_t': 'BAŞLANGIÇ', 'rank_1_p': 'İLK ADIM',
    'rank_2_t': 'DİRENİŞ', 'rank_2_p': 'RESISTANCE',
    'rank_3_t': 'ARINMA', 'rank_3_p': 'PURIFICATION',
    'rank_4_t': 'SAVAŞÇI', 'rank_4_p': 'WARRIOR',
    'rank_5_t': 'DİRİLİŞ', 'rank_5_p': 'RESURRECTION',
    'rank_6_t': 'YÜKSELİŞ', 'rank_6_p': 'ASCENSION',
    'rank_7_t': 'EGEMENLİK', 'rank_7_p': 'SOVEREIGNTY',
    'rank_8_t': 'SAF NEFES', 'rank_8_p': 'PURE BREATH',
    'rank_9_t': 'KORUYUCU', 'rank_9_p': 'PROTECTOR',
    'rank_10_t': 'ÇELİK İRADE', 'rank_10_p': 'STEEL WILL',
    'rank_11_t': 'ÖZGÜR RUH', 'rank_11_p': 'FREE SPIRIT',

    'milestone_1_t': 'Dolaşım ve Tansiyon Dengesi', 'milestone_1_d': 'Kalp atış hızınız ve kan basıncınız normale döner. El ve ayaklar ısınmaya başlar.',
    'milestone_2_t': 'Kan Dolaşımı', 'milestone_2_d': 'Kan dolaşımınız iyileşmeye başlar ve vücut ısınız normale döner.',
    'milestone_3_t': 'Karbonmonoksit Temizliği', 'milestone_3_d': 'Kandaki karbonmonoksit seviyesi azalmaya başlar, oksijen taşınımı iyileşir.',
    'milestone_4_t': 'Oksijen Seviyesi', 'milestone_4_d': 'Kandaki karbonmonoksit seviyesi normale döner, oksijen seviyesi yükselir.',
    'milestone_5_t': 'Kalp Krizi Riski', 'milestone_5_d': 'Kalp krizi geçirme riski azalmaya başlar. Vücudunuz nikotinden tamamen temizlenir.',
    'milestone_6_t': 'Tat ve Koku Duyusu', 'milestone_6_d': 'Sinir uçları onarılmaya başlar. Tat alma ve koku duyularınız keskinleşir.',
    'milestone_7_t': 'Solunumun Rahatlaması', 'milestone_7_d': 'Bronşiyol tüpler gevşer, nefes almak kolaylaşır ve enerji seviyesi artar.',
    'milestone_8_t': 'Zihinsel Berraklık', 'milestone_8_d': 'Yoksunluk belirtileri azalmaya başlar, zihinsel odaklanma ve enerji artışı görülür.',
    'milestone_9_t': 'Dolaşım ve Akciğer', 'milestone_9_d': 'Dolaşım sistemi iyileşir. Akciğer fonksiyonları %30\'a kadar artış gösterir.',
    'milestone_10_t': 'Enerji ve Performans Artışı', 'milestone_10_d': 'Cildiniz daha sağlıklı görünür. Egzersiz sırasında nefes daralması azalır.',
    'milestone_11_t': 'Akciğer Sağlığı ve Yenilenme', 'milestone_11_d': 'Akciğerler temizlenmeye başlar. Enfeksiyon riski belirgin şekilde düşer.',
    'milestone_12_t': 'Silia Yenilenmesi', 'milestone_12_d': 'Akciğerlerdeki temizleyici tüyler (silia) tamamen iyileşir ve mukusu atar.',
    'milestone_13_t': 'Kalp Hastalığı Riski', 'milestone_13_d': 'Koroner kalp hastalığı riski, sigara içen birine göre yarı yarıya azalır.',
    'milestone_14_t': 'Kalp Krizi Riski', 'milestone_14_d': 'Kalp krizi geçirme riskiniz, içmeyen birininkiyle neredeyse eşitlenir.',
    'milestone_15_t': 'Felç Riski', 'milestone_15_d': 'Felç riski azalır, 5-15 yıl içinde hiç içmemiş birinin seviyesine iner.',
    'milestone_16_t': 'Gırtlak ve Yemek Borusu', 'milestone_16_d': 'Gırtlak ve yemek borusu kanseri riski yarı yarıya azalır.',
    'milestone_17_t': 'Akciğer Kanseri Riski', 'milestone_17_d': 'Akciğer kanseri ölüm riski yarıya iner. Ağız ve boğaz kanseri riski azalır.',
    'milestone_18_t': 'Tam İyileşme', 'milestone_18_d': 'Koroner kalp hastalığı riski, hiç sigara içmemiş bir kişinin seviyesine iner.',
    
    'target_duration': 'Hedef Süre: {timeText}',
    'dream_chest_title': 'BAŞARI & HEDEFLER',
    'total_savings_amount': 'TOPLAM TASARRUF',
    'my_goals': 'HEDEFLERİM',
    'new_goal': 'Yeni Hedef',
    'target_price': 'Hedef Fiyat',
    'remaining_amount': 'Hedefe Kalan',
    'status': 'Durum',
    'completed_cheer': 'TAMAMLANDI 🎉',
    'main_goal_badge': 'ANA EKRANDA GÖSTERİLİYOR',
    'set_main_goal': 'ANA EKRANDA GÖSTER',
    'add_new_goal': 'YENİ HEDEF EKLE',
    'goal_name_hint': 'Hedefin Nedir?',
    'goal_amount_hint': 'Gerekli Tutar (₺)',
    'cancel': 'İptal',
    'save': 'Kaydet',
    'edit_goal_price': 'HEDEF FİYATINI DÜZENLE',
    'edit_goal_desc': '{title} için yeni hedef tutar girin:',
    'new_amount_hint': 'Yeni Tutar (₺)',
}

en_additions = {
    'ach_first_day_t': 'First Step', 'ach_first_day_d': 'Your first 24 hours smoke-free!',
    'ach_three_days_t': 'Determined', 'ach_three_days_d': '3 days clean. Your body is getting used to oxygen.',
    'ach_one_week_t': 'Critical Threshold', 'ach_one_week_d': 'A full week! You passed the hardest physical withdrawal.',
    'ach_one_month_t': 'Iron Will', 'ach_one_month_d': '1 month without smoking. Your savings are impressive.',
    'ach_two_months_t': 'Breath of Freedom', 'ach_two_months_d': '2 months! Lung capacity has significantly increased.',
    'ach_three_months_t': 'Breaking Point', 'ach_three_months_d': '3 months! Circulation strengthened, heart attack risk is dropping.',
    'ach_six_months_t': 'Halfway', 'ach_six_months_d': '6 months! Coughing and shortness of breath have significantly decreased.',
    'ach_nine_months_t': 'Renewal', 'ach_nine_months_d': '9 months! Your body has almost completely renewed itself.',
    'ach_one_year_t': 'Golden Year', 'ach_one_year_d': 'A full year! You have opened a brand new page in your life.',
    'ach_two_years_t': 'Steel Armor', 'ach_two_years_d': '2 years! Coronary heart disease risk is cut in half.',
    'ach_three_years_t': 'Legendary Will', 'ach_three_years_d': '3 years! A smoke-free life is now your permanent lifestyle.',
    'ach_five_years_t': 'Lifelong Freedom', 'ach_five_years_d': '5 years! Your risks are now almost the same as non-smokers.',
    'ach_ten_years_t': 'Legend', 'ach_ten_years_d': '10 years! You are now a legend of this struggle.',
    'ach_fifteen_years_t': 'Eternal Victory', 'ach_fifteen_years_d': '15 years! Heart disease risk is the same as someone who never smoked.',

    'rank_1_t': 'BEGINNER', 'rank_1_p': 'FIRST STEP',
    'rank_2_t': 'RESISTANCE', 'rank_2_p': 'RESISTANCE',
    'rank_3_t': 'PURIFICATION', 'rank_3_p': 'PURIFICATION',
    'rank_4_t': 'WARRIOR', 'rank_4_p': 'WARRIOR',
    'rank_5_t': 'RESURRECTION', 'rank_5_p': 'RESURRECTION',
    'rank_6_t': 'ASCENSION', 'rank_6_p': 'ASCENSION',
    'rank_7_t': 'SOVEREIGNTY', 'rank_7_p': 'SOVEREIGNTY',
    'rank_8_t': 'PURE BREATH', 'rank_8_p': 'PURE BREATH',
    'rank_9_t': 'PROTECTOR', 'rank_9_p': 'PROTECTOR',
    'rank_10_t': 'STEEL WILL', 'rank_10_p': 'STEEL WILL',
    'rank_11_t': 'FREE SPIRIT', 'rank_11_p': 'FREE SPIRIT',

    'milestone_1_t': 'Circulation and Blood Pressure', 'milestone_1_d': 'Heart rate and blood pressure return to normal. Hands and feet start warming up.',
    'milestone_2_t': 'Blood Circulation', 'milestone_2_d': 'Blood circulation starts to improve and body temperature normalizes.',
    'milestone_3_t': 'Carbon Monoxide Clearance', 'milestone_3_d': 'Carbon monoxide level in the blood starts to decrease, oxygen transport improves.',
    'milestone_4_t': 'Oxygen Level', 'milestone_4_d': 'Carbon monoxide level returns to normal, oxygen level rises.',
    'milestone_5_t': 'Heart Attack Risk', 'milestone_5_d': 'Risk of a heart attack begins to decrease. Your body is completely cleared of nicotine.',
    'milestone_6_t': 'Sense of Taste and Smell', 'milestone_6_d': 'Nerve endings start repairing. Senses of taste and smell become sharper.',
    'milestone_7_t': 'Breathing Relief', 'milestone_7_d': 'Bronchial tubes relax, breathing becomes easier, and energy levels increase.',
    'milestone_8_t': 'Mental Clarity', 'milestone_8_d': 'Withdrawal symptoms begin to decrease, mental focus and energy increase.',
    'milestone_9_t': 'Circulation and Lungs', 'milestone_9_d': 'Circulatory system improves. Lung function increases by up to 30%.',
    'milestone_10_t': 'Energy and Performance Boost', 'milestone_10_d': 'Your skin looks healthier. Shortness of breath during exercise decreases.',
    'milestone_11_t': 'Lung Health and Renewal', 'milestone_11_d': 'Lungs begin to clear out. Risk of infection drops significantly.',
    'milestone_12_t': 'Cilia Regeneration', 'milestone_12_d': 'Cleansing hairs (cilia) in lungs completely heal and clear out mucus.',
    'milestone_13_t': 'Heart Disease Risk', 'milestone_13_d': 'Risk of coronary heart disease is halved compared to a smoker.',
    'milestone_14_t': 'Heart Attack Risk', 'milestone_14_d': 'Your risk of having a heart attack is now almost equal to a non-smoker.',
    'milestone_15_t': 'Stroke Risk', 'milestone_15_d': 'Stroke risk decreases to the level of a non-smoker within 5-15 years.',
    'milestone_16_t': 'Throat and Esophagus', 'milestone_16_d': 'Risk of throat and esophageal cancer is halved.',
    'milestone_17_t': 'Lung Cancer Risk', 'milestone_17_d': 'Risk of lung cancer death is halved. Oral and throat cancer risk decreases.',
    'milestone_18_t': 'Full Recovery', 'milestone_18_d': 'Coronary heart disease risk drops to the level of a person who has never smoked.',

    'target_duration': 'Target Time: {timeText}',
    'dream_chest_title': 'SUCCESS & GOALS',
    'total_savings_amount': 'TOTAL SAVINGS',
    'my_goals': 'MY GOALS',
    'new_goal': 'New Goal',
    'target_price': 'Target Price',
    'remaining_amount': 'Remaining',
    'status': 'Status',
    'completed_cheer': 'COMPLETED 🎉',
    'main_goal_badge': 'SHOWN ON DASHBOARD',
    'set_main_goal': 'SHOW ON DASHBOARD',
    'add_new_goal': 'ADD NEW GOAL',
    'goal_name_hint': 'What is your goal?',
    'goal_amount_hint': 'Required Amount',
    'cancel': 'Cancel',
    'save': 'Save',
    'edit_goal_price': 'EDIT GOAL PRICE',
    'edit_goal_desc': 'Enter new target amount for {title}:',
    'new_amount_hint': 'New Amount',
}

inject_dict('tr', tr_additions)
inject_dict('en', en_additions)
inject_dict('de', en_additions) # Fallbacks to EN
inject_dict('es', en_additions) # Fallbacks to EN
inject_dict('fr', en_additions) # Fallbacks to EN
inject_dict('it', en_additions) # Fallbacks to EN
inject_dict('ru', en_additions) # Fallbacks to EN
inject_dict('ja', en_additions) # Fallbacks to EN

with open('lib/core/localization/dynamic_translations.dart', 'w') as f:
    f.write(content)

