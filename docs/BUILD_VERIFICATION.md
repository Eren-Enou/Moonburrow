# Alpha 0.1.13 build verification — December 8, 2026

## Latest isolated Keeper Sketchbook artifacts (0.3.0)

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| build/release-qa/moonburrow-0.3.0-qa-21.apk | 66,949,055 | a61b8f4ed84882d350cc42ffc311c4612469e510c2d36fdfcf50dfe253b72e9a |
| build/release-qa/moonburrow-0.3.0-qa-22.apk | 66,949,055 | 7e471b44d15552755eebea5bcc4eb78c543dc26615adcd800ed883615ef13efe |
| build/release-qa/moonburrow-0.3.0-qa-23.apk | 67,782,544 | 307a1d620cafac6e2ff3d250bbca5797a2d33c2f9a22dc32426dba0bf20bb9b9 |
| build/release-qa/moonburrow-0.3.0-qa-24.apk | 67,782,544 | 480a2ba4cab961ebf03535f388e929cd309e702f74fa8e3cc88759c8886bd6f6 |

Both built by Claude with `release_signing.ps1 -Action BuildQA -SigningDirectory <Codex package cache>` outside the sandbox; certificate 83856845928e552d7c78774c54a3274b2573c647ab3eaa5b0fe7a1ccfc40140a verified each time. QA22 source is 70a60bb. Same-key updates QA20→21→22 kept exact save hashes, and QA22 passed the full real-tap Sketchbook run. QA23 (M1–M6, ab7d0c0 plus the oracle change) and QA24 (with the device fixes) were built the same way, and their same-key updates kept exact QA save hashes. QA24 passed the sanctuary walk (ANDROID_QA.md). Not a shipping APK.

## Isolated playtest artifacts (0.3.0, `org.moonburrow.sanctuary.playtest`)

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| build/release-qa/moonburrow-0.3.0-playtest-17.apk | 67,053,956 | 9e3397ee2805afed9d2a2466578ba65729cfb89ad1d9457604e4756795b395fe |
| build/release-qa/moonburrow-0.3.0-playtest-18.apk | 67,058,052 | 45ac2cc194f46a120f5ffe67c6d7f3530b63f67dd02a1feb58de51f79a2fe577 |
| build/release-qa/moonburrow-0.3.0-playtest-19.apk | 67,058,052 | a85da64c2d237b40078a2ddd664716dc3a8bcc640164cfaecdc0ff05d9180959 |
| build/release-qa/moonburrow-0.3.0-playtest-20.apk | 67,074,436 | e719a0c5836d475f56dce0d5632f8a149cff833044b55a24aef10140bd39dd54 |
| build/release-qa/moonburrow-0.3.0-playtest-21.apk | 67,078,532 | 1f1acaab0661f4269db3b7111c0300ffad5d5884cda34f87f8cb9f2a6898f237 |
| build/release-qa/moonburrow-0.3.0-playtest-22.apk | 67,078,532 | 289014bdac25d225dd50974a98a55b218ccee1b7f026ac61003bb2a4b2898878 |
| build/release-qa/moonburrow-0.3.0-playtest-23.apk | 67,086,901 | c07e73f3e30c8f0e4147818d61c124d328a08ee058d244c0d57930b14cdde1fe |
| build/release-qa/moonburrow-0.3.0-playtest-24.apk | 67,132,348 | dcb9be9a83a6edba07d1ae29aea2e3589ca9e4b759e0219687ed24953b9bcaac |
| build/release-qa/moonburrow-0.3.0-playtest-25.apk | 67,208,428 | 6ce7dac0e84071f869ed6b72b1aa195cd80412cf5f05e527d1f35c2b46dfc648 |
| build/release-qa/moonburrow-0.3.0-playtest-26.apk | 67,208,428 | 31b3de258eab25869dd22fcc9bed98c68676ea50678743e9f81ed8b0cdd20e79 |
| build/release-qa/moonburrow-0.3.0-playtest-27.apk | 67,208,428 | 450baec918265ce8ed0ae888c1309721cbae3acb0e0cf28c6135027ae3ab2637 |
| build/release-qa/moonburrow-0.3.0-playtest-33.apk | 75,339,149 | 2ddf2bbf850b2c9a360347b37df366af7dce3c3080c28bd4b3bc33a5e98d50d6 |
| build/release-qa/moonburrow-0.3.0-playtest-34.apk | 75,343,416 | 82d60cd27bcd17661adc93effa1e23b6751c242b431993ea2386dffb62508dca |
| build/release-qa/moonburrow-0.3.0-playtest-35.apk | 75,343,416 | 8f1305fb70c6b2dbf22b159095cf814f9859c28f21fb8147ffd72d2f6e5ac510 |
| build/release-qa/moonburrow-0.3.0-playtest-36.apk | 80,090,839 | 75b13209afb014e4d9672198ac6a16c3381a86b3cedac7abf5c82bc7ac244bbd |
| build/release-qa/moonburrow-0.3.0-playtest-37.apk | 80,095,130 | 72f3aec2279f908e064f80083453fe175c8f7b29dde269fc7c66a07b7e88a1c5 |
| build/release-qa/moonburrow-0.3.0-playtest-38.apk | 80,095,130 | b225aecc16bb7008ce86d8249b8532e46b19d44915de4834f2d9cf4d76a4f2c3 |
| build/release-qa/moonburrow-0.3.0-playtest-39.apk | 80,111,681 | 68a44c26def762996cb33919ec9344bc88efa76e4d41b94371006f4b764fabaf |
| build/release-qa/moonburrow-0.3.0-playtest-40.apk | 80,181,722 | 559ca9b4ea37d95e85c0e4188dac94f315bf41e06dc6c9affa74ab932905ed38 |
| build/release-qa/moonburrow-0.3.0-playtest-41.apk | 80,830,240 | 1cebc98bd78d3765e9a9504445453b5f191f53d39f63b17e0103016a8760cb01 |
| build/release-qa/moonburrow-0.3.0-playtest-42.apk | 80,872,106 | 476b878c90205ca9f6bbba1ba073f64663083112c8d9607008a5951584b75a0c |
| build/release-qa/moonburrow-0.3.0-playtest-43.apk | 80,872,106 | 487bc625b11094e7fe0db3a1d0e318883a5ae85971b74bd88ff34f376ff51e05 |
| build/release-qa/moonburrow-0.3.0-playtest-44.apk | 80,872,106 | 879c55deeef1ae77f46da97c7a7c5b40eb8857d2da7159f3a18da08c65820963 |
| build/release-qa/moonburrow-0.3.0-playtest-45.apk | 80,872,106 | cd57ae5e6a105f4c2833cb13de919607cf41404ebca7d8c4bbf0875c1c17598d |
| build/release-qa/moonburrow-0.3.0-playtest-46.apk | 86,249,567 | 0ec96b375d9cd2b43d2507842424074a7feaa3b599a72e9fc21c4ecf0f965afe |
| build/release-qa/moonburrow-0.3.0-playtest-47.apk | 86,249,567 | 3e902717c0825e00faf2ef769bcd94e64a46a23d20d89a6a26d81a8a05efa97d |
| build/release-qa/moonburrow-0.3.0-playtest-48.apk | 86,249,567 | d02c9c627666968b2fdb955f04877f9d6acf6ee23e4c0e9bc4376ed31685ddbe |
| build/release-qa/moonburrow-0.3.0-playtest-49.apk | 101,411,271 | ee3be9d49e20d5253b84e5af34c96637e9ef20aa671812e17933546fef6ea53b |
| build/release-qa/moonburrow-0.3.0-playtest-50.apk | 104,529,213 | 1f42e0e0b17003903effcd2a3c6a1f2abaed9bf62e8639f43bb186a892e94b17 |
| build/release-qa/moonburrow-0.3.0-playtest-51.apk | 103,882,045 | fb6ff672a8140c047a97423cfc16c75a07d45c3cd4ba64ecf684406b65affb8a |
| build/release-qa/moonburrow-0.3.0-playtest-52.apk | 104,784,293 | 1db3c035c9091d9950f9184e14784497f00c92115a26efb0497fbf7ec7393698 |

**Playtest 52** is from source `6d5ac12`: 51, with Morel, Wisp, Selene, Cinder and Nyx in their newer paintings too. Full suite passed on the committed tree (a second run: committing new files changes the suite's fingerprint) and preflight passed. Same certificate. Built with the developer's yes and **installed** on the Moto G on December 17 (ANDROID_QA.md). Trial artwork; never a release candidate.

**Playtest 51** is from source `6fd8196`: 50, with Hex's experiment screen given its pose and Button, Hex and Velvet wearing their newer paintings everywhere (poses imported at most 512 px). Full suite passed on these files and preflight passed. Same certificate. Built with the developer's yes and installed on December 17; replaced by 52. Trial artwork; never a release candidate.

**Playtest 50** is from source `1f9545c`: the Phase II art the developer chose (HEX-03 paw fur, HEX-17 notebook page, HEX-14A ribbon, Button's three poses), the notebook that fits its writing to the page, and Velvet's ornaments raised onto the bridge. Those pictures and the notebook script were confirmed inside the APK. Full suite passed on these files and preflight passed. Same certificate. Built with the developer's yes on December 17 and installed the same day; replaced by 51. Trial artwork; never a release candidate.

**Playtest 49** is from source `bf5d4f5`: the prepared art of December 15 and Hex's poses without mipmaps, before Phase II. Built with the developer's yes, never installed, superseded by 50.

**Playtest 47** is from source `cbf2ac1`: 46, and the sketchbook holds one small picture of each Keeper. Full suite, preflight and certificate as for 43. Installed on the Moto G, replaced by 48. **It carries trial artwork** and is never a release candidate.

**Playtest 48** is from source `7159e0b`: 47, with Gathered coils and Curtain locks fitted and five brow variants. Its catalogue was confirmed inside the APK (47's has neither). Full suite passed on these files; preflight's three stages passed and the acceptance check inside the stage reads NOT READY for C11 only, as intended. Same certificate. **Installed** on the Moto G with the developer's yes. Trial artwork; never a release candidate.

**Playtest 46** is from source `57e860b`: the first with the painted Atelier (PAINTED_ATELIER_PLAYTEST.md), and the first with Hex's adventure. Full suite, preflight and certificate as for 43. It was on the Moto G before 47.

**Playtest 45** is from source `26d4024` (game files as in `071ef2e`): 44, and the portraits in a new game answer a tap. Full suite, preflight and certificate as for 43. It was on the Moto G before 46.

**Playtest 44** is from source `a963ac0`: 43 with the editor's tabs standing still and a lighter wait for its pictures. Full suite, preflight and certificate as for 43. It was on the Moto G before 45.

**Playtest 43** is from source `7fca6c1` (game files as in `d682202`): 42 with the six faults a finger found put right. **Playtest 42** is from `e508d1d` (game files as in `6fd0071`): the creative work of December 10. For both the full suite passed on exactly these files, the preflight passed at all three stages with nothing waived, and the certificate is the permanent one. Both were on the Moto G (ANDROID_QA.md).

**Playtest 41** is from source `991022c` (game files as in `b80f69c`): all of the December 10 gameplay polish. The full suite passed on exactly these files, and the preflight passed at all three stages (source, stage, APK) with nothing waived. Permanent certificate. **Built, not installed:** the phone was off the network. Playtest 40 was a measuring build and need not be installed.

**Playtest 39** is from source `0eb72b2` (the Keeper editor prepared for painted art; today's Pilot v1 art). Permanent certificate; installed as a same-key update with the main save byte-equal and the QA app unchanged. Results: ANDROID_QA.md.

**Playtest 33** is from source `daa573e` (Button's approved tale, Keepers in tales, Hex's cauldron). Permanent certificate; installed as a same-key update with the main save byte-equal and the QA app unchanged. Only its chooser has been seen. **Playtest 34** is from source `3fcad1e` (portrait export, the full tale rehearsal). Built with the same certificate; never installed. **Playtest 35** is from source `cc55915` (the host review fixes, below) and replaces 34. Same certificate; **not installed yet**. It happens to be the same size as 34; the changed scripts inside were confirmed to differ. **Playtest 36** is from source `07d0091` (the S26 Ultra adjustments) and replaces 35. **37** (`49ec3f3`) and **38** (`517932f`) fix what the phone showed (ANDROID_QA.md). Same certificate; each was installed as a same-key update with the main save byte-equal and the QA app unchanged. **38 is installed and is the one to playtest.**

Playtest 20 is from source 8c62274 and playtest 21 from 16318c5 (the Living World cycle); both have the permanent certificate and passed the same build checks. Each installed as a same-key update with the main save byte-equal and the QA app unchanged. 20 passed the real-tap walk in ANDROID_QA.md. On 21, the centred reward moment with its title and the Art swap rehearsal screen (verdict "no gaps", every look, both error cases) were verified on the phone. Playtest 22 is from source 37f5961 (pre-art stabilisation). The two-tap profile reset was verified on it, and the Keeper creator audit (KEEPER_CREATOR_AUDIT.md) was walked on it.

Playtest 23 is from source 64eb52e: dye masks, the audit fixes, and the ×10 large-catalogue profile. Same certificate and checks; installed as a same-key update with the main save byte-equal and the QA app unchanged. Verified on the phone:
- the dye-mask GPU samples;
- the large-catalogue profile;
- the centred leave dialog and "recolour";
- tap timings and a long idle (ANDROID_QA.md, Dec 9).

**Playtest 24** is from source `0667041`: Familiar Tales, save schema v5, outfit renaming, the five familiar looks, makeup (stand-ins in the rehearsal only). Same certificate and build checks. It installed over 23 as a same-key update, with the main save byte-equal and the QA app unchanged. Verified on the phone (ANDROID_QA.md, Dec 9, Tales):
- the makeup GPU samples;
- the established save's v4→v5 migration;
- offering, beginning and continuing a tale;
- tale progress surviving a stop and relaunch.

**Playtest 25–27** are from sources `f0a319c` (expressive Familiar Tales, Button's table), `5f7ac8f` ("Carry on" at the beginning; the tale rehearsal) and `33c8169` (the rehearsal continues until finished). Same certificate and build checks; each installed as a same-key update with the main save byte-equal and the QA app unchanged. The walks are in ANDROID_QA.md (Dec 9, Expressive Familiar Tales).

**Playtest 28–31** are from sources `b47c302` (Keeper identity and gallery), `cb41492` (centred viewer, stacked identity fields), 30 (invalid, below) and `e3d4d72` (the thumbnail scroll fix `1ff6cf3`, plus the new Mosswild, Moonwater and Starfall paintings and eight find icons). Same certificate and build checks; each installed as a same-key update with the main save byte-equal and the QA app unchanged. 31: SHA-256 `104093a90115cea3dc68b451299be01cb05b91794829e4562f3ba5792ced5b85`, 74,555,171 bytes (the paintings add about 7 MB). The walks are in ANDROID_QA.md (Dec 9, Keeper gallery).

**Playtest 30 (SHA-256 `4c84d201…5c670b8`) is invalid.** The build stages Git-tracked files only, and 30 carried the edited wanderings content without its untracked images, so the game refused the content. Add new assets to Git before building.

**Playtest 32** is from source `cbf5012`: 31 plus the keyboard fix (the focused text field is scrolled above the on-screen keyboard). SHA-256 `d77ca3b6b4a1f7f5cb3fd55561e09116bc836631172a702454c89a92a1fe25fb`, 74,555,171 bytes; same checks and install guarantees.

**Playtest 32 is the one to playtest.** It carries the afterword wording fix, the gallery, the new art and the keyboard fix. Playtest 24–31 are superseded.

Playtest 23: a second build of the same inputs had byte-identical contents and a different APK hash (RELEASE_PREPARATION.md §6). It was deleted after the comparison.

Built by Claude with `release_signing.ps1 -Action BuildPlaytest`; permanent certificate, v2/v3 signatures, non-debuggable and VIBRATE-only checks passed for each. 17 showed the chooser wider than the screen; 18 fixed it; 19 adds the visitor-placement fix and is the one to playtest. Each install by `tools/android_playtest.py` reported the main save byte-equal and the QA app unchanged. On 19, real taps verified: both sanctuaries open (established migrates from the complete v1 fixture), the map's Feeds lines, a colour find on the meadow painting, all four meadow finds, the finale appearing and opening as page 1 of 5, the island's story button and Button's untold-story hint in Craft. PSS 216–221 MiB (220,770 and 226,232 KiB).

## Earlier isolated portrait study artifacts

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| build/release-qa/moonburrow-0.2.1-qa-19.apk |66924234|c5f6dd9d9068c8d7417b822043db4703185fe59bc76bc98d39434ca3a8555d73|
| build/release-qa/moonburrow-0.2.1-qa-20.apk |66924234|69a27b5d402624a4be3dbcbac0df7c5a485b33d0914b2c6ee2d6e552d055c996|

Both fresh serialized imports/exports completed, audited non-debuggable isolated package, permanent certificate83856845928e552d7c78774c54a3274b2573c647ab3eaa5b0fe7a1ccfc40140a/v2+v3 signatures and VIBRATE-only permissions. Stage manifests record51d2d08 plus the working build-only workaround; every production input/QA entry byte was subsequently verified against committed50bd2d7. Native exact-hash QA18→19→20 retention and reopened art preview pass. All six looks/color pair and qualified repeated-view PSS evidence are in ANDROID_QA.md/KEEPER_PORTRAIT_PILOT.md. The art viewer is test-only; no saved Keeper editor, new schema migration, human art acceptance or final shipping APK is claimed. Main/debug and Windows known-good builds remain0.1.13.

## Current expanded engineering checkpoint

0.2.1 QA18: build/release-qa/moonburrow-0.2.1-qa-18.apk, 66,249,349 bytes, SHA-256 961dc29b0ff6a0aa32707d13cfc67f5542bd8f048e99055a71b867aba48cde6b, source e80cf46. Permanent certificate 83856845928e552d7c78774c54a3274b2573c647ab3eaa5b0fe7a1ccfc40140a; v2/v3 signatures, non-debuggable isolated QA package and VIBRATE-only audit passed. Fresh import/export completed exit0. Same-key QA17→18 update, draft recovery, native v1→v2 commit, two independent animal designs, linked display and force-stop restore passed; see ANDROID_QA.md for exact limits. It contains QA diagnostics and is not a shipping APK/performance certification.

QA17 (0.2.0) SHA-256 34004c9d15d1d3fa68e00201952bfc7a26949ab61e4e3e34637ee82b69499f1c remains local historical evidence. QA16's final host report failed after signature/package verification; QA17 corrected it. One fresh stage font import failed and a separate retry passed, preserving both logs. No claim that the intermittent importer problem is resolved.

Main phone and known-good main/Windows artifacts remain 0.1.13 as recorded below. Source normal Android preset is now 0.2.1/code16, but that main APK has not been installed or called verified. An intermediate 0.2.0/code15 debug export exists locally and is uninstalled; it is not the corrected review candidate. Protected original-alpha tag/artifacts are unchanged. The humanoid-primary amendment now governs the next build milestone.

Development alpha; main Android code 14, isolated release QA code 15, save schema 1. No expanded feature or gift release is claimed. Original tag/artifact identities remain protected under baseline/original-alpha-0.1.12.

| Current local ignored artifact | Android code | Bytes | SHA-256 |
|---|---:|---:|---|
| `build/moonburrow-debug.apk` | 14 | 71,327,903 | `f044da93583e95bffc9b1c6aa75fd546940af92f92584f9ad3d8782da9d71417` |
| `build/release-qa/moonburrow-0.1.13-qa-15.apk` | 15 | 66,052,076 | `27b54144069d70f1cf1548f4739344a8a91f29eeb41fea9ec40be8c89f3dd339` |
| `build/Moonburrow.exe` | — | 109,116,336 | `58c8ad43424945d4ddb24cfe34bf328ddddd4be384acd000191c05b327579051` |

Current patch: unknown Grimoire pages report a met collection prerequisite instead of asking for already-welcomed friends. Locked profiles/recipes show the actual remaining count with singular/plural wording. Collection, rewards, recipes, save schema, art/audio and discovery secrecy are unchanged.

- Final full headless wrapper passes 26 host safety tests and all existing Godot checks; additional Grimoire headless review passes 976 checks.
- Targeted native source and exported-Windows Grimoire each pass 1,136 checks over 72 profiles/four locked-card views; native offering review passes 32 workflows and UI smoke passes 20 layouts/first loop. Windows package audit loads 52 textures from 0.1.13 outside source resources; packaged main smoke exits cleanly. No blanket full -Render rerun or new performance benchmark is claimed.
- Debug and release-QA APKs verify v2/v3 with their existing respective certificates, correct package/version, API 24/35 and VIBRATE only. Main is debuggable; isolated QA is not. Their actual compiled app.gdc bytes match (SHA-256 `868e607e3a79d3a07da60ae944ac7abf51d37225d9141bbf3573f27861399943`); QA feature is absent from main.
- Actual same-key QA 14→15 update retains both committed-save hashes. Phone inspection confirms Morel's met prerequisite, Hex's one remaining friend, and recipe counts 1/2/6; mystery silhouettes/identities stay hidden and saved progress is unchanged.
- Actual main debug 0.1.12/code13→0.1.13/code14 install-r snapshots and retains the entire eight-familiar/eighteen-decor/seven-slot/16-Dust save. Found Button page, Back/Home/resume and force-stop/restart retain exact state and final bytes (`4ec175b5931cc4342bbb684ed9164de0cfc1217b1481a5f397243dbf87ed0c76`). Both apps finish stopped; scoped final logs have no script/fatal markers.

The initial post-update screenshot still showed the boot splash; later found-profile and restored-room captures were inspected. Activity completion/early capture is not interactive-ready timing. Permanent shipping-package transition, portable key recovery, human audiovisual/play acceptance and expanded roadmap review remain pending.

The x86 emulator APK was not rebuilt for this patch; its preserved 0.1.12 identity appears below. It has no emulator runtime acceptance. Prior signed main candidates remain 0.1.12 and uninstalled; the new release-engine verification is the isolated QA package above.

## Historical alpha 0.1.12 verification — December 8, 2026

Development alpha, Android code 13; not the Christmas release. The original physical collection/profile/full-room cycle is closed; final human acceptance and permanent-signature device/update validation remain open. Historical milestones are preserved in DEVELOPMENT_LOG.md and Git history.

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| `build/baselines/original-alpha-0.1.12/moonburrow-debug.apk` | 71,327,903 | `6216bf298c1648044a042bdd4f2255af1efd867df47f8dca2cc92ee2de4fd3e7` |
| `build/baselines/original-alpha-0.1.12/Moonburrow.exe` | 109,115,872 | `9c80e8eac65c56b20bbe1b7de4be7163721284c24d2ed8855cb31d11fcbb127d` |
| `build/update-fixture/moonburrow-emulator-0.1.12-code13-debug.apk` | 45,662,202 | `814a7bec995ac8c420ed2c8b834967bedeac90e6212a9f208ca4ba66ebc22fb2` |
| `build/update-fixture/moonburrow-0.1.11-debug.apk` | 71,327,903 | `b68100bf396ac2d32b3038dad5f7339684fcd670011aeab787ad1e7bfd32db23` |
| `build/update-fixture/moonburrow-0.1.10-debug.apk` | 71,114,686 | `b86051c0a8aafa22c3b219b59f489f4ae03268de16490e5a70993de4e45a595b` |
| `build/update-fixture/moonburrow-0.1.0-debug.apk` | 62,292,528 | `060bff76dec93314adc2234b7e06d5203d40127267257cd382d3e04f6e8ced37` |
| `build/review/Moonburrow-0.1.8.exe` | 108,897,352 | `dfcc3f3897a48b9639111ab90b9bf1c80581556455214e1008f13635db6d3454` |

Local ignored outputs; rebuilding can change hashes. The 0.1.10 physical-update fixture, original 0.1.0 ARM baseline and stable 0.1.8 human pacing copy remain separate. No release publication.

## Current 0.1.12 verification

- Final headless wrapper passes, including 193 touch-scroll checks, 58 audio, 22 legacy-audio save checks, six Back-policy checks, all domain/progression/save/asset/input/icon checks and process restoration.
- Full -Render checkpoint passes all existing suites with the first 151-case scroll test. The subsequent familiar/toggle propagation additions pass final 193 checks in headless, native source and actual exported Windows, plus rerun 150 native effects and 60 ambience UI checks. The controlled old STOP policy fails 25 checks; zero deadzone fails 11 ordinary-tap checks. Do not relabel the earlier 151-case full-render checkpoint as a blanket 193-case full-render rerun.
- Exported Windows, outside source resources, passes 193 native touch checks, 52-texture/version audit and main/save/font/art/audio smoke. All three exports complete with clean logs.
- Both APK signatures verify v2/v3 with certificate SHA-256 `776f7a8de892623cbbdb36661c16cff032ad0745d76a5051ef3c55b8826b2085`. Package org.moonburrow.sanctuary, version 0.1.12/code 13, min API 24 / target API 35, ARM64+ARMv7 phone/x86_64 QA, VIBRATE only. Exact catalogue/personalization/notices, compiled app/UI-kit/audio/save, ambience sample/import and silhouette shader are present; tests/tools/.tools excluded.
- Actual Moto G 0.1.11→0.1.12 install-r retains the complete eight-familiar save and settings. Button-origin and card-origin catalogue swipes visibly move the list without changing progress; ordinary subsequent placement/purchase taps work. All 18 decorations now bought/placed, all seven slots furnished, 8 familiars / 8 recipes / 5 milestones, 16 Dust. Full collection retains exact semantic JSON across force-stop/absent process/fresh launch and Home/resume. Activity COLD 809 ms / HOT 43 ms are not full game-ready timings.

## Remaining gates

The animated full-room probe completed 600.922 s / 21 samples with one process and exact save retention; all eight found profiles were opened, captured and inspected. These results close the current original-alpha cycle, with sampling limits in ANDROID_QA.md. Broader interruption/rapid-input, thermal/battery, explicit radio-off, human audio/haptics/readability/pacing, portable key recovery and permanent-signature release/update acceptance remain open. No production catalogue/save/economy/art/audio changes in 0.1.12. Development alpha; no main integration or release publication.

## Baseline closure

The animated full-room run and all eight physical found-profile checks have completed; see ORIGINAL_ALPHA_BASELINE.md for final scope and limits. A sanitized complete v1 fixture adds 11 passing checks to the final headless wrapper. Preserved known-good debug/desktop files and inspected signed candidate identities are in original_alpha_baseline.json. No production source or asset change followed the verified 0.1.12 exports, so no further rebuild was needed for these test-only additions. The permanent candidate remains uninstalled; it is not a final gift release.

## Permanent signed development candidate

`build/moonburrow-release-candidate.apk`: 66,047,621 bytes, SHA-256 6e9e222a89cfcacacf1bb6ca51abed192959663b8096906bbf44a82509f28763, 0.1.12/code 13. Non-debuggable, stable package, ARM64/ARMv7, VIBRATE only; v2/v3 verify with permanent public certificate 83856845928e552d7c78774c54a3274b2573c647ab3eaa5b0fe7a1ccfc40140a. The candidate is preserved separately from the known-good debug APK and is not installed/published. A second wrapper-verification export has SHA-256 2f96b907ee301288c7b7fffd0d6b6211fc0baf346c43a8995c913f8fe5a491de in build/signing-verification; rebuild hashes can differ. Permanent-key backup and native same-signature acceptance remain open.

## Expanded-design preparation checkpoint

Tag `baseline/original-alpha-0.1.12` resolves to `8dcbdb5a06b36ff9e9858ce4210e565edfcf56f2`. The reconciliation documents add proposals, not expanded runtime features. No production source/assets or artifact identities changed during this documentation milestone. Future Atelier/migration/resident cases are explicitly unrun in EXPANSION_ACCEPTANCE.md; they require new builds and evidence after roadmap review.

## Original-alpha passive-input follow-up

The unchanged installed 0.1.12 subsequently passed two 74-tap guarded navigation/familiar runs, six total Home/resume + force-stop/restart cycles, and a 12-tap modal shielding case. Exact complete state and final save bytes are retained; app-specific logs in the logged repeat/final modal check have no script/fatal markers. ANDROID_QA.md records methods, visual sampling and limits. This adds QA tooling/evidence only: preserved artifact hashes, production source/assets and the original baseline tag remain unchanged; no new export or release approval is claimed.

## Isolated permanent-signature QA artifacts

The ARM non-debuggable QA package uses org.moonburrow.sanctuary.qa and the permanent certificate; actual native first loop and code 13→14 update retention pass. It contains only a staged read-only save-hash reporter beyond the unchanged game. Main data/baseline artifacts remain intact. [ANDROID_RELEASE_QA.md](ANDROID_RELEASE_QA.md) records exact sizes/hashes, source staging, audits, host failure and sampling/acceptance limits.

Normal Build regression output `build/signing-verification/main-after-qa-refactor.apk` is 66,047,621 bytes / SHA-256 `980d6557595484f6db4bf9cb48193875e1a0fbdd01ccc70e00d8f8f4346d9607`; v2/v3/permanent certificate/stable main package/non-debuggable/VIBRATE-only checks pass. Its actual ZIP/project has no QA entry resources or QA feature flag. It is not installed or published. The prior known-good copies/hashes stay authoritative for the preserved original alpha.
