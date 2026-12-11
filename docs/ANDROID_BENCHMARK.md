# Repeatable Android benchmark

A fixed sequence for comparing builds on the same phone. It uses only the isolated playtest package (`org.moonburrow.sanctuary.playtest`). Every step's tool guard verifies that the main game's save is byte-equal and the QA app unchanged. **These are measurements, not human usability or enjoyment acceptance.**

## Setup

- Hold the device lease (`python tools/agent_session.py hold --agent <you> --device`).
- Define the tool:
  ```
  P="python tools/agent_session.py run --agent <you> -- python tools/android_playtest.py --output .tools/android-playtest/<build>"
  ```
- Install the build as an update with `$P install <apk>`. Never uninstall.
- Screen coordinates assume 720×1600. Chooser:
  - **From Playtest 46:** Painted Atelier (360,552), Painted new player (360,766), Fresh (360,1005), Established (360,1177), "Begin again, and developer checks" (360,1383). The rehearsals are behind that last one; capture before tapping. The four below are for 45 and earlier.
  - Fresh (360,425)
  - Established (360,597)
  - Art swap rehearsal (360,1051)
  - Large catalogue (360,1248)

  Tabs at y=1515: Home 89, Wander 224, Craft 359, Grimoire 493, Decor 628. Home: Atelier (187,450), Moon Journal (550,450).

  The Keeper editor, from Playtest 44: Hair (134,378), Colours (352,378), Face (570,378), Outfit (134,466), Extras (352,466), Backdrop (570,466), Looks (134,554), Name (352,554), Surprise me (570,554). In 39 to 43 the Hair page has every tab 58 lower.

## Sequence (about 25 minutes)

| # | Step | Command | Record |
|---|---|---|---|
| 1 | Cold start ×3 | `$P stop`, `$P launch` (prints `am start -W` TotalTime) | ms to the chooser |
| 2 | Established Home | tap (360,597), wait 8 s, `$P memory` | PSS KiB |
| 3 | Tab cycle ×5 | Wander, Craft, Grimoire, Decor, Home (2 s each), `$P memory` after each cycle | PSS per cycle: should rise once, then stay flat |
| 4 | Editor taps at ×1 | Atelier, Create (360,442), then `$P tapprobe` on Hair, three hair choices, Face, Colours. If an old sketch is offered, resume it first and look at a capture | worst / p95 interval ms per tap |
| 5 | Interruption | `$P home`, wait 20 s, `$P launch` | state kept; PSS |
| 6 | Editor taps at ×10 | `$P stop`, `$P launch`, Large catalogue (360,1248), Atelier, Create, the same taps as step 4 | worst / p95 per tap |
| 7 | GPU dye check | `$P stop`, `$P launch`, rehearsal (360,1051), `$P capture dye` | crown pixels of "Mask · split": R≈B (sRGB would give R≫B) |
| 8 | Long idle | Established Home, `$P probe --seconds 900 --interval 60` | fps range, worst and p95 interval, PSS first/min/max/last |
| 9 | Logs | `$P logcat` | count of `SCRIPT ERROR` / `ERROR:` lines (expected 0) |

## Reading the results

- **One frame** at the Moto G's ~89 Hz is 11.2 ms. A tap's worst interval of 2–4 frames (22–45 ms) is today's normal. Investigate anything above about 100 ms.
- **`tapprobe`** taps and then reads SurfaceFlinger's last ~1.5 s of presented frames. Separate `tap` and `probe` commands are too slow to catch the tap.
- **Memory** is the whole-process PSS. Compare like with like (same profile, same screen).
- Record each run in ANDROID_QA.md with the build, its SHA-256 and the source commit.

## Baseline: playtest 23 (Dec 9)

| Measure | Value |
|---|---|
| Editor tap, ×1 | worst 11–34 ms; p95 11.2 ms |
| Editor tap, ×10 | worst 22–56 ms; p95 11.2 ms |
| Editor PSS | 246–260 MB |
| Dye check | crown R/B 122–125 / 121–125 against 246 ends (weight 0.50) |

The long idle result and the other steps are in ANDROID_QA.md (Dec 9).
