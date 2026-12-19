# Engineering handoff — technical art production review

December 19. Branch `art/technical-production-2026-12-19` from `04f8a10`. [Gallery](index.html), [report](REPORT.md), [creative decisions/intake](ASTRA_INTAKE.md). No application branch merge, Studio-state change, phone/saves/signing or runtime catalogue edits.

Published review/artwork checkpoint **`854e863`** on `origin/art/technical-production-2026-12-19`; later checkpoint commits update reconciliation/handoff only.

**No new runtime allowlist:** Velvet and the proposed Cinder composition resources remain Eren-review candidates. Do not merge this branch wholesale or ship role masks, templates, galleries, proofs or fixtures.

## Velvet

Three 640×320 packed ivory review PNGs are mapped to the existing `mask_moth_ivory.png`, `mask_rose_ivory.png`, `mask_crescent_ivory.png` destinations in [integration-manifest.json](integration-manifest.json). This is a **proposed** map, not approval. All other fifteen mask variants, six color identifiers, scene data and ornaments are unchanged.

If Eren accepts the actual candidates, replace only these three PNGs. Keep 1280×720 scene canvas, mask `(320,240)`, ornament `(560,312)`, ornament frame 160×160, existing layer order and shadows. Use the existing fixed `by_color` variants with white modulation; never tint these packed ivory textures again. Keep lossless imports, no mipmaps, straight alpha, no alpha-border color fixing and current size policy. Reimport at final paths; no isolated UIDs/caches are portable identities.

The masks in `art-source/velvet-material-v3/masks/` are **editing data**, not a new runtime material/shader architecture. Source alpha and eye holes are exact to existing projected ivory; defined full metal/botanical cores preserve native source RGB. Review still needs to resolve mixed edge pixels, mirrored contours and fabric value mapping. The actual current `MoonTales` selector and CPU source-over path cover all72 combinations, including all12 ivory/ornament cases; source pixels/imports and unchanged non-ivory resources have separate checks.

Three changed textures total **2.344 MiB calculated base RGBA**. This replaces existing same-sized variants; it is not an added preload budget or measured runtime memory. Role masks are not shipping resources. Perform GPU/phone comparison beside sage, ornament contact inspection, Back/reopen and save-compatible scene regression after integration.

## Cinder

[cinder-registration.json](cinder-registration.json) maps a shared 293×220 quilt and **one shared 277×182 shadow** to two top-left offsets on the existing 1280×801 nook. Both compositions reconstruct the Phase II proofs exactly; there are no extra scene variations. The two descriptive labels in the manifest are documentation, not approved new saved IDs.

Proposed order: nook0, contact shadow10, quilt20. Preserve aspect ratio and consult the explicit local visible-alpha bbox: the frame bottom at y545 is a registration convention, not the painted foot pixel. Do not add a second blanket or shadow. Existing CINDER-02 is the background; FP1 Sleeping Loaf stays an independent conversation illustration; H3 everyday master remains unchanged.

New shared quilt/shadow textures total **0.438 MiB base RGBA**. Existing full nook is3.911 MiB; one displayed scene is therefore4.349 MiB before overhead/mipmaps; FP1 is separate. No claim of GPU residency. After Eren approves scale, contact and lighting in both locations, stage only selected resources through existing placed layers. No new renderer, furniture system or pose animation is needed.

## Selene

Use the preserved gallery establishing illustration and FP2 appreciation pose separately. The same empty gallery serves the empty-frame route. Optional Keeper appearance should use the existing snapshot `{id,name,appearance}` / saved `keepers` machinery and existing portrait renderer in a separate presentation; do not bake a sample Keeper or demand a new arch-rendering system.

Later Atelier changes must not mutate the remembered recipe. Validate legacy part IDs against the catalogue when rendering old snapshots, and confirm current vs remembered presentation on actual saves. This session read those contracts; it did not test new save behavior. Original source references are in the report; historical arch-filled proofs remain review history. An optional crescent-on-ledge treatment still needs composition review, but does not block the unmodified gallery or separate snapshot path.

## Already prepared engineering resources

- **Wisp:** current local Studio worktree/branch `studio/OBJ-0001-stage-the-approved-wisp-moonwater-v2-art@be9b95a` stages the five exact approved resources. All five byte comparisons pass. Studio MB-0001 is `awaiting_eren`, reviews complete; the branch has not been merged/pushed by this art session. Keep the 1188×1320 portrait canvas and approved position anchors. Main application branch is still `ce249a8`. No discrepancy requires an art rebuild.
- **Morel:** central `technical/morel-modular-v2@0bae08e`; local allowlist `docs/art-review/morel-modular-v2/integration-manifest.json`. All27 local resource hashes and import conventions checked. Preserve V3 narrative direction from Eren/Astra,27 habitats,four phases,1280×801 and shelter mapping open moonlight→Moonbloom,broad leaf→Wildsong,curved bark→Crystalroot. Original memory and editable current garden remain engineering responsibilities; technical fixtures are not shipping saved IDs.
- **Atelier:** seven B3j makeup styles × nine eyes and48 dye masks exist in current painted catalogue. Six older replacement stand-ins remain; blush correction is prepared but not consumed. [Intake](ASTRA_INTAKE.md#atelier) names exact files/templates. Do not stage another partial catalogue or redo the existing coils/curtain fixes.

**Latest parallel engineering:** `feat/wisp-morel-integration@81cd9aa` in `C:/Users/Aaron/CoderViber2/Moonburrow-worktrees/wisp-morel` builds on Wisp staging and `21f51ba` Morel import. All26 painted Morel assets are byte-exact; the package's1px `empty` fixture sentinel is deliberately unnecessary. Its garden/tall-scene mechanisms and drafts are not merged or deployed. Do not restage either package or discard the branch's untracked `tests/garden_test.gd.uid`. Our renderer tests remain pinned to the actual main application `ce249a8`, not claimed as tests of this newer branch. Reconcile it before final candidate integration. Missing Morel production ZIP and Wisp narrative contract, rather than art pixels, are the remaining source inputs for that work.

## Reproduction

Hold the Codex art writer lease, then run each via `python tools/agent_session.py run --agent codex -- python`:

1. `tools/production_1219/prepare.py`
2. `tools/production_1219/render.py`
3. `tools/production_1219/support.py`
4. `tools/production_1219/godot_check.py` and `tools/production_1219/godot_check.py --cinder`
5. `tools/production_1219/gallery.py`
6. `tools/production_1219/validate.py --rebuild`

Python uses existing ignored Pillow/numpy/OpenCV; Godot4.5.2 is resolved from the shared Git directory. The fixture is isolated under `.tools/production-1219/application` at pinned engineering `ce249a8`; fonts and unrelated UI are excluded from this non-UI check, while exact source copies of MoonAudio/MoonWorkbenchPicture/MoonUI satisfy the domain's compile dependencies. Initial incomplete-class/cold-font import failures were corrected in fixture setup; use final reports, not earlier partial logs. No app entry point or protected saves are run.

Full reconciliation reproduction also requires the recorded **local** engineering Git objects `be9b95a`, `21f51ba` and `81cd9aa`. They have not been pushed by this task; a fresh remote-only clone must obtain them from Claude's authorized publication before claiming to reproduce those read-only integration checks. No automatic fetch/push/merge of those gated branches is attempted.
