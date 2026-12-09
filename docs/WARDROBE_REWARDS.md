# Wardrobe and creative rewards: assessment and proposals (M5)

**Status:** an assessment with proposals. **Nothing here is built** unless it is marked "done". Every proposal that adds, moves or locks content needs developer approval. Under the December 20 feature freeze, anything not approved by then waits until after the gift.

**Fixed rules** (from the goal):
- Never re-lock a free piece.
- Never raise gathering costs.
- New locks apply only to new content.

## What exists today (measured from content, December 9)

| Reward kind | Count | Earned by |
|---|---|---|
| Keeper pieces (parts) | 42: **41 free**, 1 locked | The locked one, `keeper_keepsake` (Crescent keepsake), is crafted once through the `moon_pendant` keepsake project. It then belongs to every Keeper and familiar |
| Wardrobe looks (whole outfits: outfit, extras, backdrop, sometimes hair colours) | 16 in 8 collections | 4 free starters; 2 from familiars arriving (Velvet → Velvet rose, Hex → Hollow witch); 3 from wander finds (frog choir, constellation, comet); 6 from journal projects; 1 from owning the keepsake piece |
| Earnable colours (beyond the 20 built-in palettes, skin tones included) | 29 (25 general, 4 skin) | 14 of the 35 wander finds give a colour; earned colours appear with "✧" in the Colours tab |
| Saved outfits ("outfit rail") | Up to 12, any Keeper can wear them | Free, made by the player |
| Familiar designs | Separate animal creator | Unchanged by this assessment |

**Distinctions the game already keeps:**
- **Free starters** are every face, hair and body piece, and 4 looks. Nothing creative is gated behind progress.
- **Reusable pieces** (parts) are owned once, for every Keeper. Only one is earned.
- **Presets** (looks) are combinations of free pieces plus colours. A look grants no pieces: wearing one applies pieces the player already has, so a look is a *suggestion and a colour story*, not new content.
- **Colours** are earned by exploring.
- **Decorative rewards** (sanctuary decor) belong to the sanctuary, not the wardrobe.

## Gaps worth closing

1. **Five familiars give no wardrobe reward.** Morel, Selene, Wisp, Button and Cinder each "belong" to a collection (`familiar` field) but no look is earned by their arrival. Velvet and Hex do give one.
2. **Only one reusable piece is earned.** Everything earned beyond the keepsake is a colour or a preset. When painted art arrives, a few **new** earned pieces would make finds feel like they add to the creator, not only re-arrange it.
3. **The rail's outfit names are automatic** ("Outfit 3", "Wren's outfit"), and there is no rename. With 12 slots, that becomes hard to tell apart; the new rail pictures (M3, done) help.

## Proposals (need approval)

| # | Proposal | Kind | Size | Risk |
|---|---|---|---|---|
| P1 ✅ **done Dec 9** (`e11d0c1`) | **Rename a saved outfit**: a text field on the rail entry. The name is already stored, so no schema change. `MoonAtelier.rename_outfit(id, name)` with the same name validation as Keepers | Small usability | Small: one domain function, a field, tests | Low |
| P2 ✅ **done Dec 9** (`e11d0c1`): Mushroom picnic, Moonlit vanity, Half awake, Tidy apprentice, Fireside nap | **A look for each remaining familiar** (Morel → Mosswild, Selene → Astral, Wisp → Dreamtide, Button → Patchwork, Cinder → Hearth). Each is a new look built from **existing free pieces** plus that collection's colours, with `source: {"familiar": id}` | Preset reward | Content only: wardrobe.json plus wardrobe_test | Low. A familiar-sourced look already works (Velvet, Hex) |
| P3 | **New earned painted pieces** (for example a moth-wing hair clip from the Hollowveil secret, or a frog-lantern necklace from the frog choir), as new part IDs with an `entitlement` granted by an existing find or project | Reusable piece | Needs painted art (Codex) and an entitlement grant per source | Medium: new art, an approval each. Existing pieces stay free |
| P4 | **Journal link:** a journal line "New in your wardrobe: …" when a look or piece is earned, using the existing collection follow text | Feedback | Small | Low |
| P5 | **Recolour a saved outfit** in place (colour edits on the rail) | Usability | Medium | Low; recommended after the gift |

**Recommendation:**
- **P1 and P2 before the freeze**, if approved. They are small, use existing systems and need no new art or schema.
- **P3 after the painted catalogue lands** and is approved, one piece at a time with its own art approval.
- **P4 and P5 after the gift.**

## Reward-to-source map (December 9, after Familiar Tales and makeup)

Measured from the content files and `tests/route_probe.gd`. The validators (wardrobe, journal, companions and tales) enforce that **every earnable reward has exactly one source** and that every source can be reached in play (`tests/player_journey_review.gd`: 22/22 looks, 27/27 notes, 3/3 tales).

| Reward | Total | Source → count |
|---|---|---|
| Wardrobe looks | 22 | starter 4 · familiar arrives 7 (P2 added 5) · wander find 3 · journal project 6 · Familiar Tale 1 (Masquerade, Velvet) · owning the keepsake piece 1 |
| Earnable colours | 31 | wander find 13 · journal project 16 · Familiar Tale 2 (Spellspark, Hex; Masquerade wine, Velvet) |
| Sanctuary lights (atmospheres) | 10 | free 3 · journal project 5 · Familiar Tale 2 (Supper lamps, Button; Spellspark, Hex) |
| Grimoire stories (notes) | 27 | wander find 8 · friends (favourites and friendship) 16 · Familiar Tale 3 |
| Keeper pieces | 42 | free 41 · crafted keepsake 1 |
| Makeup | 0 styles live | The system is built (save v5); styles arrive with approved painted makeup, free like other face pieces unless the developer decides otherwise |
| Outfit rail | 12 slots | free; rename added (P1) |

**What the rules hold to:**
- Each tale reward is new content (a colour, look, light or story). The tale gives it once (validated; a finished tale grants nothing again).
- No reward is a currency, and nothing free was re-locked.
- Re-wearing a look or outfit costs nothing.
- The Masquerade look only combines pieces the player already owns, as every look does.

**Still open:**
- **P3**, new earned painted pieces: after the painted catalogue is approved.
- **P4, P5:** after the gift.
- **Makeup styles:** free, or a few earned (for example, one from a tale)? That is a developer decision when the painted makeup is approved. Free is the default.

## What not to do

- Gate any current free piece, look or colour behind progress.
- Charge Moon Dust for looks or outfits.
- Turn colours into a currency.
- Add a shop.
- Make looks grant pieces the player could not otherwise use. That would quietly create locked content.
