# Button supporting artwork — Phase II review

December 11, 2026. Artwork branch `art/button-table-technical`, dedicated Moonburrow-Art worktree. Original table delivery baseline: `86d16438805581b8afcb115ad69a1e86aa2dcb68`. First serving pilot checkpoint: `30d0771`. No application integration has been performed.

The package supplies all four established recipe choices through six full-frame treat PNGs, plus two optional narrative concepts. [Open the offline gallery](index.html), [measured inventory](asset-manifest.json), [Claude handoff](CLAUDE_HANDOFF.md), [checks](validation.json) and [Godot evidence](godot-import-check.json).

## What changed

- Clover Biscuit: two small clover/crescent shortbreads on a worn ivory dish.
- Ember Truffle: two cocoa confections in fluted gold cases, with restrained ember seams and crystal details.
- Midnight Macaron: two lavender cream macarons, preserving crescent/star decoration.
- Dreamcap Tea: painted woodland brew and floating leaf inside the two existing cups. Three automatically selected geometry fits preserve the three different porcelain sets. No extra vessel, garnish, steam or player choice.
- Recipe page: optional worn parchment, botanical/spoon sketches, stitched ribbon and floury paw mark; no fake text.
- Cupboard: optional small plum-brown Gothic cupboard, fabrics, assorted porcelain and ordinary treasured objects. This is supporting narrative art, not a new inventory system.

Three foods share one understated dish design. The full plated painting is the editable pigment component; the food is **not** independently detachable from the dish. Generated dish pixels differ slightly between paintings. Each has a separate, neutral reconstructed table-contact shadow; painted internal food/dish contact remains in the pigment. No artificial illumination overlay was added where it was unnecessary.

## Source methods and preservation

The current recipes/item identities and tale/UI contracts were read from application snapshot `563eb3907d8c36a20c7aef47e9caec613034d413` without modifying Claude's checkout. Exact item sources are archived with hashes. Ingredients, recipe IDs and descriptions were not invented or changed. Built-in image generation genuinely repainted three plated food perspectives; a tilted icon was not disguised as new painting. Eight native generation outputs, exact prompts/reference names, source hashes and tool receipts are retained in `art-source/button_supporting/generated`. Model/seed were not exposed by the tool. No private photographs or personal artwork were uploaded or committed; no new third-party licensing claim is made.

Dish-v1 (too coordinated/floral) and biscuit-v1 (steep perspective and brown halo) are retained as rejected studies, distinct from preferred dish-v2 and biscuit-v2. The preferred food sources use their native alpha, largest connected subject cleanup, crop and **uniform** scale to112px dish width; no perspective distortion. Final alpha-zero RGB is cleaned. Scripts preserve source PNG bytes.

Dreamcap is a documented **source-derived liquid texture adaptation**, not a newly illustrated perspective. Only the existing item's inset painted liquid/leaf swatch `(420,480,770,545)` is UV-registered into six measured, antialiased cup-mouth ellipses. Vessel, steam, table and background are excluded. Masks, material crop, fitted pigment and empty shadow components are editable. Rims, handles and original porcelain bytes remain unchanged. See all six before/after close-ups in the gallery. The developer explicitly approved the existing-cup-fill representation during production; this does not constitute final approval of resulting pixels.

All312 protected Phase I files, including ten candidate PNGs, fourteen original paintings, registration sources, tools and evidence, retain their recorded SHA256. The new PNGs live in a separate directory so Phase I's exact-ten contract remains intact. No Atelier, gameplay, saves, signing, Android or sibling checkout changes.

## Actual validation

- **108/108** actual ordinary-alpha compositions: four logical recipes × three cloths × three porcelain sets × three centerpieces. None excluded. Twelve3×3 sheets and108 full1280×800 JPEG presentation copies; raw pre-encoding RGBA SHA256 retained. Layer sources remain lossless PNG.
- All twelve contact sheets were visually inspected across the full108 combinations, alongside six enlarged cup-mouth before/after comparisons. This technical-art inspection found no new tableware collision or detached serving; it is not developer artistic approval or phone acceptance.
- **48** representative nominal previews: every recipe on every cloth, default wildflower/lantern, at1067×667,800×500,533×333 and363×227. Exact size and hash checks pass. Mobile previews are desktop resamples, not screenshots or phone acceptance.
- **687** preservation/material/placement/artifact checks pass. Food layers clear all existing physical porcelain/centerpiece pigment and cushion/floor; Dreamcap intentionally occupies only inset cup interiors. Per-composition differences remain confined to the new layer mask.
- **18** exact Godot4.5.2 imported texture readbacks: ten existing table PNGs and eight new PNGs. All108 Godot CPU source-over composites agree with independent Pillow composition within4/255 per channel. The test uses an isolated ignored project, Dummy audio and no live app. No production import settings are changed.
- **43** source/derived/candidate files are byte-identical after rebuilding all eight candidates from preserved sources.312 Phase I hashes also checked before/after.

The renderer uses base0 → cloth10 → porcelain20 → treat25 → centerpiece30. All treat layers are1280×800 RGBA8, sRGB, straight alpha, full-frame top-left origin. Narrative concepts are1200×800 opaque RGBA. Imports: lossless, no mipmaps, no resizing/3D conversion, no premultiplication, alpha-border processing disabled, matching the prior exact-pixel contract. Godot GPU filtering and edge behavior still require in-app review.

## Artistic assessment and limitations

The understated ivory dish holds its silhouette on all cloths, and the pastry colors remain distinct without competing with the place settings. The new paintings keep the gouache material and imperfect domestic character. Dreamcap fits avoid redundant tableware and reward the actual brew choice. Optional narrative concepts reinforce hospitality without adding mechanics or unreadable writing.

The established treat region is deliberately small. At363px scene width a112px dish is roughly32px wide: pastry type/color reads better than crescent, clover or tiny crystal detail. Dreamcap is subtler still; its leaf motif and amber surface cannot carry recipe identification alone at that size. Retain genuine recipe text/accessibility information in the application. Do not enlarge or rearrange the approved table silently to resolve this. Food contact shadows are reconstructed approximations; no physically measured lighting is claimed. The leaf is repeated in both cups; this is a modest recognizable material convention, not two independently painted surfaces.

The isolated imports and CPU composites do not prove GPU sampling, app layout, narrative timing, saved-memory retention, phone performance or human enjoyment. No Android device was used. Optional concept frame studies are fit illustrations, not app screenshots. Recipe-page text should remain real UI text outside the painting unless Claude deliberately implements a proper overlay. Cupboard placement still needs a suitable narrative beat/journal decision: the current arrange view does not consume a stage picture.

## Review and next work

The complete technical-art package is ready for artistic review. All new pixels remain candidates; the Dreamcap representation gate alone is approved for development. After approval, Claude can integrate only the reviewed candidates using [the handoff](CLAUDE_HANDOFF.md), then verify actual recipe resolution, ActIV timing, memory display, touch/layout/GPU edges and physical Android behavior. No merge or live switch is authorized by this report. Final release acceptance remains separate.
