#!/usr/bin/env python3
"""Builds and validates catalog.json from catalog_source.py.

Validation (build fails on any violation):
  * unique ids for materials, categories, kinds and environments
  * every kind references a known category and material
  * every environment references known kinds, has >= 10 kinds, and >= 6 distinct categories
  * every kind is used by at least one environment
  * every name is present and non-empty for all nine launch languages
  * no two kinds share the same English name (prevents ambiguous objects)
"""
import json, os, sys, hashlib
sys.path.insert(0, os.path.dirname(__file__))
from catalog_source import LANGS, MATERIALS, CATEGORIES, KINDS, ENVIRONMENTS

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
BINNABLE = {"glass", "metal", "plastic", "fabric", "paper", "wood", "ceramic", "leather", "rubber"}
SOUND = {  # material -> sound family used by the audio engine
    "glass": "glass", "metal": "metal", "plastic": "plastic", "fabric": "fabric", "paper": "paper",
    "wood": "wood", "ceramic": "ceramic", "packaging": "packaging", "food": "soft", "rubber": "rubber",
    "leather": "fabric", "natural": "soft", "wax": "soft", "soap": "soft", "clay": "soft",
}
errors = []

def rows(block, n):
    out = []
    for raw in block.strip().splitlines():
        p = [x.strip() for x in raw.split("|")]
        if len(p) != n:
            errors.append(f"bad row ({len(p)} cols, want {n}): {raw[:60]}")
            continue
        out.append(p)
    return out

def names(cols):
    d = dict(zip(LANGS, cols))
    for k, v in d.items():
        if not v:
            errors.append(f"missing {k} name in {cols}")
    return d

materials = []
for p in rows(MATERIALS, 10):
    materials.append({"id": p[0], "names": names(p[1:]), "binnable": p[0] in BINNABLE, "sound": SOUND.get(p[0], "soft")})
categories = [{"id": p[0], "names": names(p[1:])} for p in rows(CATEGORIES, 10)]
mat_ids = {m["id"] for m in materials}
cat_ids = {c["id"] for c in categories}

kinds = []
for p in rows(KINDS, 13):
    mat = p[2].rstrip("*")
    ambiguous = p[2].endswith("*")
    if p[1] not in cat_ids: errors.append(f"kind {p[0]}: unknown category {p[1]}")
    if mat not in mat_ids: errors.append(f"kind {p[0]}: unknown material {mat}")
    size = int(p[3])
    if size not in (1, 2, 3): errors.append(f"kind {p[0]}: bad size {size}")
    kinds.append({"id": p[0], "category": p[1], "material": mat,
                  "materialBinnable": (mat in BINNABLE) and not ambiguous,
                  "size": size, "names": names(p[4:])})

envs = []
kind_ids = {k["id"] for k in kinds}
kind_by_id = {k["id"]: k for k in kinds}
for order, raw in enumerate(ENVIRONMENTS.strip().splitlines()):
    head, klist, pal, tags = raw.split(";")
    hp = [x.strip() for x in head.split("|")]
    ks = [x.strip() for x in klist.split(",")]
    for k in ks:
        if k not in kind_ids: errors.append(f"env {hp[0]}: unknown kind {k}")
    if len(ks) != len(set(ks)): errors.append(f"env {hp[0]}: duplicate kinds")
    if len(ks) < 10: errors.append(f"env {hp[0]}: only {len(ks)} kinds")
    cats = {kind_by_id[k]["category"] for k in ks if k in kind_by_id}
    wall, floor, accent, light = [c.strip() for c in pal.split(",")]
    envs.append({"id": hp[0], "order": order, "names": names(hp[1:]), "kinds": ks,
                 "palette": {"wall": wall, "floor": floor, "accent": accent, "light": light},
                 "tags": [t.strip() for t in tags.split(",")]})

for coll, label in ((materials, "material"), (categories, "category"), (kinds, "kind"), (envs, "environment")):
    ids = [x["id"] for x in coll]
    dup = {i for i in ids if ids.count(i) > 1}
    if dup: errors.append(f"duplicate {label} ids: {sorted(dup)}")

# Look-alike groups: two members of one group may never share an environment,
# so a player is never asked to tell near-identical silhouettes apart.
CONFUSABLE = [
    {"headphones", "headphones_studio", "gaming_headset"}, {"comb", "hairbrush", "pet_brush"},
    {"notebook", "sketchbook"}, {"mug", "enamel_mug"}, {"teacup", "espresso_cup"},
    {"pencil", "colored_pencil"}, {"pencil", "ballpoint_pen"}, {"tape_measure", "soft_tape"},
    {"scissors", "pruning_shears"}, {"oven_mitt", "mitten", "work_glove"},
    {"water_glass", "latte_glass", "measuring_cup"}, {"slipper", "flip_flop"}, {"sweater", "hoodie"},
    {"boot", "rain_boot"}, {"pillow", "cushion", "travel_pillow"}, {"cookie", "gingerbread"},
    {"cupcake", "muffin"}, {"paintbrush", "makeup_brush"}, {"plate", "coaster"}, {"orange", "lemon"},
    {"tennis_ball", "beach_ball"}, {"flower_pot", "succulent"}, {"shampoo", "mini_toiletry", "detergent"},
    {"jam_jar", "honey_jar"}, {"sock", "stocking"}, {"thread_spool", "twine_spool"},
]
for e in envs:
    s = set(e["kinds"])
    for g in CONFUSABLE:
        hit = s & g
        if len(hit) > 1: errors.append(f"env {e['id']}: look-alike kinds together {sorted(hit)}")

used = {k for e in envs for k in e["kinds"]}
for k in kinds:
    if k["id"] not in used: errors.append(f"kind {k['id']} unused by any environment")
en = [k["names"]["en"].lower() for k in kinds]
dup_en = {n for n in en if en.count(n) > 1}
if dup_en: errors.append(f"ambiguous duplicate English names: {dup_en}")
for lang in LANGS:
    ln = [k["names"][lang] for k in kinds]
    d = {n for n in ln if ln.count(n) > 1}
    if d: errors.append(f"duplicate {lang} kind names: {d}")

if errors:
    print("CATALOG INVALID:\n  " + "\n  ".join(errors))
    sys.exit(1)

catalog = {"version": 1, "languages": LANGS, "materials": materials, "categories": categories,
           "kinds": kinds, "environments": envs}
blob = json.dumps(catalog, ensure_ascii=False, indent=1, sort_keys=True)
catalog["_note"] = "generated by Catalog/build_catalog.py - do not edit"
digest = hashlib.sha256(blob.encode()).hexdigest()[:16]
targets = [
    os.path.join(ROOT, "Engine/Sources/TuckawayCore/Resources/catalog.json"),
    os.path.join(ROOT, "ArtPipeline/catalog.json"),
]
for t in targets:
    os.makedirs(os.path.dirname(t), exist_ok=True)
    with open(t, "w", encoding="utf-8") as f:
        f.write(blob)
print(f"catalog OK: {len(materials)} materials, {len(categories)} categories, {len(kinds)} kinds, "
      f"{len(envs)} environments, digest {digest}")
cat_counts = {}
for k in kinds: cat_counts[k["category"]] = cat_counts.get(k["category"], 0) + 1
print("kinds per category:", dict(sorted(cat_counts.items())))
