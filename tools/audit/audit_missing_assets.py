#!/usr/bin/env python3
"""Lista assets referenciados por require()/import no código original que NÃO existem no repositório.
Uso: python3 tools/audit/audit_missing_assets.py /caminho/Meme-Fighter-Game"""
import os, re, sys
from collections import Counter
root_repo = sys.argv[1] if len(sys.argv) > 1 else '.'
os.chdir(root_repo)
EXT = r'(?:png|webp|jpe?g|gif|mp3|wav|ogg|ttf|svg|json)'
refs = {}
for root, _, files in os.walk('src'):
    for f in files:
        if not f.endswith(('.ts', '.tsx')): continue
        p = os.path.join(root, f)
        txt = open(p, encoding='utf8', errors='ignore').read()
        for rx in (rf"require\(\s*['\"]([^'\"]+\.{EXT})['\"]\s*\)", rf"from\s+['\"](\.[^'\"]+\.{EXT})['\"]"):
            for m in re.finditer(rx, txt):
                refs.setdefault(os.path.normpath(os.path.join(root, m.group(1))), set()).add(p)
missing = sorted(a for a in refs if not os.path.exists(a))
print(f'referências: {len(refs)} | ausentes: {len(missing)}')
for d, n in Counter(os.path.dirname(m) for m in missing).most_common(): print(n, d)
