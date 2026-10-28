import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/dynamic_translations.dart';

class MotivationService {
  static final Map<String, List<MotivationItem>> _cachedItemsMap = {};

  static const List<Map<String, String>> kMultiLingualQuotes = <Map<String, String>>[
    <String, String>{
      "en": "Discipline is choosing between what you want now and what you want most.",
      "tr": "Disiplin, şimdi istediğin şey ile en çok istediğin şey arasında seçim yapmaktır.",
      "it": "La disciplina è scegliere tra ciò che vuoi ora e ciò che vuoi di più.",
      "fr": "La discipline consiste à choisir entre ce que tu veux maintenant et ce que tu veux le plus.",
      "de": "Disziplin bedeutet, zwischen dem zu wählen, was du jetzt willst, und dem, was du am meisten willst.",
      "es": "La disciplina es elegir entre lo que quieres ahora y lo que más quieres.",
      "ja": "規律とは、今欲しいものと一番欲しいもののどちらを選ぶかということです。",
      "ru": "Дисциплина — это выбор между тем, чего ты хочешь сейчас, и тем, чего ты хочешь больше всего."
    },
    <String, String>{
      "en": "Small daily improvements over time lead to stunning results.",
      "tr": "Zaman içinde yapılan küçük günlük gelişmeler, göz alıcı sonuçlara yol açar.",
      "it": "Piccoli miglioramenti quotidiani nel tempo portano a risultati straordinari.",
      "fr": "De petits progrès quotidiens finissent par donner des résultats époustouflants.",
      "de": "Kleine tägliche Verbesserungen führen im Laufe der Zeit zu beeindruckenden Ergebnissen.",
      "es": "Pequeñas mejoras diarias con el tiempo conducen a resultados deslumbrantes.",
      "ja": "日々の小さな改善が、やがて驚くべき結果につながる。",
      "ru": "Маленькие ежедневные улучшения со временем приводят к потрясающим результатам."
    },
    <String, String>{
      "en": "Your body can stand almost anything. It’s your mind that you have to convince.",
      "tr": "Vücudun neredeyse her şeye dayanabilir; ikna etmen gereken zihnindir.",
      "it": "Il tuo corpo può sopportare quasi tutto. È la tua mente che devi convincere.",
      "fr": "Ton corps peut tout supporter ou presque. C'est ton esprit qu'il faut convaincre.",
      "de": "Dein Körper hält fast allem stand. Es ist dein Geist, den du überzeugen musst.",
      "es": "Tu cuerpo puede soportar casi cualquier cosa. Es tu mente la que tienes que convencer.",
      "ja": "あなたの体はほとんどのことに耐えられる。説得しなければならないのはあなたの心だ。",
      "ru": "Твое тело способно выдержать практически все. Убедить нужно свой разум."
    },
    <String, String>{
      "en": "Mastery isn't about being the best. It's about being better than you were yesterday.",
      "tr": "Ustalık en iyi olmakla ilgili değildir; dünkünden daha iyi olmakla ilgilidir.",
      "it": "La maestria non significa essere il migliore. Significa essere migliore di ieri.",
      "fr": "La maîtrise ne consiste pas à être le meilleur. Il s'agit d'être meilleur qu'hier.",
      "de": "Meisterschaft bedeutet nicht, der Beste zu sein. Es geht darum, besser zu sein als gestern.",
      "es": "La maestría no se trata de ser el mejor. Se trata de ser mejor que ayer.",
      "ja": "極めるとは一番になることではない。昨日の自分より良くなることだ。",
      "ru": "Мастерство — это не стремление быть лучшим. Это стремление быть лучше, чем вчера."
    },
    <String, String>{
      "en": "Energy flows where attention goes. Fuel your body for maximum output.",
      "tr": "Enerji, dikkatin gittiği yere akar. Maksimum performans için vücudunu doğru besle.",
      "it": "L'energia scorre dove va l'attenzione. Alimenta il tuo corpo per la massima resa.",
      "fr": "L'énergie va là où va l'attention. Nourris ton corps pour un rendement maximal.",
      "de": "Energie fließt dorthin, wo die Aufmerksamkeit hingeht. Nähre deinen Körper für maximale Leistung.",
      "es": "La energía fluye hacia donde va la atención. Alimenta tu cuerpo para un rendimiento máximo.",
      "ja": "エネルギーは意識の向かうところに流れる。最高のパフォーマンスのために体を燃料で満たせ。",
      "ru": "Энергия течет туда, куда направлено внимание. Подпитывай свое тело для максимальной отдачи."
    },
    <String, String>{
      "en": "Action is the foundational key to all success.",
      "tr": "Eylem, tüm başarıların temel anahtarıdır.",
      "it": "L'azione è la chiave fondamentale di ogni successo.",
      "fr": "L'action est la clé fondamentale de tout succès.",
      "de": "Handeln ist der grundlegende Schlüssel zu jedem Erfolg.",
      "es": "La acción es la clave fundamental de todo éxito.",
      "ja": "行動こそがすべての成功の基本となる鍵である。",
      "ru": "Действие — это фундаментальный ключ к любому успеху."
    },
    <String, String>{
      "en": "Push harder than yesterday if you want a different tomorrow.",
      "tr": "Yarın farklı bir şey istiyorsan, dünlükten daha sert zorla.",
      "it": "Spingi più forte di ieri se vuoi un domani diverso.",
      "fr": "Pousse plus fort qu'hier si tu veux un demain différent.",
      "de": "Streng dich mehr an als gestern, wenn du ein anderes Morgen willst.",
      "es": "Esfuérzate más que ayer si quieres un mañana diferente.",
      "ja": "違う明日を望むなら、昨日よりも強く自分を追い込め。",
      "ru": "Выкладывайся сильнее, чем вчера, если хочешь другого завтра."
    },
    <String, String>{
      "en": "Consistency beats intensity when intensity is inconsistent.",
      "tr": "Yoğunluk istikrarsız olduğunda, süreklilik her zaman yoğunluğu yener.",
      "it": "La costanza batte l'intensità quando l'intensità è incostante.",
      "fr": "La régularité bat l'intensité quand l'intensité est irrégulière.",
      "de": "Beständigkeit schlägt Intensität, wenn die Intensität unbeständig ist.",
      "es": "La constancia vence a la intensidad cuando la intensidad es inconstante.",
      "ja": "強さが不確かであるとき、継続は強さを打ち負かす。",
      "ru": "Постоянство побеждает интенсивность, когда интенсивность непостоянна."
    },
    <String, String>{
      "en": "You don't get what you wish for. You get what you work for.",
      "tr": "Dilediğini değil, uğruna çalıştığını alırsın.",
      "it": "Non ottieni ciò che desideri. Ottieni ciò per cui lavori.",
      "fr": "Tu n'obtiens pas ce que tu désires. Tu obtiens ce pour quoi tu travailles.",
      "de": "Du bekommst nicht, was du dir wünschst. Du bekommst, wofür du arbeitest.",
      "es": "No obtienes lo que deseas. Obtienes por lo que trabajas.",
      "ja": "望むものが手に入るのではない。努力したものが手に入るのだ。",
      "ru": "Ты получаешь не то, о чем мечтаешь. Ты получаешь то, ради чего работаешь."
    },
    <String, String>{
      "en": "Pain is temporary. Pride is forever.",
      "tr": "Acı geçicidir, gurur kalıcıdır.",
      "it": "Il dolore è temporaneo. L'orgoglio è per sempre.",
      "fr": "La douleur est temporaire. La fierté est éternelle.",
      "de": "Schmerz ist temporär. Stolz währt ewig.",
      "es": "El dolor es temporal. El orgullo es para siempre.",
      "ja": "痛みは一時的なものだが、誇りは永遠だ。",
      "ru": "Боль временна. Гордость вечна."
    },
    <String, String>{
      "en": "Build a body that works as hard as your ambition.",
      "tr": "Hırsın kadar sıkı çalışan bir vücut inşa et.",
      "it": "Costruisci un corpo che lavori sodo quanto la tua ambizione.",
      "fr": "Construis un corps qui travaille aussi dur que ton ambition.",
      "de": "Baue einen Körper auf, der so hart arbeitet wie dein Ehrgeiz.",
      "es": "Construye un cuerpo que trabaje tan duro como tu ambición.",
      "ja": "あなたの野心と同じくらいハードに働く体を作り上げろ。",
      "ru": "Построй тело, которое работает так же упорно, как твои амбиции."
    },
    <String, String>{
      "en": "The only bad workout is the one that didn't happen.",
      "tr": "Tek kötü antrenman, hiç yapılmayandır.",
      "it": "L'unico brutto allenamento è quello che non è stato fatto.",
      "fr": "Le seul mauvais entraînement est celui qui n'a pas eu lieu.",
      "de": "Das einzige schlechte Training ist das, das nicht stattgefunden hat.",
      "es": "El único mal entrenamiento es el que no se hizo.",
      "ja": "最悪のワークアウトとは、行われなかったワークアウトだけだ。",
      "ru": "Единственная плохая тренировка — это та, которой не было."
    },
    <String, String>{
      "en": "Excellence is not an act, but a habit.",
      "tr": "Mükemmellik bir eylem değil, bir alışkanlıktır.",
      "it": "L'eccellenza non è un atto, ma un'abitudine.",
      "fr": "L'excellence n'est pas un acte, mais une habitude.",
      "de": "Exzellenz ist keine Handlung, sondern eine Gewohnheit.",
      "es": "La excelencia no es un acto, sino un hábito.",
      "ja": "卓越性とは単発の行為ではなく、習慣である。",
      "ru": "Совершенство — это не действие, а привычка."
    }
  ];

  static Future<void> initialize([String? langCode]) async {
    final String activeLang = langCode ?? Intl.defaultLocale ?? 'tr';
    if (_cachedItemsMap.containsKey(activeLang)) return;
    try {
      final String assetPath = 'assets/tactical_quotes_$activeLang.json';
      final String response = await rootBundle.loadString(assetPath);
      final List<dynamic> data = json.decode(response);
      _cachedItemsMap[activeLang] = data.map((json) => MotivationItem.fromJson(json, activeLang)).toList();
    } catch (_) {
      try {
        final String fallbackResponse = await rootBundle.loadString('assets/tactical_quotes_tr.json');
        final List<dynamic> data = json.decode(fallbackResponse);
        _cachedItemsMap[activeLang] = data.map((json) => MotivationItem.fromJson(json, 'tr')).toList();
      } catch (e) {
        _cachedItemsMap[activeLang] = <MotivationItem>[
          MotivationItem(
            title: DynamicTranslations.get(activeLang, 'motivation_title_fallback'),
            content: DynamicTranslations.get(activeLang, 'motivation_content_fallback'),
            category: "tip",
          ),
        ];
      }
    }
  }

  static MotivationItem getDailyMotivation([String? langCode]) {
    final String activeLang = langCode ?? Intl.defaultLocale ?? 'tr';
    final List<MotivationItem> items = getAllItems(activeLang);
    if (items.isEmpty) {
      return MotivationItem(
        title: DynamicTranslations.get(activeLang, 'category_motivation'),
        content: DynamicTranslations.get(activeLang, 'motivation_content_fallback'),
        category: "motivasyon",
      );
    }
    final Random random = Random();
    return items[random.nextInt(items.length)];
  }

  static List<MotivationItem> getAllItems([String? langCode]) {
    final String activeLang = langCode ?? Intl.defaultLocale ?? 'tr';
    final List<MotivationItem> cached = _cachedItemsMap[activeLang] ?? <MotivationItem>[];
    
    final List<MotivationItem> extraItems = kMultiLingualQuotes.map((Map<String, String> qMap) {
      final String text = qMap[activeLang] ?? qMap['en'] ?? qMap['tr'] ?? '';
      return MotivationItem(
        title: DynamicTranslations.get(activeLang, 'category_motivation'),
        content: text,
        category: 'motivasyon',
      );
    }).toList();

    return <MotivationItem>[...extraItems, ...cached];
  }
}

class MotivationItem {
  final String title;
  final String content;
  final String category;

  MotivationItem({
    required this.title,
    required this.content,
    required this.category,
  });

  factory MotivationItem.fromJson(Map<String, dynamic> json, [String? langCode]) {
    final String activeLang = langCode ?? Intl.defaultLocale ?? 'tr';
    final String category = json['category'] ?? 'Gelişim';
    final String title = _getTitleForCategory(category, activeLang);
    
    return MotivationItem(
      title: title,
      content: json['text'] ?? '',
      category: category,
    );
  }

  static String _getTitleForCategory(String category, String langCode) {
    switch (category) {
      case 'motivasyon':
        return DynamicTranslations.get(langCode, 'category_motivation');
      case 'saglik':
        return DynamicTranslations.get(langCode, 'category_health');
      case 'dogacevre':
        return DynamicTranslations.get(langCode, 'category_nature');
      case 'kisiselgelisim':
        return DynamicTranslations.get(langCode, 'category_quote_of_day');
      case 'bilgi':
        return DynamicTranslations.get(langCode, 'category_did_you_know');
      default:
        return DynamicTranslations.get(langCode, 'category_daily_message');
    }
  }
}
