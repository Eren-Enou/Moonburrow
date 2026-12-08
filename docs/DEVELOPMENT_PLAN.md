# Development roadmap

Start: December 7, 2026. Target feature complete December 20; QA December 21–23; signing/release December 24; gift December 25. Status describes actual evidence, not intended quality.

| ID | Task | Priority | Dependencies | Status | Acceptance and references |
|---|---|---|---|---|---|
| M0 | Foundation and native navigation | P0 | None | Verified on Windows | Godot 4.5.2 import/launch; 20 portrait page/layout checks pass. project.godot, scenes/main.tscn, scripts/ui/. Android install remains M8. |
| M1 | Forage, merge, store, harvest, persistence | P0 | M0 | Verified domain/desktop | 5×6 board; max-tier/invalid/full-board tests pass. scripts/domain/foraging.gd, tests/test_runner.gd. Physical touch/rapid taps pending. |
| M2 | Craft → Button → home → decor first loop | P0 | M1 | Verified automated desktop | Actual UI handlers execute loop, save and placement. tests/ui_smoke.gd. Human new-player flow pending M7. |
| M3 | Eight familiars, recipes, milestones, journal | P0 | M2 | Implemented; domain verified | All eight obtained through normal domain actions; milestones cannot repeat. tests/progression_test.gd. Full journal/roster human review pending. |
| M4 | Eighteen decorations and seven slots | P0 | M2 | Implemented; domain verified | All bought, placed, removed, full collection restored in progression test. Individual and full-room desktop alignment/action checks pass; human/phone review pending M6/M7. |
| M5 | Tutorial, settings, interactions, comfort | P0/P1 | M2 | In progress | Intro/field guide/contextual stages, reduced motion, haptics toggle, letter, audio controls present. Home/Forage now derive actionable next steps from saved pantry/offerings and focus the matching recipe; 99 rendered and 75 packaged headless guidance checks pass. Need human usability and interruption checks. |
| M6 | Cohesive release art/audio/polish | P0/P1 | M3/M4 | In progress | Painted sanctuary, eight familiars, twelve ingredients, eight offerings and 18 decorations integrated as candidates. Alpha/size, board, cauldron and decoration workflow checks pass on desktop. The three environments, logo and opening illustration are now integrated as candidates. Native merge/craft/placement/reward/menu feedback and distinct six-cue audio now pass desktop cancellation/reduced-motion/mute checks. Versioned legacy/adaptive/themed launcher candidates pass source/desktop/exported-resource checks. The new original 80s sanctuary waltz has developer direction approval and passes source/native/package playback checks; final mix/phone listening remains open. Four decoration and eight familiar designs have provisional development/integration feedback; contrasting-backing native alpha review resolves the apparent broad source-glow concern at inspected regions. All creative approvals remain provisional. True unknown silhouettes and 64 profile views pass desktop/package review. Independent ambience player/control is required next; native launcher/phone readability and final mix/release review remain open. ASSET_MANIFEST.md. |
| M7 | Balancing, save lifecycle and QA | P0 | M3–M6 | In progress | Automated reachability/layout checks run; require human enjoyment, real-device performance, force-close and update tests. TESTING.md, BALANCING.md. |
| M8a | Debug Android feasibility | P0 | M0 | Export verified | ARM and isolated x86_64 QA APKs verify signatures/manifests. No usable Android session: host hypervisor unavailable; software attempts failed. Installation outstanding. ANDROID_QA.md. |
| M8b | Private signed release and update | P0 | M7/M8a | Planned; identity/device needed | Developer-controlled permanent key, device install/full loop/offline/update preserving progress, release archive. ANDROID_BUILD.md. |
| P2 | Friendship, secret familiar, variants | P2 | Verified P0 release | Deferred | Do not start while essential release work remains. |

## Next implementation priorities

1. Obtain human pacing/new-player feedback: developer chose to play the alpha before deciding. Stable 0.1.8 Windows review copy and prompts are in PLAYTEST_GUIDE.md. Compressed alpha remains shorter than the provisional 2–5 hour target; neither brevity nor a changed target is approved.
2. Continue cohesive creative iteration autonomously within the established aesthetic; all current art/audio feedback is provisional for development/integration. Source hashes/feedback are preserved in art_approvals.json. Evaluate remaining art and final mix through gameplay/phone testing, without routine per-asset signoffs. Add independent ambience playback/volume with safe older-save defaults next.
3. Refine contextual guidance, economy and feedback after human playtesting; touch targets and pinned Forage controls already improved.
4. Test debug APK on the identified 4 GB RAM / 64 GB storage phone once it is operational and USB debugging is connected; continue independent development meanwhile. No phone is connected and host firmware virtualization/hypervisor is unavailable; software-emulator attempts failed. Prepared QA update pair and preflight are in ANDROID_QA.md.
5. Supply permanent signing identity through local/environment settings and verify update installation. No keys or secrets in Git.

The goal is not complete. No mandatory Christmas requirement has been silently deferred.
