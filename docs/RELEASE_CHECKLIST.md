# Release candidate for December 24 (checked December 21)

Nothing below is a release. A final build, its installation as the gift and every
merge need Eren's explicit approval. "Desktop" never stands in for the phone.

**Eren's direction (December 21):** December 24 with all eight familiar experiences;
no narrative scope reduction and no content cutoff without Eren. Astra's stories
come in the order Wisp, Nyx, Cinder, Selene; each approved package is integrated
as it arrives and validated by Codex. Eren does the phone and audio acceptance.

**Fallback:** Playtest 56 (game code ce32856, on the Moto G since December 21),
kept with its checksum in Studio handoffs/claude/playtest56-fallback. Each
integrated story makes a new candidate; 56 stays until one is accepted.

**Candidate on the phone:** Playtest 59 (game code 0d7beef, all eight tales;
installed over 57 on the Moto G December 22 as an update in the playtest app,
main save byte-equal, QA app unchanged, same certificate 8385…140a; APK SHA-256
3565db97…ec84f). It opens; the established sanctuary's Journal shows Wisp's,
Cinder's and Selene's offers and Nyx's card "Find all five island story pages."
on the phone. Playtest 58 (5a64b49) was built and never installed. 57 (d679701)
and 56 (ce32856) stay recoverable from their checksummed builds.

## Engineering evidence in hand

- [x] Full suite on 0d7beef (Playtest 59): `run_checks.ps1` passed and recorded. Codex accepted Nyx and Cinder from desktop captures and Selene's routes (MSG-0126); Selene's raster fix and edge cases are with Codex (MSG-0128).
- [x] Full suite on d679701 (Playtest 57): `run_checks.ps1` passed and recorded; progression audit 1,573,465 checks, 0 failures.
- [x] Full suite on ce32856: `run_checks.ps1` all 73 steps pass; preflight source 9500, stage 8142, APK 2437 checks, 0 problems.
- [x] Progression and saves (December 21): `tests/progression_audit.gd`, 24 random players from a fresh save and 15 from three real older saves (0.1.12, native v1, Atelier v2) all reach everything; the save stays valid after every step; nothing given is taken away or given twice; the finished life now loads back **exactly** and re-saves unchanged (1,566,770 checks, 0 failures).
- [x] Same-signer update on the phone: 56 over 55 kept the main save byte-equal and the QA app unchanged.
- [x] Older saves are kept whole: Button's retired table choices keep their pictures; *An Unfinished Spell* stays for saves from Playtests 24–45 (its flat practice cauldron is reachable only there; Codex, MSG-0086: optional polish, not a blocker).
- [x] First opening on desktop at Moto G size: title and invitation, first Keeper, new and early Home (Studio handoffs/claude/rc-160e7ec). Codex found no new defect (art report e5146e3).
- [x] Nyx's Starfall at the tale view's 480 x 533: registration and feedback pass, reach 34 logical px (Codex, MSG-0083). Prototype only.

## Still to check on the phone (needs the Moto G and someone listening)

- [ ] Sound in 56: friend arriving, Morel's garden growing, music and ambience levels, mute.
- [ ] The first growth page turn's one-time pause (246 ms in 55): trace it.
- [ ] From December 20: the save-failed note; the first page's double tap.
- [ ] First-time experience on a fresh profile, by a person: intro, first Keeper, Button's arrival, first craft. Only Eren's "Fresh start" is clean, and it is Eren's.
- [ ] Back button and returning after Android closes the game, on 56.
- [ ] Compact buttons (43 dp): watch for missed taps.

## Content that is not finished (what a player would meet)

- [x] **Wisp's tale** built (December 21): all 27 tellings, interruption and older saves tested. Codex accepted it on desktop captures at d679701 (MSG-0103). In Playtest 57; still Eren's phone check. After 57: Wisp names Hex only once Hex lives here (Eren, December 22).
- [x] **Nyx's tale** built (December 22): *When the Stars Remember*, all 18 tellings, touch reach, double taps and leaving at every group tested; the evening's question fits the S26 Ultra. Still: Codex's visual check, Eren's phone check of touch and the sky.
- [x] **Cinder's tale** built (December 22): *Something Worth Keeping*, all 36 tellings, the truffle spent only when shared, interruption and older saves tested. Still: Codex's visual check, Eren's phone check.
- [x] **Selene's tale** built (December 22): *A Moon of Many Faces*, all 36 tellings, unnamed and long names, empty sketchbook, decline, changed and deleted source designs, interruption and older saves tested; the Keeper hung through Codex's surface recipe. Still: Codex's visual check, Eren's phone check of the arch crop and faces at actual size.
- [x] **The vector Keeper** is the accepted release fallback (Eren, December 21). The painted catalogue stays an upgrade, switched only whole after six paintings and review.
- [ ] Optional: Selene's left portrait; Velvet's three fold maps.
- [ ] Makeup has no live styles (system built, nothing shown); Neon Menagerie has no early look; two Wanderings finds use stand-in icons; Moon Dust has no use once every treasure is kept.
- [ ] Eren's reading of Morel's tale, and final approval of Button, Hex, Velvet.

## Release steps, in order, each needing Eren

- [x] Version 1.0.0, code 100 (Eren, December 22); feature freeze. Candidate: RELEASE_1.0.0.md.
- [ ] Portable signing-key backup, on separate media, opened and checked (Eren personally; RELEASE_SIGNING.md).
- [x] Eren approves the final candidate commit: `f52d552`, 1.0.0 / 100 (December 22). Physical gameplay acceptance is Eren's, separately.
- [ ] The second dialogue pass (tales/DIALOGUE_PASS_2.md): new candidate `a5ddbc5` on the UI correction `a26b29d` (Eren's bounded exception). The suite passed and it is stamped. Left: Eren's reading in the game and approval. `f52d552` stays recoverable until then.
- [ ] Illustrated endings (`art/narrative-endings-v1` @ `7a68d86`): not integrated; after their review and Eren's choice.
- [ ] Merge decisions (MB-0001 and `feat/wisp-morel-integration`).
- [ ] Final signed build from the approved commit, its checksum archived, installed as an update on the phone with progress kept.
- [ ] README, known issues and release notes match the shipped build.


## Earlier gate (December 8)


Overall goal is incomplete. These checks apply to the actual final build, not merely this alpha's files.

- [x] Godot project imports and launches on Windows in documented stable version.
- [x] First loop and all eight discoveries reachable through automated domain tests.
- [x] All 18 decorations obtainable, compatible placements/removal verified in domain tests.
- [x] Debug Android APK exports; signature and minimal-permission manifest inspected.
- [ ] Final complete test suite repeated after final art/UX changes; clean logs retained.
- [ ] Final cohesive art approved; all prototype assets resolved explicitly.
- [ ] Final audio approved, volume/mute and seamlessness checked by listening.
- [ ] Human new-player tutorial and progression playtest; repetitions/bottlenecks addressed.
- [ ] Real phone install, complete offline loop, collection/customization, touch/Back checked.
- [ ] Cutout/aspect-ratio/readability and performance/idle behavior on intended device.
- [ ] Pause/force-close/reopen and corrupted-save recovery on device.
- [ ] Permanent signing key supplied, securely backed up, not committed.
- [ ] Versioned signed release APK exported and inspected.
- [ ] Same-signer APK update preserves all progress on phone.
- [ ] Release source commit, APK checksum and installation/update instructions archived.
- [ ] README, manifest, roadmap and known issues match the shipped build.
- [ ] Developer accepts remaining documented limitations; no unresolved P0 blockers.

Do not claim mobile or release verification from headless tests. No optional expansion should displace these gates.

## Original-alpha preparation checkpoint (not final acceptance)

- [x] Known-good 0.1.12 debug APK and complete v1 fixture preserved; physical collection/profile/lifecycle and sampled full-room cycle documented.
- [x] Permanent identity created privately and private-key access verified; no secrets committed.
- [x] Non-debuggable permanently signed development candidate exported and inspected.
- [ ] User-chosen portable backup, separate-media copy and independent recovery verification.
- [x] Isolated non-debuggable permanent-key QA install/first loop and compatible update retain QA save and main debug progress.
- [ ] Actual final shipping-package installation/update accepted; isolated QA does not close this gate.

The final-build gates above remain open until tested on the accepted gift artifact. The expanded roadmap is proposed in EXPANSION_RECONCILIATION.md and DEVELOPMENT_PLAN.md. Roadmap review is complete; handoff infrastructure and complete playable slices precede substantial implementation/content scaling; the tagged baseline does not satisfy the expanded gift scope.

## Expanded gift scope — proposed, not completed

- [x] General expanded roadmap/architecture and production strategy reviewed/approved December 8; connected Atelier authorized.
- [x] Cross-agent handoff/exclusive-session infrastructure validated before substantial implementation; source/app/device rules recorded.
- [ ] Complete Atelier slice passes S1–S8/S10 in EXPANSION_ACCEPTANCE.md: two distinct bases, independent saved creations, reversible customization, normal earned reusable part, linked sanctuary display and bounded companion behavior.
- [ ] Human creative-session gate S9 passes before large content scaling; meaningful-duration observations recorded without claiming permutations or automatic reachability prove hours.
- [ ] Original and expanded saves migrate safely with exact original-byte protection, failed-write safeguards and actual same-signer update evidence.
- [ ] Every selected room/activity/content extension is complete, usable and tested; omitted proposals create no unfinished promises in the gift.
- [ ] Cockatiel actual art/motion/introduction individually approved and opt-in behavior tested, **or** bird content/invitation remains disabled/absent. General roadmap/art approval is insufficient.
- [ ] Art provenance and the reported art-method preference addressed honestly; personal artwork/photos are not reproduced.
- [ ] December 20 freeze honored; December 21–23 human/physical regression and December 24 final artifact preparation completed or explicit revised scope agreed.

Use EXPANSION_ACCEPTANCE.md for detailed future cases rather than duplicating them here. All unchecked expanded items are pending; no new feature was implemented by the reconciliation milestone.
