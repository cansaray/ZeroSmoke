import re

def process_file(path, replacements):
    try:
        with open(path, 'r', encoding='utf-8') as f:
            content = f.read()
            
        for old, new in replacements.items():
            content = content.replace(old, new)
            
        with open(path, 'w', encoding='utf-8') as f:
            f.write(content)
    except FileNotFoundError:
        pass

# Add imports to top
def add_import(path):
    try:
        with open(path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        needed_import = "import 'package:zero_smoke/core/localization/dynamic_translations.dart';\nimport 'package:zero_smoke/core/localization/locale_provider.dart';"
        
        if 'DynamicTranslations' not in content:
            content = content.replace("import 'package:flutter/material.dart';", f"import 'package:flutter/material.dart';\n{needed_import}")
            
        with open(path, 'w', encoding='utf-8') as f:
            f.write(content)
    except FileNotFoundError:
        pass


process_file('lib/features/dashboard/presentation/screens/dream_chest_screen.dart', {
    'Text("Hata: $e", style: TextStyle(color: dayCycleTheme.textPrimary))': 'Text("${DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'error_label\')}: $e", style: TextStyle(color: dayCycleTheme.textPrimary))'
})

process_file('lib/features/dashboard/presentation/screens/savings_detail_screen.dart', {
    'Text("Kurlar güncellenirken hata oluştu: $e")': 'Text("${DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'error_currency_update\')}: $e")'
})

process_file('lib/features/dashboard/presentation/screens/stats_detail_screen.dart', {
    'Text("Hata: $e", style: TextStyle(color: dayTheme.textPrimary))': 'Text("${DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'error_label\')}: $e", style: TextStyle(color: dayTheme.textPrimary))'
})

process_file('lib/features/dashboard/presentation/screens/dashboard_screen.dart', {
    'Text("Ses seçme özelliği için \'file_picker\' paketi gereklidir.")': 'Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'error_file_picker_needed\'))',
    'const Text("Özel Ses Seç",': 'Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'select_custom_sound\'),'
})

process_file('lib/features/dashboard/presentation/widgets/crisis_heatmap.dart', {
    'Text("Düşük ",': 'Text("${DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'low\')} ",'
})

process_file('lib/features/dashboard/presentation/widgets/dashboard_extra_cards.dart', {
    'Text("Canlı Döviz Kurları Güncellendi! 💱")': 'Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'currency_updated\'))'
})

process_file('lib/features/dashboard/presentation/widgets/dream_chest_card.dart', {
    'Text("İPTAL",': 'Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'cancel\').toUpperCase(),',
    'Text("KAYDET",': 'Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'save\').toUpperCase(),'
})

process_file('lib/features/dashboard/presentation/widgets/health_milestone_card.dart', {
    'Text("Paylaşım hatası: $e")': 'Text("${DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'share_error\')}: $e")'
})

process_file('lib/features/dashboard/presentation/widgets/smart_focus_banner.dart', {
    'Text("Motivasyon sözü panoya kopyalandı!")': 'Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'quote_copied\'))'
})

process_file('lib/features/onboarding/presentation/screens/onboarding_screen.dart', {
    'const SnackBar(content: Text("Lütfen adınızı girin"),': 'SnackBar(content: Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'onboarding_error_name\')),',
    'const SnackBar(content: Text("Lütfen bırakma tarihinizi seçin"),': 'SnackBar(content: Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'onboarding_error_date\')),',
    'const SnackBar(content: Text("Lütfen tüketim bilgilerini eksiksiz doldurun"),': 'SnackBar(content: Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'onboarding_error_consumption\')),',
    'const SnackBar(content: Text("Lütfen maliyet ve kullanım süresini girin"),': 'SnackBar(content: Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'onboarding_error_cost\')),'
})

process_file('lib/features/achievements/presentation/widgets/achievement_card.dart', {
    'const Text("DEVAM ET",': 'Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'btn_continue\').toUpperCase(),'
})

process_file('lib/features/settings/presentation/screens/edit_settings_screen.dart', {
    'const Text("Sıfırlama tamamlandı. Yeni sayfan hayırlı olsun! 🚀")': 'Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'reset_completed\'))'
})

process_file('lib/features/recovery/presentation/screens/relapse_autopsy_screen.dart', {
    'const Text("ANALİZİ TAMAMLA",': 'Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'complete_analysis\'),'
})

process_file('lib/features/auth/presentation/screens/login_screen.dart', {
    'Text("Giriş başarısız: $e")': 'Text("${DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'login_failed\')}: $e")'
})

process_file('lib/features/sharing/presentation/widgets/share_story_widget.dart', {
    'Text("Paylaşım başlatılamadı: $e")': 'Text("${DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'share_failed\')}: $e")'
})

process_file('lib/features/spotter/presentation/screens/spotter_screen.dart', {
    'Text("Hata: $e")': 'Text("${DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'error_label\')}: $e")',
    'const SnackBar(content: Text("Partner başarıyla bağlandı!"))': 'SnackBar(content: Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'spotter_connected\')))',
    'Text("SPOTTER (ACCOUNTABILITY)",': 'Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'spotter_title\').toUpperCase(),',
    'Text("DAVET KODU OLUŞTUR",': 'Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'spotter_create_code\').toUpperCase(),',
    'Text("BİR PARTNER\'A KATIL",': 'Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'spotter_join\').toUpperCase(),',
    'const Text("KOD İLE BAĞLAN",': 'Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'spotter_connect_with_code\').toUpperCase(),',
    'const Text("Arkadaşın bu kodu girerek sana bağlanabilir.",': 'Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'spotter_code_hint\'),',
    'const SnackBar(content: Text("Kod kopyalandı!"))': 'SnackBar(content: Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'code_copied\')))',
    'const Text("KODU KOPYALA")': 'Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'copy_code\'))',
    'Text("PARTNER DURUMU (CANLI)",': 'Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'spotter_status_title\').toUpperCase(),',
    'const Text("Veri bekleniyor...")': 'Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'waiting_data\'))',
    'const Text("ONA DESTEK MESAJI AT")': 'Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, \'spotter_send_support\'))'
})

process_file('lib/core/services/auth_cleanup_service.dart', {
    'Text("Tüm yerel veriler ve ayarlar başarıyla sıfırlandı.")': 'Text(DynamicTranslations.get(Localizations.localeOf(context).languageCode, \'reset_success_msg\'))',
    'Text("Veri sıfırlama sırasında bir hata oluştu: $e")': 'Text("${DynamicTranslations.get(Localizations.localeOf(context).languageCode, \'reset_error_msg\')}: $e")'
})

process_file('lib/core/navigation/app_router.dart', {
    'const Text("Sayfa Bulunamadı")': 'Text(DynamicTranslations.get(Localizations.localeOf(context).languageCode, \'page_not_found\'))'
})

process_file('lib/core/security/biometric_auth_service.dart', {
    'const Text("Anladım",': 'Text(DynamicTranslations.get(Localizations.localeOf(context).languageCode, \'info_got_it\'),'
})

# Add missing imports for files missing it
add_import('lib/features/dashboard/presentation/screens/savings_detail_screen.dart')
add_import('lib/features/dashboard/presentation/screens/dashboard_screen.dart')
add_import('lib/features/dashboard/presentation/widgets/crisis_heatmap.dart')
add_import('lib/features/dashboard/presentation/widgets/dashboard_extra_cards.dart')
add_import('lib/features/dashboard/presentation/widgets/dream_chest_card.dart')
add_import('lib/features/dashboard/presentation/widgets/smart_focus_banner.dart')
add_import('lib/features/onboarding/presentation/screens/onboarding_screen.dart')
add_import('lib/features/achievements/presentation/widgets/achievement_card.dart')
add_import('lib/features/settings/presentation/screens/edit_settings_screen.dart')
add_import('lib/features/recovery/presentation/screens/relapse_autopsy_screen.dart')
add_import('lib/features/auth/presentation/screens/login_screen.dart')
add_import('lib/features/spotter/presentation/screens/spotter_screen.dart')
add_import('lib/core/services/auth_cleanup_service.dart')
add_import('lib/core/navigation/app_router.dart')
add_import('lib/core/security/biometric_auth_service.dart')

