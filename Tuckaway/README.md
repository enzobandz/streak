# Tuckaway: Cozy Tidy Puzzle

An original iOS organization puzzle game: tap and drag clutter into the containers that want
it, plan with a limited holding tray, open furniture, deep-clean and decorate 31 cozy rooms.
1,470 solver-verified levels, 10 modes, 282 original objects, 9 languages, fully offline.

**Start here:** [PROJECT_STATUS.md](PROJECT_STATUS.md) (what is done, verified, and still needed).

| Doc | Purpose |
|---|---|
| [ARCHITECTURE.md](ARCHITECTURE.md) | Code structure and design decisions |
| [Docs/GAME_DESIGN.md](Docs/GAME_DESIGN.md) | Mechanics, modes, fairness, economy |
| [LEVEL_VALIDATION.md](LEVEL_VALIDATION.md) | How every level is proven solvable; difficulty report |
| [TEST_RESULTS.md](TEST_RESULTS.md) | What was tested, how, and the results |
| [MONETIZATION_SETUP.md](MONETIZATION_SETUP.md) | Products, ads policy, credentials to supply |
| [APP_STORE_CHECKLIST.md](APP_STORE_CHECKLIST.md) | Steps to TestFlight and release |
| [ASSET_LICENSES.md](ASSET_LICENSES.md) | Provenance of every asset |
| [Docs/](Docs) | Research, privacy, metadata, localization, analytics, performance |
| [Marketing/](Marketing) | Icon, website, marketing plan with 30 ad concepts |

## Quick start (macOS)
```sh
brew install xcodegen
cd Tuckaway/App && xcodegen generate && open Tuckaway.xcodeproj
# Select the Tuckaway scheme and an iOS 17+ simulator, then Run (StoreKit test config is preconfigured).
```

## Engine and content pipeline (macOS or Linux)
```sh
cd Tuckaway/Engine
swift test -c release -Xswiftc -enable-testing          # 73 tests
swift run -c release tuckaway-tool verify Sources/TuckawayCore/Resources/levels.json
swift run -c release tuckaway-tool stress 100000
swift run -c release tuckaway-tool campaign Sources/TuckawayCore/Resources/levels.json  # regenerate (~13 min on 4 cores)

python3 Catalog/build_catalog.py         # validate + rebuild the content catalog
node ArtPipeline/render.mjs objects      # re-render object art (needs Playwright + Chromium)
node ArtPipeline/render.mjs scene        # backdrops, containers, decor, icon
python3 AudioPipeline/synth.py --check   # re-synthesise audio (numpy, scipy, ffmpeg)
python3 Localization/build_xcstrings.py  # rebuild String Catalogs
```
On Linux without Swift installed, use Docker: `docker run --rm -v "$PWD":/src -w /src swift:6.1 swift test`.
