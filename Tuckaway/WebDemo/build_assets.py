#!/usr/bin/env python3
"""Builds the phone web demo's data and downscaled assets from the real game content."""
import json, os, subprocess, shutil
from PIL import Image
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT = os.path.join(os.path.dirname(__file__), "public")
A = os.path.join(ROOT, "App/Tuckaway/Resources/Assets.xcassets")
shutil.rmtree(OUT, ignore_errors=True)
for d in ("img", "snd"): os.makedirs(os.path.join(OUT, d))
lib = json.load(open(os.path.join(ROOT, "Engine/Sources/TuckawayCore/Resources/levels.json")))
cat = json.load(open(os.path.join(ROOT, "ArtPipeline/catalog.json")))
N = 60
levels = lib["packs"]["classic"][:N]
for l in levels: l.pop("solution", None)
kinds_used, envs_used = set(), []
for l in levels:
    for p in l["pieces"]: kinds_used.add(p[0])
    for c in l["containers"]:
        r = c["rule"]
        if r.startswith("k:"): kinds_used.add(r[2:])
    if l["environment"] not in envs_used: envs_used.append(l["environment"])
mats = {m["id"]: m for m in cat["materials"]}
kinds = {}
for k in cat["kinds"]:
    if k["id"] in kinds_used or k["category"] in {c["rule"][2:] for l in levels for c in l["containers"] if c["rule"].startswith(("c:",))}:
        kinds_used.add(k["id"])
for k in cat["kinds"]:
    if k["id"] in kinds_used:
        kinds[k["id"]] = {"cat": k["category"], "mat": k["material"], "bin": k["materialBinnable"], "size": k["size"],
                          "snd": mats[k["material"]]["sound"], "name": k["names"]["en"]}
cats = {c["id"]: c["names"]["en"] for c in cat["categories"]}
rooms = {e["id"]: e["names"]["en"] for e in cat["environments"] if e["id"] in envs_used}
def save(src, dst, size):
    im = Image.open(src).convert("RGBA")
    im.thumbnail(size, Image.LANCZOS)
    im.save(os.path.join(OUT, "img", dst), "WEBP", quality=86, method=6)
for k in kinds:
    save(f"{A}/Objects.spriteatlas/obj_{k}.imageset/obj_{k}.png", f"obj_{k}.webp", (144, 144))
for e in envs_used:
    im = Image.open(f"{A}/Backdrops/room_{e}.imageset/room_{e}.jpg").convert("RGB")
    im = im.resize((590, 1278), Image.LANCZOS); im.save(os.path.join(OUT, "img", f"room_{e}.webp"), "WEBP", quality=78, method=6)
scene = [f"container_{s}_{l}" for s in ["basket","crate","box","jar","tray","rack","bin","hamper","caddy","giftbox"] for l in ["back","front"]]
scene += [f"furniture_{s}_{o}" for s in ["drawer","cabinet","chest","lidbox"] for o in ["open","closed"]]
scene += ["stain_1","stain_2","stain_3","sparkle","ui_star","ui_star_empty","ui_coin"]
scene += [f"material_{m}" for m in ["glass","metal","plastic","fabric","paper","wood","ceramic","leather","rubber"]]
for s in scene:
    save(f"{A}/Scene/{s}.imageset/{s}.png", f"{s}.webp", (300, 300))
save(f"{ROOT}/Marketing/AppIcon-1024.png", "icon.webp", (256, 256))
snds = ["tray_in","container_complete","container_arrive","drawer_open","cabinet_open","box_open","wipe","scrub","win","lose","refuse","undo","hint","star","sparkle"]
snds += [f"pick_{m}_1" for m in ["glass","metal","plastic","wood","ceramic","fabric","paper","packaging","rubber","soft"]]
for s in snds:
    subprocess.run(["ffmpeg","-y","-loglevel","error","-i",f"{ROOT}/App/Tuckaway/Resources/Audio/{s}.caf","-ac","1","-b:a","64k",f"{OUT}/snd/{s}.mp3"], check=True)
subprocess.run(["ffmpeg","-y","-loglevel","error","-i",f"{ROOT}/App/Tuckaway/Resources/Audio/music_afternoon.m4a","-b:a","80k",f"{OUT}/snd/music.mp3"], check=True)
json.dump({"levels": levels, "kinds": kinds, "cats": cats, "rooms": rooms, "sounds": snds},
          open(os.path.join(OUT, "data.json"), "w"), separators=(",", ":"))
print(len(levels), "levels", len(kinds), "kinds", len(envs_used), "rooms")
