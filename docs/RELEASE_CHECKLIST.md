# Christmas release gate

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
- [ ] Actual permanently signed device install/update while preserving the existing debug test progress.

The final-build gates above remain open until tested on the accepted gift artifact. Expanded-scope requirements will be reconciled separately before implementation.
