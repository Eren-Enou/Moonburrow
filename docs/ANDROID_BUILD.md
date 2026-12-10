# Android builds, signing and updates

Source status: 0.2.1/code16/schema2, with a complementary animal creator and a coordinated Keeper portrait compositor/art pilot. The main phone/known-good main artifact remains 0.1.13/schema1; isolated QA19/20 add the art-only portrait viewer, not a saved Keeper editor. See BUILD_VERIFICATION.md/ANDROID_QA.md for current hashes and limits. No shipping release or main permanent-signer transition is implied.

Fresh project imports now use editor/import/use_multiple_threads=false after repeated Windows font-import failures. Two separate fresh QA19/20 builds completed with that mitigation; root cause remains unproven. release_signing.ps1 retains redacted import/export output even on native nonzero exit. Do not suppress a failed import to obtain an APK, and preserve immutable artifact names. The change is editor/build configuration, not runtime thread behavior.

Before automated device/build commands, claim the exclusive session described in [AGENT_HANDOFF.md](AGENT_HANDOFF.md). Examples use the codex owner; substitute claude/manual for your actual owner. Never overlap agents.

## Current feasibility

Godot 4.5.2 standard, prebuilt APK template export (Gradle disabled). The initial 0.1.0 debug APK exported on December 7, 2026; its apksigner check verified v2/v3, and aapt reported `org.moonburrow.sanctuary`, version 0.1.0/code 1, minimum API 24 (Android 7.0), target API 35, ARMv7 and ARM64, portrait and VIBRATE only. No INTERNET, storage, camera, microphone, contact or location permissions. A Moto G 5G (2022) is now connected through paired wireless ADB; the original full collection/decor/profile cycle and debug update retention pass. Final human/shipping-package acceptance remains outstanding. Isolated software-emulator attempts did not produce a usable Android session; see ANDROID_QA.md.

Current review build is **0.1.13/code 14** with the same package, SDK/architecture/permission settings and development signing certificate. The original 0.1.0/code 1 APK is preserved as `build/update-fixture/moonburrow-0.1.0-debug.apk`. Exact current checksums and certificate comparison are recorded in BUILD_VERIFICATION.md. Save schema remains 1 and saved IDs remain stable. Optional ambience defaults silently for old saves without load-time rewrite. Actual 0.1.10→0.1.11, 0.1.11→0.1.12 and 0.1.12→0.1.13 debug updates retained the complete main save; the older 0.1.0 fixture and shipping-package permanent-key transition remain separate unexecuted cases. A distinct non-debuggable permanent-key QA update chain now passes; it does not replace that transition.

Reference: [Godot 4.5 Android export](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_android.html). The Windows workstation has JDK 17 at `C:/Program Files/Eclipse Adoptium/jdk-17.0.4.8-hotspot`. Ignored `.tools/android-sdk` contains platform-tools 37.0.3, build-tools 35.0.0 and Android platform 35. Matching Godot export templates are installed in the user's Godot export_templates directory. SDK command-line tools and an API35 x86_64 emulator image are now installed for runtime QA. NDK/CMake are not installed: they are not needed for prebuilt, non-Gradle APK export. Install the full documented toolchain if enabling custom/Gradle builds later.

## Debug export on this workstation

```powershell
$env:JAVA_HOME='C:\Program Files\Eclipse Adoptium\jdk-17.0.4.8-hotspot'
python tools/agent_session.py run --agent codex -- .tools/godot/Godot_v4.5.2-stable_win64_console.exe --headless --path . --export-debug Android build/moonburrow-debug.apk
.tools/android-sdk/build-tools/35.0.0/apksigner.bat verify --verbose build/moonburrow-debug.apk
.tools/android-sdk/build-tools/35.0.0/aapt.exe dump permissions build/moonburrow-debug.apk
```

If setting up another computer, install matching official templates, JDK and SDK first. Optional local bootstrap helpers `tools/fetch_templates.py` and `tools/bootstrap_android_sdk.py` download official packages; they are setup tools, never runtime dependencies. Configure editor Android SDK/Java paths. `tools/configure_android_cli.gd` sets local workstation paths when run with `--headless --editor --script`; update paths for a different machine. No global PATH changes were made.

Local `.tools/debug.keystore` is a conventional Android development key, excluded from Git. It is not the permanent release identity. Never regenerate a shipping key casually. A debug-to-release signer change does not install as an ordinary same-package update: do not gift the debug build as if it were the final release.

## Preflight: what stops a build (Dec 10)

`tools/release_signing.ps1` runs `tools/preflight.py` by itself, three times:

| When | What stops it |
|---|---|
| Before anything is copied | A game file changed or not in Git. A picture, sound or font that the content, scripts or scenes name and that is missing, spelled with other capitals, or left out of the export. A picture without import settings, or with ones that would damage it (dye masks most of all). A wrong package, version code, permission or backup setting. Signing material, the recipient's name or unapproved content. A full suite that has not passed on exactly this game |
| After the copy is imported | The copy itself, started headless: content rules, every picture, the shipped ledger, a new sanctuary and a v1 one on every page, the original bytes kept |
| After export | The APK against its sources, file by file |

Playtest 30 (new art on disk, not in Git) fails at the first. `-AcceptUnverified`
skips only the suite's pass, only for the isolated packages, and says so.

```powershell
python tools/preflight.py source --variant playtest --code 41   # at any time, a few seconds
python tools/preflight.py package ../Moonburrow-Art              # art waiting elsewhere, read only
```

**When Codex's painted package arrives:** `preflight.py package` on its
checkout, then `tools/keeper_candidate_check.gd` (KEEPER_ART_INTEGRATION.md
§8). Neither copies or changes anything. The swap itself still waits for the
developer. New content that is ready to ship is added to the ledger with
`tests/content_ledger_test.gd -- --update`, which only ever adds.

## Permanent release identity — created locally, backup pending

A new RSA-3072 identity was created privately after the developer confirmed a new keystore was needed. Use tools/release_signing.ps1 -Action Verify or Build; do not rerun New or replace the key. Full fingerprint, DPAPI/ACL protection, candidate status and the interactive portable backup procedure are in RELEASE_SIGNING.md. Backup/recovery on separate storage and final shipping-package acceptance remain open; isolated permanent-key QA installation/update now passes. The standard environment overrides are:

- `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`
- `GODOT_ANDROID_KEYSTORE_RELEASE_USER`
- `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`

Do not commit these values or the key. The permanent public certificate SHA-256 is 83856845928e552d7c78774c54a3274b2573c647ab3eaa5b0fe7a1ccfc40140a. A non-debuggable signed 0.1.12 candidate was built and inspected, not installed or published. The current on-phone debug signer differs; preserve its progress and do not uninstall to bypass that boundary.

```powershell
python tools/agent_session.py run --agent codex -- .tools/godot/Godot_v4.5.2-stable_win64_console.exe --headless --path . --export-release Android build/moonburrow-release.apk
```

Run signature and manifest checks on the actual final APK. Archive release source commit, APK checksum, version/code and signer fingerprint in a private release record. Do not change package ID, signer or content identifiers after gifting.

## Install, test and update

Enable USB debugging on a compatible phone and authorize the computer, then run `adb devices`. Install with `adb install build/moonburrow-debug.apk` for a fresh debug test; create progress; later use `adb install -r path/to/same-signer-newer.apk` to update. For private sideloading, transfer the release APK and allow installation from the chosen file application when Android asks. No Play Store account is required. Revoke that installation permission afterward if desired.

Verify intro → Button → decor → close/reopen, airplane mode, Android Back, suspension/force-close and several portrait aspect ratios. Update a progress-bearing installation and confirm board, collection, economy, placement and settings exactly survive. **Do not uninstall** to resolve an update error: uninstalling can erase private save data. Check signer/package/version first. Increase `version/code` on every distributed update; preserve versioned save migration support.

Release checklist remains incomplete until installation and same-signer update are verified on real hardware. No manual player-facing export/import exists yet; preserve app data and keys accordingly.

For the prepared debug update pair on a test phone: install `build/update-fixture/moonburrow-0.1.0-debug.apk`, create a partly merged board, discover Button and place a decoration; close/reopen and record the exact state; then run `adb install -r build/moonburrow-debug.apk`. Confirm version 0.1.10, identical board/pantry/currency/familiars/placements/settings and the new artwork, slot composition and illustrated discovery/Forage scenes. Do not uninstall between builds. This procedure is prepared but has not been executed on a phone.

An additional Android Emulator QA preset exports x86_64-only development artifacts without replacing the ARM phone APK. Prepared same-signer 0.1.0/0.1.10 emulator variants, hashes, host limitations and test steps are in [ANDROID_QA.md](ANDROID_QA.md). Native installation and update preservation have not been executed for the x86_64 emulator fixtures.

## Isolated physical release QA

Use `tools/release_signing.ps1 -Action BuildQA` and `tools/android_release_qa.py` for the separate ARM Moonburrow QA application. [ANDROID_RELEASE_QA.md](ANDROID_RELEASE_QA.md) documents actual code 13→14 permanent-key retention, first-loop/decor evidence, guarded commands and artifact identities. Production project/presets remain unchanged, the main debug save stays byte-identical, and the test-only reporter is absent from normal gift exports. No root, private-file bypass, extra storage/network permission, uninstall or data clear is used. Do not equate this isolated instrumented package with final shipping-package or performance acceptance.
