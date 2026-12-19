# Moonburrow game design

December19 technical art preserves the established two Cinder placements,optional/empty Selene snapshot route,Nyx Cup/Ears/Lamp intent,and Morel shelter mapping supplied by Eren. No gameplay state,narrative flow or saved ID was implemented/renamed in this artwork pass. [Current handoff](art-review/production-2026-12-19/CLAUDE_HANDOFF.md).

Technical art state (December 17): [department report](TECHNICAL_ART_DEPARTMENT_STATUS.md). This audit changes no narrative, gameplay, rewards or saved IDs; paired Selene review portraits are composition studies, not approved mechanics.

**Phase II technical preparation, December15:** no gameplay design or saved choice IDs changed. Wisp/Selene/Cinder placement proofs and Nyx diagnostic constellation layouts are art demonstrations,not new implemented systems. Morel mature outcomes remain pending. [Report](art-review/familiar-phase-ii/REPORT.md) separates approved source art from runtime proposals.

Keeper source pilot now composes six original illustrated portrait studies with independent hair/face/colors/clothing/fantasy/backgrounds (KEEPER_PORTRAIT_PILOT.md). It does not yet save Keeper characters or implement the new editor/notes/framed room link. The normal animal/economy/save schema remain unchanged; QA-only art viewing grants/spends nothing. This distinction matters for both playability claims and the mass-production art review gate.

**Governing amendment:** primary Keeper Creation is an expressive illustrated humanoid bust/shoulder-up creator and independent original-character Sketchbook. Familiar Creation remains distinct and complementary; authored familiar collection stays intact. Give hair/face/fashion/fantasy/background experimentation generous free choices, no gender locks or character quality/rarity scoring. Earn additional permanent reusable cosmetics through existing creative progression without excessive merging. Framed sanctuary portraits connect the primary creator to the world. See ATELIER_CREATIVE_AMENDMENT.md/HUMANOID_ATELIER_PLAN.md; prior animal-only descriptions below record current reusable implementation, not the amended goal's completion. Full-body humanoids, extensive outfit systems/export/import and broad regions are deferred.

Connected source 0.2.0 now exposes the Atelier early from Home and Grimoire: independent names/characters, layered editing, Undo/Reset, Save/Cancel/dirty navigation, recovery, duplicate/delete confirmation, project pin/craft and linked display. Original familiars retain discovery/lore/rewards. Optional curious cat has idle/inspect/settle/tap behavior, visibility and sound preference; reduced motion keeps a static companion. This implementation still requires native and human creative acceptance before content scaling.

Atelier implementation checkpoint: two layered bases, solid/split coats, six colors, three eyes and five compatible part definitions now exist. New durable domain operations support independent designs, duplication, deletion/reference cleanup, reusable crafting unlock, pinning and resident preferences; editor and connected room gameplay remain upcoming. Crescent keepsake costs one Moonleaf and one Crystal Shard after one authored discovery, then equips freely across designs. Custom creations grant no familiar/milestone reward.

December 8, 2026. Current implementation: alpha 0.1.13, retaining the original systems. Expanded direction/sequence: reviewed and approved December 8; implement the connected Atelier slice after cross-agent infrastructure. See EXPANSION_RECONCILIATION.md and the full canonical PERSONAL_DESIGN_BIBLE_v4.md. Do not confuse a planned system with playable functionality.

## Vision and invariants

The Keeper restores a magical floating sanctuary and makes it their own. Rabbit familiars remain primary, with original character creation, expressive fashions, rooms and optional animal residents proposed as interconnected creative activities. The dark celestial sanctuary is the calm home base; natural, handmade, spooky, pastel, bright and theatrical themes provide choice. Personal gift, offline, original IP; no ads, payments, energy, punitive absence, daily obligations, randomized paid collection, accounts or compulsory networking.

Several meaningful hours and open-ended creativity are objectives, not measured current properties. Early free experimentation and clear player-chosen projects should create reasons to play. Do not inflate costs or repetition to simulate duration. Keep short interrupted sessions safe and longer creative sessions pleasant.

## Implemented original alpha

Forage → merge → store → craft offering → discover familiar → buy/arrange decor. Three selectable families produce tier-I ingredients on a persistent 5×6 board. Matching IDs merge through four tiers; empty-slot moves are allowed, mismatched occupied cells do not swap, terminal ingredients do not merge. Any tile can be stored intact or harvested for 1/2/4/8 Dust. Full boards can always be recovered without losing materials by storage. Board control remains tap-to-select/tap-to-merge, not drag-and-drop.

Pantry-only crafting is deterministic. Locked/invalid/insufficient recipes consume nothing; prepared offerings persist until used. Button, Morel, Hex, Wisp, Selene, Cinder, Velvet and Nyx are eight authored discoveries with stable IDs and one-time rewards. Nyx requires seven friends. Duplicate summons cannot pay again. Five sanctuary milestones at 0/1/3/5/8 discoveries award **0/10/25/50/350** Dust. Total discovery+milestone payout is 765; the initial 18-decor catalogue costs 750. No active restoration-purchase system or care meter exists.

Decor ownership is permanent. Seven compatible slots—wall, shelf, lighting, botanical, rug, cushion, floor—support replace/remove without destroying ownership; one treasure cannot occupy two slots in this one room. No wallpaper/floor skin system, extra room or free-placement editor exists yet.

The Grimoire has real unknown silhouettes/hints (remaining discovery counts, or an offering hint once the collection requirement is met), found identity/personality/affinity/rarity/favorites and saved NEW acknowledgements. Familiar taps give short original dialogue/sound/bounce; reduced motion bypasses motion. Intro/guide/contextual stages teach the first loop. Home/Forage guidance prefers prepared offerings or stocked recipes and focuses the relevant Craft action without consuming anything. An optional provisional letter is content configuration, not invented personal history.

Music, ambience and SFX have independent persisted levels; reduced motion and optional haptics persist. Existing v1 saves missing ambience load silent without rewrite; new games default it to 25%. Android Back closes overlays, returns Home or asks before exit. Card/action/familiar/toggle touch drags reach their scrollers with 12 logical pixels of tap slop; sliders retain their own handling. Save/load uses schema 1, validated temp/backup/rename and corrupt/future protections.

Actual Moto G testing has completed the eight-familiar/eight-recipe/five-milestone route, all 18 decoration purchases/placements, all eight found profiles, Back/Home/force-stop and same-signer debug updates. Animated full-room sampling and preserved files are in ORIGINAL_ALPHA_BASELINE.md. Human enjoyment/pacing, physical audio/haptics/cutout quality and final release approval remain open.

## Proposed player-directed loop

```mermaid
flowchart LR
    Goal[Choose or pin a creative project] --> Play[Forage / explore / merge]
    Play --> Craft[Craft a reusable part or treasure]
    Craft --> Create[Create / edit / equip freely]
    Create --> Home[Display / arrange / observe companions]
    Home --> Goal
    Play --> Fam[Existing authored familiar discovery]
    Fam --> Home
```

Projects are optional signposts. The player can preview a desired item, see owned/required resources, choose a route and resume later. Core creator access is early and not gated behind completing eight rabbits. Permanent parts/palettes are reusable; preview, recolor and equip/unequip do not consume materials. A first earned accessory connects the existing resource engine to creative expression without another currency.

## Proposed Keeper's Atelier

Authored familiars retain identities/lore/discovery. Custom creations have independent local instance IDs, names and appearance recipes; they do not increase authored collection totals or mint rewards. The first slice needs upright/lop silhouettes, six starter colors, solid/split patterns, several eyes, four starter accessories and one earned reusable part compatible with both bases.

Live preview is a draft; Save commits, Cancel preserves the last saved design, Duplicate makes an independent copy, and Delete requires confirmation and safe display-reference cleanup. At least two visibly different named creations must survive restart and edits without affecting each other. Bounded draft recovery/Undo and thumbnail caching support experimentation; bitmaps are not save truth. Layer/anchor/compatibility and transaction rules are in ATELIER_CONTRACTS.md.

A saved design can occupy a player-chosen guest display anchor and update after committed edits. Existing authored ownership stays intact; the player can restore the previous display. Keep legacy sprite and layered rendering side by side. Baked hats/bows in current PNGs are not detachable wardrobe parts; support authored overlays only where explicitly compatible.

## Proposed rooms, companions and discovery

Extend slots/layers gradually: preview/Cancel, reversible placement and later a modular studio with independent wall/floor skins. The proposed additional-room rule reuses owned decor per room, with one instance per treasure per room; review it explicitly. Existing burrow placements remain canonical and unchanged by migration. No precise pixel furniture chores or physics editor in the first slice.

One original curious-cat idle/inspect/settle/tap behavior proves a small shared resident controller. Residents are optional and separate from authored collection, with no feeding debt, decay, illness/death or absence simulation. Bounded anchors, pause/cancel, mute and hide/show are essential. More species are conditional; avoid cats/dogs chasing birds.

The optional cockatiel is a high-priority personal candidate with ordinary grey/yellow/orange/white markings and cheerful social behavior from v4 §7. Use a neutral optional perch/invitation with decline/hide/revisit. No real name or private backstory is assumed. **Individual developer approval of the actual candidate/introduction is required before enabling it in the gift.** Otherwise it stays absent/disabled without blocking the rest of the release.

Add a region only for a distinct useful acquisition/discovery activity; a recolored forage screen is insufficient. A Mosswild material/sketch route is a conditional pilot, with a non-punitive crafting alternative. Protect deterministic access and the original loop. New chapter rewards need distinct once-only IDs; existing claimed milestones are never replayed to fund new content.

## Scope and evaluation

The first connected slice and its human review come before content scaling. Recommended Christmas targets and cuts are in DEVELOPMENT_PLAN.md; detailed new-system checks are in EXPANSION_ACCEPTANCE.md. Post-Christmas candidates include art import/stencil tools, humanoids/other custom species, many regions, aquarium/festival systems and free placement. No P2 breadth can displace a usable Atelier, preserved saves or final gift QA.

Current art/audio approvals are provisional integration feedback. Provenance and the reported art-method preference need honest review before a larger modular asset batch. Measure human creative choices and voluntary interest; automation proves state/routes/rendering, not several hours of fun.
