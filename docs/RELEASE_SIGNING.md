# Permanent Android identity and private backup

## Cross-agent (see AGENT_HANDOFF.md) sandbox/environment requirement (December 8, Claude takeover)

Codex (sandbox_mode workspace-write, Windows sandbox "elevated") and Claude Code (its own Windows command sandbox) report the same Windows user, USERPROFILE (C:/Users/Aaron) and LOCALAPPDATA (C:/Users/Aaron/AppData/Local), but **do not see the same `%LOCALAPPDATA%/Moonburrow` contents**. From Claude's sandboxed shells the Codex-created `Signing/` directory and Codex's `AgentSession/` lock are absent; the Moonburrow folder contained only the AgentSession that Claude's own hold created. Consequences:

- The OS-lock lease is **not mutually exclusive across Codex and Claude sandboxes**. A Codex orphan holder (`agent_session.py hold --agent codex`, started 10:35 Dec 8, still running after Codex's quota ended) stayed invisible to `status`. The developer confirmed Codex had stopped before Claude took the lease. Until both agents share one view, the human must confirm the other agent has stopped at every handoff; do not rely on `status` alone.
- `release_signing.ps1 -Action BuildQA/Build/Verify` fails from Claude's sandbox with "No recorded permanent identity". **Never run -Action New** to "fix" this. The documented identity (certificate 83856845…40140a) is believed intact where Codex created it.
- An out-of-sandbox, read-only existence check was refused by Claude Code's permission policy and was not attempted any other way. To restore permanent-key QA from Claude, the developer must either allow Claude to run the signing/build commands outside its sandbox (a permission rule for those specific commands), or run Verify/BuildQA in an ordinary user terminal (where the real lock and Codex's orphan holder are visible; release it with `release --agent codex --owner-confirmed-stopped` first). Verify the printed fingerprint equals 83856845928e552d7c78774c54a3274b2573c647ab3eaa5b0fe7a1ccfc40140a before any install.
- ADB itself works from Claude's sandbox (the Moto G was listed); only the signing identity is unreachable.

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
| Portable backup | **Not yet created or verified on separate media** |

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

## Debug and permanent identities

Current on-phone development APKs use debug certificate `776f7a8de892623cbbdb36661c16cff032ad0745d76a5051ef3c55b8826b2085`. The permanent certificate above differs. An ordinary same-package update requires compatible signing identity; see [Android signing and updates](https://developer.android.com/studio/publish/app-signing). The helper therefore does not attempt to replace the existing debug installation or erase its progress.

Permanent-signature physical installation/update acceptance remains open. Use an explicitly isolated Moonburrow QA fixture/package or an approved, backed-up transition plan; do not uninstall or clear the existing game to manufacture a passing update result. No signing-key rotation or shared history rewrite has been performed.

## Executed checks

New identity generation, DPAPI unwrap/private-key verification, RSA candidate signing and v2/v3/package/non-debuggable/minimal-permission checks pass. Verify runs under PowerShell 7 and Windows PowerShell 5. Existing-key New refusal preserves exact keystore/protected-password bytes; a repository destination is rejected before creation. Restricted ACL and caller-environment restoration pass. The export log was checked in memory against the actual password without printing it. P12/PFX/DPAPI/key files are ignored as additional protection. Portable backup and permanent-signature device/update checks remain unverified.

## Executed isolated physical chain

`-Action BuildQA` now builds a separate non-debuggable ARM org.moonburrow.sanctuary.qa with the existing key, without editing production project/presets. Its staged test-only reporter observes committed-save hashes. Actual fresh native first-loop/decor and code 13→14 same-key update retain progress while the original main debug save is byte-identical. Default version metadata comes from production; use a higher explicit -QaVersionCode for updates and a new output path to preserve prior artifacts. Native scheme/fingerprint/package/permission/resource isolation checks pass. See [ANDROID_RELEASE_QA.md](ANDROID_RELEASE_QA.md).

This closes the isolated permanent-key release-engine/update test, **not** the final shipping-package install/update, portable recovery backup or human gift acceptance. The stable-package signed candidates remain uninstalled; no debug signer rotation, main uninstall or data clear occurred. The initial host font-import crash and normal-save byte rewrite are retained with their corrected test scope rather than reported as clean passes.
