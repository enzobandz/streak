# Test results

All results below were produced in this development session on a Linux container
(Swift 6.1 in Docker, 4 cores). Raw logs: `Docs/reports/validation-run.log`.
**Nothing here was run on iOS, a simulator or a device** (no macOS available; see PROJECT_STATUS.md).

## 1. Engine unit tests — 73/73 passed
`cd Tuckaway/Engine && swift test -c release -Xswiftc -enable-testing` (≈24 s)

| Suite | Tests | Covers |
|---|---|---|
| RulesTests | 16 | tap placement, tray parking, completion → arrival → tray flow, layering/blocking, overflow loss vs Mistake Shield refusal, immediate "no room" detection, priority kind > category, drag to a chosen basket, illegal tray target, material bins exclude mixed-material objects, outfit sets (one per category), compartments (blocked/open), grime wipe, stains gate the win, magnet booster, extra-slot revive, move/rule code round-trips, level JSON round-trip |
| SolverTests | 5 | solves + replays, proves an impossible level unsolvable (exhaustive, not budget), validator rejects it, larger tray makes it solvable, following hints from start always wins |
| GeneratorTests | 4 | determinism, **golden cross-platform fingerprint**, structural soundness across the curve + tutorial levels use their mechanic, 400 random configs never break invariants |
| ValidatorTests | 5 | unbalanced counts, cycles, unknown kind, non-binnable material bin, tray < 3, stacked pieces, impossible assignment |
| CatalogTests | 5 | volume, references, all 9 languages present, no duplicate names per language, locale fallback (es-MX, pt-PT, zh-Hant-TW, zh-CN, it) |
| LibraryTests | 4 | all 1,470 shipped levels load; every stored solution replays to a win; every 10th level re-validated from scratch; no duplicates; mechanics never used before their tutorial; difficulty rises across the campaign |
| ProgressionTests | 8 | transparent stars, first-win vs replay rewards, XP curve, deterministic missions, streak rest day, economy spending/limits, seasons across New Year, achievement ids |
| SaveTests / SaveCompatibilityTests | 3 / 2 | round trip, corrupted main file → backup, checksum, all collections encode; saves from older versions with missing fields still load |
| CommerceTests | 3 | lifetime bundle expands; consumables never become entitlements; interstitial policy (13 conditions) and rewarded availability |
| MakeoverTests | 2 | restored-room requirement, locked/premium styles, coin unlock, decorated-room achievement, seasonal availability |
| AnalyticsTests | 2 | D1/D7/D30 retention flags, opt-out records nothing, frustrating-level detection, no personal-data keys |
| PlacementTests | 3 | all 150 shelf puzzles solvable and start unsolved, hints converge, determinism |
| ModesTests | 5 | Daily identical for everyone and different per day, UTC day numbering, Zen can never be lost (random play always wins), Endless/Speed produce verified levels, mode rules match promises |
| SessionTests | 6 | tap/undo/restart, shield + continue with extra slot, honest hint ("undo 2" verified by hand), save/restore by replay reproduces exact state, speed timer, collected-object counts |

Notes: one test expectation was corrected during development after hand-checking showed the
engine was right (two undos are needed, not one). The golden fingerprint was re-recorded once
after an intentional generator change (wider clutter spread).

## 2. Shipped level verification — 1,470/1,470
`tuckaway-tool verify levels.json`: every level re-validated from scratch (references, balance,
assignment, DAG, geometry, fresh solver run) **and** its stored solution replayed to a win.
Result: `VERIFIED 1470 levels: all solvable, stored solutions replay to a win`.

## 3. Stress test — 100,000 random configurations
`tuckaway-tool stress 100000`: random rooms, container counts 3–20, trays 3–8, 1–4 open slots,
burial/density 0–100, compartments, grime, stains, category/material/outfit containers. Each
accepted level's solution is replayed, then a random legal playthrough must end in a declared
win or loss without the tray ever exceeding capacity.

| Metric | Result |
|---|---|
| Configurations | 100,000 (905 s on 4 cores) |
| **Engine invariant violations** | **0** |
| Accepted (solver-verified, solution replayed) | 70,322 |
| Rejected: solver budget exhausted (treated as unsolvable) | 23,742 |
| Rejected: unsolvable (search space exhausted) | 5,901 |
| Rejected: stacked pieces / too few opening moves | 35 |
| Time per configuration | median 0.8 ms · p99 269 ms · max 694 ms |

Rejected configurations are expected: the stress inputs include deliberately impossible
settings (e.g. a 3-slot tray with one open container and deep piles); the validator correctly
refuses them. These configurations are not shipped.

## 4. Daily Challenge — 120/120 days
`tuckaway-tool daily 330 120`: every day from day 330 (2026-11-27) for 120 days produced a
solver-verified puzzle on the same code path the app uses.

## 5. Content checks
* Catalog build: 282 kinds / 33 categories / 15 materials / 31 rooms; all names in 9 languages; no duplicate names in any language; no look-alike pairs in a room. ✅
* Localization build: 312 keys × 9 languages, placeholders preserved. ✅
* Asset catalog: 426 JSON files valid; every image set's file exists. ✅
* Audio: 56 files, peaks ≤ −6 dBFS (−10 for tap/refuse), clipping risk 0. ✅ (not listened to)
* Art: all objects, backdrops, decor and icon visually reviewed via contact sheets (`Docs/art-review/`). Layout previews of real levels (`level-previews.png`) used to tune clutter spread.

## 6. iOS app code
* `swiftc -parse` on every app and UI-test Swift file: **no syntax errors**.
* `Support/Localization.swift` type-checked against the real `TuckawayCore` module (with a
  Linux shim for Apple-only `String(localized:)`): no errors.
* Engine APIs used by the app were cross-checked by hand against the engine's public interface.
* **Not done:** compiling against the iOS SDK, XCUITests (written: launch → play, menus,
  screenshot capture), simulator play-through, device testing, accessibility audit, purchases in sandbox.
