# Development checklist

Status key: [x] done and verified here · [~] done but unverified (needs Xcode/device) · [ ] not done

## Research & identity
- [x] Competitive research with sources and stated limits (Docs/COMPETITIVE_RESEARCH.md)
- [x] Original name, branding, icon (trademark search still required)
- [x] Game design doc with 8 original mechanics (Docs/GAME_DESIGN.md)

## Engine (Linux-verified)
- [x] Rules: tap/drag, tray, queue, layering, compartments, grime, stains, flexible containers, outfit sets, boosters
- [x] Independent solver; replay verification; honest hints with undo advice
- [x] Seeded deterministic generator; golden cross-platform fingerprint test
- [x] Validator: balance, bipartite assignment, DAG, reachability, geometry, tray ≥ 3, solvable
- [x] Measured difficulty; campaign planner with mechanic schedule; asymmetric tuning
- [x] 1,470 shipped levels generated, verified twice (stored-solution replay + fresh validation)
- [x] 100,000-configuration stress test, 0 invariant violations
- [x] Daily (120 days checked), Endless, Zen, Speed on-device generation
- [x] Progression, missions, weekly, streak, milestones, seasons, achievements
- [x] Saves: atomic, checksum, backup, tolerant decoding; run restore by replay
- [x] Entitlements, ad policy, rewarded offers (unit-tested)
- [x] Perfect Placement (150 puzzles verified), Makeover rules
- [x] Privacy-first analytics with opt-out

## iOS app (written; syntax-checked; NOT compiled here)
- [~] XcodeGen project, Info.plist, entitlements, privacy manifest, StoreKit config
- [~] SpriteKit GameScene (layout, input, drag/snap, animations, Peek, hints, glow-up)
- [~] SwiftUI screens: Home, Modes, Level map, Game HUD, Results (before/after + share), Loss, Pause, Tutorials, Missions, Collection + inspector, Makeover, Shop, Settings, Stats, Achievements, Perfect Placement
- [~] Services: audio engine, haptics, StoreKit 2, AdMob + UMP + ATT, Game Center, connectivity
- [~] VoiceOver action list, Dynamic Type, reduced motion, shape marks
- [~] UI tests (launch/play, menus, screenshot capture)
- [ ] First successful Xcode build and simulator run
- [ ] Device profiling (Instruments)
- [ ] App Store screenshots and preview video from the running app

## Content
- [x] 282 original objects rendered (visually reviewed: Docs/art-review/*.png)
- [x] 31 room backdrops (iPhone + iPad), containers, furniture, decor, UI marks, icon
- [x] 56 original audio files, peak-checked (no clipping)
- [x] 9-language String Catalog (312 keys) + 9-language object/room names
- [ ] Native-speaker translation review
- [ ] Human listening pass on audio

## Release
- [x] Docs: architecture, status, validation, tests, monetization, privacy, store metadata, checklist, marketing, licenses
- [ ] Credentials: Team ID, AdMob ids, App Store Connect products, Game Center ids
- [ ] Hosting for privacy/support site
