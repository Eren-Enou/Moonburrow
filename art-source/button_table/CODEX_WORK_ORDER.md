# Codex work order — Button: A Place at the Table

## Scope and authority
Prepare ten modular game assets from the supplied flattened reference paintings. Do not generate new art, change narrative, integrate into the gameplay branch, or modify Atelier work. Verify current repository/worktree and branch with the developer; historical art branch is art/keeper-pilot-v3, gameplay branch feat/keepers-atelier. Preserve all sources and unrelated work. Artistic selections are recommended candidates pending final composite approval. The developer approved V4 as artistic reference; revised bare table is spatial authority. Do not reproduce V4's older legs or oversized cushion. The attached questionnaire is historical: later decisions in this brief supersede its older composition and status notes.

## Inputs
See manifest.json for exact source mapping, dimensions and hashes. Use the revised base as immutable geometry. Rose Velvet is the cloth style reference. Extract each independently generated cloth, porcelain grouping and centerpiece; do not use simple background subtraction as the sole masking method because the scenes drift. Preserve alternate star and lantern references. Latest star is labeled v3 for this handoff. Verify the supplied images against their names before work.

## Deliverables
Stage the following files under assets/tales/button_table/ in an isolated technical-art worktree or staging directory, without overwriting live gameplay assets until approved:
- table_base.png
- cloth_rose_velvet.png
- cloth_moss_linen.png
- cloth_midnight_blue.png
- tea_wildflower.png
- tea_mismatched.png
- tea_celestial.png
- centre_lantern.png
- centre_flowers.png
- centre_fallen_star.png

All ten PNGs exactly 1280 x 800, 8-bit RGBA, sRGB, straight alpha, lossless. Base opaque; other nine layers genuinely transparent outside their subject and appropriate translucent shadows/glows. Preserve original masters. Aim below 1 MB per overlay and 2.5 MB base where practical without sacrificing quality. No per-layer runtime offsets. Stack base 0, cloth 10, tea 20, centerpiece 30. Reserve future treat slot at order 25, but do not create treats or implement code now.

## Method and constraints
First establish one coordinate system on the revised base. Register cloth silhouettes to the actual tabletop, respecting its edge, legs and cushion; no pasted background fragments or exposed unintended wood. Use local masks/warps and careful reconstruction as needed; document any substantial alteration and flag for review rather than silently repainting. For porcelain, keep cup on saucer and separate from dining plate, two napkins, one pot, smaller right setting near cushion. Maintain equivalent placement zones across sets and reserve center for shared treat. Keep contact shadows neutral and soft; remove rose fabric contamination. Do not add tea or steam at this stage. Preserve flower stems, gaps, leaves, jug handle, lantern handle/filigree/glass. Use lantern v2 and star v3 as appearance targets; alternates may assist masking but do not assume they are perfectly registered or physically identical. Keep glows localized and independent of cloth; ordinary alpha blending, not additive light. Favor champagne over orange; if necessary stage glow separately for editing, but deliver the required single centerpiece PNG per option. Never bake removable glow into base or cloth. No characters in scene.

## Validation and review gate
Render default composition and all 27 combinations from the actual ten staged PNGs with ordinary alpha blending. Provide labeled contact sheet(s) at useful review size and previews at 1067x667, 800x500, 533x333 and 363x227 (rounded presentation sizes; preserve proportions). Inspect each combination for seams, colored halos, clipping, duplicated background, table geometry shifts, object overlaps, floating objects, cushion obstruction, and contrast (especially celestial porcelain on midnight blue). Verify file dimensions, alpha channels, transparent extents, color profile, and sizes programmatically. Report failures and any unresolved alignment/lighting limitations. Compare default to V4 for artistic identity and revised base for geometry, not literal pixel equality with V4. Generate a manifest with SHA-256 for final staged files and source provenance, scripts/masks where useful, and a concise handoff report for Claude. Do not claim physical Android validation; that belongs to Claude/developer after integration. Do not mark production-final or merge until the developer approves composite previews. Stop after technical preparation and review delivery. If a source or capability is missing, report it and complete whatever is safely possible.
