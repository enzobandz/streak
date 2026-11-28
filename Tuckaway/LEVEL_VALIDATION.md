# Level validation

## Guarantee
Every shipped level (1,470 in `Engine/Sources/TuckawayCore/Resources/levels.json`) can be won
**with its starting tray, without boosters, hints, purchases or ads**. This is proven, not
estimated: each level ships with a concrete winning move list found by an independent solver,
and that list is replayed through the real rules engine to a win, both at generation time and
again by `tuckaway-tool verify` and the test suite.

## Pipeline
1. **Plan** (`CampaignPlanner`): room, mechanic introductions, target difficulty and generation knobs per level.
2. **Generate** (`LevelGenerator.build`): deterministic seeded layout (integer math only).
3. **Validate** (`LevelValidator`), rejecting any level that fails:
   * every piece/kind/category/material reference exists; material bins only use binnable materials and only accept objects whose material is unambiguous;
   * item count equals total container capacity **and** a perfect assignment of items to container slots exists (bipartite matching: no impossible basket requirements);
   * blocking relations form a DAG (Kahn's algorithm over pieces + compartments): no circular dependencies, every object and compartment reachable;
   * blockers are always drawn above what they block (no misleading visuals); objects in a compartment are only blocked from inside it;
   * tray capacity ≥ 3; at least 3 actions available at the start; no two objects stacked on the same spot; all positions on the field;
   * the solver finds a win within its budget (if the budget runs out, the level is treated as unsolvable and rejected), and the solution replays to a win.
4. **Measure** difficulty (`DifficultyAnalyzer`): 48 simulated casual playthroughs, 16 careful (one-step lookahead) playthroughs, longest dependency chain, solver effort, tray pressure → score 0–100 and tier.
5. **Tune** (`TunedBuilder`): retry with steered knobs until the measured score is in the target window; acceptance may widen *downward* (easier) but only by ≤4 points upward (Expert: ≤20). A final safety net produces a deliberately gentler level. Tutorial levels must actually contain the mechanic they introduce.
6. **Deduplicate**: structural fingerprint per pack; duplicates fail the build.
7. **Verify again** from scratch (`tuckaway-tool verify`), and in tests (`LibraryTests`).

## Solver
Depth-first search with memoisation on (removed set, opened/scrubbed masks, tray as a multiset
of kinds, open containers' fill state, queue position). Dominance rules applied without
branching: opening any openable compartment, scrubbing uncovered stains, and placing a free
item into an open exact-kind container. Interchangeable "leaf" items of the same kind are tried
once. Pruning can only make the solver *miss* solutions (which rejects a level); it can never
report a false solution because every solution is replayed.

## Honest hints at runtime
`GameSession.requestHint` runs the same solver from the player's current position. If no win
exists from there, it searches backwards through recent positions and reports how many undos
restore a winnable position (unit-tested).

## Results
See the generated report below (`tuckaway-tool report`).

### Generated report (2026-11-28, generator v1)

| Pack | Levels | Relaxed | Easy | Medium | Hard | Expert | Median score | Median casual win % | Median careful win % | Max solver nodes |
|---|---|---|---|---|---|---|---|---|---|---|
| classic | 1000 | 55 | 118 | 340 | 376 | 111 | 45 | 33 | 100 | 8343 |
| deep_clean | 100 | 35 | 27 | 31 | 7 | 0 | 24 | 62 | 100 | 7 |
| closet | 100 | 11 | 25 | 41 | 19 | 4 | 36 | 52 | 75 | 6134 |
| expert | 150 | 0 | 0 | 0 | 12 | 138 | 73 | 0 | 31 | 55073 |
| grand_tour | 120 | 0 | 1 | 34 | 65 | 20 | 53 | 20 | 100 | 47 |

## Classic campaign curve (every 25th level)

| Level | Room | Pieces | Containers | Tray | Slots | Depth | Casual win % | Careful win % | Score | Tier | Introduces |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | cozy_bedroom | 9 | 3 | 7 | 3 | 1 | 100 | 100 | 1 | relaxed | tapToTuck |
| 2 | cozy_bedroom | 12 | 4 | 7 | 2 | 1 | 100 | 100 | 1 | relaxed | tray |
| 3 | cozy_bedroom | 12 | 4 | 7 | 3 | 1 | 100 | 100 | 1 | relaxed |  |
| 4 | cozy_bedroom | 12 | 4 | 7 | 3 | 2 | 100 | 100 | 2 | relaxed | layers |
| 5 | cozy_bedroom | 15 | 5 | 7 | 3 | 2 | 100 | 100 | 2 | relaxed |  |
| 6 | cozy_bedroom | 15 | 5 | 7 | 3 | 2 | 100 | 100 | 2 | relaxed |  |
| 7 | cozy_bedroom | 18 | 6 | 7 | 3 | 3 | 100 | 100 | 4 | relaxed | nextUp |
| 8 | cozy_bedroom | 18 | 6 | 7 | 3 | 1 | 100 | 100 | 2 | relaxed |  |
| 9 | cozy_bedroom | 18 | 6 | 7 | 3 | 2 | 100 | 100 | 8 | relaxed |  |
| 10 | cozy_bedroom | 18 | 6 | 6 | 3 | 2 | 87 | 100 | 10 | relaxed |  |
| 11 | luxury_kitchen | 15 | 5 | 7 | 3 | 1 | 100 | 100 | 1 | relaxed |  |
| 12 | luxury_kitchen | 15 | 5 | 7 | 3 | 1 | 100 | 100 | 1 | relaxed | drawers |
| 20 | luxury_kitchen | 21 | 7 | 6 | 3 | 2 | 50 | 62 | 36 | medium | categoryBins |
| 25 | modern_bathroom | 18 | 6 | 7 | 3 | 2 | 100 | 100 | 4 | relaxed |  |
| 30 | modern_bathroom | 21 | 7 | 6 | 3 | 4 | 66 | 100 | 25 | easy | grime |
| 40 | walkin_closet | 24 | 8 | 8 | 3 | 2 | 45 | 62 | 39 | medium | materialBins |
| 50 | living_room | 29 | 9 | 6 | 2 | 4 | 52 | 100 | 36 | medium | capacities |
| 60 | home_office | 25 | 9 | 7 | 3 | 4 | 56 | 62 | 37 | medium | outfitSets |
| 75 | makeup_station | 24 | 8 | 7 | 3 | 2 | 79 | 93 | 15 | easy |  |
| 80 | makeup_station | 28 | 10 | 6 | 3 | 4 | 50 | 100 | 36 | medium | peek |
| 100 | grocery_store | 33 | 10 | 6 | 3 | 4 | 37 | 100 | 41 | medium |  |
| 125 | art_studio | 30 | 10 | 6 | 3 | 3 | 64 | 62 | 30 | medium |  |
| 150 | laundry_room | 35 | 11 | 6 | 2 | 3 | 33 | 100 | 43 | medium |  |
| 175 | flower_shop | 33 | 11 | 6 | 3 | 3 | 68 | 100 | 20 | easy |  |
| 200 | hotel_suite | 38 | 12 | 6 | 3 | 3 | 41 | 100 | 38 | medium |  |
| 225 | luxury_apartment | 33 | 11 | 6 | 3 | 2 | 68 | 62 | 28 | easy |  |
| 250 | music_studio | 41 | 14 | 7 | 2 | 4 | 22 | 100 | 54 | hard |  |
| 275 | holiday_room | 39 | 13 | 6 | 2 | 2 | 62 | 100 | 29 | easy |  |
| 300 | dream_dollhouse | 40 | 14 | 7 | 3 | 3 | 66 | 62 | 31 | medium |  |
| 325 | luxury_kitchen | 42 | 14 | 7 | 2 | 5 | 45 | 100 | 35 | medium |  |
| 350 | walkin_closet | 48 | 15 | 6 | 2 | 5 | 14 | 100 | 55 | hard |  |
| 375 | gaming_room | 42 | 14 | 7 | 2 | 4 | 64 | 100 | 27 | easy |  |
| 400 | garage | 47 | 16 | 8 | 4 | 4 | 64 | 75 | 30 | medium |  |
| 425 | library | 45 | 15 | 7 | 2 | 3 | 43 | 100 | 39 | medium |  |
| 450 | pet_room | 46 | 16 | 7 | 2 | 4 | 10 | 100 | 59 | hard |  |
| 475 | restaurant | 45 | 15 | 7 | 2 | 5 | 56 | 100 | 32 | medium |  |
| 500 | beach_house | 52 | 17 | 7 | 3 | 4 | 47 | 25 | 48 | hard |  |
| 525 | vacation_home | 48 | 16 | 6 | 2 | 3 | 56 | 75 | 33 | medium |  |
| 550 | toy_store | 53 | 17 | 7 | 2 | 5 | 10 | 100 | 62 | expert |  |
| 575 | camping_cabin | 48 | 16 | 7 | 2 | 3 | 27 | 56 | 53 | hard |  |
| 600 | craft_workshop | 57 | 18 | 7 | 3 | 7 | 16 | 43 | 66 | expert |  |
| 625 | cozy_bedroom | 51 | 17 | 7 | 2 | 5 | 29 | 100 | 44 | medium |  |
| 650 | modern_bathroom | 56 | 18 | 7 | 2 | 5 | 12 | 100 | 60 | hard |  |
| 675 | home_office | 51 | 17 | 7 | 2 | 4 | 56 | 100 | 31 | medium |  |
| 700 | makeup_station | 49 | 18 | 5 | 3 | 3 | 20 | 100 | 49 | hard |  |
| 725 | coffee_shop | 54 | 18 | 6 | 2 | 4 | 43 | 100 | 38 | medium |  |
| 750 | art_studio | 50 | 18 | 7 | 2 | 5 | 0 | 100 | 67 | expert |  |
| 775 | bakery | 54 | 18 | 7 | 2 | 5 | 52 | 100 | 30 | medium |  |
| 800 | flower_shop | 53 | 18 | 7 | 3 | 5 | 2 | 75 | 68 | expert |  |
| 825 | garden_shed | 54 | 18 | 7 | 2 | 4 | 22 | 100 | 54 | hard |  |
| 850 | luxury_apartment | 53 | 18 | 7 | 2 | 5 | 12 | 93 | 61 | hard |  |
| 875 | classroom | 54 | 18 | 7 | 2 | 4 | 37 | 87 | 40 | medium |  |
| 900 | holiday_room | 48 | 18 | 5 | 3 | 3 | 4 | 81 | 65 | expert |  |
| 925 | farmers_market | 54 | 18 | 7 | 2 | 5 | 35 | 100 | 43 | medium |  |
| 950 | luxury_kitchen | 54 | 18 | 7 | 2 | 4 | 6 | 100 | 59 | hard |  |
| 975 | living_room | 54 | 18 | 7 | 2 | 4 | 29 | 93 | 46 | hard |  |
| 1000 | gaming_room | 52 | 18 | 7 | 3 | 4 | 16 | 31 | 68 | expert |  |

Score scale: <14 relaxed, <30 easy, <46 medium, <62 hard, ≥62 expert. "Casual" = taps fitting items 85% of the time, otherwise random; "careful" = one-step lookahead. Classic targets are capped at 58 (measured scores reach at most 70); the first expert-scored classic level is level 330, and only 6 of the first 300 levels have a careful-player win rate below 50%.
