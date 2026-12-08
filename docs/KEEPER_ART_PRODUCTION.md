# Keeper portrait art production — method evaluation and Pilot v3 brief

**Status (December 8, 2026):** pilot v2 reviewed and **not approved** as the artistic direction. v1 stays in the live game; v2 stays in the repository as a technical fallback. No component mass production until a Pilot v3 direction is visually approved.

## Review outcome (developer, Dec 8)

The modular architecture is promising and must be preserved. The v2 portraits look too basic, rigid, childish and mechanically constructed: symmetrical faces, narrow pointed proportions with little anatomical variety, generic glossy eyes, mechanically arranged strands, wig-like hair, geometric clothing, uniform line work, personality carried only by color and accessories, and too little feminine, masculine and androgynous range. **More gradients, strands, sparkles or highlights will not fix this; the character design itself must improve.**

The target is original expressive indie fantasy illustration for a sophisticated character creator:
- organic faces and proportions, with varied eyes, brows and mouths;
- intentional flowing hair silhouettes, larger masses with selective strand detail;
- natural neck and shoulders;
- recognizable contemporary and alternative fashion with layers, necklines and jewelry;
- organic line work with controlled variation, and selective shading;
- characters with personality.

Stylized, not realistic. The player's own characters from other creator apps set the quality bar and general direction only; nothing is traced or reproduced, and those images stay out of Git.

## Honest capability assessment

| Who/what | Can do | Cannot do |
|---|---|---|
| **Claude Code (this environment)** | Write code and SVG, render and look at results headless, build compositors, recoloring, validation, ingestion and review tooling, and integrate any art into the game. | Generate or paint images: no image-generation tool and no drawing hand. Everything visual is coordinates in code. |
| **Codex (OpenAI desktop)** | Built-in image generation; it produced every painted familiar, room and ingredient (`docs/art_generation_prompts.json`, `ASSET_MANIFEST.md`). That painted work is the quality level the sanctuary already has. | Guarantee pixel-aligned, interchangeable parts from one-shot generations. Its quota was exhausted at the Dec 8 takeover; availability is the developer's call. |
| **Human illustrator** | True modular design: consistent anatomy, aligned layers, intentional fashion. The surest route to the bar. | Free or instant: needs a brief, budget and time before the Dec 20 feature freeze. |

**What v1 and v2 show.** Procedural SVG gives clean, perfectly aligned, recolorable layers. It also gives exactly the mechanical symmetry and regularity the review rejects. Hand-tuning paths by coordinates can make faces asymmetric and shapes more organic. But reaching expressive indie illustration that way is slow and uncertain, and Claude does not recommend it as the main route. Making ever more complex SVG generators would not reach the quality of illustrated or painted components.

## Production methods compared

| Method | Art quality ceiling | Modularity / alignment | Recoloring | Feasible by Dec 20 | Verdict |
|---|---|---|---|---|---|
| Procedural SVG (v1/v2) | Low–medium; mechanical | Perfect | Exact (multiply) | Yes | Technical fallback only |
| Improved hand-authored vector (Claude) | Medium; cleaner but stiff | Perfect | Exact | Partly | Not the main route; acceptable for simple accessories and frames |
| Layered raster from image generation (Codex) | High, matches sanctuary | Hard: needs a fixed template and mask-constrained edits, then cleanup | Good with grayscale value layers + ramp tint | Plausible for a small v3; risky at scale | **Recommended for v3**, if Codex is available |
| Transparent PNG/WebP drawn by an illustrator | Highest | Designed for it | Good with grayscale masks | Depends on commission time | **Best quality**; recommended if budget/time allow |
| Hybrid raster + vector | High | Good | Good | Yes, once raster exists | Use with either raster route: painted hair, skin and clothes plus vector line details, metals and frames |
| Artist/master templates per base | n/a (process) | Makes everything else align | n/a | Yes | Required for any raster route |
| Grayscale shading + color masks | n/a (process) | n/a | Keeps painted highlights on any color (ramp mode) | Yes, implemented | Required for any raster route |

## Recommended route for Pilot v3

A **hybrid raster pipeline on master templates**, produced by Codex image generation or an illustrator. Claude owns ingestion, validation and integration.

1. **Master templates.** Draw 2–3 bases on the fixed portrait frame: bald head and shoulders in one consistent pose, for example:
   - a soft oval face with a slender neck;
   - a strong jaw with a broader neck and shoulders;
   - a round, youthful face.

   Every base shares the skull, hairline and eye line, so hair and accessories fit all of them. Anatomy varies in the jaw, cheeks, nose, neck and shoulders.
2. **Components.** Each one is generated or drawn *on top of a template* (edits constrained to a mask, transparent background), then separated into full-frame layers. Raster layers are full-frame transparent PNG/WebP at any exact multiple of 512×640 (1024×1280 recommended).
3. **Recolor split.** Each recolorable area (hair, skin, iris, clothing primary) becomes a **grayscale value layer** using `"tint": "ramp"`: black is deep shade, mid-gray is the chosen color, white is highlight. Line art, eye whites, metals, lace and prints stay untinted. Hair dyes (split, streaks, gradient) keep working through the same shader.
4. **Validation.** `MoonKeeperPackCheck` (scripts/content/keeper_pack_check.gd; test `tests/keeper_component_pack_test.gd`) rejects:
   - misaligned frames and undersized raster layers;
   - empty layers, and non-background layers with no transparency;
   - colored recolorable layers.

   Then `tools/keeper_review_raster.gd` renders full-size, card-size and in-room review sheets headless.
5. **Integration.** A v3 catalog sits beside v1/v2 with the same schema. Swapping catalogs needs no save migration when part IDs and slots are kept. New anatomy uses additional bases, and a part's `compatible_bases` controls fit.

Known risks: image generation rarely keeps the same hairline, pose and lighting across separate requests, so expect a cleanup pass. Painted hair over different bases needs the shared skull to really match. Raster layers cost more memory than SVG (portrait textures stay capped at 512 px per side as today; measure on the Moto G before scaling up).

## Pilot v3 brief (original characters; no traced or reproduced references)

Four substantially different characters: different faces, hairstyles, expressions and clothing, not recolors.

1. **Mature alternative fantasy.** A long face with defined cheekbones, heavy-lidded knowing eyes and a dark lip. An asymmetric undercut with a long side-swept fall of hair. Septum and ear piercings. Layered lace over a structured high-collar bodice, with a statement pendant.
2. **Colorful expressive fantasy.** A round, freckled face, wide bright eyes and a big lopsided grin. Voluminous two-tone curls in high pigtails, small fae ears and star clips. An oversized patterned cardigan over a graphic top, with layered beaded necklaces.
3. **Androgynous or masculine-presenting.** A stronger jaw and brow, a broader neck and shoulders, a calm half-smile and a brow slit. A shaggy wolf cut. A long coat with an open collar over a mesh layer, a chain, mismatched earrings and optional small horns.
4. **Naturally styled contemporary.** Warm brown skin, soft natural features and a gentle smile. Coily hair in a high puff, or box braids. Round glasses and gold hoops. A chunky knit sweater with a collared shirt peeking out.

Deliverables:
- Full-size portraits.
- Sketchbook-size (128×160) previews.
- Component studies: at least one hair swapped between two bases, one outfit on two bodies, and expression swaps on one face.
- Each character framed in the burrow room and compared with the painted familiars.

Style anchor (from the sanctuary's recorded direction): original gothic-cute celestial storybook gouache with delicate plum ink, extended to contemporary and alternative fashion, a broader palette, varied line weight and selective shading. No text, logos or watermarks, and nothing copied from other creator apps.

## Decisions needed from the developer

- **Production route:** Codex image generation (when available), a commissioned illustrator, or both (Codex for v3 exploration, illustrator for final parts).
- **Reference calibration:** whether to share the player's reference characters privately in chat, so the brief can describe the quality bar more precisely. They would not be committed, traced or reproduced.

Until then, Claude continues engineering and gameplay work that does not depend on the art direction.
