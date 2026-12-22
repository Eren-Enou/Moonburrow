# Known issues, limits and open gates

- **Playtest 56 (December 21) is installed:** Home's bubbles seen clear of faces on the phone. Earlier: **Playtest 55 (December 20, evening) had that day's changes.** Seen there by automated taps: the arrow, a tale from a friend's page, friends' sizes, Moonwater's glimmers. Not heard: the sounds of a friend arriving and of Morel's garden growing.
- **Starting again keeps an unsaved Atelier sketch.** Deliberate: it is offered, not applied, and can be discarded.

- **From December 20, not yet on a phone:** the note that a save failed, and the double tap on the very first page. The rest passed in Playtest 54. The double-tap guard's times (350 and 200 ms) are judged, not measured on a finger.
- **Home's bubbles:** a friend in the front row whose bubble had to go high gets a short point, not one reaching them.
- **The first growth page turn pauses once:** 452 ms in Playtest 54, 246 ms in 55. The second turn is smooth (22 ms), so it is a first-time cost. Not the game's own work: on the desktop the turn costs the same each time (about 30 ms, December 21), and the chimes are made ahead at start. What is left is the phone's: a first texture upload, a shader compiled by the GL Compatibility renderer, or the save written to storage. It needs a trace on the phone.
- **Wisp's tale is in Playtest 57 and waits for Eren's phone check.** The tall Moonwater painting with its prompt is what to watch. In 57, Wisp mentions Hex even before Hex arrives; from the next build Wisp says Eren's approved alternatives instead (December 22).
- **Fixed December 22: five project endings spoke of a friend who might not be home** ("Mostly by Selene, but still." could be read with two friends, before Selene can come). While that friend is away, the ending now says the same words without them, or nothing for the two that are wholly about them (A Celestial Sanctuary, A Wardrobe to Dream In); once they are home the whole ending shows. No new words. `tests/journal_test.gd` checks every project.
- **Moonwater's door clue names Wisp** ("Wisp would know how to go through it."), and Moonwater opens with three friends, so the clue can appear before Wisp comes home. Kept: it points to Wisp's Grimoire note. Eren's call.
- **Tale notes carry their titles in the text** (Eren, December 22): "A second ring · …", "Something Worth Keeping · …", "Out of Earshot · …", "An Open Gallery · …". Button's, Hex's, Velvet's and Morel's handoffs give their notes no title, so theirs are unchanged.
- **Nyx's Starfall (a workshop prototype) has unselected stars about as bright as the sky's own.** Codex and Claude agree to keep Eren's approved B with the instruction and the "Wake the next stars" button, and to watch a first-time player find the stars on the phone before asking for any cue (MSG-0083).
- **Hex's practice cauldron is flat placeholder art,** reachable only from saves that finished *An Unfinished Spell* (Playtests 24–45). New players never see it. Optional polish (MSG-0082, MSG-0086).
- **The gameplay polish of December 10 has not been on a phone.** The phone was off the network. Playtest 39 is still what is installed there. Speed, memory, sound on its speaker, vibration strength, the keyboard, and returning after Android closes the game are all to be checked (AGENT_HANDOFF.md, "On the phone, when it is back").
- **Small pictures are now held between pages, about 30 MB at most.** They make pages open sooner on the desktop. Whether the Moto G has the memory to spare is to be measured; `MoonUI.KEPT_SIZE` in `scripts/ui/ui_kit.gd` is the one place to change it.
- **Compact buttons are about 43 dp tall on the Moto G and 40 dp on the S26 Ultra**, under Android's advised 48. Main buttons are above it. Left as they are: taller ones push choices off the screen. Watch for missed taps in a playtest.
- **Every placement waits for the save**, about 20 ms on the desktop with 64 Keepers. Deliberate: it is written, read back, checked and copied before the game goes on.
- **Moon Dust has no use once every treasure is kept** (PROGRESSION_PROPOSALS.md, P5; a decision).

- **Playtest 33 and 35 have not been walked on the phone** (Dec 9; it left the network after 33 installed). Button's approved tale, the Keeper stage, Hex's cauldron and the portrait export rest on headless tests only. Steps: AGENT_HANDOFF.md.
- **"Save as a picture" is unproven on Android.** Drawing and writing are tested separately on the host; the phone decides whether it stays. It is expected to need Android 11 or later; an older phone is told kindly that it could not save.
- **On a short screen (16:9), choosing in a scene returns to the picture at the top**, so the last row needs a small scroll each time (Button's table, about 100 logical px). On the Moto G everything fits once the first choice is made. Left as is: the picture is what changed. Watch for it in a playtest.
- **Button's table art is placeholder.** The teapot crowds the centrepiece, and the celestial set is hard to see on midnight blue (docs/art-review/button-table-27-placeholder.png). BUTTON_ART_SPEC.md asks the painted set to avoid both.

- **Fixed in playtest 32: the on-screen keyboard covered the Atelier's text fields.** The focused field in any scrolling page or dialog is now raised above the keyboard. Verified on the phone for Title and Notes; dialog fields (outfit rename) use the same code but were not checked on the phone.
- **Keeper identity is free text, only for the player.** No pronoun list, no use in other text, no length beyond 40/24 characters. The saved picture's file name uses the Keeper's name (plain letters and digits only).
- **The Wanderings paintings (Dec 9) are integrated, not approved.** Mosswild, Moonwater, Starfall and eight find icons came from the developer's art inbox with no recorded prompts (ASSET_MANIFEST.md). `water_otherside` and `star_second_stone` still use stand-in icons. The pond icon shows one reflection where the text speaks of two.
- **Fixed Dec 10: a playtest could be built from content whose new art was not in Git** (playtest 30, a blank screen). `tools/preflight.py` now stops such a build (ANDROID_BUILD.md).
- **Familiar Tales (Dec 9) are verified headless, and Button's rebuilt tale was played end to end on the phone by automated taps** (playtest 25–27: conversation, interruption, arrangement and its restoration, ending, memory, afterwords; ANDROID_QA.md). No human has judged the writing, pacing or enjoyment.
- **Superseded Dec 9 for the text (the approved narrative is in). Button's earlier text and the table art were provisional placeholders** written and drawn by Claude (`"status": "provisional…"` in content/tales.json; assets/tales/placeholder/README.md). The developer's narrative and approved art replace them. On the midnight cloth, the placeholder moon pot is hard to see.
- **Hex's and Velvet's narratives are unchanged**, apart from Hex's practice cauldron and Velvet's guest stage (a technical reference whose words need review). The narrative proposals are in TALE_REVIEW_HEX_VELVET.md, awaiting the developer.
- **Tale framework limits** (TALE_AUTHORING.md, "Current limitations"): one test per line; answers change lines, not the order of parts; scenes are fixed categories of full-frame layers, with no free placement. In the journey bot, Velvet's tale takes 292 taps from beginning to end, mostly waiting on the bot's own unrelated progress.
- **Every familiar has a tale** (Button, Hex, Velvet, Morel, Wisp, and Cinder, Nyx and Selene since December 22). The last three wait for Codex's visual check and Eren's phone check. Nyx's waits for all five story pages; while Nyx is home and pages are missing, the Journal shows the tale with the approved line "Find all five island story pages." The release checklist (RELEASE_CHECKLIST.md) lists what each needs.
- **Makeup has no live styles.** The system, save field (v5) and editor are built and validated with synthetic stand-ins. Players see nothing until painted makeup is approved and added to the catalogue (ART_COORDINATION.md).
- **Neon Menagerie is still the only collection without an early look** (route_probe).
- **Older builds cannot open a v5 save.** Playtest 23 and earlier refuse it, rather than misreading it. That is intended; the original main app is never given a v5 save.

- **Painted art is not integrable yet (Dec 9).** The B3f candidate is NOT READY under `tools/keeper_candidate_check.gd`. It lacks 12 shipped IDs, including `fringe_wisps`, which the live default and so every existing Keeper wears. Ten of the 16 wardrobe looks depend on them. Its 48 mask `.import` files also need `detect_3d/compress_to=0`. See ART_COORDINATION.md. No art was substituted or integrated.
- **Phone timings are single samples by automated taps** (`tapprobe`, LARGE_CATALOG_READINESS.md). They show the order of size (one or two frames per tap), not a distribution. No human has judged responsiveness.
- **Every editor choice rebuilds the whole page.** This is fine to at least 10× today's catalogue on the Moto G; past about 400 pieces, update in place instead (LARGE_CATALOG_READINESS.md).

- **Living World changes (Dec 8) are verified headless, by the journey bot (623 taps: every find, secret, note and all 16 projects) and on the phone** (playtest 20 and 21, ANDROID_QA.md). Treat sharing, look previews, ideas tap-throughs, follow and unfollow are now device-verified. The full five-page story with its ending and the frog-choir light secret were tapped on playtest 21 (Dec 8–9). No human has played any of it.
- **The welcome and ambient lines can briefly cover back-row familiars** (the bubble sits above the speaker for about 6.6 s). Kept because it is short and never blocks input; revisit if a playtester finds it intrusive.
- **A secret's clue shows before its prerequisite find.** In the ruins, for example, the candle clue appears before the candle stubs are found. That is intended as a nudge; whether it reads well is for a playtest.
- **Secret icons reuse other paintings** (ART_REQUESTS.md, Island secrets).
- **The island-story finds use decoration icons** until the five paintings in ART_REQUESTS.md exist.
- **Treat stories are one-time.** Sharing again is a pleasant moment with no new content. That is deliberate (no grind), but it means gathering has no new reward after the eight stories.
- **The established playtest sanctuary is synthetic** (the complete v1 fixture). It has no Keepers and may differ from the recipient's real decorations and settings.
- **Thumbnail caching is not built.** Nothing measured shows that composing Keepers is slow; revisit only if the Sketchbook measures badly with many Keepers.

- **M1–M6 are verified headless and by a scripted phone walk (QA24).** There has been no human playtest yet, and the 1–2 hour target is an estimate. The first-session Keeper choice was walked on the phone on Dec 9 (playtest 22, fresh profile; ANDROID_QA.md). Find and reward dialogs leave empty space below short text.

- **Looks reuse the 42 existing pieces**, so collections differ mostly in combinations and colours until Pilot v3 or later art adds pieces. Earning a look gives a styled preset and its earned colours, not a piece that could not be picked by hand.
- **Saved outfits are named automatically** ("Name's outfit" or "Outfit N"). They can be renamed from the rail since Dec 9 (P1), and each rail entry shows a picture.

- **Atmosphere is a tint plus glow over the painted room**, not relit art. The glow has been reviewed only as code; the review raster shows the tint alone. Check it on the phone.
- **Undo lasts only for the session.** A restart clears it, by design.

- **Journal rewards are colours only for now.** Atmosphere (M4) and earned Keeper pieces (M5) are planned as further project rewards. The journal page was seen on the phone in playtest 20.
- **The default Keeper's dusky hair counts as both violet and ink**, so two journal ideas are met by an unchanged default Keeper. This is intentionally generous.

- **Companionship is untested on the phone.** Bubble placement was checked headless at the default window size only.

- **Wanderings scenes reuse three paintings** (Moonwater shows no water). They are functional until the ART_REQUESTS.md paintings exist.
- **Not yet tested by hand.** Wanderings has no human or phone verification yet. Composition was reviewed only through the headless raster.
- **Exploration content is front-loaded.** In the journey, 12 finds come in the first 47 taps; later milestones add longer-term reasons to return.

Keeper art direction is open: v1 is live but unapproved, v2 was rejected as the direction and is kept as a fallback, and Pilot v3 needs raster illustration that Claude cannot produce (Codex image generation or an illustrator; see KEEPER_ART_PRODUCTION.md). Ramp tint is implemented and validated but has no real painted components yet. Raster portrait layers will cost more texture memory than SVG; measure on the Moto G before scaling.

Painted pilot v2 awaits review and is not in the live game; 14 v1 parts still need v2 redraws before a swap. v2 hair is procedural and can still look regular in long straight styles; Carnival ruff and horns are simple. Review room images approximate the Home layout rather than device captures.

Keeper Sketchbook 0.3.0/schema v3 passes on the Moto G (QA22, 27 real-tap checks), but no human creative/enjoyment acceptance yet. Building QA from Claude needs -SigningDirectory to the Codex MSIX package cache, run outside Claude's sandbox (fingerprint verified, see AGENT_HANDOFF.md); the lease lock is not shared across the two MSIX apps. The keepsake was earned via host tests, not in the device run. The keepsake is the only non-starter Keeper part and is earned only via the shared animal moon_pendant recipe; Keeper-only entitlements would need atelier.unlocked validation extended. Only one sanctuary frame exists (data supports more). Hair streak/split masks look hard-edged in the pilot art. Sketchbook renders one full portrait per card (about 40 nodes each; 64 Keepers ≈ 2,550 nodes, 147 ms host build); consider cached thumbnails if phone timing warrants. Editor rebuilds the page per tap (21 ms host median); felt usable during phone runs but no phone frame timing was measured.

Primary portrait technical study now passes on the Moto G (six looks, independent color pair, bounded repeats, lifecycle and exact-hash updates). Art/enjoyment remains unapproved. The roughly113s/five-point PSS sample is not full-room, long-session, GPU/thermal/leak or frame-latency validation. Keep mass components gated. Actual Keeper save/editor/notes, explicit v1/v2→next migration, ordinary earned portrait-cosmetic workflow and real framed display remain unimplemented. The current viewer is explicitly QA-only. Main v1 and actual synthetic v2 are preserved; both apps stopped at this checkpoint.

Fresh-import mitigation: editor/import/use_multiple_threads=false now serializes project imports; two independent fresh QA19/20 builds passed after another parallel font-import access violation. Underlying engine root cause is not proven fixed; retain failed stages and stop on errors. Native nonzero import/export streams are now saved redacted before a concise exception, with two host regression tests (41 host tests total). Review PNGs use docs/art-review/.gdignore rather than unnecessary Godot import metadata. No game/runtime threading or save format change is implied.

Humanoid pilot now renders six coordinated looks from independent parts, but no saved Keeper editor/library or schema3 exists. Art direction is unapproved; current vector illustration may need refinement for cohesion with painted legacy assets. Phone preview/color-isolation/performance is pending. Full all-layer estimate66.3MiB is not PSS/GPU measurement; use visible portrait/layer budgets before scaling. Room framing image is illustrative, not implemented placement. Preserve the original schema1 main and actual QA schema2 records for the next explicit migration.

QA18 safe checkpoint now verifies the refresh correction, retained draft, actual v2 migration/original bytes, independent animal designs, linked display and process-death restore. Main remains complete v1. Expanded native earned-part/resident/performance/delete-cancel breadth is still open; primary humanoid creation is not implemented. Preserve this engineering checkpoint while reconciling the new amendment; do not call the whole old or new slice complete.

0.2.1 source fixes repeated-refresh control renaming caught by QA17 real inputs. New UI19/full headless/native effects150 pass; QA18 verification is next. The phone still retains the unfinished PilotLop draft and original QA v1 file; do not clear it to bypass recovery. Main has not been updated. Earlier connected 0.2.0 source descriptions below are historical checkpoints.

Android QA diagnostics: QA16's oversized log record was truncated; QA17's bounded chunk transport and host compatibility parsing are validated. Signed QA16 build completed its audits but failed final Get-FileHash reporting; streamed .NET hash fixes that on QA17. Fresh-stage Godot font import remains intermittently unreliable (Unicode errors on one new stage, separate fresh retry passed); preserve logs and stop failed imports rather than suppressing them. Actual gameplay failure has not been inferred from that workstation importer issue.

Connected source 0.2.0 supersedes the earlier domain-only checkpoint below: editor/library/draft recovery, project crafting, linked room displays and optional cat runtime are now implemented. Full headless and initial native desktop tests pass; Android migration/touch/performance, human creativity/readability and cohesion are still outstanding at this checkpoint. Cat uses the existing generic familiar SFX cue. Vector pilot assets remain visually simpler than the painted room/familiars. The sketchbook currently builds its bounded library controls together; larger libraries need phone profiling before raising limits.

Earlier domain-only checkpoint: layered assets and schema2 commands preceded the connected runtime described above. Installed device builds remain 0.1.13/schema1. Unknown Atelier visual IDs currently refuse writable loading; a non-destructive in-app repair/quarantine view is not implemented. Preserve shipped IDs rather than removing definitions.

## Current original-alpha implementation

- The current physical cycle is closed. No critical runtime defect is known in the exercised original flows; all eight discoveries/recipes, 18 decoration purchases/placements, seven slots, eight found profiles, Back/Home/force-stop and two same-signer debug updates pass. Untested cases are not passed. See ORIGINAL_ALPHA_BASELINE.md and ANDROID_QA.md.
- Serialized repeated navigation/familiar taps and a modal-shield route now pass with exact save retention; simultaneous multitouch, broader gesture/economic-action bursts, external audio/lock interruptions, native launcher/cutout judgement, explicit radio-off and sustained interactive thermal/battery cases remain open. Ten-minute one-familiar/full-board and animated full-room sampling passed within their documented limits, not continuous performance certification.
- All art/audio feedback is provisional integration approval. Final whole-game composition, phone listening/tactile/readability and human new-player/enjoyment acceptance remain open. Earlier broad-halo concerns were resolved at inspected transparent regions; do not treat them as an established current defect.
- Current compressed progression is 114 domain actions/163 core taps, not measured human duration. Several enjoyable hours are unproven. The earlier request to play the alpha before changing pacing remains historical feedback; the expanded goal now seeks meaningful creative play, not grind.
- Existing domain actions mutate RAM before save(); a failed write warns/protects files but does not roll back that in-memory action. New creator/unlock/delete transactions must stage/persist before installing state; consider old-action coordination incrementally with evidence.
- Save schema remains 1. Unknown IDs trigger protective recovery/read-only handling; no general migration is implemented. SAVE_MIGRATION_PLAN.md proposes explicit source-version validation/original-byte backup and visual fallbacks without relaxing economic validation.
- Tap-to-select/merge and slot-based decor are implemented; furniture drag/free placement is not. Scrolling across cards/buttons/portraits/toggles is fixed in 0.1.12 with a 12-logical-pixel deadzone and physical evidence.
- Host emulator could not produce a usable guest; physical Moto G is the ongoing test resource. The custom editor configuration helper can emit editor-only exit warnings; normal current imports/game tests/exports are clean. Godot ADB shutdown-on-exit is disabled to preserve wireless sessions.

- The former singular/stale unlock-hint defect is fixed and physically verified in 0.1.13: remaining counts and met prerequisites are accurate. Original 0.1.12 archives retain their historical wording.
- One fresh Windows Godot QA export exited 0xC0000005 during font import. Separate import/export then passed and now fails explicitly on importer errors, but root cause/repeatability remains unresolved; preserve logs rather than claim the host crash fixed.

## Signing and delivery

- Permanent private RSA 3072 identity and inspected non-debuggable signed candidate exist. The isolated non-debuggable permanent-key QA first-loop/update chain passes. Portable backup/separate-media recovery and actual shipping-package acceptance remain open. The installed debug signer differs; never uninstall/clear progress to manufacture an update pass. See RELEASE_SIGNING.md.
- Final accepted APK/source/signature/hash/install/update archive and human approval are still required. Nothing is published as the gift release.

## Proposed expanded direction

- Atelier, independent custom characters, modular wardrobe, extra rooms/surfaces, regional activity and ambient resident controllers are **not implemented**. The roadmap is approved; agent-independent handoff/ownership must precede substantial implementation, and the complete slice/creative value precede large content growth.
- Current familiar PNGs have baked hats/bows and cannot become interchangeable clothing through metadata alone. The two-base layered pilot, real anchors/masks, independent materials and coherent art method are new work.
- Reported dislike of AI art is a material suitability concern. Current generated candidates retain honest provenance; no new bulk batch or private-art reproduction is authorized by their provisional status.
- Cockatiel concept/markings are specified, but candidate art/motion/invitation and individual release approval are absent. Keep it disabled/absent until specifically approved; do not add a private story, assumed name or forced reveal.
- Christmas breadth and several-hour enjoyment remain risks. Prioritize a complete creative slice and human evidence; defer broad counts and P2 systems rather than cut save safety or QA.
