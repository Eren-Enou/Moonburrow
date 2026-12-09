# B3h design coordination — no integration before artistic approval

## B3h style delivery — existing saved contract, isolated art evidence

The bounded candidate in styles/cosmetics-library.json uses the implemented app contract directly: shadow/blush/liner/lashes/lipstick definitions, independent style/color/amount, nine eye IDs per eye style through art_by_eyes, and twelve mouth-specific lipstick masks. The full review catalogue remains art-only because it also retains historical prototype slots/colors. Do not replace live content with it or persist its review_skin_aware flag.

Six selected new source paintings yield 54 new fitted masks; the existing nine dramatic-fan fits are reused. Seven distinct eye styles, blush and one lip-pigment treatment are selectable independently. No intensity texture copies. The adapter in styles/contract_review.gd resolves every material contribution independently, including the same PNG reused for base mouth and differently colored lipstick. It inherits shared CPU raster/tint/ramp/blend behavior, not the runtime shader.

Unfiltered inspection then exposed legacy mouth alpha gaps under dark pigment. Nine additional cosmetic-only masks close those source-derived micro-gaps, retaining original coverage and bounds; three matte B3h mouth masks remain direct source reuse. Original mouth PNGs and all twelve zero-opacity results stay intact. This is coverage cleanup within the existing per-mouth masks contract, not another saved field or nine new lip designs. See styles/lip-mask-recipes.json and lip-mask-study.png.

The current shadow library order is **71.5**, above preserved eye detail70/iris71 and below liner72/lashes73. Source contact masks prevent crossing into the eye opening. The old Phase1 order69.5 and its catalogue remain historical evidence. An isolated order study revealed that source paint also needed refinement; the rejected triangular shadow results and source attempts remain labeled in styles/history and source-receipts.json. This is a documented art-owned order choice under the existing numeric ordering contract, not a silent app renderer change.

New-style imports are normalized by an art-owned helper because this checkout's shared import helper predates Claude's --masks option. The helper never edits old asset metadata. Existing historical dramatic-fan imports and the previously noted dye masks still require current import normalization in an eventual approved staging/export. Keep immutable checkpoints intact. Current tests/captures are desktop CPU evidence; no GPU/Android or latest application acceptance is claimed.

Read the app coordination at the latest shared origin/feat/keepers-atelier ref (cb90948 when this note was written). Persistent controls/schema-v5 migration are already implemented there with stand-ins, so no second schema proposal is needed. The art workstream has not modified that checkout, device, saves or signing. Painted cosmetic compatibility approval is still required before integration. The unrelated missing shipped IDs/default/wardrobe replacement gaps remain open.

## December9 coordination update — use the implemented contract

Read the latest app ART_COORDINATION.md and KEEPER_ART_INTEGRATION.md at97d8ccf (the shared remote branch has since advanced to f0a319c). Claude has implemented independent makeup with synthetic stand-ins and schema-v5 persistence, including cosmetics kinds shadow/blush/liner/lashes/lipstick, style.art_by_eyes and per-mouth lipstick masks. Numerical hair masks and ordering reconciliation are also implemented. No painted makeup is live. This supersedes the earlier assumption below that these semantics still need a new implementation.

The art proof's eye_variants/opacity_control/cosmetic_intensity fields are isolated prototype inputs, not a competing shipping schema. The reviewed art library should be delivered using the existing cosmetics definitions and appearance.cosmetics {style,color,amount}. No saved per-eye fit IDs. The art workstream will prepare data only; actual integration still waits for the developer's cosmetic compatibility approval. No app merge or save experiment is authorized here.

The new review_skin_aware switch only compares original fixed-RGB base washes with derived skin-tinted inputs. It need not be persisted: an approved export can resolve the selected treatment offline into ordinary skin-channel layers. Every original source and preset remains intact. Current app candidate/replacement/migration/native checks remain Claude's responsibility after approval. The existing12replacement gaps and48hair-mask detect_3d metadata issues are separate from this bounded cosmetic goal; no unrelated saved-ID retirement is authorized on the art branch.

## Original Phase1 proposal (historical context)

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
