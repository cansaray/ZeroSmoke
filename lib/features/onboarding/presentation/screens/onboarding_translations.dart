class OnboardingTranslations {
  static const Map<String, Map<String, String>> strings = {
    'tr': {
      'q1_n1': 'Hiç kimse geriye gidip yeni bir başlangıç yapamaz; ama bugün ',
      'q1_h': 'YENİ BİR SON',
      'q1_n2': ' yapıp yeniden başlayabilirsin.',
      'q2_n1': 'Güçlü bir yolculuk, ',
      'q2_h': 'KENDİNE VERDİĞİN İSİMLE',
      'q2_n2': ' ve doğru kimlikle başlar.',
      'q3_n1': 'Kendi potansiyelini keşfet, ',
      'q3_h': 'BİYOLOJİK KORUMA',
      'q3_n2': ' seviyeni üst düzeye çıkar.',
      'profile_title': 'Kullanıcı Profili & Kimlik',
      'profile_desc': 'Yolculuğunu kişiselleştirmek için adını ve soyadını gir.',
      'profile_hint': 'Adınız ve Soyadınız',
      'profile_eg': 'Örn: Kadir Can',
      'continue_btn': 'Devam Et',
      'start_btn': 'Yolculuğa Başla',
    },
    'en': {
      'q1_n1': 'Nobody can go back and start a new beginning, but anyone can start today and make a ',
      'q1_h': 'NEW ENDING',
      'q1_n2': '.',
      'q2_n1': 'A strong journey begins with the ',
      'q2_h': 'NAME YOU GIVE YOURSELF',
      'q2_n2': ' and the right identity.',
      'q3_n1': 'Discover your potential and maximize your ',
      'q3_h': 'BIOLOGICAL PROTECTION',
      'q3_n2': ' level.',
      'profile_title': 'User Profile & Identity',
      'profile_desc': 'Enter your first and last name to personalize your journey.',
      'profile_hint': 'Your First and Last Name',
      'profile_eg': 'e.g. Kadir Can',
      'continue_btn': 'Continue',
      'start_btn': 'Start Journey',
    }
  };

  static String get(String langCode, String key) {
    if (strings.containsKey(langCode)) {
      return strings[langCode]![key] ?? strings['en']![key] ?? '';
    }
    return strings['en']![key] ?? '';
  }
}
