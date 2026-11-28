#!/usr/bin/env python3
"""Builds App/Tuckaway/Resources/Localizable.xcstrings and InfoPlist.xcstrings.
Fails if any extracted UI key lacks a translation or a translation changes placeholders."""
import json, os, re, sys, subprocess
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from translations import T, ACH_TEMPLATES
LANGS = ["es", "fr", "de", "pt-BR", "ja", "ko", "zh-Hans", "zh-Hant"]
OUT = os.path.join(HERE, "..", "App", "Tuckaway", "Resources")
subprocess.run([sys.executable, os.path.join(HERE, "extract.py")], check=True, stdout=subprocess.DEVNULL)
keys = json.load(open(os.path.join(HERE, "keys.json")))
catalog = json.load(open(os.path.join(HERE, "..", "ArtPipeline", "catalog.json")))
mat_names = {m["id"]: m["names"] for m in catalog["materials"]}

entries = {}
errors = []
def ph(s): return re.findall(r"%(?:lld|@)", s)
def add(key, en, values):
    if len(values) != 8: errors.append(f"{key}: {len(values)} translations"); return
    for lang, v in zip(LANGS, values):
        if sorted(ph(v)) != sorted(ph(en)): errors.append(f"{key} [{lang}] placeholder mismatch: {v}")
    entries[key] = {"en": en, **dict(zip(LANGS, values))}

for k in keys:
    if k not in T: errors.append(f"missing translation: {k!r}"); continue
    add(k, k, T[k])
for k in ["Relaxed", "Easy", "Medium", "Hard", "Expert", "Classic", "Cottage", "Modern", "Scandi", "Botanical",
          "Festive", "Coastal", "Gilded", "Midcentury", "Japandi", "Royal"]:
    add(k, k, T[k])

ach_ids = (["first_tuck"] + [f"classic_{n}" for n in (10, 50, 100, 250, 500, 1000)] + [f"items_{n}" for n in (100, 1000, 5000, 20000)]
           + [f"perfect_{n}" for n in (10, 50, 200)] + ["all_rooms", "first_drawer", "daily_first", "daily_streak_7", "daily_streak_30",
           "daily_25", "zen_30min", "expert_10", "expert_100", "speed_10", "endless_10", "endless_30", "placement_10", "placement_100",
           "decorate_first", "decorate_10", "discover_100", "discover_all"] + [f"material_{m}_250" for m in ("glass", "fabric", "wood", "metal", "ceramic", "paper")]
           + ["player_level_10", "player_level_50"])
for aid in ach_ids:
    tpl, n, m = None, None, None
    for pat, vals in ACH_TEMPLATES.items():
        rx = "^" + re.escape(pat).replace(r"\{n\}", r"(?P<n>\d+)").replace(r"\{m\}", r"(?P<m>[a-z]+)") + "$"
        mm = re.match(rx, aid)
        if mm: tpl, n, m = vals, mm.groupdict().get("n"), mm.groupdict().get("m"); break
    if not tpl: errors.append(f"no achievement template for {aid}"); continue
    langs = ["en"] + LANGS
    out = {}
    for i, lang in enumerate(langs):
        s = tpl[i]
        if n: s = s.replace("{n}", f"{int(n):,}" if lang == "en" else n)
        if m: s = s.replace("{M}", mat_names[m][lang if lang != "pt-BR" else "pt-BR"])
        out[lang] = s
    entries[f"ach.{aid}"] = out

if errors:
    print("LOCALIZATION ERRORS:\n  " + "\n  ".join(errors[:60])); sys.exit(1)

def catalog_json(entries):
    strings = {}
    for key, vals in sorted(entries.items()):
        strings[key] = {"extractionState": "manual", "localizations": {
            lang: {"stringUnit": {"state": "translated", "value": v}} for lang, v in vals.items()}}
    return {"sourceLanguage": "en", "strings": strings, "version": "1.0"}

json.dump(catalog_json(entries), open(os.path.join(OUT, "Localizable.xcstrings"), "w"), ensure_ascii=False, indent=2)
att = {"en": "Your choice lets ads stay relevant. Tuckaway never requires ads to finish a level, and you can play fully offline.",
       "es": "Tu elección permite que los anuncios sean relevantes. Tuckaway nunca exige ver anuncios para terminar un nivel y puedes jugar sin conexión.",
       "fr": "Votre choix permet d’afficher des publicités pertinentes. Tuckaway n’impose jamais de pub pour finir un niveau, et se joue entièrement hors ligne.",
       "de": "Deine Wahl hält Werbung relevant. Tuckaway verlangt nie Werbung, um ein Level zu schaffen, und läuft komplett offline.",
       "pt-BR": "Sua escolha mantém os anúncios relevantes. O Tuckaway nunca exige anúncios para concluir um nível, e dá para jogar totalmente offline.",
       "ja": "許可すると広告があなたに合った内容になります。Tuckawayはレベルクリアに広告視聴を求めることはなく、完全にオフラインでも遊べます。",
       "ko": "허용하면 광고가 더 관련성 있게 표시돼요. Tuckaway는 레벨을 깨기 위해 광고를 요구하지 않으며 완전히 오프라인으로도 즐길 수 있어요.",
       "zh-Hans": "你的选择能让广告更贴合你。Tuckaway 从不要求看广告才能过关，并可完全离线游玩。",
       "zh-Hant": "你的選擇能讓廣告更貼近你。Tuckaway 從不要求看廣告才能過關，並可完全離線遊玩。"}
info = {"NSUserTrackingUsageDescription": att, "CFBundleDisplayName": {l: "Tuckaway" for l in ["en"] + LANGS}}
json.dump(catalog_json(info), open(os.path.join(OUT, "InfoPlist.xcstrings"), "w"), ensure_ascii=False, indent=2)
print(f"Localizable.xcstrings: {len(entries)} keys x 9 languages; InfoPlist.xcstrings: {len(info)} keys")
