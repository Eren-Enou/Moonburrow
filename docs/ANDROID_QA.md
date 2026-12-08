# Physical Android QA — December 8, 2026

## 0.1.12 touch-scrolling correction and full catalogue

The 0.1.11 content-swipe issue below is now fixed and physically verified: card panels, buttons, room/familiar portraits and settings toggles pass gestures to their ancestor scroller; 12 logical pixels distinguish a drag from tap jitter. Sliders retain their own input handling. Real button-origin and card-origin swipes visibly move Decor without changing the save; ordinary placement and purchasing still work.0.1.11→0.1.12/code13 install-r retained all eight familiars and existing settings exactly.

All 18 decorations have now been bought and placed through actual input, with slot replacement retaining ownership. Mirror/Star Lantern removal and re-placement are also verified. The full save has 8 familiars, 8 recipes, 5 milestones, 18 owned decorations, 7 occupied slots and 16 Dust. Two coordinate misses stopped on unchanged state: repeated Star placement after a card resize, and a Terrarium purchase using a capture taken before swipe inertia settled. Re-observed coordinates succeeded. Allow inertia to settle; do not reuse positions after content height changes. No injected resources, save writes, uninstall or clear.

The completed collection survives actual force-stop/absent PID/fresh process and Home/resume with exact full semantic state. Reduced motion was switched off through the real Settings toggle for the next animated-room probe; only that field changed. Activity timings COLD 809 ms / HOT 43 ms are not full game-ready measurements. The first lifecycle verifier treated pidof's expected exit 1 for an absent process as a transport failure; the helper now explicitly returns None for that exact case. Verified absence, then resumed the same test from its saved checkpoint without repeating the toggle.

The animated full-room 600 s probe is currently running, not passed. Human quality, all-profile and broader device acceptance remain separate. See BUILD_VERIFICATION.md for current hashes and precise desktop regression scope.

Initial native QA now passes on the authorized Moto G over paired **wireless ADB**. This is ongoing development evidence, not complete release acceptance. Public machine-readable results: [android_device_results.json](android_device_results.json). Raw screenshots, own-app saves/logs and probe samples remain ignored under `.tools/android-qa`; unique serials, endpoints and pairing codes are omitted from Git.

## Full roster continuation — 0.1.11

All eight familiars and eight recipes are now obtained through actual phone forage/merge/store/brew/altar input, with all five milestones and751Dust after Nyx (includes earlier mirror purchase and1Dust harvest). Button came from the prior fresh0.1.10 first loop; this continuation started with Button/prepared Dreamcap Tea, so it is not a new fresh-run timing. Captured the completed Home. `android_collection_probe.py` checks full save state after every saved action and retains app-only evidence. Run `python tools/android_collection_probe.py midnight_macaron` to prepare an unlocked recipe's pantry through input; `--brew X Y`, `--altar X Y` and decor actions require newly observed button coordinates, not assumed fixed scroll positions. The measured Forage profile refuses displays other than720×1600; ADB addresses remain dynamic.

Full decoration and profile checks continue. Content/button drag scrolling exposed a0.1.11 regression; source correction is in progress and needs a physical update/retest. A test-coordinate miss on repeated Star Lantern placement stopped safely with unchanged progress. Do not call either issue a passed workflow.

## Connected device

Motorola Moto G 5G (2022), device austin, Android13/API33, security patch2025-02-01; hardware mt6833; ABI arm64-v8a/armeabi-v7a/armeabi. Actual Godot Compatibility renderer reports ARM Mali-G57 MC2/OpenGL ES3.2. Display720×1600 at280dpi, nominal90Hz (11111111ns). Physical memory3748440KiB; available1267864KiB at inspection. Data filesystem52074464KiB, available31211880KiB. These free values fluctuate and do not prove runtime headroom.

Pairing succeeded and `adb devices -l` confirmed authorization. Pair and connect ports differ; mDNS discovers the current connection service. The USB cable currently charges only. No further physical interaction is required while the paired transport stays available. If it expires, request a fresh pairing endpoint/code rather than storing credentials. Godot editor setting shutdown_adb_on_exit=false prevents exports from killing the ADB server.

## Actual physical checks

| Case | Observation |
|---|---|
| Native install/start | ARM0.1.10 fresh install then0.1.11/code12 update succeed; actual Mali renderer starts. First Activity COLD TotalTime1703ms, later warm-cache COLD808ms; not full game-ready timings. |
| Intro/tutorial | Story/field guide screenshot inspection shows readable text and pinned actions at720×1600. Human comfort/readability judgement remains separate. |
| First loop | Real ADB taps forage twice, merge, store Moonleaf, craft Clover Biscuit, discover Button. Save confirms Button,25Dust, two milestone IDs and tutorial 6. |
| Decor/Grimoire | Buy Crescent Mirror for15Dust, placewall, remove/re-place without losing ownership/currency. Found profile NEW acknowledgement persists; unknown Morel renders flat silhouette on Mali. |
| Save/lifecycle | Mixed three-family board, pantry, unsummoned Dreamcap Tea, Button, mirror, Dust and settings retain exact semantic JSON across force-stop/relaunch. Home/resume retains process/save; HOT Activity timing47ms. |
| APK update | Actual install -r0.1.10→0.1.11 preserves complete main save before/after install. Existing music0.2/SFX0.55, reduced-motion/haptics true remain; missing ambience loads silent without rewriting. Native slider0.35 adds only the new setting. No uninstall/data clear. |
| Back regression | Baseline Back from a profile terminated the app. Fixed SceneTree quit_on_go_back=false. Six physical key events now route Settings→Home, found/unknown profile→journal, journal→Home, Home→exit prompt and prompt dismissal, with same PID and unchanged save. |
| Full board | Fill30slots through repeated guarded forage taps; extra forage rejected with unchanged save. Harvestone gives1Dust, refill succeeds; force-stop retains full board/settings/progress. This burst is not a measured simultaneous multitouch test. |
| UI hierarchy/logs | Godot exposes Surface/View rather than native Control labels. Used screenshots plus save assertions. App-PID logs show no GDScript/fatal errors in final run; nonfatal OEM audio/libmagtsync diagnostics occur. |
| Offline boundary | APK has no INTERNET permission and game has no runtime services. Wireless remained on for ADB; radio-off behavior has not been tested. |

## Scoped ten-minute performance probe

`android_idle_probe.py --seconds 600 --interval 30 --label full-board-one-familiar` completed600.875s/21samples, one PID, unchanged semantic save. Fixture:30occupied board slots, one familiar, reduced motion true; music0.2/ambience0.35/SFX0.55. PSS223070–230754KiB (217.84–225.35MiB), first223070/last229451; RSS327752–336920KiB. No crash or unbounded growth is demonstrated within this sampled scenario; this is not a guarantee against leaks.

Recent app-surface ring windows sampled82.668–86.513presentations/s; worst sampled interval55.996ms. Windows cover roughly1.4–1.5s each, not the entire ten minutes. Android13 FrameTracker columns are desired/actual-present/frame-ready; use actual-present and exclude zero/pending fences. Query overhead may perturb frames. This is neither a continuous frame trace nor input-latency/full-content/thermal acceptance. The original full sample report remains local and a sanitized summary is tracked.

## Repeatable commands and boundaries

```powershell
python tools/android_device_qa.py discover
python tools/android_device_qa.py devices
python tools/android_device_qa.py pair IP:PAIR_PORT
# Code is privately prompted, never put into a command or tracked file.
python tools/android_device_qa.py connect IP:CONNECT_PORT
python tools/android_device_qa.py inspect
python tools/android_device_qa.py install build/moonburrow-debug.apk
python tools/android_device_qa.py launch
python tools/android_device_qa.py capture checkpoint
python tools/android_device_qa.py save
python tools/android_device_qa.py memory
python tools/android_device_qa.py logcat
python tools/android_idle_probe.py --seconds 600 --interval 30 --label idle
```

The helper chooses the unique authorized Moto transport (preferring one mDNS alias), or accepts global --serial / MOONBURROW_ADB_SERIAL. Guards refuse capture/input outside foreground Moonburrow or on an active keyguard, reject out-of-screen coordinates, and check APK package identity before install-r. Save reads use only Moonburrow's own debug sandbox; update compares full semantic main JSON and halts on mismatch without restoring/clearing. No unrelated app operations, personal file/account access, root, reset, bootloader changes or global settings. Pair wrapper's private prompt is implemented; original successful pairing used direct ADB, so no repeat-pair result is claimed.

## Outstanding acceptance

Run full eight-familiar/all-decor touch/scroll workflows and maximum-room repeated effects/performance; assess phone readability/safe areas, actual audio/haptics, enjoyment and pacing with a human. Test external audio interruptions, explicit radio-off use when transport permits, final signed APK and permanent-key update retention. Debug update success does not satisfy permanent-release-signature acceptance. Do not overwrite the existing phone save to create fixtures; isolate fixture profiles first.

## Historical emulator preparation (superseded device availability)

The following December7 record explains earlier host failures and prepared fixtures. Statements that no phone was connected describe that earlier checkpoint only; commands using the older fixture remain unexecuted plans, not current results.

# Android runtime QA preparation — December 7, 2026

Runtime verification is **not passed**. The workstation has no connected phone, firmware virtualization is disabled, and no usable hypervisor is installed. Google Emulator 37.3.10 software-mode attempts either exited with native access violation `0xC0000005` or stalled before ADB became usable. The stalled process had unchanged CPU time, an offline ADB transport and an unresponsive console; it was explicitly stopped. Archived stable Emulator 35.4.9 also exited with `0xC0000005`. No game installation or guest save was created. These failures establish a host test limitation, not an app defect or successful Android test.

The developer has identified a 4 GB RAM / 64 GB storage phone, currently charging after inactivity. They will enable USB debugging and connect it when operational. Continue independent development rather than waiting. Once connected, record actual Android/API/ABI/display/GPU information; check app memory at first loop and full roster/decor, repeated effects, scrolling, a ten-minute idle, sound/haptics, pause/force-stop, offline behavior and same-signer ARM update retention. Storage capacity and the desktop image estimate do not prove runtime headroom.

## Prepared test artifacts

The new **Android Emulator QA** export preset changes only the Android ABI to x86_64, plus its preset name/runnable flag/output filename. Package, SDK settings, game content, signing identity and version match the corresponding ARM build. This preset is for an x86_64 virtual device; the ARM review APK remains the phone artifact.

| Test artifact | Source | Bytes | SHA-256 |
|---|---|---:|---|
| `build/update-fixture/moonburrow-0.1.0-emulator-debug.apk` | isolated 688ca68 checkout, QA preset added locally | 36,626,827 | `e7b95fb1eb281d13924edbe71d33bcb2646d0d8be1c9b60a609e91accac073d6` |
| `build/moonburrow-emulator-debug.apk` | current 0.1.10 game source, QA ABI preset | 45,448,985 | `cd87c1a65fc5c0e72dfca377bcb0f800ee1f1ec60b88810aee33b037495fe269` |

Both verify with the existing debug certificate SHA-256 `776f7a8de892623cbbdb36661c16cff032ad0745d76a5051ef3c55b8826b2085`, package `org.moonburrow.sanctuary`, launch activity `com.godot.game.GodotApp` and x86_64 only. Versions are 0.1.0/code 1 and 0.1.10/code 11. Extracted catalogues match their exact source revisions. The old QA catalogue also matches the preserved original ARM 0.1.0 artifact. This pair is a **rebuilt ABI variant**, not the original phone-update pair. The original ARM baseline remains unchanged; the current ARM review APK is refreshed to the matching 0.1.10/code 11; see BUILD_VERIFICATION.md.

The isolated baseline lives at ignored `.tools/android-update-baseline`. Its initial cold import ended unsuccessfully at font import. Font source hashes and import settings matched the current project; copying the matching same-engine font import cache into the isolated checkout allowed a complete import/export with exit 0. No source/artwork was substituted, and the fixture contains no fallback to the working project. It is retained for reproducibility, not committed.

## Local setup

`tools/bootstrap_android_emulator.py` resolves Google's stable Windows SDK metadata, downloads emulator/command-line tools/API35 default x86_64 image, verifies archive sizes and SHA-1, checks extraction paths, and installs under `.tools`. Re-running it checks installed revision identity. It does not enable firmware virtualization, install a hypervisor driver, change Windows features or alter global PATH. SDK Manager may need to register emulator metadata after direct archive extraction; this was executed successfully here.

```powershell
$env:JAVA_HOME='C:\Program Files\Eclipse Adoptium\jdk-17.0.4.8-hotspot'
python tools/bootstrap_android_emulator.py
$moonSdk=(Resolve-Path .tools/android-sdk).Path
.tools/android-sdk/cmdline-tools/latest/bin/sdkmanager.bat --sdk_root=$moonSdk emulator
tools/start_android_qa.ps1
```

`start_android_qa.ps1` first runs the real `-accel-check` and refuses to launch without a usable hypervisor. That guard was executed and fails as expected on this host. Once acceleration is available, it creates a task-local AVD if needed and runs it in the foreground without a window, audio or snapshots. The create/start branch after the guard has not run here; the existing isolated 540×960/API35 AVD was created separately with AVD Manager. Audio listening and phone performance remain separate checks.

Google's [acceleration requirements](https://developer.android.com/studio/run/emulator-acceleration) describe AMD SVM/firmware virtualization and Windows Hypervisor Platform. Current emulator help marks software CPU emulation unsupported; the explicit opt-in was tried only diagnostically. The [official archive](https://developer.android.com/studio/emulator_archive) supplied 35.4.9, with verified SHA-256 `8f0ead88560cb1841ddb38681669b33bbf71c39081b1cc0ada6c56d6aad2cb6f`. Neither firmware nor Windows features were changed. A compatible USB-debugging phone is another test path, described in [Android's device guide](https://developer.android.com/studio/run/device).

## Execute when a device is ready

Use an explicit device serial from `adb devices -l`. On a fresh isolated x86_64 AVD, install the old QA APK, launch, and use actual touch events to complete the first loop. Keep a mixed board, pantry ingredients, Button, a purchased/placed decoration and changed settings. Capture the private save through `run-as` on this debug build, plus screenshots/logcat and device/API/ABI information. Find the actual save under the app's private files; do not assume a path without checking.

```powershell
.tools/android-sdk/platform-tools/adb.exe -s emulator-5554 install build/update-fixture/moonburrow-0.1.0-emulator-debug.apk
.tools/android-sdk/platform-tools/adb.exe -s emulator-5554 shell am start -W -n org.moonburrow.sanctuary/com.godot.game.GodotApp
# Play, close/reopen, record exact progress, then update without uninstalling.
.tools/android-sdk/platform-tools/adb.exe -s emulator-5554 install -r build/moonburrow-emulator-debug.apk
```

After updating, confirm the higher version, successful native startup and identical full save state, then exercise the new art/UI. Test Android Back, Home/resume, force-stop/reopen, offline operation, mute/settings, full board and rapid touches. Inspect startup/discovery/layout captures and errors. Never uninstall to work around a signer/version error. On a phone use the preserved ARM pair instead. An emulator pass will be recorded separately from physical touch, haptics, cutouts, thermal/battery/performance and permanent-release-key update acceptance.

## Closed original-alpha cycle — final0.1.12 result

The animated full-room probe completed600.922s with21samples,8familiars/18owned decorations/7occupied slots, reduced_motion=false, one PID and unchanged full save. PSS223521–233947KiB, first233947/last225755; RSS333344–341568KiB. Recent app-surface windows84.508–89.279presentations/s, worst sampled interval44.810ms; these are sampled windows, not continuous tracing or thermal/battery acceptance. All eight found profiles were then opened, captured and inspected; exact full-save assertions allow only the requested NEW acknowledgement, and real Back closes each. The current app-PID log contains no GDScript/fatal errors. Apparent missing leading A glyphs in repeated image previews were disproved by exact matching176-bright-pixel leading-glyph patches in Button/Hex/Cinder/Velvet captures; no font defect was introduced or claimed.

The final app-only save was preserved, own app stopped, absent PID confirmed and complete acknowledged collection rechecked. Current cycle is closed; earlier “running”/“pending full catalogue” statements are historical checkpoints. Known-good files and tag/limits are in ORIGINAL_ALPHA_BASELINE.md and original_alpha_baseline.json. Human quality, broader rapid-input/external interruption, radio-off and permanent-signature acceptance remain open. No current critical runtime defect is known in the exercised flows; untested cases are not passed.
