# Keeper's Atelier contracts

**Amended authority:** ATELIER_CREATIVE_AMENDMENT.md and HUMANOID_ATELIER_PLAN.md supersede rabbit-first scope below. The existing animal implementation/source 0.2.1 is reusable and partly native-validated; humanoid Keeper Creation is the primary next system and is not implemented yet. Roadmap engineering approval is complete; actual coordinated humanoid art review precedes mass production. Preserve distinct appearance/art contracts and source-version migration.

## Keeper portrait profile — normative new requirements

- Separate Keeper portrait and familiar appearance definitions/validators/renderers. Shared independent record lifecycle, ownership, draft/Undo/cancellation and atomic persistence do not imply identical anatomy or layer order.
- A Keeper record has stable random ID, optional bounded name/notes, independent versioned appearance and revision. Portrait previews derive from that recipe; no single-avatar restriction or quality/rarity score. Optional outfits/personalities/companion assignment/export remain later investigations.
- Data-defined ordered contributions support background/effects/rear hair/rear fantasy/body/clothes/head/ears/markings/eyes/brows/nose/mouth/makeup/front hair/fringe/horns/headwear/glasses/piercings/jewelry/foreground/frame, with genuine compatibility/exclusion rules and explicit overrides. These are supported responsibilities, not a requirement to ship every layer in the pilot.
- Independent front/rear/fringe hair choices and primary/secondary channels must support distinct silhouettes, split dye/streak/highlights without tinting ink/skin/eyes. Separate eye colors/heterochromia, expressive brows/mouths, skin options and ungendered clothing/accessories are required architectural capabilities.
- Derive the human frame, proportions, pose, facial alignment and anchors from actual coordinated pilot drawings. Existing animal 512×512 anchors are not human measurements. Preserve padding, neutral shading/color masks, source, frame/revision metadata and material isolation. Thumbnail/visible-layer budgets must be measured on the phone.
- Preserve atelier.designs and animal display references; add separate keeper_designs and portrait_displays only through explicit validated migration. Keep one canonical entitlement set and map profile-specific rendered components to it. Reusable ownership never charges per character/equip/recolor.
- Keep legacy animal recovery profile/path unambiguous; Keeper drafts have a separate bounded profile/path. Save/Cancel/delete use the same durable guarantees without cross-profile mutations. Framed sanctuary portraits are appropriate; full-body humanoid animation is deferred.
- A coordinated contact sheet, real assembled combinations and phone previews require developer art-direction review before large batches. Human quality/enjoyment cannot be certified by automation. See HUMANOID_ATELIER_PLAN.md for the pilot and scope.

The remainder records still-valid animal/shared contracts from the first approved slice; references to two rabbit bases do not define completion of the amended primary creator.

## Identity and ownership

| Entity | Stable key | Meaning |
|---|---|---|
| Authored familiar | Existing catalogue ID | Discovered once; fixed identity/lore/offering/reward; never replaced by a custom design |
| Custom design | New local instance ID | Independent name and appearance recipe; no discovery reward or familiar-count contribution |
| Cosmetic definition | Part/pattern/palette ID | Reusable content with provenance, compatibility and acquisition information |
| Cosmetic ownership | Set of unlocked IDs | Permanent, separate from equipped choices; using/removing never consumes ownership |
| Resident | Separate resident content ID | Optional ambient animal/preferences; not an authored discovery or custom instance |
| Room display reference | Kind + entity ID | Links a saved design or authored familiar to an eligible display anchor |

Keep user names out of filenames and internal IDs. Generate a random local instance ID once; duplicate gets a different ID and a deep copy of appearance. Do not share mutable dictionaries or ShaderMaterials between designs. Names are optional, bounded, Unicode text; no imagined personal names, quality score, account or network identifier. A proposed initial library cap of 64 compact definitions is a storage/UI guardrail, not a resource/time gate; validate it during the slice.

## Definition responsibilities

These are illustrative data responsibilities, not shipped schemas/classes:

```text
BaseDefinition
  id, species, frame_version, canvas_size, feet_pivot
  base_texture_id, mask_ids, named_anchors, layer_order_overrides
  compatible_pattern_ids, safe_default_parts

PartDefinition
  id, category, display_name, art_by_base_id
  optional_mask_ids, anchor_id, local_offset, scale, draw_order
  palette_channels, compatible_base_ids, exclusion_tags
  acquisition_recipe_id, fallback_id, provenance_id

AppearanceDefinition
  appearance_version, base_id, pattern_id
  color_by_channel, optional_palette_preset_id, part_by_slot

DesignInstance
  instance_id, name, appearance, optional_note, revision

DisplayReference
  kind = authored_familiar | custom_design
  entity_id
```

Use stable resource IDs in saved recipes; resolve paths centrally. Color values should preserve the player's committed colors, even if a named palette preset is later revised. Store bounded validated RGBA values and the optional preset ID rather than silently reapplying a changed palette on load. Start with six attractive starter colors and channel swatches; a full precision paint editor is unnecessary for this slice.

New registries can live alongside MoonCatalog, with indexes and cross-reference validation confined to those registries. Do not replace working ingredient/familiar IDs or require ResourceLoader for headless domain rules. A missing texture is a presentation fallback; an invalid economic reference remains an error. Retire shipped visual IDs through aliases/tombstones instead of removing their meaning.

## Part compatibility and rendering

Begin with upright and lop bases that are visibly different at room/thumbnail size. Accessories need explicit compatible variants or transforms for each base; do not stretch one hat over an incompatible ear silhouette and call the result supported. Four starter accessories must cover eyewear, headwear and neckwear; the earned part must explicitly support both pilot bases and be freely usable by both saved designs.

Recommended draw order: rear ornaments/wings, body, coat masks/markings, eyes/face, ear overlays, headwear, eyewear, neckwear, front clothing, optional restrained foreground effect. Allow data-defined overrides. A head item may require rear/front pieces. Compatibility checks include base IDs, slot/category, exclusions and required anchors. Invalid selections show a reason and remain uncommitted; base changes may stage a compatible fallback with a visible explanation and Undo/Cancel.

Use a common proposed 512×512 authoring canvas, top-left origin, +x right/+y down, consistent pose and transparent padding. Each base declares a feet pivot and named head/eyes/neck/ear/back anchors. **Exact coordinates are not approved yet**: establish them from the two actual pilot drawings, then freeze/version them. Do not invent measured anchor numbers before assets exist. Keep full-canvas alignment for the small pilot; trimming/atlasing later must preserve source-frame offsets and be justified by profiling.

Legacy sprites keep their existing centered display-box pivots and 540×600 room transform. A display adapter maps a legacy sprite or layered actor into the room; it does not reinterpret the old PNG as detachable clothes. Authored baked hats/bows are tagged as unavailable overlay regions unless a specific compatible part is validated. All-eight wardrobe support is not an automatic result of adding generic anchor names.

Share immutable textures. Use separate per-character color/material values so changing a preview cannot affect another design or a saved room. Neutral shading/explicit masks should preserve line art, eye whites and unselected accessories. Test simultaneous different characters on the Mali GPU. No per-frame image composition, global recoloring of shared resources, synchronous thumbnail batch or unnecessary 3D/physics skeleton.

## Editing and durable commands

| Intent | Expected semantics |
|---|---|
| Open/edit | Copy committed appearance into an ephemeral draft; library/room remains unchanged |
| Select available part/color | Update draft preview only; no resource use or main-save write per drag |
| Preview locked part | Show appearance/acquisition hint; Save cannot equip it until unlocked |
| Undo/reset | Restore bounded draft history; never revoke ownership or spend currency |
| Save | Validate all chosen IDs/compatibility/ownership, persist candidate state, then update library/display |
| Cancel/Back | Keep last committed design; offer Save/Discard/Keep editing for dirty state, after dismissing keyboard as appropriate |
| Duplicate | Deep-copy committed data to a fresh ID; no material charge or discovery/milestone payout |
| Delete | Confirm affected displays; atomically remove design and clear its references, restoring safe room defaults |
| Craft part | One deterministic acquisition consumes materials and adds permanent ownership together; repeated request cannot charge twice |

For new multi-field commands: copy current state → validate intent → apply candidate → validate whole candidate → safe persist → install state.value → feedback. Any rejected command or failed write leaves the original resource/design/display state intact. Existing domain algorithms can operate on the candidate without broad rewrites. Preserve the MoonState object or deliberately rebind domain references when installing a new value.

Use a small controller for the draft and a focused Atelier domain for committed operations. Existing app.gd retains navigation/lifecycle and delegates the new screen/library/room view. Add only modules with a clear responsibility; no generic transaction framework for hypothetical systems.

A separate bounded draft file is recommended for interruption recovery. It cannot grant ownership, mutate inventory or replace the committed save. Debounce draft writes after gestures and flush on pause; this is I/O management, not a progress timer. On return, offer to resume/discard the draft. Thumbnails/Undo stacks/animation positions are not main-save truth.

## Acquisition and discoverability

Expose Atelier early with a prominent Home entry, without requiring eight discoveries. Retain the five working primary destinations initially; evaluate a sixth tab only after real-phone layout review. The editor needs visible preview, large category controls, clear selected/locked states and accessible Save/Cancel. The sketchbook is a separate library, linked from Grimoire without merging completion totals.

One optional pinned project is enough for the slice. Show its desired item, available/required materials and next action; give it priority because the player chose it. Existing prepared-offering/pantry hints remain useful secondary guidance. Pin/unpin never consumes anything and resumes from saved intent.

The earned cosmetic can use existing ingredient IDs and a small new recipe after an early familiar milestone. Do not add fabric/pigment scarcity or another currency before it changes a decision. Re-equipping/recoloring the unlocked item on multiple designs is free. New chapter rewards require distinct once-only IDs; never replay the five already-claimed sanctuary milestones to fund expansion.

## Sanctuary evolution

Keep existing decor ownership and seven slots. The first custom display is a linked reference at an explicitly selected guest anchor. If it replaces an authored guest's visible spot, the player chooses that and can restore the original; collection ownership and lore remain intact. Default migrated display remains the existing authored roster. Saving an edited design updates linked displays; duplication does not retarget them. Confirmed deletion clears references safely.

For later rooms, put new state behind a RoomDomain/display adapter. Preserve top-level placements as the sole canonical original-burrow map in the first migration. New room state may contain its own placements; never maintain a second writable burrow copy. This small compatibility boundary avoids a premature rewrite and can be consolidated deliberately after Christmas if worthwhile.

Proposed ownership rule: owned decor is reusable in each room, but one instance of a treasure per room. Preview/Cancel does not mutate placements; commit replaces a compatible slot without losing old ownership. New wallpaper/floor skins need separated artwork and explicit surface bounds. The current baked background remains a valid legacy room shell; it does not gain independent surfaces magically. Keep select/place and optional snap anchors; no free physics editor in the initial slice.

## Residents and interaction budgets

Prototype one original curious cat with idle → inspect eligible prop → settle behavior, a tap response and a fallback when its prop/anchor disappears. Use data-defined safe anchors, bounded moves and species poses; no NavMesh or unbounded autonomous simulation. Timers/tweens pause/cancel on background, room exit and reduced-motion changes. Do not simulate elapsed absence or serialize movement history.

Keep up to eight authored/custom guest positions and a small separate ambient-resident budget (one in the slice, proposed maximum two after profiling). These are render/display choices, not lost ownership. Textures are shared and hidden rooms do not keep live controllers. Per-resident visibility and sound preference should persist; short resident cues respect existing SFX mute and a shared burst limit. Add another volume bus only if playtesting shows it is needed.

The cockatiel follows v4 §7 and a separate approval gate: ordinary grey/yellow/orange/white markings, social crest/head-tilt/hop/chirp, neutral invitation, decline/hide/revisit, no predator-like chase or private story. Concept authorization does not enable gift content. Release inclusion defaults off and must be checked against explicit approval of the candidate art, movement and introduction. If approval is missing, do not load/invite the bird or show an unfinished promise in the gift.

## Completion boundary

The slice is complete only when two distinct independent designs can be created, edited, duplicated, canceled/deleted safely, restored after process death, furnished into the sanctuary and equipped with a genuinely earned reusable part—while the original collection/progress survives. One bounded companion behavior and real-device evidence are part of the connected slice, not implied by a static mockup. Human creative-session review precedes content scaling.
