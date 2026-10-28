import re

def process_file(path, add_import=None):
    with open(path, 'r') as f:
        content = f.read()
    
    if add_import and add_import not in content:
        content = content.replace("import 'package:flutter/material.dart';", f"import 'package:flutter/material.dart';\n{add_import}")
        
    with open(path, 'w') as f:
        f.write(content)

process_file('lib/features/dashboard/presentation/providers/milestone_provider.dart', "import 'package:zero_smoke/core/localization/locale_provider.dart';")
process_file('lib/features/sharing/presentation/widgets/share_story_widget.dart', "import 'package:zero_smoke/core/localization/locale_provider.dart';\nimport 'package:flutter_riverpod/flutter_riverpod.dart';")
process_file('lib/features/dashboard/presentation/widgets/medal_ceremony_overlay.dart', "import 'package:zero_smoke/core/localization/locale_provider.dart';\nimport 'package:flutter_riverpod/flutter_riverpod.dart';")

