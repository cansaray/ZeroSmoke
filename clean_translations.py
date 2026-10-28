import re

with open('lib/core/localization/dynamic_translations.dart', 'r') as f:
    lines = f.readlines()

new_lines = []
lang_block = None
seen_keys = set()

for line in lines:
    m_lang = re.match(r"\s*'([a-z]{2})':\s*\{", line)
    if m_lang:
        lang_block = m_lang.group(1)
        seen_keys = set()
        new_lines.append(line)
        continue

    m_key = re.match(r"\s*'([a-zA-Z0-9_]+)':", line)
    if m_key and lang_block:
        key = m_key.group(1)
        if key in seen_keys:
            continue
        seen_keys.add(key)
    
    new_lines.append(line)

with open('lib/core/localization/dynamic_translations.dart', 'w') as f:
    f.writelines(new_lines)

