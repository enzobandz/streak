# Competitive research: Tidy Room! (Circle Games) and the tidy/sort genre

## Method and limits (please read)
* Research was done from this development environment on 2026-11-28 with web search.
  **Direct access to apps.apple.com, play.google.com and appbrain.com was blocked by the
  environment's network policy**, so the competitor's store pages, full review lists, IAP price
  table and privacy labels could not be read first-hand.
* Everything below is either (a) from search-result summaries of those pages, clearly marked
  *[search summary]*, or (b) genre knowledge, marked *[genre pattern, unverified for Tidy Room!]*.
* Before launch, a human should open the App Store page (https://apps.apple.com/us/app/tidy-room/id6831317859)
  and confirm/extend this document, especially IAP prices.

## What was found
| Fact | Source |
|---|---|
| App Store listing "Tidy Room! App" exists (id6831317859); Google Play package `com.CircleGames.TidyRoom`. | search results |
| App Store rating ~4.8 from ~2.6K ratings. | [search summary] |
| Google Play reviewers complain that continuing requires coins or ads to unlock tray "spots". | [search summary] |
| A reviewer reports needing ~20 ads to pass a level. | [search summary] |
| Exceeding the 5th slot costs coins or a long ad. | [search summary] |
| One reviewer said they did not see many ads (opinions differ). | [search summary] |
| Similar apps (Tidy Room: Calm & Chill, Perfect Organizer: Tidy Room, My Tidy Life, Tidy Up) draw recurring complaints: ads everywhere, forced waits, two ads in one level, paywalls to remove ads. | [search summary] |
| Genre analysis (Unity on Match Triple 3D): early interstitials make a game feel ad-heavy and drive drop-off; steep difficulty jumps feel unrewarding. | Unity blog (search) |
| Genre analysis: aggressive monetisation of utility items (boosters/slots) triggers churn. | Marlvel AI analysis (model-generated; directional only) |
| Sort-puzzle monetisation ranges from pure IAP to hybrid IAP+ads. | PocketGamer.biz (search) |

## Inferred core loop of the competitor *[genre pattern, unverified]*
Cluttered scene → tap objects → objects go to category baskets or a limited slot tray →
full tray = fail → continue by paying coins / watching ads for extra slots.

## Verified weaknesses → Tuckaway answers
| Weakness | Tuckaway |
|---|---|
| Extra tray slots gated behind ads/coins; failing pushes monetisation. | Every shipped level is solver-verified winnable **with the starting tray**; undo is free and unlimited in Classic; the loss screen explains exactly why and offers a free undo first. Extra slots exist only as clearly-labelled optional boosters. |
| Very high ad load ("~20 ads to pass a level"). | Interstitials only *between* levels, only after a win, never in the first 15 levels, ≥4 levels and ≥5 min apart, max 3/session and 8/day, none in Zen/Daily/Placement/Makeover, none offline, none for ad-free buyers. Rewarded ads are opt-in with stated rewards. All unit-tested (`CommerceTests`). |
| Ambiguous objects (genre-wide complaint) | 282 original objects with distinct silhouettes; build-time validator forbids look-alike pairs in the same room and duplicate names in any language; Collection inspector; optional names on baskets. |
| Unfair/unwinnable states | Independent solver + replay verification for 1,470 shipped levels; honest hints that say "undo N moves" when a position is lost. |
| Paywall to remove ads | One-time $4.99 Remove Ads; optional Everything Bundle; no subscriptions. |

## Market opportunity
Players in this genre like the *satisfaction* of tidying but resent being squeezed. A game that
is equally satisfying, measurably fair and light on ads has a clear positioning:
**"The cozy tidy puzzle that never squeezes you."**
