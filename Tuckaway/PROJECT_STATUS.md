# Project status — Tuckaway

_Last updated: 2026-11-28 (development session 1)._

## TL;DR
* **Engine, content and pipelines: complete and verified on Linux** (73 passing tests,
  1,470 shipped levels verified twice, 100,000-configuration stress test with 0 invariant
  violations, 120 consecutive Daily puzzles verified).
* **iOS app layer: fully written but never compiled or run.** The development environment had
  no macOS/Xcode/simulator (Linux container; no Mac was attached). All app Swift files pass
  `swiftc -parse`; the Foundation-only file was type-checked against the real engine module.
  Expect a round of compile fixes on first Xcode build.
* **Not done:** Xcode build, simulator/device play-testing, Instruments profiling, App Store
  screenshots/video from the real app, native translation review, audio listening pass,
  production credentials (Team ID, AdMob, App Store Connect products, Game Center ids).

## Verified vs. unverified
| Area | State | Evidence |
|---|---|---|
| Rules engine, solver, generator, validator, difficulty | ✅ verified | `Engine/Tests`, TEST_RESULTS.md |
| 1,470 levels (classic 1000, deep clean 100, closet 100, expert 150, grand tour 120) | ✅ verified solvable | `tuckaway-tool verify`, LEVEL_VALIDATION.md |
| Progression, missions, achievements, saves, entitlements, ad policy, analytics, Perfect Placement, makeover | ✅ unit-tested | TEST_RESULTS.md |
| Catalog (282 objects, 31 rooms, 9 languages), look-alike rules | ✅ validated by build script | `Catalog/build_catalog.py` |
| Object art, backdrops, decor, icon | ✅ rendered and visually reviewed | `Docs/art-review/*.png` |
| Audio (56 files) | ✅ generated, peak/clipping-checked; 🟡 not listened to | `App/Tuckaway/Resources/Audio/manifest.json` |
| Localization (312 UI keys × 9 languages) | ✅ complete + placeholder-checked; 🟡 not native-reviewed | `Localization/build_xcstrings.py` |
| SwiftUI/SpriteKit app, StoreKit 2, AdMob/UMP/ATT, Game Center, haptics | 🟡 written, syntax-checked only | needs Xcode |
| Performance targets (60/120 fps, launch time, memory) | ❌ not measured | Docs/PERFORMANCE.md |
| Screenshots / app preview | ❌ not produced (must come from the real app) | APP_STORE_CHECKLIST.md |

## Content totals (honest counts)
* Levels: 1,470 shipped + unlimited verified procedural (Daily/Endless/Zen/Speed) + 150 Perfect Placement shelves.
* Environments: 31 (target 30). Objects: 282 distinct drawings (target was 500; quality and
  recognisability were prioritised — no recolours were counted).
* Modes: 10, all implemented in code.

## Continuation instructions (next session)
1. On a Mac with Xcode 16+: `brew install xcodegen; cd Tuckaway/App; xcodegen generate; open Tuckaway.xcodeproj`.
2. Build; fix compile errors (most likely spots: SwiftUI generic inference in `Views/*`, SpriteKit
   actor isolation in `Scene/GameScene.swift`, Google SDK API names in `Services/AdService.swift`
   if SPM resolves a different major version).
3. Run `Engine` tests in Xcode (`swift test` also works) — they must stay green; the golden
   fingerprint test must pass on macOS/iOS too (cross-platform determinism).
4. Run the app on simulators (iPhone SE 3, iPhone 16 Pro Max, iPad Pro 13"); play levels 1–30;
   check layout of shelf/field/tray against `SceneLayout`.
5. Profile with Instruments; capture screenshots; fill in credentials (MONETIZATION_SETUP.md);
   follow APP_STORE_CHECKLIST.md to TestFlight.

## Regenerating content
All generated assets are reproducible from source with the commands in README.md. Changing
generator code changes levels: re-run `tuckaway-tool campaign`, `verify`, the test suite, and
update `GoldenValues.fingerprint321` only if the change was intentional.
