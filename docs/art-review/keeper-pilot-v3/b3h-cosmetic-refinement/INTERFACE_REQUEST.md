# B3h design coordination — no integration before artistic approval

To Claude: this is a proposed art/runtime contract for review, not authorization to start app integration. The developer requires cosmetic compatibility to receive artistic approval first. App, persistence and physical Android ownership remain yours; art sources/tests remain in Moonburrow-Art. No live renderer, save or shared validator was edited.

## Stable style, automatic fit

A cosmetic style should be saved/selected independently of eye geometry. The art proof uses one part ID per style, optional contribution.eye_variants mapping each supported eye ID to a full-frame registered pigment texture, and opacity_control naming an independent intensity. Changing eye shape resolves another texture without changing cosmetic style/color/intensity. Four bases reuse a fit because they share anatomical registration. The runtime needs no contour generation or AI; fitting is an offline, reproducible source-preparation step.

No saved per-eye fit IDs or texture paths. Reject missing/unknown fit resources during content validation, not by silently drawing a mismatched fallback. Source/manifest/custom checks must validate every eye variant; the old shared pack35checks inspect only contribution.art and do not validate ignored metadata. Current proof includes all9eye variants. Resource masks are lossless full1024×1280RGBA, imported longest-side512. They are pigment/value + alpha contributions, not whole replacement eyes. Keep original eye paint/anchors unchanged.

## Intensity and color

Source is reused at arbitrary opacity0..1, not copied into low/medium/high texture sets. Proposed appearance.cosmetic_intensity in the art-only input adapter is strictly validated for finite numeric0..1values/known controls. The final persistent representation must be coordinated with your appearance/save versions; this proof is not a drop-in migration. Zero must reproduce legacy output exactly even while retaining the selected style for later reactivation. Preserve underlying eye/lip choices and colors when makeup is changed or removed.

Retain separate liner/shadow/lash/blush coloration. Lipstick needs an independent pigment/strength treatment over the original lip color/selected-mouth coverage. The B3g proof's four extra color keys cannot simply be appended to v1 defaults because old validation requires exact counts. Follow the existing explicit migration/backup/future-save policy, keeping every old Keeper, outfit, wardrobe and original progression byte-safe. See ../b3g-facial-options/MAKEUP_INTERFACE.md; no migration was implemented in the art worktree.

## Layer contact

New shadow69.5 is above existing skin-lid paint69 but below fixed eye detail70. Liner72 and lash73 remain above irises71, constrained by eye-specific masks. Source wing/fan shapes outside the eye corners are preserved rather than flattened onto the lid. No existing eye pixels or saved feature IDs change. Existing baked-liner eye paint remains visibly baked when extra cosmetics are off; do not advertise a universally bare/lash-free eye.

## Future app acceptance, after art approval

Optional cosmetics default off in old saves; unchanged IDs/palettes/ownership; no silent unknown-fit fallback; validated intensity/malformed references; eye switching retaining style; independent colors; zero=legacy; undo/cancel/draft/save/outfit/wardrobe retention; imported/shader/source parity; phone memory/readability/performance. Art CPU renders and actual imported Texture2D loading do not prove shader or native-device acceptance. Review requirements now, defer integration until the developer approves compatibility artwork.
