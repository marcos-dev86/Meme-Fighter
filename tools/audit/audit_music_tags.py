#!/usr/bin/env python3
"""Lê as tags ID3 das músicas do original (título/artista) para apoiar a auditoria de licenças.
Uso: pip install mutagen; python3 tools/audit/audit_music_tags.py /caminho/Meme-Fighter-Game"""
import glob, os, sys
from mutagen.mp3 import MP3
base = sys.argv[1] if len(sys.argv) > 1 else '.'
for f in sorted(glob.glob(os.path.join(base, 'assets/audio/music/*.mp3'))):
    m = MP3(f); t = m.tags or {}
    g = lambda k: str(t[k]) if k in t else '-'
    print(f'{os.path.basename(f):22s} {m.info.length:6.1f}s  {g("TIT2")} | {g("TPE1")}')
