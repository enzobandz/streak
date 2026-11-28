# Analytics

## What exists
* `TuckawayCore/Analytics.swift`: event schema (session start/end, level start/end/abandon with
  outcome, moves, seconds, hints, undos; booster/hint use; object inspections; ad shown/rewarded;
  store viewed; purchase; restore) and `LocalAnalytics` aggregates (active days → D1/D7/D30
  retention flags for this install, average session length, levels per session, per-level
  starts/wins/losses/abandons, hint use, most-inspected objects, ad and purchase counts).
* Aggregates persist in the save file and power the in-app "Your stats" screen.
* Players can switch analytics off (Settings → Privacy); then nothing is recorded.
* **Nothing is sent anywhere.** `AnalyticsSink` is a protocol with no implementation shipped.

## Measuring the business metrics honestly
Cross-player metrics (retention cohorts, funnel, ARPDAU, LTV) need either:
1. **App Store Connect → App Analytics** (free, no SDK): impressions, downloads, sessions,
   active devices, retention (D1/D7/D28), crashes, IAP proceeds, from users who opted in to
   share with developers. Recommended first.
2. **AdMob reports**: ad impressions, eCPM, rewarded completion.
3. Optional: plug a privacy-respecting analytics service into `AnalyticsSink` (e.g. a
   self-hosted endpoint). If you do, update the App Privacy answers (Usage Data → Product
   Interaction, not linked, not tracking) and the privacy policy.

No analytics numbers, retention figures or revenue projections are claimed in this project:
none have been measured yet.

## Using the data to tune levels
`LocalAnalytics.frustratingLevels()` flags levels whose loss+abandon rate ≥ 60% (≥5 starts);
`mostInspected()` lists objects players look up most (candidates for clearer art). During
TestFlight, ask testers to share their stats screen, or add a sink for the beta build only.
