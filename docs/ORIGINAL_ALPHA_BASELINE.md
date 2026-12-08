# Original playable alpha baseline — 0.1.12

Baseline tag: `baseline/original-alpha-0.1.12`. The tag records the implemented original feature set and completed current Android test cycle. **Final release acceptance is incomplete**: human pacing/enjoyment/creative approval, broader interruption/rapid-input checks and permanent-signature device acceptance remain open. No Atelier/expanded sanctuary system is implemented at this baseline.

Production gameplay source is3b0466c; subsequent baseline commits contain evidence, fixtures and signing tooling. Full machine-readable artifact identities are in original_alpha_baseline.json. Preserved local files are under ignored `build/baselines/original-alpha-0.1.12/`. Copies were hash-checked and never overwrite a differing baseline. The debug ARM APK is the known-good physical-runtime artifact. The permanently signed candidate is inspected, but has not been installed; do not confuse these statuses.

## Verified implementation and physical evidence

Godot4.5.2 Compatibility; offline portrait720×1600 Moto G5G(2022), Android13/API33/Mali-G57 MC2. Actual intro/guide, forage/merge/store/harvest, eight recipes/familiars, five milestones, all18 decoration purchases/placements, slot replacement/removal, all eight found profiles and NEW acknowledgements pass. The unknown Morel silhouette was separately observed before collection. Real Android Back, Home/resume, force-stop/relaunch and two same-signer debug version updates retain progress. Final test save has8familiars/18decor/7slots,16Dust, no unread markers; it was preserved, then the own app was stopped and save retention rechecked. No phone data clear, uninstall or unrelated-app/private-data access.

Two device-found defects are fixed: Android Back auto-quit(0.1.11) and blocked card/button touch drags(0.1.12). The latter has193 injected-event checks with controlled failing variants and actual phone swipe/ordinary-tap verification. Current headless suite also passes the11-check physical-v1 fixture oracle, all domain/save/progression/asset/audio/input tests and separate-process restoration. Native/package scope is detailed in TESTING.md and BUILD_VERIFICATION.md.

## Performance observations

Full-room run:600.922s/21samples,8familiars,18owned decor,7occupied slots, motion enabled, one PID and unchanged full save. PSS223521–233947KiB(218.28–228.46MiB), first233947/last225755; RSS333344–341568KiB. Recent frame windows84.508–89.279presentations/s, worst sampled interval44.810ms on nominal90Hz. These are short ring windows sampled every30s; queries may perturb rendering. This is not continuous tracing, sustained interaction/thermal certification or a leak-free guarantee. Earlier one-familiar/full-board600.875s result remains separately recorded.

## Reproduce and continue safely

Use tagged source with the documented engine/JDK/SDK, `tools/run_checks.ps1 -Render` for a full rendered regression and `android_device_qa.py`/`android_collection_probe.py` for guarded real input. The current complete schema-1 oracle is tests/fixtures/android_complete_v1.json; preserve it when designing migrations. It contains game catalogue IDs/settings only, no personal or device identifiers. Its load/save/backup and no-repeat-milestone checks pass. Keep paired transport discovery dynamic and respect AGENTS.md device boundaries.

All art/audio approvals are provisional. Automated114-action collection reachability is not measured human playtime; several-hour enjoyment is unproven. The baseline protects working gameplay while the expanded roadmap is reviewed, and does not silently waive remaining original release gates.
