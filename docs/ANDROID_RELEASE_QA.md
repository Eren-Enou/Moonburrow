# Isolated permanent-signature Android QA

Build reliability update: serialized project resource imports mitigated the observed fresh Windows font-import crash in two independent QA19/20 builds. Source .gdignore keeps documentation review images outside engine import. Redacted native import/export logs are saved before nonzero-exit throws; two synthetic credential-log tests pass without loading the private identity. See DECISIONS.md/KNOWN_ISSUES.md for evidence and remaining uncertainty.

## Atelier diagnostic transport checkpoint — December 8

Connected source e0e510b is packaged as 0.2.0 QA17 (permanent identity, non-debuggable, VIBRATE only), installed over QA16 with unchanged committed v1 byte/semantic hashes and unchanged protected main bytes. Its new read-only visible-control geometry drives guarded real ADB input through tools/android_atelier_qa.py; it never invokes gameplay methods or writes game state. Native expanded gameplay/migration results are recorded separately as the cycle runs.

QA16 installed/launched but its enlarged JSON oracle exceeded Android's log-line limit. QA17 uses numbered bounded base64 chunks (700 characters), validates complete sequences and supports Unicode. The host can recover only QA16's complete hash prefix for a safe update; truncated UI is explicitly unavailable and no migration version is inferred. Legacy projection normalizes version as a JSON float to match the old canonical hash. Default updates still require exact hashes; --allow-v1-migration additionally permits only v1→v2 with equal legacy projection and exact .v1-original bytes.

QA16 export/signature/package checks passed, but its final host checksum report failed because Get-FileHash was unavailable; the helper now streams SHA-256 through .NET. QA17 build then completed with exit0 and fingerprint/permission checks. One fresh stage import reported Unicode/font-import errors and was stopped; a separate fresh retry completed cleanly. This intermittent host importer issue is not claimed resolved. Logs/stages remain ignored and preserved. Host safety suite now has 39 passing tests, including chunk/Unicode/conflict/truncated-prefix cases; reporter parse check passes.

Before automated device/build commands, claim the exclusive session described in [AGENT_HANDOFF.md](AGENT_HANDOFF.md). Examples use the codex owner; substitute claude/manual for your actual owner. Never overlap agents.

December 8, 2026. **Executed original-alpha QA, not expanded gameplay or final gift acceptance.** The main debug installation and its complete collection remain intact. A separate `Moonburrow QA` application uses `org.moonburrow.sanctuary.qa`, the permanent certificate and a non-debuggable release engine. Both applications are stopped at this checkpoint.

## Build boundary and provenance

`tools/stage_android_release_qa.py` copies tracked production inputs into a new ignored .tools project. It never edits the original project or export presets and refuses an existing destination. The copy changes only its entry scene, package/launcher label, QA feature and chosen Android version code. A source manifest beside the stage records 262 input hashes, source HEAD and the test-entry hash. No signing material, personal source documents, test saves or caches are copied as inputs.

The copy uses current working bytes of tracked/indexed production files; input hashes identify those bytes beyond HEAD alone. Stage intended new production files in Git before building a pre-commit QA artifact. Untracked references and credential extensions are not silently pulled into a fixture.

The test-only entry instantiates the unchanged main scene. Every half second it reads the committed QA save and reports a canonical semantic SHA-256, raw UTF-8 file SHA-256 and a small progress summary to its own process log when the result changes. It never writes/grants/resets state. It requires the QA export feature and a release engine. This diagnostic polling is additional work: this package is not a shipping performance benchmark.

`release_signing.ps1 -Action BuildQA` reuses the existing private permanent identity; it does not generate/rotate keys. It stages, completes a separate headless import, exports, verifies v2/v3, permanent fingerprint, isolated package, non-debuggable status and VIBRATE-only permissions. Defaults derive the version name/code from production; supply a higher `-QaVersionCode` for an update. An existing QA output is refused. Logs remain redacted and caller signing environment is restored.

The normal Build path remains the production package. A regression export was inspected: no qa_runtime entry resources and no moonburrow_qa feature in its packaged project. Both QA APKs have those resources/feature. No tests/tools/.tools resources or private signing filenames are present in the three audited APKs. Streaming checks of their decompressed entries and nine relevant build logs found no actual signing password.

## Actual artifacts

| Local ignored artifact | Bytes | SHA-256 | Result |
|---|---:|---|---|
| `build/release-qa/moonburrow-0.1.12-qa-13.apk` | 66,052,076 | `8e11c0cf81d51c33d986c277a5c2cef7833a57ebabffd5af0b291de2ad76188a` | Fresh physical QA install/first loop |
| `build/release-qa/moonburrow-0.1.12-qa-14.apk` | 66,052,076 | `842daf04003c98fae000bc4458128540fb845266da3e5dafa9c5ff2e3fd5f275` | Same-key physical update retains committed save |
| `build/signing-verification/main-after-qa-refactor.apk` | 66,047,621 | `980d6557595484f6db4bf9cb48193875e1a0fbdd01ccc70e00d8f8f4346d9607` | Normal Build regression, inspected only; not installed |

All use the permanent certificate recorded in [RELEASE_SIGNING.md](RELEASE_SIGNING.md). The original known-good artifacts/tag in [ORIGINAL_ALPHA_BASELINE.md](ORIGINAL_ALPHA_BASELINE.md) remain unchanged.

## Executed Moto G route

1. Installed code 13 alongside the main debug app. Its read-only oracle reports release engine/non-debug build and initially no committed save. Captured/inspected opening story and field guide.
2. Used actual controls to forage two sprouts, merge, store Moonleaf, brew Clover Biscuit and place it at the altar. Committed summaries confirm ingredient consumption, one recipe, Button, two milestones and 25 Dust. No grants or save injection.
3. Bought Crescent Mirror for 15 Dust and placed it in the wall slot. The committed fixture has Button, mirror ownership/placement, 10 Dust, completed tutorial, unchanged fresh settings, empty board and consumed ingredient/offering.
4. Performed non-destructive code 13→14 install-r with the same permanent signer. Pre/post committed-file byte SHA-256 is `609f02e640174be08e6c921ed3cf753b0cf9f0c723cd46d323f40c191c099420`; semantic SHA-256 is `3b814e362aa712a0d0a8fa12153038436b00d9eae5a226e55822f6827a032d34`. Both match across the actual update. Captured/inspected restored Button/mirror room.
5. Two Back events retain process/state; Home/resume retains PID and semantic state. Force-stop verifies absent QA process, then relaunch restores the committed fixture. The post-restart app-PID log has no script/fatal markers. Final stop leaves both QA and main processes absent.
6. Main foreground guard rejects the QA activity on the actual device; exact package boundaries prevent the shared name prefix from authorizing the wrong capture/input. Main save remains byte-identical throughout, SHA-256 `4ec175b5931cc4342bbb684ed9164de0cfc1217b1481a5f397243dbf87ed0c76`.

The main save was read only through its authorized debug sandbox. No run-as access was attempted for the non-debuggable QA save; its hashes come from the test-only application reporter. No uninstall, data clear, unrelated app/personal files or global device setting changes occurred.

## Reuse

Python 3.9+, JDK 17, existing SDK and matching Godot 4.5.2 templates are required. Use fresh observed coordinates; this tool does not locate UI controls automatically. Endpoint discovery is dynamic; `--serial` can select the current authorized transport. Pairing codes/addresses are not stored.

```powershell
python tools/agent_session.py run --agent codex -- powershell -NoProfile -File tools/release_signing.ps1 -Action BuildQA -JavaHome 'C:\Program Files\Eclipse Adoptium\jdk-17.0.4.8-hotspot' -QaVersionCode 13
python tools/agent_session.py run --agent codex -- python tools/android_release_qa.py install build/release-qa/moonburrow-0.1.12-qa-13.apk
python tools/agent_session.py run --agent codex -- python tools/android_release_qa.py launch
python tools/agent_session.py run --agent codex -- python tools/android_release_qa.py capture observed-screen
python tools/agent_session.py run --agent codex -- python tools/android_release_qa.py oracle
# Actual touches use observed centers:
# python tools/android_release_qa.py tap X Y
python tools/agent_session.py run --agent codex -- powershell -NoProfile -File tools/release_signing.ps1 -Action BuildQA -JavaHome 'C:\Program Files\Eclipse Adoptium\jdk-17.0.4.8-hotspot' -QaVersionCode 14
python tools/agent_session.py run --agent codex -- python tools/android_release_qa.py install build/release-qa/moonburrow-0.1.12-qa-14.apk
python tools/agent_session.py run --agent codex -- python tools/android_release_qa.py stop
```

These artifacts already exist on this workstation and the historical pair ends at QA version 14 (the subsequent 0.1.13 patch is installed as QA code 15): do not rebuild over them or attempt a downgrade to repeat this example. Choose a new version/output when appropriate. An update requires the existing QA app running and its committed oracle available; launch first. The host snapshots the main save and refuses a change without restoring/overwriting it. An existing guard directory belongs to that specific protected state; do not replace it to hide a mismatch. Keep raw evidence under .tools; `--output` refuses other locations.

Installer preflight rejects main/foreign/debuggable packages, a different certificate or missing v2/v3 verification. The transport allows only the main and isolated QA IDs; package-scoped PID, capture and input never authorize an unrelated app. Save-oracle parsing refuses debug engine, missing hashes and script/fatal markers. It is a test observation mechanism, not a player save-export feature.

## Limits and failures retained

The initial code-14 combined fresh-import/export attempt exited with Windows Godot access violation 0xC0000005 during font import. Its stage/log remain ignored evidence; no APK install occurred from that failure. The subsequent explicit import then export completed cleanly. BuildQA now separates these operations and stops on importer failures. The host crash's root cause is unresolved; one successful workaround is not proof that it cannot recur.

A lifecycle harness initially demanded byte equality across an ordinary focus-loss save. Semantic hash stayed identical while numeric serialization changed the file bytes. The actual APK update retains both hashes; normal save/lifecycle acceptance uses semantic equality. After that normal rewrite, raw file hash also equals `3b814e...32d34`; force-stop/relaunch retained it. The failed assertion is not called a successful byte-preservation check.

When integrating Python host tests into run_checks.ps1, Windows PowerShell 5 initially treated unittest's normal stderr progress as a terminating NativeCommandError. Scoped stderr capture/exit-status handling corrected that wrapper; final headless wrapper passes 25 host safety tests and all existing Godot checks. No final blanket -Render rerun is claimed.

A controlled host-check exit 7 makes the wrapper fail before Godot starts. Final targeted host tests also pass after the last exact-boundary/credential-staging checks. Forty local documentation links, original source hashes, untouched production inputs and all three protected baseline artifact hashes were checked during this milestone.

This verifies an **isolated permanent-key update chain**, not the final org.moonburrow.sanctuary package transition, full expanded migration, recipient enjoyment, listening/haptics, radio-off, thermal/battery or whole-game release approval. The shipping package remains on its protected debug signer on this phone. Portable key backup/recovery and final shipping-artifact installation/update still require their documented evidence. The expanded roadmap remains pending review; no Atelier/room/resident implementation began.

## Subsequent 0.1.13 guidance patch

QA code 14→15 (game version 0.1.12→0.1.13) retains both committed-save hashes. Real unknown Morel/Hex pages and sealed recipes show met/remaining prerequisites correctly, retaining mystery silhouettes and progress. Main debug code 13→14 separately preserves its complete collection and exact final save bytes. Both apps are stopped. See BUILD_VERIFICATION.md and ANDROID_QA.md for current artifacts/evidence; the original 0.1.12 pair above remains historical. This update does not close final shipping-package, human or expanded-feature gates.
