# Monetization setup

Tuckaway is free to download with optional purchases and light, capped ads. **No level ever
requires spending or watching an ad**: every shipped level is verified winnable with its
starting tray and no boosters (see LEVEL_VALIDATION.md).

## Products (StoreKit 2)

| Product ID | Type | Price (USD, proposed) | What it does |
|---|---|---|---|
| `com.tuckaway.game.removeads` | Non-consumable | $4.99 | Removes all forced (interstitial) ads forever. Optional rewarded ads stay available. |
| `com.tuckaway.game.pack.grandtour` | Non-consumable | $3.99 | Grand Tour Collection: 120 premium verified levels. |
| `com.tuckaway.game.decor.midcentury` | Non-consumable | $2.99 | Midcentury decor style for all rooms. |
| `com.tuckaway.game.decor.japandi` | Non-consumable | $1.99 | Japandi decor style for all rooms. |
| `com.tuckaway.game.decor.royal` | Non-consumable | $2.99 | Royal decor style for all rooms. |
| `com.tuckaway.game.lifetime` | Non-consumable | $14.99 | Everything Bundle: all five items above (sum $16.95). |
| `com.tuckaway.game.coins.small` | Consumable | $1.99 | 600 coins. |
| `com.tuckaway.game.coins.large` | Consumable | $4.99 | 2,000 coins. |

Pricing rationale: genre reviews show ad-removal paywalls and slot paywalls are the main
irritants; a single fair $4.99 ad removal and a no-subscription model are positioning
advantages. Competitor IAP prices could not be read from this environment (store pages were
blocked); confirm against current competitor listings before launch. No "was/now" pricing
or fake discounts are used; the bundle simply states what it contains.

### App Store Connect steps
1. Create the app record (bundle id `com.tuckaway.game`, or your own: change `PRODUCT_BUNDLE_IDENTIFIER` in `App/project.yml` and the `ProductID` prefix in `Engine/Sources/TuckawayCore/Commerce.swift`).
2. Create each product above with the same id, type and price tier; add a localized display name and description (copy in `Docs/APP_STORE_METADATA.md`) and a review screenshot.
3. Agreements, Tax and Banking: sign the Paid Apps agreement (required before IAP works in TestFlight/production).
4. Local testing works without App Store Connect: the scheme uses `App/Tuckaway/Resources/Tuckaway.storekit`.

### Implementation notes
* Entitlements are derived only from StoreKit-verified (`VerificationResult.verified`), non-revoked transactions via `Transaction.currentEntitlements`, re-checked on launch and on `Transaction.updates`. A cached copy keeps purchases working offline.
* Consumables are granted once per transaction id (`SaveFile.processedTransactions`) and then finished.
* Restore Purchases calls `AppStore.sync()` (Shop and Settings).
* Server-side receipt validation is not required for this model (no server, no cross-platform accounts). If you add a backend later, verify the JWS with App Store Server API.

## Advertising (Google AdMob)

* SDK: Google Mobile Ads 11.x + User Messaging Platform 2.x via Swift Package Manager (pinned major versions in `project.yml`).
* **Currently configured with Google's public test ids** (`GADApplicationIdentifier` in `project.yml`; ad unit ids in `AdService.Units`). Replace before release:
  1. Create an AdMob account and app → copy the App ID into `GADApplicationIdentifier`.
  2. Create one Interstitial and one Rewarded ad unit → set `AdService.Units`.
  3. In AdMob → Privacy & messaging, create a GDPR message and a US state regulations message (UMP shows them).
  4. Add Google's full current `SKAdNetworkItems` list to Info.plist (only Google's own id is included now).
  5. Set your app-ads.txt on your developer website.
* Content rating is limited to **G** (`maxAdContentRating = .general`).
* Consent order: UMP form (where required) → ATT prompt (only if UMP allows ads) → SDK start. Declining keeps ads non-personalised.
* Ads/consent are not started until the player is close to the first eligible level (level 12+), so the first session is never interrupted by consent pop-ups.

### Interstitial policy (TuckawayCore.AdPolicy, unit-tested)
Shown only when **all** hold: not ad-free; not in a puzzle; online; consent allows ads; mode is
Classic/Deep Clean/Closet/Endless/Expert/Speed (never Zen, Daily, Perfect Placement or Makeover);
the last level was **won**; ≥15 classic levels cleared; ≥4 levels and ≥300 s since the last ad;
<3 this session; <8 today.

### Rewarded ads (always optional, clearly labelled)
* Loss screen: "Watch an ad for +1 slot (optional)" — continues the level with one extra tray slot.
* Results: "Watch an ad to double coins (optional)".
* Capped at 12 per day.

## Economy
* Coins: earned per first win (10 + 5 × tier + 5 per extra star), missions (30), weekly challenge (250), milestones. Replays only reward star improvements, so grinding is never needed.
* Spend on: decor styles (120–400), hints (40), boosters (Extra Slot 90, Magnet 120).
* 3 free hints per day (top-up, not cumulative) + 1 per player level-up.

## Remaining production credentials (you must supply)
| Item | Where |
|---|---|
| Apple Developer Team ID | `DEVELOPMENT_TEAM` in `App/project.yml` |
| AdMob App ID + 2 ad unit ids | `project.yml` (`GADApplicationIdentifier`), `AdService.Units` |
| Game Center leaderboards `tuckaway.lb.daily` (low-to-high), `tuckaway.lb.endless`, `tuckaway.lb.speed` and 40 achievements `tuckaway.ach.*` | App Store Connect → Game Center (ids listed in `Docs/APP_STORE_METADATA.md`) |
| Privacy policy & support URLs (currently `https://tuckaway.app/...`) | Host `Marketing/site/` and update `SettingsView` links if your domain differs |
