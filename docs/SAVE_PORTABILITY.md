# Saves, debug versus release installs, and moving progress

**Status:** documentation of safe options only. **Nothing here deletes a save, changes an app identity or touches the signing key.** Each option that does more than read needs the developer's explicit approval at the time.

## Where a save lives

- Godot's `user://` is the app's private storage on the phone, `/data/data/<package>/files/`. The game writes `moonburrow.json`, with `.bak` (the last good copy), `.tmp` (written then renamed) and, for an open Keeper sketch, `.keeper-draft`.
- **Each Android package has its own storage:**
  - `org.moonburrow.sanctuary` (the game);
  - `org.moonburrow.sanctuary.qa`;
  - `org.moonburrow.sanctuary.playtest`.

  None can read another's. This is why the QA and playtest apps can never touch the real save.
- Android cloud backup is **off** (`user_data_backup/allow=false`), so a save leaves the phone only by a deliberate copy.

## Debug versus release installs

| | Debug-signed (the Moto G's main install today) | Release-signed (permanent key `83856845…140a`) |
|---|---|---|
| How it got there | Godot one-click deploy, debug keystore | `tools/release_signing.ps1 -Action Build` |
| Debuggable | Yes: `adb shell run-as` can read its files | No: its files cannot be read over adb |
| Update with the other key | **Refused by Android** (signature mismatch) | **Refused by Android** over the debug install |
| Update with the same key | Yes, save kept | Yes, save kept (proven on QA: codes 13→14 and 20→24) |

So the developer's debug install and the gift's release install cannot replace one another in place. Uninstalling to switch **loses that install's save**. No tool here will do that.

## Safe options for the Moto G's own progress

1. **Leave it** (recommended, no risk). Keep the debug install as the developer's copy. Install the release build on the recipient's phone, and, if wanted, on the Moto G only after the decision below.
2. **Read-only copy out of the debug install** (needs approval, no change on the phone):
   ```
   adb exec-out run-as org.moonburrow.sanctuary cat files/moonburrow.json > <private folder>/moonburrow-<date>.json
   ```
   - This is how `android_device_qa.py` reads it, so it is proven safe; the guard compares bytes the same way.
   - Store it outside Git: it is private.
   - A copy can be checked against a candidate catalogue with `tools/keeper_candidate_check.gd --save`.
3. **Moving progress into a release install** needs either:
   - **(a)** an in-game save export/import (a new feature: a file picker or share sheet, validation through `MoonSaveStore.valid_source`, a backup before replacing). **Developer decision; after the December 20 freeze unless prioritised.** Or
   - **(b)** a one-off sideload through a *debuggable* build of the release package. That needs a debug build signed with the permanent key, which the release process deliberately does not make. **Not recommended.**

## Moving a save to a new phone (the recipient's, later)

The same applies: release installs are not readable over adb and backup is off. Until an export/import exists, progress stays on the phone it was made on. Updates with the same key keep it. This is acceptable for the gift: one phone, updated in place. Revisit if the recipient changes phones.
