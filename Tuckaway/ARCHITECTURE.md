# Tuckaway — Architecture

Tuckaway is a native iOS organization puzzle game (iPhone + iPad, iOS 17+). It is built as
two layers so that everything that decides *what happens* is platform-independent and tested,
and everything that decides *how it looks and sounds* is a thin native shell.

```
Tuckaway/
├── Catalog/            Single source of truth for content (objects, categories, materials,
│                       rooms, 9-language names) + validator → catalog.json
├── Engine/             Swift package "TuckawayCore" (Foundation only; builds on iOS and Linux)
│   ├── Sources/TuckawayCore/   rules, solver, generator, validator, difficulty, campaign,
│   │                           modes, progression, achievements, saves, commerce/ad policy,
│   │                           analytics, Perfect Placement, makeover, GameSession
│   ├── Sources/TuckawayCore/Resources/  catalog.json, levels.json (1,470 verified levels)
│   ├── Sources/TuckawayTool/   offline content pipeline CLI (campaign/verify/stress/report/daily)
│   └── Tests/                  73 XCTest cases
├── App/                iOS app (SwiftUI + SpriteKit), XcodeGen project.yml
│   └── Tuckaway/  App/ Scene/ Views/ Services/ Support/ Resources/
├── ArtPipeline/        Original vector art authored as code → PNG/JPG via headless Chromium
├── AudioPipeline/      Original audio synthesised in Python (numpy/scipy) → CAF/M4A
├── Localization/       String extraction, translations, String Catalog builder
├── Docs/               Research, validation reports, art review sheets, legal, store copy
└── Marketing/          App icon, store assets, ad concepts, website
```

## Core engine (TuckawayCore)

| Module | Responsibility |
|---|---|
| `Random.swift` | xoshiro256** PRNG + SplitMix seeding, FNV-1a stable hashing. No `SystemRandomNumberGenerator`, no `Hasher`, no float layout math in generation → bit-identical levels on every platform. A golden-fingerprint test pins this. |
| `Catalog.swift` | Loads `catalog.json`; kinds have one category, one material and a `materialBinnable` flag (false for visibly mixed-material objects). |
| `Level.swift` | Level data: pieces (position, layer, blockers, compartment, grime), compartments, stains, container queue, active slots, tray capacity, measured metrics, verified solution. Compact JSON coding. |
| `Rules.swift` | The game rules as a pure state machine. `GameState` is a value type (undo = keep old copies). Emits `GameEvent`s the UI animates. |
| `Solver.swift` | Independent DFS solver with memoisation and dominance pruning; returns a concrete move list. |
| `Validator.swift` | Rejects malformed / unfair / unsolvable levels (see LEVEL_VALIDATION.md). |
| `Difficulty.swift` | Measures difficulty by simulated casual and careful players, reasoning depth, solver effort and tray pressure. |
| `Generator.swift` | Seeded procedural layout: piles, layering, compartments, stains, grime, flexible containers. |
| `Campaign.swift` | Planner (mechanic introduction schedule + difficulty curve) and `TunedBuilder` (steers generation until measured difficulty is on target; may only miss on the easy side). `LevelLibrary` = shipped `levels.json`. |
| `Modes.swift` | Mode rules and on-device procedural levels (Daily, Endless, Zen, Speed), each solver-verified before play. |
| `GameSession.swift` | `@Observable @MainActor` live session: tap/drag/open/scrub, undo, restart, Mistake Shield, honest hints, boosters, timer, save/restore by move replay. |
| `Progression.swift`, `Achievements.swift` | XP/levels, transparent stars, coins, daily missions, weekly challenge, streaks with a weekly rest day, collection milestones, recurring seasons, 40 achievements. |
| `Makeover.swift` | Decor spots × styles, coin/seasonal/premium unlocks. |
| `Commerce.swift` | Product ids, `EntitlementSet` (from verified transactions), `AdPolicy` (interstitial frequency caps; never in puzzles, never offline, never after a loss), rewarded offers. |
| `SaveStore.swift` | Atomic JSON saves with checksum + last-good backup; tolerant decoding so app updates never break saves. |
| `Analytics.swift` | Privacy-first event schema + on-device aggregates (retention flags, session length, failure/abandon rates, hint use, inspections). Pluggable sink, off by default. |
| `PerfectPlacement.swift` | Shelf-arrangement puzzles: rules, judge, constructive generator, hints. |

### Rules summary
* Open containers (`activeSlots`) sit on a shelf; the rest queue behind them (the next two are always shown).
* Tapping a free item puts it in the best accepting open container (exact kind → outfit set → category → material, leftmost on ties), otherwise in the tray. Dragging chooses the container explicitly.
* A full container completes and the next one arrives in its slot; tray items then flow into any container that accepts them.
* Items are blocked while anything above them overlaps; drawers/cabinets/boxes are blocked while something rests on them and are opened for free; grimy items take a wipe first; stains must be scrubbed for the room to be done.
* The level is lost only when no remaining item fits an open container and the tray is full (or, with Mistake Shield off, when an item is sent to a full tray). Undo is always free outside Expert/Speed.

## App layer

* **SwiftUI** for all menus/HUD; **SpriteKit** (`GameScene`) for the room: layered pieces with drop shadows, blocked-item shading, containers drawn as back/items/front layers, tray, furniture, stains, grime masks, Peek lens, hint ring, room "glow-up" dimming. Animations are event-driven and never gate input (state is updated instantly; visuals follow).
* **Services**: `AudioService` (AVAudioEngine voice pool for SFX, crossfading music/ambience, `.ambient` session), `HapticsService` (Core Haptics, material-aware), `StoreService` (StoreKit 2), `AdService` (AdMob + UMP consent + ATT, test ids), `GameCenterService`, `Connectivity` (NWPathMonitor).
* **AppModel** coordinates saves, level loading (shipped packs instantly; procedural levels generated off the main thread), results, rewards, ad pacing and purchases.
* **Accessibility**: VoiceOver gets a dedicated action list (every available move as a labelled button); Dynamic Type via text styles; reduced-motion support; shape marks on containers; optional basket names.
* **Localization**: String Catalogs (`Localizable.xcstrings`, `InfoPlist.xcstrings`) in 9 languages; object/room names come from the catalog.

## Data flow for one tap
`GameScene.touchesEnded` → `GameSession.tap` → `Rules.apply` (pure) → `[GameEvent]` → `GameScene.animate` (flights, sounds, haptics) → on `.won/.lost` → `GameHUDModel.finished` → `AppModel.finish` (rewards, analytics, Game Center, save) → `ResultsView`/`LossView`.

## Why not SwiftData
Saves are one small document. A checksummed atomic JSON file with a backup is simpler, fully
unit-tested on Linux, migration-tolerant, and avoids store corruption modes. SwiftData can be
adopted later for cloud sync if needed.
