# App Store metadata (English; localize in App Store Connect)

**Name (30):** Tuckaway: Cozy Tidy Puzzle
**Subtitle (30):** Sort, organize & unwind
**Bundle ID:** com.tuckaway.game  **SKU:** TUCKAWAY001  **Primary category:** Games → Puzzle  **Secondary:** Games → Casual
**Keywords (100):** organize,sort,tidy,clean,declutter,asmr,relax,cozy,room,decor,match,satisfying,offline,zen,brain

**Promotional text (170):**
Tidy 1,000 cozy rooms, now with Daily Challenges and Perfect Placement shelves. Every level is solver-verified fair: no ads needed, ever, to finish.

**Description:**
Turn cluttered rooms into calm, perfectly organized spaces, one satisfying tuck at a time.

Tap an item and watch it glide into the basket that wants it. Plan ahead with the holding tray, open drawers and cabinets, wipe dusty finds and scrub away stains while the room brightens around you.

FAIR BY DESIGN
• Every one of the 1,470 built-in levels is checked by a computer solver: you can always win with the tray you start with.
• Undo is free. Hints are honest: if a room can't be finished from where you are, Tuckaway tells you how many moves to undo.
• Ads never appear during a puzzle, never after a loss and never when you're offline.

SO MUCH TO TIDY
• 1,000 Classic levels across 31 rooms: bedrooms, kitchens, closets, bakeries, libraries, beach houses, a dollhouse and more.
• 282 hand-drawn original objects, each named clearly in 9 languages. Unsure what something is? Inspect it in your Collection.
• 10 modes: Classic, Zen, Deep Clean, Closet Makeover, Perfect Placement, Daily Challenge, Endless, Room Makeover, Expert and Speed Tidy.

MAKE IT YOURS
• Restore rooms and decorate them with styles you earn.
• Collect objects, complete daily missions and weekly challenges, and unlock achievements.

MADE FOR EVERYONE
• Fully playable offline. No account needed.
• VoiceOver support, reduced motion, shape marks for color-independent play, adjustable sound and haptics.
• Gentle original music and material-specific sounds: glass clinks, fabric swishes and wooden knocks.

Optional purchases: Remove Ads, Grand Tour level collection, premium decor styles and coins. No subscriptions.

**What's New (1.0):** Welcome to Tuckaway! 1,470 verified levels, 31 rooms and 10 ways to tidy.

**Support URL:** https://tuckaway.app/support  **Marketing URL:** https://tuckaway.app  **Privacy Policy URL:** https://tuckaway.app/privacy
**Copyright:** © 2026 [Your company name]

## In-app purchase metadata
| Product | Display name | Description (≤45) |
|---|---|---|
| removeads | Remove Ads | No more between-level ads, forever. |
| pack.grandtour | Grand Tour Collection | 120 premium hand-picked levels. |
| decor.midcentury | Midcentury Decor | Walnut & teal decor for every room. |
| decor.japandi | Japandi Decor | Calm neutral decor for every room. |
| decor.royal | Royal Decor | Purple & gold decor for every room. |
| lifetime | Everything Bundle | No ads, Grand Tour and all decor styles. |
| coins.small | Coin Jar | 600 coins. |
| coins.large | Coin Chest | 2,000 coins. |

## Game Center
Leaderboards: `tuckaway.lb.daily` (Daily: fewest moves, sort low→high, recurring daily),
`tuckaway.lb.endless` (best run, high→low), `tuckaway.lb.speed` (score, high→low).
Achievements (40): `tuckaway.ach.` + first_tuck, classic_10/50/100/250/500/1000, items_100/1000/5000/20000,
perfect_10/50/200, all_rooms, first_drawer, daily_first, daily_streak_7/30, daily_25, zen_30min,
expert_10/100, speed_10, endless_10/30, placement_10/100, decorate_first, decorate_10,
discover_100, discover_all, material_glass/fabric/wood/metal/ceramic/paper_250, player_level_10/50.
Point values are in `Engine/Sources/TuckawayCore/Achievements.swift`; titles in `Localizable.xcstrings` (`ach.*`).

## App Review notes (paste into App Store Connect)
> Tuckaway is a single-player puzzle game; no account or login is required. All purchases are
> optional: every level can be completed without purchases or ads. To test purchases use the
> sandbox; "Restore Purchases" is in Shop and Settings. Ads (AdMob) appear only between levels
> after a win, starting after level 15; consent (UMP) and ATT prompts appear around level 12.
> Game Center is optional. To reach later modes quickly, the reviewer can play the first levels
> (each takes under a minute). The game works fully offline.

## Screenshots
Required sizes: 6.9" (1320×2868 or 1290×2796), 6.5" (1284×2778), 13" iPad (2064×2752).
Capture from the real app on the simulator (`TuckawayUITests.testScreenshots` attaches
candidates; or `xcrun simctl io booted screenshot`). **No screenshots are included yet**:
they must be captured from the running app (see APP_STORE_CHECKLIST.md). Suggested set:
1. A cluttered room mid-tidy ("Tap. Tuck. Breathe.") 2. Before/after glow-up 3. Drawers & Peek
4. Collection inspector ("282 objects, clearly named") 5. Room Makeover 6. Modes grid 7. Perfect Placement.
