# Large-catalogue readiness (M4), December 9, 2026

**Question:** will the Keeper creator stay responsive when the painted catalogue grows well beyond today's 42 pieces?

**Answer:** yes, to at least 10× (420 pieces and 65 colours) on the target phone, with **no optimisation needed now**. Costs grow linearly, nothing leaks, and texture memory follows what is on screen, not how many pieces exist.

## Method

- **Fixture.** `MoonLargeCatalogFixture` (tests only) builds an in-memory catalogue:
  - N copies of every part, all free;
  - up to 4× the colours;
  - the shipped layer files reused.

  Nothing is written to `content/`; the production catalogue is untouched (a test asserts it stays at 42).
- **Host.** `tests/large_catalog_review.gd`, in the full suite. Headless CPU timing on the development PC: parse, validate, app ready, editor open, every tab, a far-end hair choice, scrolling, colour taps, 20 create/edit/save cycles, and a 32-Keeper Sketchbook.
- **Phone.** Playtest 23's chooser entry "Large catalogue rehearsal (×10)" uses the identical fixture (a test keeps them equal) on its own fresh copy of the established sanctuary. `android_playtest.py tapprobe X Y` taps, then reads the presentation times SurfaceFlinger keeps for about 1.5 s. Two separate commands were too slow to catch the tap's frames.

## Host results (development PC, headless, CPU only)

| Measure | ×1 (42 parts) | ×5 (210) | ×10 (420) | ×20 (840) |
|---|---|---|---|---|
| Parse catalogue | 1.0 ms | 4.5 | 7.8 | 14.6 |
| Validate catalogue | 5.5 ms | 25.6 | 49.4 | 101.9 |
| Editor open | 53 ms | 68 | 80 | 111 |
| Hair choice (median) | 21 ms | 36 | 57 | 84 |
| Slowest tab switch | 37 ms (Looks) | 41 (Face) | 67 (Face) | 118 (Face) |
| Colour choice (median) | 20 ms | 39 | 39 | 45 |
| Scroll step (worst) | 6.9 ms | 6.9 | 7.0 | 7.0 |
| Hair page height | 974 px | 2,294 | 4,030 | 7,530 |
| Create, edit and save cycle (median) | 103 ms | 140 | 185 | 277 |
| Node growth over 20 cycles | 0 | 0 | 0 | 0 |
| Sketchbook with 32 Keepers | 101 ms | 101 | 108 | 112 |

What grows: every tap rebuilds the whole editor page. The cost is about one option button per piece in the open tab, plus validation of the whole catalogue at start-up. Scrolling, the Sketchbook and memory do not grow with the catalogue.

## Phone results (playtest 23, 720×1600, ~89 Hz display)

Worst frame interval right after each tap (one frame is 11.2 ms). The 95th percentile stayed at 11.2 ms in every sample.

| Tap | ×1 (established) | ×10 (large rehearsal) |
|---|---|---|
| Hair tab | 22.4 ms | 44.8 ms |
| Hair choice (3 taps) | 33.6 / 22.4 / 22.4 | 44.8 / 44.8 / 33.6 |
| Face tab | 33.6 ms | 22.4 ms |
| Colours tab | 33.6 ms | 56.0 ms |
| Back to Hair | 11.3 ms | 33.6 ms |
| App memory (PSS) | 252–260 MB | 246–260 MB |

At ×10 a tap costs one or two more missed frames than today: worst cases of 45–56 ms, against 22–34 ms. That is under the ~100 ms at which a response starts to feel late. Memory does not change.

**Limits:**
- These are single samples per tap, by automated input.
- The painted catalogue's *texture* memory is not measured here, because the fixture reuses the shipped files. It depends on how many distinct painted layers are on screen at once (one portrait in the editor; up to 12 rail pictures and a Sketchbook page), at 512×640 each. Measure it in the integration rehearsal with the real pack (KEEPER_ART_INTEGRATION.md §8).
- This is not human usability acceptance.

**Playtest 43 (December 10), since the choices have pictures:** at ×1 a hair choice costs 11 to 45 ms; at ×10 it costs 22 to 202 ms, above the 100 ms set below. Each choice asked for a new texture for every picture on the page. From 44 they share one blank until drawn: at ×10 most choices cost 22 to 45 ms, and two of six 123 ms. The game has 42 pieces. **If a package brings the catalogue near 200 pieces, measure, and if needed update the editor in place as described here.**

## When to act

- **Above ×10 (about 400 pieces), or if a tap's worst frame on the phone passes ~100 ms:** update the editor in place on a choice (move the ✓, redraw the portrait) instead of rebuilding the page. Measured hot spot: the Face and Hair pages.
- **If option thumbnails are added:** re-measure first. Each thumbnail is a portrait, so 40 thumbnails would multiply both the draw and the texture cost.
- **Validation** at about 100 ms for 840 pieces runs once at start-up. No action needed.
