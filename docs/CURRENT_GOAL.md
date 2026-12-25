---
development_branch: feat/keepers-atelier
status: active
roadmap_approved: 2026-12-08
creative_amendment: humanoid-primary-2026-12-08
---

# Current goal — primary humanoid Keeper Creation

## Now (December 24, late evening)

Eren accepted `63952ca` with no further application changes and concluded application development for 1.0.0. The five polish items are deferred in [POST_RELEASE_BACKLOG.md](POST_RELEASE_BACKLOG.md). Physical acceptance passed on the Moto G with Playtest 61, built from exactly `63952ca`. The production APK has static verification only, with no device install (no second phone, no emulator hypervisor); see RELEASE_1.0.0.md, "Android acceptance". Still open: Eren's Google Drive link, after which the studio session checks the checksum, packages the gift and runs the temporary preview. Production deployment and the merge into main wait for Eren's explicit approval.

## Now (December 24, evening): the painted Atelier goes live

Eren chose to ship the painted Atelier in the gift (DECISIONS.md, 2026-12-24). Branch `feat/painted-atelier-live` (from `release/1.0.0` @ `efd81fe`): Eren's six paintings (cherry-picked from 02b46c2) and the switch. Strict candidate check 11/11 READY. Next: the full suite, captures for Eren's acceptance, then the studio session brings it onto `release/1.0.0`, re-runs the suite and builds the signed APK; the gift is packaged from `gift/firebase-hosting` with the APK on Google Drive. efd81fe is the fallback.

## Now (December 24, afternoon): one release candidate, `release/1.0.0` at `8feaa3b`

The studio session holds the candidate on `release/1.0.0` (cut at `8feaa3b`: the dialogue pass and the three ending paintings on the approved `f52d552`). Playtest 60 is built from it and not installed. The convergence pass on `fix/rc-polish-2026-12-24` is in [RELEASE_CONVERGENCE_2026-12-24.md](RELEASE_CONVERGENCE_2026-12-24.md): a clean-checkout suite pass, a settings persistence test to cherry-pick, and the corrected gift step. Eren's decisions are listed there in section 4.

## Now (December 23): 1.0.0 narrative polish on `feat/wisp-morel-integration`

The release work lives on `feat/wisp-morel-integration`, not on `feat/keepers-atelier`. The approved 1.0.0 candidate is `f52d552` (RELEASE_1.0.0.md). Eren authorized the second dialogue pass, 107 lines, as a bounded exception to the freeze; it is applied and tested. What was done, the results and what is open: [tales/DIALOGUE_PASS_2.md](tales/DIALOGUE_PASS_2.md). The latest handoff section has the state and next commands.

- [x] All 107 test operations passed; all 107 replacements applied, string values only.
- [x] Continuity read; text expectations moved to the new words; `tests/test_dialogue_pass.py` added.
- [x] Five `tale_walk_test` layout checks: the two-line UI correction, approved by Eren as a bounded freeze exception, is `a26b29d`.
- [x] `run_checks.ps1` passed on the new candidate `a5ddbc5`; `preflight.py stamped` says yes.
- [ ] Eren's reading of the lines in the game and approval of `a5ddbc5`.
- [ ] Not authorized without Eren: signed build, phone, gift package, publication, merge into main.
- [ ] Illustrated endings (`art/narrative-endings-v1` @ `7a68d86`): deferred, not integrated.

The developer's [Atelier amendment](ATELIER_CREATIVE_AMENDMENT.md) supersedes earlier rabbit-first/deferred-humanoid decisions. Read it with [reconciliation](HUMANOID_ATELIER_PLAN.md), NEXT_DEVELOPMENT_GOAL.md, AGENTS.md and AGENT_HANDOFF.md. General engineering is authorized; the specific coordinated humanoid art direction must be reviewed before mass component production. Do not ask again for routine roadmap approval or silently substitute animal recoloring for this objective.

Resume **origin/feat/keepers-atelier**, never outdated main. Original baseline tag baseline/original-alpha-0.1.12 and known-good artifacts remain protected. Source e80cf46 implements the complementary animal creator; physical evidence commit 0fedc62 records QA18's safe engineering checkpoint. Neither is a humanoid creator. Main phone remains the complete original 0.1.13/schema1 save; isolated permanent-key QA18 is schema2 with two synthetic animal designs. Both apps were stopped at the checkpoint.

## Completed reusable work

- [x] Approved original expansion, cross-agent CLAUDE/handoff/goal documents and exclusive writer/device lease.
- [x] Central replaceable animal layers, independent materials, stable instances and durable candidate commits.
- [x] Host-tested library/edit/duplicate/delete, Undo/Cancel/recovery, acquisition/project/display and optional cat source.
- [x] Actual QA18 APK-retained draft, locked preview, v1-to-v2 commit/exact original backup, independent animal duplication/edit, linked display and whole-state force-stop restore; complete main bytes untouched.
- [x] Safely checkpoint active phone work before the new primary direction.

Animal native acquisition/reuse, delete/cancel/Undo breadth, resident quality and matched performance remain partial, as recorded in ANDROID_QA.md. Preserve functioning code and those limitations; do not spend the next cycle expanding the animal catalogue ahead of the portrait pilot.

## Application Integration and Familiar Experience (Dec 15; delivery Dec 25, freeze Dec 20)

The developer's milestone, in order A–E. Detail: AGENT_HANDOFF.md (latest section) and docs/art_integration/README.md.

- [x] **A.** Reconciled `feat/keepers-atelier`, `art/cohesion-preparation@b55636e`, `art/button-table-technical`, `art/keeper-pilot-v3@47359be` and the central art repository (`b4ef710`).
- [x] **B.** Button, Hex and Velvet prepared art integrated (70 files, each traced; provisional). All 27 tables, all 72 masks and all 6 phenomena are drawn painted, with fallbacks. Hex's registration is as Codex proposed (1280×960, not stretched).
- [x] **B.** Dec 17, from Codex's Phase II (developer's choice): HEX-03 paw fur, the HEX-17 text-safe notebook page (the notebook fits its writing to it), the softened HEX-14A ribbon, and Button's three poses. Velvet keeps its masks; ornaments raised onto the bridge. 75 files.
- [ ] **B.** Atelier: the developer painted the six missing pieces (Dec 21); they are cut into the painted Atelier, in the playtest only. The live catalogue is unchanged.
- [x] **C.** Morel's groundwork: `redesign` (current arrangement apart from the memory; preview, confirm, cancel), tested. Plan: docs/tales/MOREL_ARCHITECTURE.md.
- [x] **C.** Dec 19: Morel's garden works from beginning to end on stand-in words, outside the game (`feat/wisp-morel-integration`, not merged).
- [x] **C.** Dec 19: Morel's tale, from the authorized MB-0002 package, in content and tested on the desktop (same branch).
- [x] **C.** Dec 19: Morel walked through on the Moto G in Playtest 53 (ANDROID_QA.md); one layout fault, fixed after it.
- [x] **C.** Dec 20: Button, Hex, Velvet and Morel played through with touches on the desktop; double taps, hidden ways on and unseen save warnings fixed; engineering contracts for the last four tales. Suite passed on `cfe4b4f`. Playtest 54 installed and walked on the Moto G (ANDROID_QA.md).
- [ ] **C.** Codex's technical art check, and the developer's reading.
- [x] **E.** Dec 19: Wisp's Moonwater scene shown whole, as a technical draft (same branch).
- [ ] **E.** Wisp's tale: waits for the approved narrative.
- [ ] **D.** Playtest 50 (Phase II art, `1f9545c`) installed on the Moto G and walked through on Dec 17 (ANDROID_QA.md): the new art passes; Hex's experiment screen lacked a pose (fixed, needs Playtest 51); Velvet's ivory is for Codex; the developer then chose the newer paintings everywhere for Button, Hex and Velvet (done the same day; Playtest 51 installed and checked on Home, the journal, the Grimoire and Hex's experiment screen); then all eight, the other five from Phase II (Playtest 52 installed and checked on Home, the Grimoire and a profile). Rapid input, cancel, audio, the Atelier and the log are still to check. Then polish.
- [x] **E.** Feasibility notes: docs/tales/FAMILIAR_FEASIBILITY.md. Nothing implemented.
- [ ] **People:** nobody has played any of this. Nothing here is final or human-accepted.

## The painted Atelier, for trying (Dec 11)

PAINTED_ATELIER_PLAYTEST.md has the inventory, the results, what is missing and what must happen before the live switch. **The live game still uses Pilot v1.**

- [x] All 74 approved pieces, rebuilt from B3j and usable in the editor, in the playtest app only. Six old drawings stand in for the unfinished paintings.
- [x] Acceptance: ten of eleven criteria. C11 (no old drawings) fails, so the verdict is NOT READY for live.
- [x] Playtests 46 and 47 walked through on the Moto G; the sketchbook's memory corrected.
- [x] After the developer's look: Gathered coils and Curtain locks placed to fit every head and hairstyle; five brows drawn from the painted three. **Playtest 48** has them and is installed; checked on the phone.
- [x] **The developer** painted the six (Dec 21) and asked for them to be cut in: done by `tools/cut_developer_keeper_art.gd`, without repainting (`assets/keepers/pilot-v3/developer-b4/`). No old drawings remain, so C11 passes. C10 is checked with the live catalogue exported beside the candidate (`--also-ships`, playtest only), an addition, not a relaxation. Drawn on all four heads by the review renderer; **not yet in a build or on the phone**: the next playtest build needs the developer's yes. New brow shapes were not sent.
- [ ] **The developer:** which Morel the game uses (MOREL-01, its current painting, or the master), still unanswered.
- [ ] **Codex:** the corrections listed there, and the consolidated package.
- [ ] **The developer:** look at it on the phone; approve the art or say what must change.

## Velvet: An Occasion of Our Own (Dec 13)

The developer sent Velvet's tale as a **narrative production candidate** on December 13. The source is docs/tales/VELVET_AN_OCCASION_OF_OUR_OWN.md, word for word; what was built and why, VELVET_IMPLEMENTATION_NOTES.md beside it.

- [x] All four acts, as written: the invitation, the maskmaking (3 shapes × 6 fabric colours × 4 ornaments, a live preview, Velvet remarking now and then), the mirror, the masquerade, and the mask kept in Memories. Placeholder art.
- [x] Velvet's later lines: memories of the evening, greetings, quieter observations, and noticing a Keeper's new look. "She" everywhere.
- [x] *The Forgotten Masquerade* kept as an earlier edition for saves that hold it.
- [x] Every mask, answer, interruption and older save checked by machine (`tests/velvet_occasion_test.gd`).
- [x] Specification for the art: docs/tales/VELVET_ART_SPEC.md.
- [ ] **Phone:** in no build yet. The next playtest build needs the developer's yes.
- [ ] **The developer:** the words that are Claude's, and the decisions in the implementation notes ("For the developer"); final approval.
- [x] **Art (Dec 15):** prepared VELVET-01 to 07C integrated, provisional (docs/art_integration). Ivory needs a correction from Codex.
- [ ] **People:** nobody has played it.

## Hex: A Most Remarkable Accident (Dec 11)

The developer approved Hex's character, story and central interaction for production on December 11. The authority is docs/tales/HEX_A_MOST_REMARKABLE_ACCIDENT.md; what was built and why, HEX_IMPLEMENTATION_NOTES.md beside it.

- [x] All five acts, the stone-centred workbench, six phenomena asked three ways, naming, the notebook, the afterwords and free visits afterwards. Temporary art.
- [x] Every combination, interruption, name and older save checked by machine (`tests/hex_stone_test.gd`).
- [x] The artist's specification and integration checklist: docs/tales/HEX_ART_SPEC.md.
- [x] **Art (Dec 15):** prepared bench, stone, specimens, phenomena and two poses integrated, provisional. HEX-03 and HEX-17 (the notebook page) are still blocked.
- [ ] **Phone:** in Playtests 46 and 47, but not opened there yet. Look at how the moving pictures perform and how the sounds carry.
- [ ] **People:** nobody has played it.

## Creative play beyond completion, and a pipeline for the tales (Dec 10)

Done after Playtest 41; CREATIVE_LONGEVITY_REPORT.md has what changed, what is approved and what is not, and the decisions in order.

- [x] Sketchbook pages and 28 ideas; up to six looks for a Keeper; 24 outfits; 12 kept rooms with their portrait; finished tales told again; sitting with a friend.
- [x] Tale preview and lint; a character reference for all eight friends; the layered artwork check, with Button's table as its first kit.
- [x] Six prototypes in `prototypes/`, outside the game and every build. None is a story and none is approved.
- [x] Long creative evenings played by machine; four small faults fixed.
- [x] **Phone:** Playtests 42 to 45 walked through on the Moto G; the faults found are fixed and confirmed.
- [x] **Phone, a new game** up to the first friend, on 44.
- [ ] **People:** nobody has played it.
- [ ] Next from outside: Codex's painted package (about Dec 14), the developer's decisions, the phone. Content freeze Dec 20.

## Parallel art workstream (Dec 8)

The developer approved painted modular raster art on master templates, produced by Codex image generation. Codex works in `C:\Users\Aaron\CoderViber2\Moonburrow-Art` on `art/keeper-pilot-v3` per CODEX_PILOT_V3_BRIEF.md and KEEPER_V3_ART_PIPELINE.md. v1 stays the functional live art and v2 is the historical fallback. Claude continues game development here; the only dependency on the art workstream is the final visual switch, after approval.

**December 9 audit:** ATELIER_INTEGRATION_AUDIT.md records what is and is not integrated, the proposed package and the milestones. The developer approved all eight recommendations. The editor is ready for painted art; Codex's production package is next (CODEX_ATELIER_PACKAGE_BRIEF.md), then the playtest app only.

## Creative sanctuary goal (Dec 8 onward)

The developer's /goal is to turn the systems into a connected, replayable creative sanctuary. See GAMEPLAY_ASSESSMENT.md for the measured baseline and milestones.

- [x] **M1: Wanderings.** Five authored places with 25 one-time finds: ingredients, ten earnable Keeper colours, familiar notes, new paths. Familiars visit. The Wander tab opens the map; schema v4.
- [x] **M2: Companionship.** Each familiar has a favourite (collection, category or one piece), contextual lines in a speech bubble, a heart while something they love is placed, a note revealed by visiting them when content, and a favourite place. Keepers can choose a companion familiar from the Sketchbook; it sits by their portrait and mentions them.
- [x] **M3: Moon Journal.** Ten optional projects, opening as friends arrive. Each has three or four flexible ideas, read live from the sanctuary, Keepers, finds and friends, and is ready when any two are true. Finishing is the player's choice and gives a permanent Keeper colour. Home shows how many are ready.
- [x] **M4: Sanctuary expression.** Ten nooks (three new, on the curtain and window sill), five of them taking several kinds of treasure. "Arrange your room" on Decor previews any treasure in any nook before it changes anything, moves treasures between nooks and offers Undo. Eight atmospheres: three free, five from Moon Journal projects.
- [x] **M5: Wardrobe and collections.**
  - A Looks tab in the Keeper editor: an outfit rail (save the outfit, wear it on any Keeper, up to 12) and 16 authored looks in 8 collections (Velvet Reverie, Mosswild Grove, Astral Reverie, Hollowveil, Dreamtide Carnival, Neon Menagerie, Patchwork Atelier, Hearth). Four looks are free; twelve come from finds, friends, journal projects and the crafted keepsake.
  - A Collections page groups looks, colours, treasures and lights, with plain how-to text for everything not yet found.
  - No Keeper piece was re-locked and no new portrait art was made.
- [x] **M6: Merge quality of life and first session.**
  - The board gains Tidy, Pair up (each pair merges once, with no chains), ✦ wish markers and gold merge-partner edges.
  - Recipe cards give gathering routes and a "Gather on the board" shortcut.
  - Minute one offers an optional choice of the first Keeper's look; her portrait hangs at home.
  - The journey bot records progression moments, and GAMEPLAY_ASSESSMENT.md now has the progression targets and usability review.
- [x] **Phone validation of M1–M6** (QA23/QA24 on the Moto G; ANDROID_QA.md).
  - 20/20 real-tap checks, plus a project finished and Gather.
  - Real v3→v4 migration with an exact `.v3-original`.
  - Four layout and guidance findings, all fixed and re-verified on the device.
- [x] **Depth, progression and player experience** (second /goal, Dec 8). Commits 3d0ce9a, 16431bf, 558ce18, 7785c90 and the playtest checkpoint.
  - Audit: PLAYER_JOURNEY_AUDIT.md (journey, economy, priority problems and what changed).
  - First session ends at Home; the field guide moved to Settings. Home has an "Ideas for now" card (one suggestion per kind, each a tap to the place). You can follow one collection.
  - Familiars notice lights and their explored favourite place, and each shares one treat story (eight new notes). This gives the board and cauldron a purpose after the last friend. No decay, no obligation.
  - Each place ends with a finale glimmer; the five are the island's story (30 finds). Map cards say which collections a place feeds; find vignettes show the place and colour swatches.
  - Looks still to find can be previewed on your own Keeper and followed from there; project rewards show the colour on your Keeper.
  - Painted-art integration prep without integrating art: KEEPER_ART_INTEGRATION.md, stricter replacement check, swap rehearsal test, rejected v2 pilot excluded from exports.
  - Isolated **playtest app** (`org.moonburrow.sanctuary.playtest`) with Fresh and Established sanctuaries, installed on the Moto G; see PLAYTEST_GUIDE.md.
- [x] **Living magical world, creative depth and release foundation** (third /goal, Dec 8). Commits 2c8b0d4, 8c62274, 16318c5 and the docs checkpoint.
  - Identity: WORLD_GUIDE.md (the island, the Keeper, the familiars' voices, writing rules) and COLLECTIONS.md (eight collection identities and future art briefs). The island's story now closes once all five pages are found.
  - Living sanctuary: a welcome home once per session that notices accomplishments. Up to three unprompted lines while you linger. Each familiar reacts to particular treasures, finds and friends (66 new lines). No needs, decay, timers or obligations.
  - Exploration: five clue-led secrets, one per place, that point across places or to a light at home. Three new colours. "Colours remembered here" on each place.
  - Aspirations: six longer dreams in the journal (any two of several ideas, never one exact look). Six colours, one per thinner collection.
  - Expression: Compare the lights; whose favourite a treasure is; who it delighted; treasures out and put away.
  - Interface: reward and story moments centred as one piece; compact buttons at 56 px. interface_polish_test sweeps every screen for touch targets, contrast and centring.
  - Progression: route_probe.gd and PLAYER_JOURNEY_AUDIT section 5; proposals separated into PROGRESSION_PROPOSALS.md.
  - Phone: playtest 20, real taps across every new feature (ANDROID_QA.md). One defect found and fixed ("Next" pointed at the farthest colour). Performance measured; no caching warranted.
  - Art readiness: a stricter replacement check (colour channels, hair patterns), visible-but-safe compositor fallbacks, and an Art swap rehearsal screen in the playtest app.
  - Release: RELEASE_PREPARATION.md, including the open blockers (portable key backup, the debug-signed main install).
- [x] **Pre-art stabilisation** (fourth /goal, Dec 8–9; 37f5961). Phone-verified the story ending and the light secret on playtest 21. Two-tap reset for playtest profiles. 31 edge cases. ART_INVENTORY.md. Validator hardening. B3f contract review.
- [x] **Creative Atelier refinement, art integration readiness and release hardening** (fifth /goal, Dec 9). Commits 85a3942, debe213, 64eb52e, 797cfa1, 6c33a52 and the checkpoint docs.
  - M1: ART_COORDINATION.md covers the agreed interfaces, open decisions and ownership. The pipeline draw order is reconciled; the ingest launcher was already fixed.
  - M2: optional per-hairstyle `dye_masks`, drawn by the shader and the review renderer from one selection rule. Validated in game and by the pack check (including import settings). **Verified on the phone's GPU:** a mid-gray weight gives an exact 50/50 mix. No saved fields changed.
  - M3: KEEPER_CREATOR_AUDIT.md, a phone walkthrough. Fixed:
    - the broken outfit rail (Remove was squeezed; rows now show a picture);
    - larger first-look portraits;
    - clearer leave-dialog wording;
    - recovery that shows the sketch;
    - British spellings.
  - M4: LARGE_CATALOG_READINESS.md. Scale is linear with no leaks; ×10 on the phone costs one or two more frames per tap. No optimisation needed.
  - M5: WARDROBE_REWARDS.md, an assessment plus proposals P1–P5 needing approval.
  - M6: phone coverage of the first-session Keeper choice, the creator, the wardrobe, Back, Home/resume, a kill mid-edit with recovery, and a long session (ANDROID_QA.md, Dec 9).
  - M7: `tools/keeper_candidate_check.gd` with ten objective criteria and the swap procedure (KEEPER_ART_INTEGRATION.md §8). B3f is **NOT READY** (12 missing IDs; the live default and 10 looks depend on them).
  - M8: ART_CONTRIBUTOR_GUIDE.md, ANDROID_BENCHMARK.md, SAVE_PORTABILITY.md, and RELEASE_PREPARATION §6 (tested content-reproducibility) and §9 (candidate and regression procedures).
- [x] **Tales of Moonburrow** (sixth /goal, Dec 9). Commits e11d0c1, f33b901, 0667041 and the checkpoint docs.
  - M1/M2: Familiar Tales: the framework, three tales (Button, Hex, Velvet), save v5. TALE_AUTHORING.md.
  - M3: TALE_BRIEFS.md (Morel, Wisp, Selene, Cinder, Nyx).
  - M4: makeup, built and validated with stand-ins; no live styles yet (ART_COORDINATION.md).
  - M5: P1 outfit renaming, P2 five familiar looks, and the reward-to-source map (WARDROBE_REWARDS.md).
  - M9: six player paths (PLAYER_JOURNEY_AUDIT.md section 6).
  - M10: playtest 24 on the phone (ANDROID_QA.md).
  - Still open in this goal:
    - M6 (identity profile, gallery, export) if time allows;
    - M7: the developer's paintings: 3 places and 8 of 10 find icons arrived Dec 9 and are integrated (provisional); `water_otherside` and `star_second_stone` remain;
    - M8: re-run the candidate check when Codex publishes;
    - more tales (Morel next).
- [x] **Familiar Tales: expressive interactions and narrative presentation** (seventh /goal, Dec 9). Commits f0a319c, 5f7ac8f, 33c8169 and the checkpoint docs.
  - Framework: conversations, conditional lines and callbacks, arrangement scenes, memories, afterwords, pictures. TALE_AUTHORING.md has the real schema and a full Button example.
  - Button's "A Place at the Table" is the reference tale, with **provisional** text and placeholder table art.
  - Hex and Velvet: proposals only (TALE_REVIEW_HEX_VELVET.md).
  - Validated headless (tale_expression_test 128, full suite) and walked on the phone by automated taps (playtest 25–27, ANDROID_QA.md). **No human evidence yet.**
  - M7, Keeper identity and gallery (b47c302, cb41492, 1ff6cf3): optional title and pronouns, a full-screen viewer and gallery. Export not built (optional). keeper_gallery_test 40; walked on the phone (playtest 28–31). **No human evidence yet.**
  - Art: the developer's inbox delivery is integrated as provisional (e3d4d72): Mosswild, Moonwater and Starfall paintings, five finale and three secret icons. Placement re-checked, phone-verified on playtest 31. Not approved.
  - Still open: the developer's narrative and art for Button; a decision on the Hex and Velvet proposals; art approval, and the two missing secret icons. (The keyboard covering Atelier fields is fixed in cbf5012, playtest 32.)
- [ ] **Adventure content readiness and creative integration** (eighth /goal, Dec 9). Commits 0eebdc0, 93689d1, cc979cd, daa573e, 3fcad1e.
  - [x] A tale can bring a Keeper: `keeper` stage, remembered as they were, in the ending and memory (TALE_KEEPER_MEMORY.md).
  - [x] Hex's practice cauldron: every combination works, nothing scored or saved.
  - [x] Button's **approved** narrative, five acts, with older records still loading (docs/tales/BUTTON_IMPLEMENTATION_NOTES.md). Table art is still placeholder; BUTTON_ART_SPEC.md answers the art workspace.
  - [x] Readiness of Morel, Wisp, Selene, Cinder and Nyx; Morel's `grown` condition (docs/tales/ADVENTURE_READINESS.md). Narratives not written.
  - [x] Codex's B3h candidate checked read only; not integrated (ART_COORDINATION.md).
  - [ ] Keeper portrait export: built and host-tested; **kept only if the phone check passes**.
  - [ ] Phone verification and the presentation review at real size (playtest 33, then 35; layouts already measured on the host; the phone was unreachable; steps in AGENT_HANDOFF.md).
- [ ] **Primary visual target: Samsung Galaxy S26 Ultra** (confirmed Dec 9; the Moto G stays the compatibility and performance target). Reviewed on the host; the six adjustments were approved and made (`07d0091`): S26_ULTRA_REVIEW.md. Checked on the Moto G (ANDROID_QA.md, Playtest 38); not yet seen on an S26 Ultra.
- [ ] **Button's table art** (ChatGPT makes it): questionnaire answered in docs/tales/BUTTON_ART_ANSWERS.md; waiting for a flattened composition for the developer to approve, then layers.
- [x] **Comprehensive gameplay polish, living community and release readiness** (ninth /goal, Dec 10; commits up to `991022c`). Report: GAMEPLAY_POLISH_REPORT.md.
  - Player experience, friends who live together, arrangements, the Atelier over a long evening, Memories, the tale framework, sound and touch, progression, saves, speed, build preflight, gift delivery.
  - Full suite passed; Playtest 41 built.
  - [ ] Phone: install, walk and measure Playtest 41 (AGENT_HANDOFF.md). The phone was off the network.
- [ ] **Next:**
  - a human playtest with playtest 41, once the phone checks pass (PLAYTEST_GUIDE.md; until then, 39);
  - the portable signing backup (developer);
  - Codex paints the 12 missing IDs, or the developer approves per-ID retirement with a migration (ART_COORDINATION.md);
  - approval of painted makeup styles, and whether any are earned (free by default);
  - then polish, within the Dec 20 freeze.

Freeze is Dec 20. Reduce scope rather than destabilize.

## Active ordered objectives

Checkpoint Dec 8: branch feat/keepers-atelier at 70a60bb+docs. QA22 passes the full 27-check real-tap Keeper Sketchbook run on the Moto G (ANDROID_QA.md); actual device v2→v3 migration verified in run 1. Remaining: art-review answers, developer creative/enjoyment session, expansion of approved art, freeze Dec 20.

- [x] Reconcile amendment throughout shared instructions, contracts, architecture, saves, assets, roadmap and acceptance.
- [x] Establish a distinct original shoulder-up Keeper portrait base/compositor with data-defined layers/overrides, profile-specific anatomy and actual measured art anchors (portrait192 headless/196 native; pilot review still pending).
- [x] Produce a small coordinated pilot: meaningful hair silhouettes/front/rear/fringe choices, primary/secondary masks, independent eyes/expressions/skin, several outfits/accessories/fantasy options/backgrounds. Preserve editable source/provenance; no private art/photo copying.
- [ ] Present assembled contact sheet, layer/alignment and literal phone previews; obtain coordinated art-direction review before mass production. Keep this gate pending until actual feedback. (Reviewed Dec 8: **revise pilot first** — painted finish, more expressive faces, textured hair; priorities long/flowing hair and updos, Velvet, Carnival and the drafted four. See KEEPER_PORTRAIT_PILOT.md. Gate stays open until the revised pilot v2 is reviewed. v2 reviewed Dec 8: not approved (too rigid, mechanical and childish); kept as a fallback. Pilot v3 benchmark with four distinct characters on a hybrid raster pipeline is briefed in KEEPER_ART_PRODUCTION.md; awaiting the developer's choice of production route (Codex image generation and/or an illustrator). Live game still v1.)
- [x] Extend shared record/draft/ownership infrastructure incrementally; keep animal and Keeper appearance contracts distinct. Implement explicit v1/v2 migration and exact source backups before VERSION changes. (Schema v3, 2b65169; host-tested on genuine v1 and actual native v2 fixtures.)
- [x] Deliver primary Keeper editor/Sketchbook with independent A/B characters, optional notes, live preview, Undo/Cancel/recovery, edit/duplicate/confirmed delete and generated portrait previews. (Host + native desktop; phone pending.)
- [x] Connect one permanently earned reusable cosmetic and an appropriate framed sanctuary portrait display, preserving authored discoveries, decor and animal guest references. (Crescent keepsake via pantry craft; candlelit frame; host-tested.)
- [ ] (Signing located in the Codex MSIX cache and verified; use -SigningDirectory, see AGENT_HANDOFF.md.) Prove actual Moto G touch/keyboard/scroll/Back, layer/color isolation, repeated edits/thumbnails, lifecycle/process death, v1/v2 updates and measured memory/frame behavior; preserve offline operation.
- [ ] Provide a stable playable review build and human creative session, then expand coordinated content when it adds value safely.

## Scope and release gates

The portrait creator is the primary creative system. Familiar Creation remains complementary; the authored rabbit collection remains intact. Generous free personal expression comes first; no gender locks, scoring/rarity of creations, per-equip cost or resource grind. Christmas content quantities are flexible starting targets, not ceilings or acceptance substitutes.

Prioritize a smaller coherent, enjoyable portrait creator over broad inconsistent parts. Defer full-body humanoids/physics, extensive outfits/personality/companion assignment, export/import/freehand tools, many regions/rooms/species and mass collections. Preserve Dec20 freeze, Dec21–23 human/regression, Dec24 preparation and Dec25 gift. Human enjoyment/art/audio/haptics/readability, portable signing recovery and actual shipping-package acceptance remain open.

Cockatiel stays absent/disabled until individual approval of actual artwork, animation and introduction. All general creative approvals remain provisional integration approvals. No main merge, destructive Git/device action or shared-history rewrite is authorized.

Maintain incremental validated commits/pushes and current handoff. Hold the exclusive lease while writing/using ADB; at a real handoff stop owned work, checkpoint/push, release and confirm held=false. The broader gift goal remains active beyond this milestone.
