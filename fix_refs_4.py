import re

def fix_ref(path):
    with open(path, 'r') as f:
        content = f.read()
    content = content.replace("ProviderScope.containerOf(context).read(localeProvider).languageCode", "ref.read(localeProvider).languageCode")
    with open(path, 'w') as f:
        f.write(content)

fix_ref('lib/features/dashboard/presentation/providers/milestone_provider.dart')
