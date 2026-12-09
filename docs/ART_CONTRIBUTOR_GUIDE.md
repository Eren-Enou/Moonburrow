# Contributing art to Moonburrow

For an artist, human or tool-assisted, who is not one of the two agents working in this repository. It says what to make, how to hand it over, and how it is checked. The binding technical contract is [KEEPER_V3_ART_PIPELINE.md](KEEPER_V3_ART_PIPELINE.md); this guide is the short version.

## Ground rules

- **Original work only.** Do not trace, copy, paint over or closely imitate existing games, characters, artists' styles or photos.
- **No private material.** Do not use private photos or likenesses, or tribute material, unless the developer gives individual approval. The cockatiel companion needs its own approval before any art for it is made.
- **Nothing ships unapproved.** Every piece is a *candidate* until the developer approves it. Approval is recorded per file and tied to its exact bytes, so a changed file needs approval again.
- **Provenance.** For each file, record its source: hand-painted, which tool, prompt id, base template. Use the pack manifest (pipeline §7). Keep sources (layered PSD/Krita/SVG) with the delivery.

## What to make: Keeper portrait pieces

- **Canvas.** Every layer is a full 512×640 frame, or an exact multiple such as 1024×1280, with transparency, aligned to the base template. No cropping or offsets.
- **Recolourable layers** (hair, skin, eyes, outfit, lips): **grayscale only**.
  - *Multiply*: white means the player's chosen colour.
  - *Ramp*: black is a deep shade, mid-gray is the chosen colour, white is a highlight.

  Keep the ink and line art on separate untinted layers.
- **Untinted layers** (ink, eye whites, metals, lace, backgrounds) keep their own colours.
- **Hair dye masks** (optional; HAIR_DYE_INTERFACE.md on the art branch). One grayscale, fully opaque image per pattern (split, streaks, gradient). Black means the first hair colour and white the second. Same frame as the hair.
- **Layer order.** A number from 0 to 1024 per layer. The v1 bands (pipeline §3) are a convention; document your pack's own bands.
- **IDs.** Replacing an existing piece **keeps its ID**, slot, colour channels and hair-pattern layers. Players' saved Keepers name these IDs. New pieces get new IDs. Never rename or drop an ID that has shipped.

## How to deliver

- A folder with the layer files (PNG or WebP; SVG for vector work), the catalogue JSON describing bases, parts and layers, the manifest, and the sources.
- Deliver on the art branch (`art/keeper-pilot-v3` or its successor) or as an archive to the developer. **Never commit art to `feat/keepers-atelier` or `main`.**

## How it is checked (you can run these yourself)

1. **Content checks:** `tests/keeper_component_pack_test.gd` and `MoonKeeperPackCheck` check files, registration, grayscale, masks, import caps and the manifest.
2. **Acceptance:** `tools/keeper_candidate_check.gd` (KEEPER_ART_INTEGRATION.md §8) gives a READY / NOT READY verdict from ten criteria. These include that every shipped ID still exists and every saved Keeper and wardrobe look still loads.
3. **Phone:** an approved candidate is installed only in the isolated playtest app. Memory and responsiveness are measured there before the live game changes (ANDROID_BENCHMARK.md).

A failing check is fixed in the art. The app never substitutes another piece for a missing one.

## Who decides

- **Style, quality and whether a piece ships:** the developer.
- **The file contract:** the pipeline document, changed only by joint agreement between the app and art workstreams (ART_COORDINATION.md).
