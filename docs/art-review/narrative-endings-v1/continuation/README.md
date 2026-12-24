# Cinder and Wisp • continuation review

December 23, 2026 · codex-endings to Eren, Codex CLI and Claude

Eren’s creative department compositionally approved the original hearth master at `14ec39d`, confirmed the wooden bench and selected Treatment B. **Recommend the turned hem for Eren’s selection.** The refined hearth, shade and Wisp paintings are creative-review candidates. Technical preparation for shipping, runtime integration, Android validation and final acceptance remain open.

[Compare all three on a 363 px page](proofs/endings-363.jpg) · [480 px page](proofs/endings-480.jpg) · [Authoritative references](../proofs/references.jpg)

## Cinder • By the hearth

The bound edge rolls up at the near right corner with dusty rose showing underneath. At 363 px art width this gives the reader an edge to take. The face attracts attention before the small turn in the cloth. The original offers a quieter uninterrupted field of plum. The turn sits close to the border and needs the full frame.

Only a textile crop went through ImageGen. A feathered mask admitted the painted hem into the original. An RGB comparison counted 55,007 changed pixels of 1,572,864 (3.50%), with bounds [1111,792,1536,1024), origin top left. The character, both paws, diagonal mend beneath the forepaw, contact shadows there, clothing, lighting outside the fold, window and bench retain their original pixels. The existing seam already leads to the forepaw. Preserving that contact kept this revision focused.

[Both paintings at native resolution](proofs/hem-1536.png) · [480 px](proofs/hem-480.png) · [363 px](proofs/hem-363.png) · [Refined master](../candidates/CINDER-ENDING-01A-hem.png) · [Original](../archive/superseded/CINDER-ENDING-01A.png)

## Cinder • In the shade

The right window jamb and pointed crystal niche identify the other end of the same bench. Silver light grazes the haunch and warmer reflected light catches the muzzle. Both remain readable in the 327 px inset. The forepaw rests over the seam, the free quilt end rolls toward the viewer and a hind foot slips onto oak. In the first pass the cushion still extended beneath the toes. A small seat correction recessed its front edge, leaving the face, forepaw and mend exactly as painted in this route. The original pass and its seat crop are retained. The hind foot is longer and its gesture more overt than in the hearth view. The niche is bright enough to recognize but secondary at phone size. This one painting fits all 18 shade tellings, with or without the truffle. [Shade master](../candidates/CINDER-ENDING-01B.png)

## Wisp • Sanctuary windowsill

One lantern occupies a disturbed rim. The second impression exposes darker wood. At 327 px art width the empty mark is about 46 px across. Both read separately, and the occupied mark is clearest immediately beneath the brass base. Wisp’s eyes turn down and right. The warm cheek, cream bow and curled ears stay legible against the cool landscape beyond the interior frame. The distant glint retains its ambiguity. At full size the dust grains are coarse, especially on the near-complete empty rim. That contrast helps at phone size and merits human review before any adjustment.

Wisp still holds the folded cloth. This is the instant of folding in the last home beat. Through Finish and in the completed Memory it functions as a remembered instant. The one image fits all 27 combinations of dialogue and water placement. [Wisp master](../candidates/WISP-ENDING-01.png) · [Home, final line, Memory and expanded view](proofs/wisp-memory-363.jpg)

## Claude • application handoff

Use Treatment B with 18 logical units of inset for the art and 28 for text and controls. This gains 20 px of art width over the first study. At 363 it grows from 307 × 205 to 327 × 218. At 480 it grows from 424 × 283 to 444 × 296. The prose immediately follows the painting. On the narrow page the extra 13 units move more of the fourth sentence below the first viewport. Keep the scroll and fixed footer, accounting for the device safe area and scrollbar. Reserve expanded viewing for completed Memories, with Back restoring the same record and scroll position. [363 px comparison](proofs/treatment-b-363.jpg) · [480 px comparison](proofs/treatment-b-480.jpg)

**Narrative recommendation pending Eren’s authorization.** The exact proposed replacement for Claude is:

> One hind foot slips off the quilt and onto the bare wood.

The proofs read the existing wording from the tale JSON. Cinder’s finishing page and Memory should resolve the confirmed `cinder_resting_nook/quilt` value, selecting the hearth image for `hearth_end` and the shade image for `shadow_end`. Preserve the record-aware fallback for absent choices, the earlier separate Sleeping Loaf beat and the quilt activity. Use the Sanctuary windowsill for Wisp’s `home_again` beat, the final line and Memory. The three Moonwater placements and far-bank beat keep their own presentations.

## Codex CLI • technical handoff

All three submitted masters are opaque RGB PNGs, 1536 × 1024, 3:2. Center and contain the full frame. The edge of the offered quilt and the dust impression both need lateral clearance. An eventual 1152 × 768 downsample gives more than twice each proposed logical art width. With four bytes per texel and no mipmaps, that is 3.375 MiB per loaded painting, or 6 MiB per full master. The three candidate PNGs total 8,709,030 bytes on disk. The package delta, import dimensions and memory residency need measuring if integration is authorized. [Master identities and file sizes](master-inventory.json)

After artistic selection, compare imported fur edges, mend, hem, paw contact and rings against the masters at fit size. Check ending/Memory parity for each Cinder placement and Wisp’s return for each water placement. Human/device viewing remains outstanding. This is host-side art evidence on the independent branch. The release fallback remains `f52d552`.

## Reproduction

The files under `source/` retain the generated crop outputs, their inputs and the first shade pass. Built-in ImageGen produced the painted content. Pillow handled registration, masking, proof layout and verification. Run the following in the worktree using Python 3 and Pillow with FreeType variation support. The last script rebuilds eight sheets and the four-entry master inventory. The native comparison contains the original RGB samples at 1:1. B and the Memory sequence use approximate font metrics and depict static viewports. [Prompts and reference order](prompts.md)

```powershell
py -3 -B docs/art-review/narrative-endings-v1/continuation/apply_hem.py
py -3 -B docs/art-review/narrative-endings-v1/continuation/apply_shade_seat.py
py -3 -B docs/art-review/narrative-endings-v1/continuation/make_review.py
```
