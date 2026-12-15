# Wisp, Selene, Cinder and Nyx: what their experiences would take (December 15, 2026)

These are feasibility notes only, as the milestone asks. **No narrative is written or implemented, and nothing here is approved.** Each note covers what the planned experience needs, what the game already has, what would be new, and the main risk. The estimates assume approved lines and technically prepared art arrive first.

## Wisp: layered Moonwater, three lantern reflections, distortion

- **Exists:**
  - Arrangement scenes with placed pieces (`canvas`, `at`);
  - Hex's workbench, which moves painted sprites cheaply and shows one still moment under reduced motion;
  - the `water_otherside` painting.
- **New:** the Moonwater layered in depth, with three lantern reflections and a ripple distortion. Layering and reflections are sprites drawn back to front, the same pattern as Hex's echo reflection. Distortion needs a small `canvas_item` shader on the water layer: a sine offset of UVs, about 20 lines. It must be off under reduced motion and cheap on the Moto G's GPU.
- **Risk:** the shader is the one part with no precedent in the game. Prototype it on the phone before the art is final. A gentle vertical shimmer is the fallback.
- **Estimate:** about 1 day after art, with ½ day for the shader and phone checks.

## Selene: a Keeper snapshot in painted frames

- **Exists:**
  - Tales already freeze a Keeper as they were. A `keeper` stage stores `{id, name, appearance}` in the record (`keepers`), and the memory draws that snapshot. Later edits in the Atelier do not change it, and `keeper_changed` can notice them.
  - The Keeper renderer draws any appearance at any size.
- **New:** the painted frames, drawn over the portrait by a scene layer or a small frame control, plus a choice of frame (an arrangement category). The snapshot must use the **same renderer** as the Atelier. If the painted Atelier catalogue is switched on later, older snapshots must still draw. That needs checking against the painted catalogue's handling of older part IDs before Selene is built.
- **Risk:** low. Snapshot validity already has tests (`valid_guests`).
- **Estimate:** about ½–1 day after art.

## Cinder: two quilt placements and a sleeping character

- **Exists:** an arrangement scene. Two placements map to a category with two options, or two categories. A stage `pose` shows Cinder asleep. Contact shadows work as with Velvet.
- **New:** nothing structural. Keep it modest, as the milestone says.
- **Risk:** very low.
- **Estimate:** about ½ day after art.

## Nyx: star placement, guided tracing, three outcomes

- **Exists:**
  - Star placement: an arrangement scene whose pieces sit at fixed points (`at`), with categories for which stars to place.
  - Three outcomes: `effects` keyed by the arrangement, or a `choose` stage.
  - Reduced motion and touch handling for the arrangement dialog.
- **New: guided tracing.** The player draws a finger along a constellation's dotted path; the line follows the guide and snaps to it, and it cannot fail. This needs a small control: a polyline of guide points, progress along the nearest segment, and a large touch tolerance. **It is not a free drawing app, and no stroke is saved.** Only "traced" is recorded. Tapping each star in order should be an alternative for anyone who cannot drag, or under accessibility settings.
- **Risk:** medium. The touch tolerance on a small phone, and making sure a drag never scrolls the dialog (`tests/touch_scroll_test.gd` covers the dialog already).
- **Estimate:** about 1–1½ days after art, most of it the tracing control and its phone test.

## In common

None of the four needs a new save structure beyond what tales already keep. Selene's snapshot is `keepers`. If any of them should change after the tale, as Morel's garden does, the tale uses `redesign` (docs/tales/MOREL_ARCHITECTURE.md). Each needs approved narrative and prepared art before it is built, and its own Android check.
