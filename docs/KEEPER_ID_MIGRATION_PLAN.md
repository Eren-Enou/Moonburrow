# Plan: retiring Keeper part IDs that the painted art does not cover

**Superseded, December 9, 2026.** The developer approved retiring seven pieces by keeping their IDs hidden (`retired_to`), which needs no save migration. See DECISIONS.md. Kept for history; nothing here is implemented.

This needs developer approval of:
- **each mapping** (§3);
- **the save version bump** (§4);
- **the timing** (§6).

> **December 9 update: likely unnecessary.** The developer confirmed:
> - Codex is painting many more hairstyles and facial features (makeup in progress);
> - more outfits and backgrounds will be painted (OUTFIT_BACKGROUND_BRIEF.md);
> - `celestial_drape`, `mosswild_collar` and `back_prism` are repainted under their existing IDs.
>
> No real save has Keepers: the gift recipient's save and the main install are original-game v1. So if the painted set ships before the gift, the remaining hair, face and piercing gaps are a content decision, recorded as approved removals. No save migration or schema bump is needed. Keep this plan only for the case where the painted art arrives as a post-gift update.

The plan follows from ART_COORDINATION.md open item 1: B3f (art `378b88f`) lacks 12 shipped part IDs, and the candidate check (KEEPER_ART_INTEGRATION.md §8) is NOT READY until each is either painted or retired.

## 1. What is at stake

**Who has these IDs saved.** Keeper data exists only in saves made by builds since schema v3: the playtest app, the QA app and anything created before the swap.
- The gift recipient's real save is an original-game v1 save with **no Keepers**, so the save migration touches nothing of theirs.
- The developer's main install on the Moto G is the same kind of save.
- For the gift, retirement is mainly a **content** decision: which looks and first-look choices lose a distinct piece.

**Why it cannot be a quiet substitution.** A saved appearance naming a missing ID is refused when the save loads: the save is validated against the current catalogue *before* any migration runs. So a retirement must:
- resolve the old ID before validation;
- record the substitution as an explicit, approved mapping;
- keep the exact pre-migration bytes.

## 2. The twelve IDs and what uses them

All twelve are free starter pieces (no entitlement), so retiring one never changes ownership.

| ID (name) | Slot | Required slot | Wardrobe looks using it | Review looks | Default |
|---|---|---|---|---|---|
| `fringe_wisps` (Face-framing wisps) | fringe | no | — | Soft mooncat | **yes, so every Keeper made from the default wears it** |
| `fringe_curl` (Little curl) | fringe | no | — | Hearth daydream | — |
| `front_swept` (Side swept) | front_hair | no | — | Woodland spell, Forest midnight | — |
| `front_short` (Tousled fringe frame) | front_hair | no | — | Hearth daydream, Astral afterglow | — |
| `nose_angular` (Angular nose) | nose | yes | — | Hearth daydream, Forest midnight | — |
| `mouth_fangs` (Playful fangs) | mouth | yes | — | Astral afterglow | — |
| `ears_elf` (Woodland ears) | ears | yes | — | Woodland spell, Astral afterglow | — |
| `star_marks` (Starlit cheeks) | markings | no | — | Astral afterglow | — |
| `crescent_piercing` (Crescent piercing) | piercing | no | celestial, starfall_drape, neon_tide | Midnight ink, Forest midnight | — |
| `mosswild_collar` (Mosswild collar) | clothing | yes | **moss_wanderer (free first look)**, frog_lantern, comet_runner | Woodland spell, Forest midnight | — |
| `celestial_drape` (Celestial drape) | clothing | yes | **celestial (free first look)**, starfall_drape, moth_salon, dawn_ribbon, neon_tide | Astral afterglow | — |
| `back_prism` (Prismatic daydream) | background | yes | **celestial**, starfall_drape, carnival_star, dawn_ribbon, neon_tide, comet_runner, lantern_evening | Hearth daydream, Soft mooncat | — |

Saved outfits store only outfit slots (clothing, background, piercing and accessories). Saved Keepers and drafts store every slot.

**Same-slot pieces available.**
- *Shared* IDs exist in both the live catalogue and B3f, so they are safe before and after the swap.
- *B3f-only* IDs exist only after the swap.

| Slot | Shared | B3f-only |
|---|---|---|
| front_hair | front_parted | — (B3f paints the front lock into each `hair_*` hairstyle) |
| fringe | fringe_blunt | — |
| nose | nose_soft | nose_broad_b3 |
| mouth | mouth_smile, mouth_calm, mouth_smirk | mouth_beam_b3 |
| ears | ears_human | — |
| markings | freckles | rose_blush_b3, freckles_b3f, beauty_marks_b3f |
| piercing | — (the slot exists in B3f with no pieces) | — |
| clothing | hearth_sweater, midnight_lace | patchwork_cardigan_b3 |
| background | back_midnight, back_moss | — |

## 3. Recommended mapping (each row needs approval)

The recommendation is a **hybrid**:
- **retire 7 small pieces** with little identity loss;
- **ask Codex to paint 5** that define looks or fantasy features.

That cuts the art work from 12 pieces to 5.

| ID | Recommendation | Replacement | Why |
|---|---|---|---|
| `fringe_wisps` | **Retire** | *none* | B3f's own default has no fringe, and its hairstyles paint their own face-framing. Alternative: `fringe_blunt`, a heavier look |
| `fringe_curl` | **Retire** | *none* | As above. Alternative: `fringe_blunt` |
| `front_swept` | **Retire** | *none* | B3f integrates front locks into each hairstyle. Alternative: `front_parted` |
| `front_short` | **Retire** | *none* | As above. Alternative: `front_parted` |
| `nose_angular` | **Retire** | `nose_soft` | Only review looks use it. Shared, so valid before and after the swap |
| `crescent_piercing` | **Retire** | *none* | B3f has no piercing pieces. Three looks lose a small accent; `hoop_earrings` remains |
| `star_marks` | **Retire** | *none* | Only one review look uses it. Alternative: `freckles` |
| `mosswild_collar` | **Paint** | *(fallback if not painted: `patchwork_cardigan_b3`)* | Defines the free **Moss wanderer** first look. Mapping it to a shared garment would make that look a near-copy of Hearthside or Midnight lace |
| `celestial_drape` | **Paint** | *(no good fallback)* | Defines the free **Celestial** first look and 4 other looks |
| `back_prism` | **Paint** | *(fallback: `back_midnight`)* | Used by 7 looks. Retiring it leaves the painted set with 2 backgrounds against 3 today |
| `ears_elf` | **Paint** | *(fallback: `ears_human`)* | A fantasy feature, Woodland ears. Retiring it removes an option players enjoy, with no equivalent |
| `mouth_fangs` | **Paint** | *(fallback: `mouth_smile`)* | A fantasy expression. Same reason |

**Rules every approved mapping must satisfy** (checked by code, §4):
- the replacement exists in the target catalogue, in the same slot, and is not itself retired;
- a required slot never maps to *none*;
- the replacement is a free starter piece, so ownership never changes;
- no migrated appearance gains an excluded pair. Each migrated record is re-validated, and the migration fails closed.

## 4. Mechanism

1. **A retirement table owned by the app:** `content/keeper_retirements.json`, kept out of the art catalogue so a catalogue swap cannot drop it. Each entry: `{"id", "slot", "replacement" ("" = none), "approved": "<date>", "reason"}`. Validation enforces the §3 rules against the active catalogue.
2. **One pure resolver:** `MoonKeeperCatalog.resolve_retired(appearance) -> Dictionary` replaces or removes retired IDs. It touches nothing else (colours, the hair pattern, the base), and running it twice gives the same result.
3. **Save schema v6** (`MoonState.VERSION` 5 → 6; v5 was taken by Familiar Tales after this plan was written):
   - A **v4 source is validated after resolving** retired IDs. Without that, a valid v4 save would be refused, as §1 explains.
   - `migrated()` resolves `atelier.keeper_designs[].appearance`, `atelier.keeper_outfits[].parts` and **every remembered Keeper in a tale: `tales.active[*].keepers[*].appearance` and `tales.done[*].keepers[*].appearance`** (added Dec 9; a snapshot left unresolved would make the save invalid). v1 to v4 sources pass through the same step.
   - The existing pipeline then keeps an **exact, immutable `.v4-original`** before the first replacement. A conflicting earlier backup fails closed.
   - Nothing else in the save changes: familiars, decor, journal, wander, animal designs, displays and companions (these name Keeper IDs, not parts).
4. **Open sketches:** `.keeper-draft` recovery resolves too. A draft that still fails offers discard, as today; it is never silently changed.
5. **Content:** the default appearance, the wardrobe looks and the review looks are edited directly to the replacements, in the same change. No runtime aliasing of content.
6. **The art checks recognise approved retirements without waiving anything:**
   - `check_replacement` accepts a missing shipped ID **only** when an approved retirement maps it to a piece present in the candidate. It reports these as "retired (approved): A → B" lines, not silence.
   - Candidate check C6 and C7 run after resolving. An unapproved missing ID still fails.

**Why a version bump rather than silent load-time aliasing:**
- The migration is lossy: a Keeper loses a piece.
- The bump gives an exact backup to restore from if a retired piece is painted later.
- It stops an older build from misreading a migrated save.

The cost: builds from before v5 refuse v5 saves (the existing future-version gate), so a rollback means a v5 build with the old art, not an old APK.

## 5. Tests (required before any build)

- **Fixtures:** v4 saves wearing every retired ID, in a Keeper, a saved outfit and a draft.
- **Migration:** exact `.v4-original` bytes; resolved records; idempotence; v1, v2 and v3 sources unchanged except by the resolver; the complete v1 fixture (gift-recipient shape) migrates with nothing to resolve.
- **Refusals:** a required slot mapped to none, a replacement missing or in the wrong slot, a chained retirement, an excluded pair produced, a locked replacement.
- **Art checks:** the candidate check with the table is READY only if every missing ID is approved-retired or present. An unapproved gap still fails C2.
- **Full suite** and **playtest app on the phone.**
  - The fresh profile's Wren wears `fringe_wisps`.
  - Verify the update migrates her and writes `.v4-original`.
  - The main save stays byte-equal: it is a different package, and v1 with no Keepers.

## 6. Timing and order

- **Atomic with the art swap.** The retirement table, the v5 bump, the content edits and the approved catalogue land in **one change** (KEEPER_ART_INTEGRATION.md §8, step 3). Retiring now, on the v1 art, would remove pieces players can pick today for no benefit.
- **Effort:** about one day of engineering plus the tests above, once the mapping is approved. The table and resolver can be built and tested earlier against fixtures, with no live effect.
- **The December 20 freeze still applies.** If the painted art is not approved and READY by then, nothing here ships, and the gift keeps the v1 art with every ID intact.

## 7. Decisions needed

1. Approve, change or reject each row of §3 (retire to *X*, or paint).
2. Approve schema v5 with `.v4-original` (§4).
3. Confirm the timing: atomic with the swap, inside the freeze (§6).
4. Ask Codex to paint the "Paint" rows. Recommended: `mosswild_collar`, `celestial_drape`, `back_prism`, `ears_elf`, `mouth_fangs`.
