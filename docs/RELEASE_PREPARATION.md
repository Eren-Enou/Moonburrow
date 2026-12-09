# Release preparation (December 8, 2026)

What a Christmas release needs, what is already proven, and what still needs the developer. **Nothing here designates a final release.** No signing identity was created, replaced, moved or copied while writing it.

Related: RELEASE_SIGNING.md (identity and backup procedure), RELEASE_CHECKLIST.md (the gate), ANDROID_RELEASE_QA.md (isolated update evidence), BUILD_VERIFICATION.md (artifact hashes), KNOWN_ISSUES.md.

## 1. Signing

| Item | State |
|---|---|
| Permanent identity | Exists. Certificate SHA-256 `83856845928e552d7c78774c54a3274b2573c647ab3eaa5b0fe7a1ccfc40140a`. Never regenerate it: a new key cannot update anything signed with this one. |
| Where it lives | The Codex MSIX package cache (`…\Packages\OpenAI.Codex_2p2nqsd0c76g0\LocalCache\Local\Moonburrow\Signing`), DPAPI-protected for this Windows user. Claude's builds pass it with `-SigningDirectory`; nothing is copied. |
| Usage | `tools/release_signing.ps1 -Action Verify`, then `-Action Build` (stable package), `BuildQA` or `BuildPlaytest` (isolated packages). Each build checks the exact fingerprint, v2/v3 signatures, non-debuggable flag and the VIBRATE-only permission list. |
| Recovery | **Open, and the most important open item.** The portable backup (`-Action Backup`, prompting for a recovery password) has never been run. Until a backup exists on separate media and has been independently opened, the key exists only on this PC under DPAPI. Losing the PC or Windows profile means no future update can ever install over the gift. The developer must run it personally (RELEASE_SIGNING.md, "Create the portable backup locally"). |

## 2. Package identity and versions

| Package | Purpose | Signer | Notes |
|---|---|---|---|
| `org.moonburrow.sanctuary` | The game | permanent (release builds); **debug `776f7a8d…` on the Moto G today** | Holds the developer's complete 0.1.13 save. Never cleared or overwritten by any tool here. |
| `org.moonburrow.sanctuary.qa` | Isolated update tests | permanent | QA24 installed. |
| `org.moonburrow.sanctuary.playtest` | Fresh/established playtest with a chooser | permanent | Test-only entry scene; never in the shipping package. |

Versioning: `export_presets.cfg` is at 0.3.0 / code 17. A release must use a version code higher than anything installed under the same package. Isolated builds take `-QaVersionCode` and never edit the production preset. Proposal: the gift ships as 1.0.0 with code 100, leaving room below for candidates. The developer decides.

## 3. Install and update paths (decision needed)

- **A fresh phone (the recipient's).** Install the permanently signed APK. Every later update with the same key keeps the save (proven on the isolated QA package: codes 13→14 and 20→24 kept exact save hashes).
- **The Moto G's main install.** It is debug-signed, so Android refuses to update it with the permanent key. The only paths are:
  1. leave it as the developer's own copy and install the gift elsewhere;
  2. uninstall it (**loses its save**);
  3. add a save export/import before switching.

  No tool here will choose option 2. This is the developer's decision.

## 4. Save protection

- Atomic writes with `.tmp` and `.bak`, validation before replacing, and recovery from `.bak` on a corrupt main file. Covered in the suite: persistence, migration and failed-write tests.
- Schema v4 with additive optional fields (journal, follow). Loads v1 (original game) through v4. The complete v1 fixture migrates with all 8 friends and 18 treasures (route probe).
- Every phone tool (`android_playtest.py`, `android_device_qa.py`) checks that the main save is byte-equal and the QA version unchanged after its work, and refuses to touch the main package.

## 5. Offline, permissions and exclusions

- `permissions/internet=false`. The only permission is VIBRATE (haptics, which can be switched off). There are no network calls, accounts, analytics or ads. Fully offline by construction; checked on every build.
- Excluded from every export: `docs/*`, `tests/*` (including the playtest entry and QA reporter), `tools/*`, `test-results/*`, `.tools/*`, and the pilot-v2 study art and its manifest (`assets/keepers/pilot-v2/*`, `content/keeper_portraits_v2_pilot.json`). The host test `test_android_release_isolation.py` enforces the exclusions and the test-only entry points.
- Not shipped: unapproved Pilot v3 art (it lives on `art/keeper-pilot-v3` in another worktree), the cockatiel (absent), and any private photos or tribute material.

## 6. Reproducibility, size and checksums

- Toolchain: Godot 4.5.2-stable with matching export templates in `.tools/`, and Temurin JDK 17.0.4.8. The source commit is recorded with each artifact in BUILD_VERIFICATION.md.
- Godot APKs are not byte-reproducible (zip timestamps and signing), so verify by source commit plus `apksigner` fingerprint rather than by matching hashes.
- Size: about 67 MB (playtest 20 is in BUILD_VERIFICATION.md), mostly painted art and audio for two ABIs (armeabi-v7a and arm64-v8a). Proposal: arm64-only would roughly halve the native library share. The Moto G is arm64, but a recipient's phone must be checked first.
- Checksums: SHA-256 of every artifact goes in BUILD_VERIFICATION.md. For the release, archive the APK, its SHA-256, the source commit and the install instructions together (checklist item).

## 7. Install instructions (draft for the gift)

1. On the phone: Settings › Apps › Special access › Install unknown apps: allow the app you will open the APK with (Files, for example), then turn it back off afterwards.
2. Copy `Moonburrow-<version>.apk` to the phone and open it. Install.
3. Open Moonburrow. It needs no account, no internet and no setup.
4. Updates: install a newer APK signed with the same key over the top. Progress stays. Never uninstall first.

## 8. What still blocks a release (owner)

1. Portable key backup, verified on separate media (developer, personally).
2. The install-path decision for the Moto G's debug install (developer).
3. Final art approval and integration of approved Pilot v3 pieces (art review, then Claude).
4. Human playtest of new-player pacing and enjoyment (developer or recipient stand-in). Not claimable from bots.
5. A final release build at the chosen version, its checksum, and a same-signer update check on the target phone (Claude, after 1–4).
6. Freeze on December 20; December 21–23 regression; December 24 final artifact (schedule in CURRENT_GOAL.md).
