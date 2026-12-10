# Codex brief: the production Atelier package

**Released December 9, 2026.** The developer approved all eight recommendations in [ATELIER_INTEGRATION_AUDIT.md](ATELIER_INTEGRATION_AUDIT.md) section 6. Please deliver by about **December 14**; the feature freeze is December 20.

**Goal:** one clean, integration-ready package made from B3j, with nothing in it that should not ship. Work only in the art worktree on `art/keeper-pilot-v3`. Claude prepares the editor on `feat/keepers-atelier` at the same time and does the integration.

B3j is approved as the **integration candidate**. It is not final art approval: the developer gives that after seeing it on the phone. Keep manifest entries at `candidate`.

## 1. Deliver

In `docs/art-review/keeper-pilot-v3/atelier-package-v1/`:
- `catalog.json`: the whole package, makeup library included, in the live format;
- `manifest.json`: every file the catalogue names, with its hash, and nothing else;
- a short `REPORT.md`: what changed since B3j, and anything unresolved.

Art files may stay in their current folders. Commit and push, then add the commit to `KEEPER_V3_ART_STATUS.md`.

## 2. Contents

**Include** (61 pieces, 4 heads, makeup):

| Area | IDs |
|---|---|
| Heads | `keeper_bust_v1`, `keeper_bust_b3_round`, `keeper_bust_b3f_heart`, `keeper_bust_b3f_tapered` |
| Hair | `rear_waves`, `rear_curls`, `rear_crop`, `rear_bob`, the ten `hair_*` styles, `front_parted`, `fringe_blunt` |
| Eyes | `eyes_almond`, `eyes_round`, `eyes_dreamy`, `eyes_soft`, `eyes_liner_prod`, the three `_taller_exp`, `eyes_almond_larger_exp` |
| Noses | `nose_soft`, `nose_broad_b3`, the two `_defined_exp`, the three `_polished_b3h` |
| Mouths | `mouth_smile`, `mouth_beam_b3`, `mouth_calm`, `mouth_smirk`, the two `_fuller_exp`, the three `_polished_b3h` |
| Other face | 3 brows, `ears_human`, `freckles`, `beauty_marks_b3f`, `skin_aware_planes_b3h` |
| Clothing | `hearth_sweater`, `midnight_lace`, `patchwork_cardigan_b3` |
| Accessories | `round_glasses`, `hoop_earrings`, `smoky_pendant_v3`, `keeper_keepsake`, `evening_clip`, `little_horns`, `cat_ears`, `velvet_choker` |
| Backdrops | `back_midnight`, and the sanctuary painting under the **new ID `back_sanctuary`** |
| Makeup | the B3j library, with B3j's masks and B3j's orders together (shadow 69.2, liner 69.4, lashes 69.6, blush 63, lipstick 84.5) |

**Leave out** (they stay on the art branch): B2, B3 and the first v3 files; B3i masks and orders; the B3g fixed-strength makeup parts and prototype slots; the raw `_b3g` noses and mouths; `shading_local_b3g`, `localized_planes_exp`, `rose_blush_b3`, `freckles_b3f`; all `__before` copies, atlases and protection images.

## 3. Paint these six, under their existing IDs

| ID | Slot | What it is |
|---|---|---|
| `celestial_drape` | clothing | OUTFIT_BACKGROUND_BRIEF.md, Tier 1 |
| `mosswild_collar` | clothing | same |
| `back_prism` | background | same |
| `back_moss` | background | **Woodland dusk:** a quiet mossy wood at dusk, green and low contrast, so the face stays the focus. The candlelit painting no longer uses this ID |
| `ears_elf` | ears | Woodland ears: long pointed ears, recolouring with skin, clear of every hairstyle |
| `mouth_fangs` | mouth | Playful fangs: a friendly small smile showing two points, recolouring with `lip`; it also needs a lipstick mask |

If time is short, paint in this order: `celestial_drape`, `back_prism`, `mosswild_collar`, `back_moss`, `ears_elf`, `mouth_fangs`. The playtest can use the old versions meanwhile; the live switch cannot. **Send the package without waiting for the last of them.**

## 4. Seven retired pieces

Keep these IDs so saves that name them still load. They draw nothing (or another piece) and are hidden from the menus. Write them exactly like this, with every other field copied from `content/keeper_portraits.json`:

```json
{ "id": "fringe_wisps", "slot": "fringe", "retired_to": "", "layers": [] }
```

| ID | `retired_to` |
|---|---|
| `front_swept`, `front_short`, `fringe_wisps`, `fringe_curl`, `star_marks`, `crescent_piercing` | `""` |
| `nose_angular` | `"nose_soft"` |

No other piece may be retired without the developer's approval; the acceptance check enforces this list.

## 5. Format

1. **Only fields the app reads.** Remove `adaptive_art`, `review_skin_aware`, `eye_variants`, `opacity_control` and `review_before_orders`.
2. **Bake the skin-following shading** into ordinary layers: `"channel": "skin", "tint": "ramp"`, grayscale source.
3. **Exactly the seven existing colour channels**, all 20 existing palettes, and every live slot. `facial_shading` is added as an optional slot. Drop the four prototype makeup slots and colours.
4. **No two pieces from different slots share a drawing order if they can overlap.** Today these tie: hairstyle front and `front_parted` (100), their contact layers (98), and glasses, earrings, necklace and choker (95). The app now settles ties by slot order, but the art should say what it means.
5. `"whole_hairstyle": true` on every `rear_hair` piece that already paints its own front hair. "Surprise me" then adds no side lock or fringe.
6. **Proportions**, so a player can size their chosen features:
   ```json
   "proportions": {
     "sizes": [ {"id": "current", "name": "Delicate"}, {"id": "balanced", "name": "Balanced"}, {"id": "larger", "name": "Larger"} ],
     "families": [
       {"current": "eyes_almond", "balanced": "eyes_almond_taller_exp", "larger": "eyes_almond_larger_exp"},
       {"current": "eyes_round", "balanced": "eyes_round_taller_exp"}
     ]
   }
   ```
   One family per feature shape. When a size is missing, the app uses the nearest smaller one.
7. **The default Keeper is Larger:** the B3j Larger features with the skin shading, no makeup.
8. **Player-facing names** for every piece, head and makeup style, short enough for a phone button (about 22 characters). No "experiment", "polish" or version words. Heads: Oval, Rounded, Heart, Tapered.
9. The 48 dye masks keep exact import settings (`compress/mode=0`, `mipmaps/generate=false`, `detect_3d/compress_to=0`).

## 6. Small corrections, if quick

- **Backdrop beside narrow jaws.** On the heart and tapered heads, several hairstyles leave a thin strip of backdrop between jaw and hair. Worst: `hair_hearth_layers`, `rear_bob`, `hair_velvet_sweep`. See `art-review/atelier-audit/jaw-gap.png`.
- **The blush mask has a stray mark** left of the nose (about 40% across). See `art-review/atelier-audit/blush-mark.png`.

## 7. Check before handing over

From the app checkout (read only; it writes nothing):

```
godot --headless --path . --script tools/keeper_candidate_check.gd -- --catalog <catalog.json> --art-root <folder holding the res:// files>
```

C1, C2, C3, C4, C6 and C9 must pass, except for pieces from section 3 that are not painted yet. Fix gaps in the package, never by changing an ID.
