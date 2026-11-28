# Performance report

## Measured (Linux build machine, Swift 6.1 release build, 4 cores)
| Measurement | Result |
|---|---|
| Generate + validate + measure 1,470 shipped levels | ~13 min (parallel); per-level work is offline, not on device |
| Independent re-verification of all 1,470 shipped levels | ~1 s total |
| Stress test, 100,000 random configurations | 905 s; per configuration median 0.8 ms, p99 269 ms, max 694 ms (generation + solve + random playthrough) |
| Full engine test suite (73 tests) | ~24 s |

On device the shipped levels need **no generation**: they load from `levels.json` (4.5 MB
JSON, decoded once at launch). Procedural levels (Daily, Endless, Zen, Speed) are generated and
solver-verified off the main thread; on the Linux machine the same work takes milliseconds to a
fraction of a second per level, and phones are typically comparable per core. **This has not yet
been measured on an iPhone.**

## Not yet measured (requires a Mac + device)
* Cold launch time, frame pacing (60/120 Hz), memory, energy and thermal behaviour.
* Instruments plan: Time Profiler during a 46-item level with rapid taps; Allocations/Leaks
  over 20 consecutive levels; Energy Log over a 15-minute session; `os_signpost` around
  `LevelLibrary` decoding (if launch > 400 ms, move decoding to a background task and show the
  home screen first).

## Design choices for performance
* SpriteKit with one texture per object (282 PNGs ≈ 13 MB on disk; asset catalog compiles them
  into atlases); sprites ~50–70 pt on screen; drop shadows reuse the object texture (no extra
  images, no `SKEffectNode` blur).
* Event-driven animations with `SKAction` (no per-frame Swift work in `update(_:)`).
* Audio: decoded PCM buffers on a 12-voice `AVAudioEngine` pool; music via `AVAudioPlayer`.
* Rules engine state is a small value type (bitsets), so undo/hints/saves are cheap.

## Install size estimate
Objects 13 MB + backdrops 5.3 MB + decor 2.7 MB + scene 3.6 MB + audio 7.8 MB + levels 4.5 MB +
code/SDKs ≈ 45–60 MB before App Thinning (estimate; verify in the App Store Connect size report).
