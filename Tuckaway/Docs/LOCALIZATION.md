# Localization

Languages: English (source), Spanish, French, German, Portuguese (Brazil), Japanese, Korean,
Simplified Chinese, Traditional Chinese.

| What | Where | Status |
|---|---|---|
| UI strings (312 keys incl. 40 achievement titles) | `App/Tuckaway/Resources/Localizable.xcstrings` (built by `Localization/build_xcstrings.py`) | All 9 languages filled; placeholder order verified by the build script |
| Info.plist strings (display name, ATT prompt) | `InfoPlist.xcstrings` | 9 languages |
| Object (282), category (33), material (15), room (31) names | `Catalog/catalog_source.py` → `catalog.json` | 9 languages; build fails on duplicates or look-alike objects |
| App Store metadata | `Docs/APP_STORE_METADATA.md` | English only — translate in App Store Connect |

## Workflow
1. Add UI text in Swift with `String(localized:)`, `Text("…")`, `Button("…")`, etc.
2. `python3 Localization/build_xcstrings.py` → fails listing any untranslated key; add it to `Localization/translations.py`.
3. In Xcode, build once: the String Catalog editor shows any key Xcode extracts that the script did not (mark state) — reconcile before release.

## Quality caveats (must do before release)
* Translations were authored during development, not by native speakers. Commission a native
  review (especially ja/ko/zh object names and the longer tutorial texts).
* Check layouts for truncation in German and French on the smallest supported phone (iPhone SE
  3rd gen) and with the largest Dynamic Type size; buttons use `minimumScaleFactor` and
  multi-line text, but this must be verified on device.
* In-app language follows the iOS per-app language setting (Settings → Language opens it).
