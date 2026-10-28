import re

def fix_ref(path, old, new):
    with open(path, 'r') as f:
        content = f.read()
    content = content.replace(old, new)
    with open(path, 'w') as f:
        f.write(content)

fix_ref('lib/features/achievements/presentation/screens/achievements_screen.dart', "ref.watch(localeProvider)", "ProviderScope.containerOf(context).read(localeProvider)")
fix_ref('lib/features/dashboard/presentation/screens/dashboard_screen.dart', "ref.watch(localeProvider)", "ProviderScope.containerOf(context).read(localeProvider)")
fix_ref('lib/features/sharing/presentation/widgets/share_story_widget.dart', "ref.watch(localeProvider)", "ProviderScope.containerOf(context).read(localeProvider)")
fix_ref('lib/features/dashboard/presentation/widgets/medal_ceremony_overlay.dart', "ref.watch(localeProvider)", "ProviderScope.containerOf(context).read(localeProvider)")

