# App Store submission checklist

Legend: ✅ done in repo · 🟡 needs a Mac/Xcode or a human check · 🔴 needs your account/credentials/decision

## Build & signing
- 🟡 Install XcodeGen (`brew install xcodegen`), run `cd Tuckaway/App && xcodegen generate`, open `Tuckaway.xcodeproj`.
- 🔴 Set `DEVELOPMENT_TEAM` (project.yml) and confirm bundle id `com.tuckaway.game` (or yours).
- 🟡 **First compile on Xcode 16+/iOS 17+ SDK** — the iOS layer has been syntax-checked but not compiled (see TEST_RESULTS.md). Fix any compile errors, then run all tests (engine + UI tests).
- 🟡 Archive (Product → Archive) with Release config; validate; upload to App Store Connect.
- ✅ `ITSAppUsesNonExemptEncryption = NO` (export compliance).
- ✅ App icon 1024×1024 single-size (`AppIcon.appiconset`), launch screen (color + logo).
- ✅ iPhone + iPad, portrait; ProMotion enabled (`CADisableMinimumFrameDurationOnPhone`).

## App Store Connect
- 🔴 Enroll in the Apple Developer Program; sign Paid Apps agreement; tax & banking.
- 🔴 Create app record: name "Tuckaway: Cozy Tidy Puzzle" (verify availability; run a trademark search), SKU, primary language English.
- ✅ Metadata drafted: `Docs/APP_STORE_METADATA.md` (subtitle, keywords, description, promo text, What's New, review notes).
- 🟡 Localize metadata for es/fr/de/pt-BR/ja/ko/zh-Hans/zh-Hant (in-app text is already localized).
- 🔴 Create 8 in-app purchases (ids/prices in MONETIZATION_SETUP.md) with review screenshots.
- 🔴 Game Center: enable; create 3 leaderboards and 40 achievements (ids in APP_STORE_METADATA.md).
- 🔴 Host `Marketing/site/` (support + privacy pages) at your domain; update URLs in `SettingsView` if not `tuckaway.app`.
- ✅ Privacy answers drafted: `Docs/PRIVACY_DISCLOSURES.md`; privacy manifest included.
- 🔴 Age rating questionnaire → expected 4+ (contains ads: yes).
- 🟡 Screenshots (6.9", 6.5", 13" iPad) captured from the running app — not yet produced.
- 🟡 App preview video (optional) recorded from the simulator.

## Monetization & ads
- 🔴 AdMob account: app id + interstitial + rewarded unit ids → `project.yml`, `AdService.Units`.
- 🔴 AdMob Privacy & messaging: GDPR + US state messages; full `SKAdNetworkItems` list; app-ads.txt.
- 🟡 Sandbox-test every product, Restore Purchases, interrupted purchase, Ask to Buy (pending), refund (revocation removes entitlement).
- 🟡 Verify no ads before level 15, none in Zen/Daily, none offline, none after "Remove Ads".

## Quality gates (on device)
- 🟡 Play levels 1–30 start to finish on iPhone SE (3rd gen), a 6.1" iPhone and an iPad.
- 🟡 Instruments: Time Profiler + Allocations + Leaks on a long session; check 60/120 fps in busy levels (Docs/PERFORMANCE.md).
- 🟡 VoiceOver pass; Dynamic Type at XXXL; Reduce Motion; German/French truncation check.
- 🟡 Listening pass on all sounds and music with headphones and speaker (no harsh or clipped sounds).
- 🟡 Background/foreground mid-level, force-quit mid-level → progress resumes.
- ✅ Engine tests, level verification, 100k stress test (TEST_RESULTS.md).

## Review guidelines spot-check
- ✅ 3.1.1 IAP via StoreKit only; Restore Purchases present; no external purchase links.
- ✅ 3.1.2 no subscriptions. ✅ 5.1.1 no account required. ✅ 5.1.2 ATT shown only before tracking-capable ads; data use disclosed.
- ✅ 4.1 original name/art/code (no copycat assets). 🔴 trademark search still required.
- ✅ 2.3.x accurate metadata; screenshots must show real gameplay.
- ✅ Loot boxes: none. Paid random items: none.
