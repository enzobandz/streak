#!/usr/bin/env python3
"""Extracts user-facing string keys from the Swift sources the way Xcode's String Catalog does:
String(localized:), Text("..."), Label("...", ...), Button("..."), navigationTitle(Text(...)), etc.
Interpolations become format specifiers (%lld for integers, %@ otherwise)."""
import re, os, json, sys
ROOT = os.path.join(os.path.dirname(__file__), '..', 'App', 'Tuckaway')
INT_HINT = re.compile(r'^(.* \+ 1|inTray|capacity|n|i|c \+ 1|s \+ 1|count|cost|coins|left|lvl|lvl\.level|stars|reward\.stars|value|w\.wins|w\.stars|number|swaps|capacity|style\.cost|m\.progress|m\.target|tray\.count|session\..*count|.*\.count|.*Count|.*Reward|.*target.*|.*Target.*|Economy\..*|mode\.unlockAtClassicLevel|app\.profile\.playStreak\.current|session\.state\.tray\.count|session\.trayCapacity|max\(.*\)|ProductID\.coinGrant.*|.*\.level|reward\.xp|a\.points)$')
pats = [r'String\(localized:\s*"((?:[^"\\]|\\.)*)"', r'\bText\("((?:[^"\\]|\\.)*)"\)', r'\bLabel\("((?:[^"\\]|\\.)*)",',
        r'\bButton\("((?:[^"\\]|\\.)*)"', r'\bText\("((?:[^"\\]|\\.)*)"\)\.tag', r'ProgressView\("((?:[^"\\]|\\.)*)"']
keys = {}
for dp, _, files in os.walk(ROOT):
    for f in files:
        if not f.endswith('.swift'): continue
        src = open(os.path.join(dp, f)).read()
        for p in pats:
            for m in re.finditer(p, src):
                raw = m.group(1)
                def spec(mm):
                    e = mm.group(1).strip()
                    return '%lld' if INT_HINT.match(e) else '%@'
                key = re.sub(r'\\\(((?:[^()]|\([^()]*\))*)\)', spec, raw).replace('\\"', '"')
                keys.setdefault(key, f)
json.dump(sorted(keys), open(os.path.join(os.path.dirname(__file__), 'keys.json'), 'w'), indent=1, ensure_ascii=False)
print(len(keys), 'keys')
for k in sorted(keys): print(repr(k))
