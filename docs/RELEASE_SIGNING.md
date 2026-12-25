# Permanent Android identity and private backup

## Cross-agent environment requirement — MSIX app-data redirection (resolved December 8)

Codex desktop and Claude desktop are packaged (MSIX) Windows apps. Windows redirects their child processes' writes under `%LOCALAPPDATA%` into each package's private cache, while both still report the same user, USERPROFILE (C:/Users/Aaron) and LOCALAPPDATA (C:/Users/Aaron/AppData/Local):

| Writer | Where `%LOCALAPPDATA%/Moonburrow` actually landed |
|---|---|
| Codex | `C:/Users/Aaron/AppData/Local/Packages/OpenAI.Codex_2p2nqsd0c76g0/LocalCache/Local/Moonburrow` (holds **Signing/** and Codex's AgentSession) |
| Claude Code (unsandboxed) | real `C:/Users/Aaron/AppData/Local/Moonburrow` (AgentSession only; no Signing) |

Facts verified by Claude on Dec 8 with the developer's approval (folder names/metadata only; no key, password or keystore content read or printed):
- The permanent identity exists only in the Codex package path above. `release_signing.ps1 -Action Verify -SigningDirectory <that path>` reports alias moonburrow-release, RSA-3072, certificate **83856845928e552d7c78774c54a3274b2573c647ab3eaa5b0fe7a1ccfc40140a**, the documented fingerprint. DPAPI unwrap works because the Windows user is the same.
- **Never run -Action New** because the default path looks empty. Never copy the key into the repository or another location without the developer's explicit backup decision.
- The lease lock is therefore **not shared** between Codex and Claude: each sees only its own AgentSession. Until the lock path is unified, the human must confirm the other agent stopped at every handoff.

Minimum permissions for Claude Code to use the existing identity: run these specific commands **outside Claude's command sandbox** (the sandbox cannot read the Codex package cache), with explicit `-SigningDirectory`:

```powershell
$sd = 'C:\Users\Aaron\AppData\Local\Packages\OpenAI.Codex_2p2nqsd0c76g0\LocalCache\Local\Moonburrow\Signing'
python tools/agent_session.py run --agent claude -- powershell -NoProfile -File tools/release_signing.ps1 -Action Verify -SigningDirectory $sd
python tools/agent_session.py run --agent claude -- powershell -NoProfile -File tools/release_signing.ps1 -Action BuildQA -SigningDirectory $sd -JavaHome 'C:\Program Files\Eclipse Adoptium\jdk-17.0.4.8-hotspot' -QaVersionCode N
```

Read access to that one directory is the only extra requirement; ADB, Godot and the repository work inside the sandbox. Codex needs no change (its default path resolves to the same folder). A future cleanup (developer decision) could move the identity to one explicit non-virtualized path that both agents pass, after a verified portable backup.

The developer confirmed on December 8, 2026 that a new keystore was needed. A new local identity has been created and verified; it is separate from the existing debug identity. No key or password is in Git, chat, APK resources or the recorded export log.

| Property | Current value |
|---|---|
| Alias | `moonburrow-release` |
| Public certificate SHA-256 | `83856845928e552d7c78774c54a3274b2573c647ab3eaa5b0fe7a1ccfc40140a` |
| Key / signature | RSA 3072 / SHA256withRSA |
| Requested certificate validity | 10,950 days |
| Local private location | `%LOCALAPPDATA%/Moonburrow/Signing/` |
| Password | Cryptographically random; PKCS12 uses the same store/key password; no plaintext password file |
| Local protection | Directory ACL allows current Windows user and SYSTEM; password protected with current-user Windows DPAPI |
| Portable backup | **Verified December 24, 2026:** encrypted PKCS12 under Eren's recovery password, in Eren's restricted Google Drive folder with identity.json and recovery instructions. Offline USB copy still to come. |

`tools/release_signing.ps1` supports New, Verify, Backup and Build. New refuses an existing signing directory and any repository-contained destination. Never regenerate the permanent key to fix an export problem. A failed partial creation is preserved for deliberate recovery. Verify checks the public fingerprint and generates a certificate request in memory to prove private-key access. It does not publish the request.

The script supplies keytool password environment-variable names rather than literal password arguments, uses Godot's documented release environment overrides, redacts native output before writing the local export log, and restores the caller's environment in finally. The host Windows account remains the trust boundary. DPAPI protection is tied to that account; **copying password.dpapi alone is not a portable recovery plan**. See [JDK 17 keytool password modifiers](https://docs.oracle.com/en/java/javase/17/docs/specs/man/keytool.html) and [Godot 4.5 Android export variables](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_android.html).

Build/BuildQA require the exclusive owner/session wrapper in AGENT_HANDOFF.md. Verify/portable Backup do not write the repository or control ADB and can be performed privately as documented.

## Normal verification and candidate build

```powershell
$env:JAVA_HOME='C:\Program Files\Eclipse Adoptium\jdk-17.0.4.8-hotspot'
tools/release_signing.ps1 -Action Verify
python tools/agent_session.py run --agent codex -- powershell -NoProfile -File tools/release_signing.ps1 -Action Build
```

Build verifies the private identity, exports a non-debuggable ARM APK to ignored `build/moonburrow-release-candidate.apk`, checks v2/v3 signature and exact permanent fingerprint, checks the stable package and VIBRATE-only permissions, and reports the APK hash. It performs no installation or publication. Paths can be supplied for another workstation. All current creative approvals are provisional; a signed development candidate is not final gift acceptance.

The first candidate is 0.1.12/code 13, 66,047,621 bytes, SHA-256 `6e9e222a89cfcacacf1bb6ca51abed192959663b8096906bbf44a82509f28763`. It is also preserved under `build/baselines/original-alpha-0.1.12/`. It has not been installed on the Moto G.

## Create the portable backup locally

Run this yourself in a local PowerShell window. It prompts privately for a new recovery password twice. Keep that password in your own password manager; do not send it in chat or put it in a command/file in the repository. Use a new private local NTFS directory outside the repository, for example:

```powershell
$env:JAVA_HOME='C:\Program Files\Eclipse Adoptium\jdk-17.0.4.8-hotspot'
$moonBackup=Join-Path $env:LOCALAPPDATA 'Moonburrow/PortableBackup-20261208'
tools/release_signing.ps1 -Action Backup -BackupDirectory $moonBackup
```

Backup imports the same private key into a new PKCS12 protected by your chosen recovery password, validates its fingerprint and private-key access, and never changes the original key/password. It refuses an existing backup destination. It stores no recovery password. Its interactive path has not yet been executed; it must pass before relying on it.

Copy the resulting encrypted keystore and README to separate private storage. Verify the copy's file hash matches the local backup. Independently test that the copy opens with the recovery password and alias, and compare its certificate fingerprint above. A keytool certificate request from the backup proves private-key recovery; do not merely check that a file exists. The local helper alone cannot prove separate-media retention or that the recovery password was safely recorded. Record successful recovery privately before shipping.

### Portable backup verification (December 24, 2026)

- `-Action Backup` made a new PKCS12 copy of the same key under a recovery password Eren chose and keeps in
  a password manager. The original keystore and its DPAPI password were not changed (Verify passes; keystore
  file hash unchanged). The backup is 3,504 bytes, SHA-256
  `288739371fb177ba300972bddbf15d4b71d640c4c4ac8b02a23f8a7b744983aa`.
- Eren uploaded the backup, identity.json and RECOVERY_INSTRUCTIONS.txt to a restricted Google Drive folder.
  A copy downloaded back from Drive was byte-identical to the local backup.
- Recovery proof: Eren signed a throwaway copy of the 1.0.0 APK with the downloaded keystore, entering the
  recovery password privately in PowerShell (apksigner prompt). apksigner verified it: v2 and v3, one signer,
  certificate SHA-256 `83856845928e552d7c78774c54a3274b2573c647ab3eaa5b0fe7a1ccfc40140a`, the 1.0.0
  certificate. The test APK and the downloaded keystore copy were then deleted. The production APK is
  unchanged (SHA-256 8fbb6ae8…2742).
- Still to do: an offline USB copy (BitLocker), kept away from this PC. Check the backup once a year
  (`keytool -list -v -keystore moonburrow-release.p12 -alias moonburrow-release`).
- To sign on another computer: `apksigner sign --ks moonburrow-release.p12 --ks-key-alias moonburrow-release`
  and enter the recovery password at the prompt. The original signing folder cannot be used elsewhere
  because its password is sealed by DPAPI to this Windows account.

## Debug and permanent identities

Current on-phone development APKs use debug certificate `776f7a8de892623cbbdb36661c16cff032ad0745d76a5051ef3c55b8826b2085`. The permanent certificate above differs. An ordinary same-package update requires compatible signing identity; see [Android signing and updates](https://developer.android.com/studio/publish/app-signing). The helper therefore does not attempt to replace the existing debug installation or erase its progress.

Permanent-signature physical installation/update acceptance remains open. Use an explicitly isolated Moonburrow QA fixture/package or an approved, backed-up transition plan; do not uninstall or clear the existing game to manufacture a passing update result. No signing-key rotation or shared history rewrite has been performed.

## Executed checks

New identity generation, DPAPI unwrap/private-key verification, RSA candidate signing and v2/v3/package/non-debuggable/minimal-permission checks pass. Verify runs under PowerShell 7 and Windows PowerShell 5. Existing-key New refusal preserves exact keystore/protected-password bytes; a repository destination is rejected before creation. Restricted ACL and caller-environment restoration pass. The export log was checked in memory against the actual password without printing it. P12/PFX/DPAPI/key files are ignored as additional protection. Permanent-signature device/update checks of the production package remain unverified; the portable backup is verified (below).

## Executed isolated physical chain

`-Action BuildQA` now builds a separate non-debuggable ARM org.moonburrow.sanctuary.qa with the existing key, without editing production project/presets. Its staged test-only reporter observes committed-save hashes. Actual fresh native first-loop/decor and code 13→14 same-key update retain progress while the original main debug save is byte-identical. Default version metadata comes from production; use a higher explicit -QaVersionCode for updates and a new output path to preserve prior artifacts. Native scheme/fingerprint/package/permission/resource isolation checks pass. See [ANDROID_RELEASE_QA.md](ANDROID_RELEASE_QA.md).

This closes the isolated permanent-key release-engine/update test, **not** the final shipping-package install/update, portable recovery backup or human gift acceptance. The stable-package signed candidates remain uninstalled; no debug signer rotation, main uninstall or data clear occurred. The initial host font-import crash and normal-save byte rewrite are retained with their corrected test scope rather than reported as clean passes.
