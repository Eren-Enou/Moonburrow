# Pilot v3 art workstream status

## Active Phase B — developer-approved painted direction

The developer approved the Phase A direction and requested a small real interchangeable pilot. The historical Phase A pending-review wording below is retained as checkpoint history; it is superseded for style exploration. Final release and live-catalogue approval remain absent. Phase B work is confined to the art worktree with no device lease. See art-review/keeper-pilot-v3/PHASE_B_TEMPLATE.md for preservation/refinement criteria and the measured template record for registration.

### Phase B tooling request to Claude

Baseline `tools/keeper_ingest.gd` fails to parse in Godot4.5.2 at line21: `var size := options.frame.split("x")` cannot infer a type from the Variant dictionary value. This persists after headless class-cache import. Please type that local (and verify the CLI entry point) on the app branch when convenient. The art workstream has not edited it. An isolated, explicitly typed art CLI under the owned review directory calls the **unchanged** shared `MoonKeeperIngest.fit/ramp/clean` implementation, so art extraction can continue without an app-side contract change. This is a launcher mismatch, not proof that generated art fits.

December 8, 2026. Phase A: four complete painted style explorations. Developer style approval is pending. Do not decompose or expand the catalogue until this checkpoint is accepted.

## Verified environment

- Worktree: `C:/Users/Aaron/CoderViber2/Moonburrow-Art`.
- Branch: `art/keeper-pilot-v3`; clean start at shared baseline `1beb8deb960264318cb94deea12afbbfe0a5b897`.
- Fetched origin; worktree-specific Codex writer lease acquired successfully through the shared Git directory. No device lease requested; Claude retains Android and the application checkout.
- Read CODEX_PILOT_V3_BRIEF.md, KEEPER_V3_ART_PIPELINE.md and the recorded v1/v2 review. Image-generation skill selected: built-in raster generation, not another code-drawn portrait revision.
- Existing component review/ingestion pipeline inspected. It is for the later modular phase, not evidence that complete style frames are interchangeable components.

## Current pass

Four distinct people: mature alternative fantasy; colorful expressive fae; androgynous/masculine wolf cut; natural coily contemporary. Exact prompts are recorded in keeper_v3_art_prompts.json. Raw generations belong under ignored `.tools/art-work/v3/`; selected full-size review paintings and comparison sheets will be under `docs/art-review/keeper-pilot-v3/`.

The established later contract remains 512×640 logical, 1024×1280 source layers, full-frame registration, separate grayscale ramp color/untinted detail, stable IDs and measured approved-template anchors. Phase A does not freeze anatomical coordinates, produce bald masters, certify recoloring or prove cross-base fit.

## Phase A paintings and assessment

Four complete raster portraits were generated with the built-in image_gen tool, one request per character, using the exact prompts in `keeper_v3_art_prompts.json`. No reference images, personal material, external artist work, SVG drawing, retouching or inpainting were supplied. The existing Button and sanctuary paintings were viewed for medium/palette comparison and appear unchanged in the review sheet. No seed/model revision was exposed by the tool. Output ownership/provenance is AI generation from original project briefs, not a claim of hand painting or an external asset licence.

Selected original PNGs are preserved byte-for-byte under `docs/art-review/keeper-pilot-v3/`, with raw copies under ignored `.tools/art-work/v3/raw/`. They are all opaque 1122×1402 paintings: approximately 4:5, **not** exact 1024×1280 registered production layers. Do not ingest them into the component catalogue as-is. The opaque plum wash is intentional for style review.

| Frame | Strongest result | Weakness / next revision concern |
|---|---|---|
| 01 mature alternative | Adult cheek/jaw planes, knowing gaze, asymmetrical undercut and tactile lace/velvet give a clear personality. | Crown clearance is very tight; lace and pendant detail disappear at room size. Expression is reserved rather than strongly crooked. High collar needs separate behind/in-front pieces later. |
| 02 colourful fae | Distinct grin, freckles, grouped curls and contemporary patchwork cardigan; strongest expressive silhouette. | Teal/coral is muted into sage/rose; the broad pigtails crowd the side margins. Pattern/necklace density competes with the face. Adult facial construction works better than the previous childlike geometry, but the playful styling still needs the developer's judgement. |
| 03 androgynous/masculine | Broader neck/jaw, relaxed mouth and shaggy silhouette distinguish presentation without a muscular caricature. | Brow slit is not clearly delivered; half-smile is subtle. Horn/hair separation and the fine silver chain are weak at thumbnail scale. Must retain actual shoulder/anatomy differences when creating shared fit. |
| 04 natural contemporary | Warm skin planes, grouped coils, open gaze and knit texture feel approachable and contemporary. | Large puff crowds the top, and sits higher relative to the face than the other hairstyles. Glasses/hoops lose definition at room scale; knit texture can become noise. Eye-height registration differs from the other frames and is not a reusable template yet. |

Across the set, organic faces, materials and hair masses are a substantial visual departure from v1/v2's vector construction. Plum shadows, matte texture and antique metals sit plausibly beside the painted room and Button. The style is more detailed and semi-realistic than a simple anime creator; the four share rather similar almond eyes, attractive noses and warm lighting. That is a potential generic-beauty bias to correct with more varied facial design, rather than adding decoration. Shared paper texture can also feel overly uniform. These are exploratory art judgements, not developer acceptance.

At 128×160 and 84×106, major hair silhouettes, skin contrasts and expressions remain distinguishable on the desktop sheet. Piercings, knit stitches, lace and horn details largely collapse. Future components should simplify tiny details, strengthen selected value edges and give the face more quiet space. A software contact sheet does not establish physical-phone readability, colour accuracy or perceived quality.

## Review recipe and evidence

- `docs/art-review/keeper-pilot-v3/style-frames.png`: four large portraits, exact-size Sketchbook/frame windows, room picture-frame mockups, existing Button and the v1 live fallback comparison. Room mockups are explicitly opaque framed paintings, not sanctuary sprites or a screenshot of the app.
- `style-review.json`: native dimensions, opacity, SHA-256 provenance of all paintings, sheet and comparison inputs; explicitly distinct from the later modular tool's `review.json`.
- `assemble_review.py`: reproducible Pillow 13.0.0 contact-sheet recipe. It only contains/scales copies; selected native PNGs are never cropped, stretched or retouched. Windows Segoe UI is used for review labels, with a DejaVu fallback; font differences may change sheet pixels on another host.
- Rebuild: under the Codex lease, run `python tools/agent_session.py run --agent codex -- python docs/art-review/keeper-pilot-v3/assemble_review.py`. Install Pillow normally or into ignored `.tools/art-work/v3/python`; raw paths are not needed after first ingestion.
- Expressions differ **between** the four people. Same-character expression swapping, bald masters, masks, anchors, transparency, ramps, component fit, compatibility rules, replacement coverage and memory cost remain unvalidated and unimplemented in this Phase A package.
- No Android access, runtime replacement, app UI change, save change or signing operation occurred.

## Validation checkpoint

The selected files decoded successfully, are opaque and have recorded hashes. The comparison sheet was visually inspected; overlapping labels found on the first composition were corrected without modifying any painting.

The full shared `tools/run_checks.ps1` is run through the held art session using `run_isolated_checks.py`. It copies tracked inputs to ignored staging, changes only the copied project's custom host user-data directory, and forwards Godot calls there with `--headless --audio-driver Dummy`. Host safety tests retain the real worktree ownership checks. This avoids sharing host fixture saves with Claude and makes no production project changes. See `host-checks.json` for the actual latest result.

**Actual result: passed.** All 43 host Python safety tests passed. Godot 4.5.2 import and the full requested suite completed without Godot error logs, including 192 Keeper portrait checks, 80 Sketchbook checks, 375 v2 pilot checks, 29 component-pack checks, 9 ingestion checks, 204 touch/scroll checks, save/content and original-save compatibility, two-process persistence, audio and the original merge progression. Expected headless virtual-keyboard warnings occurred in Back routing checks. These counts concern existing systems, not newly decomposed v3 artwork. Host checks used Dummy audio and establish no auditory assessment.

Setup attempts: running the suite from the staging folder was correctly refused by the lease guard, so the runner was corrected to run ownership checks in the actual held worktree. Windows PowerShell then dropped an inherited empty `GIT_CONFIG_VALUE_0`, making the host tests' Git metadata subprocesses fail; the runner now omits the optional `GIT_CONFIG_*` command-config array only in its test child environment. Normal Git config, lease capabilities and parent environment remain intact. No shared tools or ownership checks were modified.

## Checkpoint and next action

Awaiting developer review of **these actual four paintings**: overall sophistication, amount of realism versus anime influence, expression, fashion, presentation range and cohesion with the existing painted quality bar. Approval here is development art-direction approval, not final gift release acceptance.

Stop catalogue expansion here. After approval or targeted revisions, prepare aligned adult base templates with breathing room, establish anchors from the accepted art, then produce a small genuine interchangeable-layer pilot and run the existing compositor/pack validations. Never force these four independently generated anatomies into a common template by stretching the faces.

## Boundaries and approval

No changes to live content, renderer, saves, signing, v1 or v2. No Android access. No private personal references. No modular decomposition or mass production in this pass. Artwork is AI-generated and experimental, not human-painted or release-approved.

## Requests to the app workstream

No renderer, catalogue or asset-contract change requested for Phase A. The optional PowerShell Git command-config environment issue above is isolated in the art review runner; consider a shared test-launch solution if it appears in other desktop-agent sessions. No shared infrastructure was changed. The app branch can continue independently; do not switch the live catalogue to these flattened paintings.
