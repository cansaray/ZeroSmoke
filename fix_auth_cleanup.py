import re

with open('lib/core/services/auth_cleanup_service.dart', 'r') as f:
    content = f.read()

content = content.replace("          const SnackBar(\n            content: Text(DynamicTranslations.get(Localizations.localeOf(context).languageCode, 'reset_success_msg')),\n            backgroundColor: Color(0xFF10B981),\n            behavior: SnackBarBehavior.floating,\n          ),", "          SnackBar(\n            content: Text(DynamicTranslations.get(Localizations.localeOf(context).languageCode, 'reset_success_msg')),\n            backgroundColor: const Color(0xFF10B981),\n            behavior: SnackBarBehavior.floating,\n          ),")

with open('lib/core/services/auth_cleanup_service.dart', 'w') as f:
    f.write(content)
