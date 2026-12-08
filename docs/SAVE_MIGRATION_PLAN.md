# Expanded save and migration plan

**Schema v3 implemented (0.3.0, host-tested).** VERSION 3 adds atelier.keeper_designs and atelier.portrait_displays. MoonSaveStore.valid_version(data, N) validates each source schema exactly; migrated() is a pure in-memory transform from v1 or v2 and returns current-version documents untouched. The first committed write stores exact source bytes as .v1-original or .v2-original (fails closed if a different backup exists). Native QA v2→v3 on the phone is pending signing access.

## Amended Keeper requirements — next migration, not implemented

Actual QA18 now contains schema2 animal designs and a display; main remains complete schema1. Preserve both genuine sources. Next Keeper schema should add separate atelier.keeper_designs/portrait_displays and optional bounded notes through explicit v1→v2→v3 transforms; do not reinterpret atelier.designs or existing guest references. Keep atelier.unlocked as the canonical entitlement set, validated against actual content, with separate profile-specific art IDs mapping to shared entitlements where appropriate. Avoid duplicate writable ownership/maps.

VERSION remains2 until the next source-version validators/fixtures/transforms are ready. Direct v1→v3 performs no intermediate disk write and retains exact v1 bytes; actual v2→v3 retains a separate exact immutable v2 source backup. Preserve original migration backups across later saves, all old animal records/revisions/projects/resident preferences and every authored/economic field. Keep future/corrupt and failed-candidate protections. Distinct keeper draft/profile/path must never reinterpret or overwrite an old animal draft. Detailed priorities/contracts: HUMANOID_ATELIER_PLAN.md. This is not a claimed v3 implementation or phone test.

**Approved migration plan; domain implementation in progress.** Source now uses schema 2 with explicit validated v1 loading and immutable .v1-original preservation before the first committed replacement. The installed 0.1.13 phone builds remain schema 1; no native migration claim yet. Migration and Atelier command tests accompany this change. Whole-slice/device acceptance below remains required.

## Protect the actual baseline

`tests/fixtures/android_complete_v1.json` comes from the completed physical cycle, with catalogue IDs/settings only: eight familiars, eight recipes, five claimed milestones, 18 owned decorations, seven placements, 16 Dust and acknowledged profiles. Its 11-check oracle passes. `tests/fixtures/legacy_audio_v1.json` covers older v1 without ambience; restart and corrupt/future fixtures remain relevant.

Preserve board order, inventory, prepared offerings, Dust, familiar/new lists, recipes, claimed milestone IDs, decor ownership/placements, tutorial and existing settings exactly in meaning. The optional letter is content configuration today, not a persisted read flag. Do not fabricate or migrate nonexistent personal fields.

## Proposed v2 additions

| Area | Proposed data | Default for fresh/migrated players |
|---|---|---|
| Atelier ownership | Unlocked base/part/pattern IDs | Defined free starter set; no currency/reward replay |
| Library | Independent instance IDs, names, versioned appearance recipes, optional bounded notes | Empty library; starter creator immediately usable |
| Pinned project | Optional kind/definition ID | None; existing familiar hints continue |
| Sanctuary extension | Active room ID, custom display overrides, later new-room state | Original burrow, no overrides, original placements untouched |
| Resident preferences | Separate optional owned/unlocked resident IDs and visibility/sound/invitation choices | No forced resident/tribute invitation; disabled content stays disabled |
| Authored aliases/cosmetics | Optional maps keyed by existing familiar ID, only when implemented | No alias/overlay; original identity/art retained |

Keep every v1 field initially; top-level placements stays the canonical original-burrow map. New room data must not duplicate that map. A room adapter resolves the old room and any later room records behind one interface. Do not add empty speculative state for systems that are not actually being delivered.

Store appearance parameters/IDs, not full bitmap thumbnails. Cache thumbnails privately and regenerate when absent/stale. Proposed bounds: 64 compact design definitions, finite validated color values, bounded names/notes and draft/Undo history; tune these at review rather than silently constraining creative play. No per-frame history or unbounded resident log.

## Migration pipeline

1. Read untrusted primary without modifying it. Preserve the future-version gate before any migration or fallback; never downgrade an unsupported save.
2. Identify source version and validate with that version's rules. A damaged v1 is not made valid by adding v2 defaults; use the existing safe backup/read-only path.
3. Copy source data to a candidate. Run a pure v1→v2 transform that adds valid defaults, retains all old IDs/quantities/order and grants no replayable reward. Treat v1's optional missing ambience as silent.
4. Validate the complete target schema, content references and invariants. Verify migration repeatability at the service boundary; loading an already migrated save cannot apply the transform/rewards again.
5. Keep the exact original bytes until the first successful committed write. **Existing save() only backs up files valid under the current validator.** After a VERSION bump, a valid v1 file would fail that check. Explicitly preserve the validated v1 source as an immutable migration backup before replacing it; do not rely on that old conditional to protect it.
6. Write/flush/validate the v2 temp file, check backup success, then rename. If any step fails, keep original bytes and committed state, report the problem and permit safe retry. Install the candidate in memory only after persistence succeeds.
7. Retain normal rolling backup and corrupt/future protections. Do not overwrite the sole original migration backup during later v2 writes or cleanup.

Migration should not rewrite a valid source merely because a preview opened. Keep corrupted/future bytes untouched; no automatic reset to make an editor usable. Test a real same-signer APK update on the complete phone state plus separate fresh/partial fixtures. Never uninstall/clear the main app as a migration test.

## Validation and fallback

Authored discovery, custom designs and residents have separate namespaces/counts. Duplicate design IDs, illegal ownership, incompatible equipped parts, invalid display references, nonfinite/out-of-range colors and oversized structures are rejected before mutation. A duplicate unlock request is a no-op/failure without material consumption; deleting a displayed design atomically clears only its references.

Distinguish a missing image from an invalid economic ID. Preserve shipped definitions through tombstones/aliases and render a safe visual fallback if an asset is absent. Unknown visual choices can be retained/quarantined for repair without deleting the user's recipe; they cannot grant ownership or bypass acquisition checks. Do not weaken current board/currency/ingredient validation globally to accept arbitrary unknown data. Unsupported instance appearance versions may be viewable with a fallback but must not be silently rewritten by editing.

## Required proof before implementation is accepted

- Empty, partial, complete physical-v1, old-without-ambience, corrupt-primary/valid-backup, unsupported-future and invalid-new-field fixtures.
- Exact legacy-field preservation, original-byte backup, no duplicate milestones/unlocks, no load-time spending, repeated load stability, safe failed-write/failed-migration behavior.
- A/B design isolation, deep-copy duplication, linked-display save/cancel behavior and confirmed deletion cleanup; simultaneous previews cannot share mutable color state.
- Actual main-phone v1→v2 same-debug-signer update retaining its complete collection; separate fresh review profile without overwriting that state.
- Permanent-signature update acceptance separately; the new permanent signer is different from the installed debug key. Follow RELEASE_SIGNING.md and a non-destructive QA/explicitly approved transition plan.

The existing future-version guard is a protection mechanism, not a completed migration system. The migration cannot be called finished from serialization tests alone.

## Available isolated release chain

Original-alpha schema-1 native first-loop and same-permanent-key QA update now pass in a separate package with committed-file byte/semantic hash observation, while main complete-v1 bytes stay intact. See ANDROID_RELEASE_QA.md. This is not a v1→v2 migration test or the final shipping package. Normal post-load saving can rewrite numeric serialization without semantic change; preserve original migration bytes deliberately, while checking subsequent gameplay/lifecycle semantics. Fresh expanded fixtures, failure injection and actual complete-main-save migration remain required.
