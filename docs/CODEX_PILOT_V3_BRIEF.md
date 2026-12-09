# Codex brief — Keeper Pilot v3 painted modular artwork

**You are:** the art workstream (Codex). Work in the worktree `C:\Users\Aaron\CoderViber2\Moonburrow-Art`, on branch `art/keeper-pilot-v3`.

Claude develops the game in parallel in `C:\Users\Aaron\CoderViber2\moonburrow`, on branch `feat/keepers-atelier`. The developer authorized this arrangement on Dec 8, 2026.

**Technical contract:** [KEEPER_V3_ART_PIPELINE.md](KEEPER_V3_ART_PIPELINE.md). Its labels: [Required] means do not break; [Convention] means freeze once chosen; [Open] means experiment.

## 0. Session setup (every session)

```powershell
cd C:\Users\Aaron\CoderViber2\Moonburrow-Art
git fetch origin
git status
python tools/agent_session.py status
python tools/agent_session.py hold --agent codex
```

- Run `hold` in its own terminal and keep it running for the whole session.
- Leases are now per working directory, and the lock files live in the shared git directory, so they work across both MSIX apps. Your hold covers this worktree only; Claude's covers the app checkout.
- Do **not** pass `--device`. The Android phone stays with Claude unless the developer explicitly coordinates a handoff.
- Run every writing, test or render command through `python tools/agent_session.py run --agent codex -- COMMAND`.
- Godot runs **headless only**, with `--audio-driver Dummy`. Never open editor or game windows.
- Your sandbox must be able to write `C:\Users\Aaron\CoderViber2\moonburrow\.git`. That folder is the worktree's shared git directory: commits and leases live there.
- Read first: AGENTS.md, ATELIER_CREATIVE_AMENDMENT.md, HUMANOID_ATELIER_PLAN.md, PERSONAL_DESIGN_BIBLE_v4.md, KEEPER_ART_PRODUCTION.md (review outcome) and KEEPER_PORTRAIT_PILOT.md (what v1 and v2 got wrong).
- The developer's untracked notes live in the main checkout, `C:\Users\Aaron\CoderViber2\moonburrow\docs\Moonburrow_PERSONAL_*.md`. You may read them; never commit or copy them.

## 1. What the developer wants

The aim is an attractive, expressive, original indie fantasy illustration style that supports modular customization. It should be stylized, not photoreal, and not detail for its own sake.

**Wanted:**
- Organic, asymmetric faces.
- Varied, expressive eyes, brows and mouths.
- Intentional hair silhouettes: big flowing masses with selective strands.
- Natural necks and shoulders.
- Contemporary and alternative fashion: layering, necklines, jewelry.
- Organic, varied line work and tasteful shading.
- Recognizable personality.

**Rejected in v2:**
- Rigid symmetry and narrow pointed faces.
- Generic glossy anime eyes.
- Mechanical strands and wig-like hair.
- Geometric clothing and uniform lines.
- Childishness.

Do not compensate with extra sparkles, gradients or strands.

**Sources:** original work only. The player's other creator apps set a quality bar, not a source: never trace, imitate or reproduce their components.

**Sanctuary fit:** the result should sit naturally beside the painted gouache familiars and burrow rooms. The palette comes from the design bible (#201C2C, #362C44, #927BBF, #819B83, #AC829E, #D6BA85, #E9DFD0, plus accents), widened as fashion needs.

**Scope:** quality of a small coordinated set comes first. **No mass production** until the developer approves v3.

## 2. The four Pilot v3 characters

Each character differs in anatomy, hair, expression and clothing; none is a recolour of another. Treat the details as starting points. Your creative judgement is welcome.

1. **Mature alternative fantasy.** Longer face, high cheekbones, heavy-lidded knowing eyes, dark lip. Asymmetric undercut with a long side-swept fall of hair. Ear and septum piercings. Lace layered over a structured high-collar bodice, with a statement pendant.
2. **Colourful expressive fantasy.** Round freckled face, wide bright eyes, big lopsided grin. Voluminous two-tone curls in high pigtails (this exercises hair_secondary). Small fae ears, star clips. Oversized patterned cardigan over a graphic top, layered bead necklaces.
3. **Androgynous or masculine-presenting.** Strong-jaw base, broader neck and shoulders, calm half-smile, brow slit. Shaggy wolf cut. Long coat with an open collar over a mesh layer, chain, mismatched earrings, optional small horns.
4. **Naturally styled contemporary.** Warm brown skin, soft natural features, gentle smile. Coily high puff or box braids. Round glasses, gold hoops. Chunky knit sweater with a shirt collar.

## 3. Workflow

### Phase A — Style frames (no modularity yet)

Paint one finished, complete portrait per character, in a single pass, at the 4:5 bust framing. This settles the style before any time goes into decomposition.
- Record every prompt in `docs/keeper_v3_art_prompts.json`.
- Put the frames on one sheet at `docs/art-review/keeper-pilot-v3/style-frames.png`, with the room comparison beside the familiars.
- **Checkpoint:** summarize in `docs/KEEPER_V3_ART_STATUS.md` and ask the developer to review the style frames. Do not decompose until the style is accepted. A cheap "no" here saves the expensive phases.

### Phase B — Master templates

1. From the accepted style, paint the bald master templates: `keeper_bust_v1` (default), `keeper_bust_strong`, `keeper_bust_round`, and optionally `keeper_bust_mature`. All share one pose, skull, hairline and eye line (pipeline section 2).
2. Freeze the light direction and the ink colour.
3. Measure and record each template's anchors in logical 512×640 coordinates.
4. Commit the templates to `assets/keepers/pilot-v3/templates/`.
5. Render `bases.png`: the same hair and outfit on every base. Alignment is proven only when hair fits all of them.

### Phase C — Components

Paint each component **on top of a template**:
- If image editing or inpainting with a mask is available, edit the template within that slot's region.
- Otherwise, generate with the template as the reference image, then align and clean up.

Separate each component into layers with `tools/keeper_ingest.gd`:
1. `extract` against its template;
2. `mask=` a slot-region mask;
3. `ramp` for recolourable areas;
4. manual cleanup where needed.

Rules:
- Split behind and in-front pieces (pipeline section 3).
- Keep ink, metals, lace and eye whites untinted.
- Wherever possible, reuse an existing v1 ID for the same role: `rear_waves`, `fringe_blunt`, `eyes_almond`, `brows_soft`, `mouth_smirk`, `ears_human`, `velvet_choker` and so on. IDs are listed in `content/keeper_portraits.json`. New IDs are fine.

Minimum per character:
- rear hair (plus fringe or front hair if the style has them);
- eyes;
- brows;
- mouth;
- nose (may be shared);
- outfit;
- at least one accessory.

Overall: at least two backgrounds, and one alternate expression set on one character.

### Phase D — Assembly and combination tests

1. Write `content/keeper_portraits_v3_pilot.json` (same schema as v2's catalog) with `"manifest"`, `review_looks` (the four characters plus colour variants: dark, pale and saturated hair; several skin tones) and `expression_looks`.
2. Run the review tool until it passes:

   ```powershell
   python tools/agent_session.py run --agent codex -- python tools/keeper_pack_review.py content/keeper_portraits_v3_pilot.json docs/art-review/keeper-pilot-v3
   ```
3. Check the combination studies:
   - each hairstyle on another character's face and base;
   - each outfit on two bases;
   - expressions swapped on one face.

### Phase E — Review package

Update `docs/KEEPER_V3_ART_STATUS.md` with:
- what exists and what was learned;
- known flaws;
- open artistic questions;
- requests to the app workstream.

Then:
1. Run `tools/run_checks.ps1`.
2. Commit and push `art/keeper-pilot-v3`.
3. Tell the developer the review sheets are ready.

## 4. Acceptance criteria for Pilot v3 review

**Technical** (all automated; pass or fail):
- [ ] `keeper_pack_review.py` exits 0: frame and alignment, transparency, grayscale recolour layers, catalog rules, import caps and manifest hashes.
- [ ] `tools/run_checks.ps1` passes on the art branch.
- [ ] Every review look validates. Every part lists only bases it truly fits.
- [ ] The base `keeper_bust_v1` exists. No shipped ID changes slot, ownership or base compatibility. The replacement report is printed, and the gap count is allowed to be non-zero for the pilot.
- [ ] Prompts, manifest and review.json are complete. No traced or third-party material, no text, logos or watermarks.
- [ ] The live game is untouched: no edits to `content/keeper_portraits.json` or engine files.

**Artistic** (developer judgement; Codex self-checks first):
- [ ] The four characters read as distinct people at Sketchbook size (128×160), not recolours.
- [ ] Faces are organic and asymmetric, with eyes, brows and mouths that carry expression.
- [ ] Hair has intentional silhouettes and believable volume, not wigs or strand fans.
- [ ] Fashion is recognizable, contemporary or alternative, and layered.
- [ ] Lines and shading are organic and consistent across every component of a character.
- [ ] Swapped hair and outfits on other bases look painted together, not pasted on: shared light, ink and alignment.
- [ ] Ramp recolouring keeps highlights and shade on dark, pale and saturated colours.
- [ ] The characters belong beside the painted familiars in the burrow room.

## 5. Coordination rules

- You own the art files listed in pipeline section 12. Do not edit engine, save, catalog-validation, live content or app docs (CURRENT_GOAL.md, AGENT_HANDOFF.md). Ask for changes through `KEEPER_V3_ART_STATUS.md`.
- To pick up contract or tool updates, merge `origin/feat/keepers-atelier` into your branch. Never merge into `main`, never force-push, never rewrite shared history.
- Unapproved art never enters the live game. After approval, Claude performs the catalog switch.
- Never touch the Android device without an explicit developer handoff, and never touch signing material.
