# Phase V art handoff — first approved resources

## Wisp E

Use [Wisp E manifest](wisp/manifest.json). Keep `assets/art-prepared/wisp-moonwater-v2/moonwater.png` at **1188×1320** and existing FP3 unchanged. Four new individually prepared RGBA pieces are in `assets/art-prepared/wisp-luminosity-e-v1/`: `lantern.png` **79×155**, `reflection.png` **134×142**, `glow.png` **134×52**, `air-halo.png` **160×220**. All are byte-exact copies of the reviewed E candidate. Draw in this order: background, reflection, glow, air halo, lantern. Coordinates are source-canvas top-left, no rescale:

| Position | Reflection | Glow | Air halo | Lantern |
| --- | --- | --- | --- | --- |
| Left | (218,725) | (218,707) | (206,546) | (246,579) |
| Centre | (503,725) | (503,707) | (491,546) | (531,579) |
| Right | (788,725) | (788,707) | (776,546) | (816,579) |

Source/output hashes, true alpha counts, native composites and mobile previews are in the manifest. The three 640×711 composites reproduce the previously approved review candidate byte-for-byte. Use lossless RGBA imports with straight alpha, no premultiplication, alpha-border fix, mipmaps or size cap. Recheck live rendering, transitions, portrait crop and Android on your side. Keep the unfinished Wisp tale inaccessible until Astra's narrative handoff.

## Cinder dual quilt

Use [Cinder manifest](cinder/manifest.json). The approved nook background is **1280×801**. Prepared pieces: `assets/art-prepared/cinder-dual-quilt-v1/quilt.png` **293×220** and `contact-shadow.png` **277×182**, both byte-exact copies of the prior validated pieces. Draw background, shadow at order 10, quilt at order 20:

| Technical position | Shadow top-left | Quilt top-left |
| --- | --- | --- |
| Hearth | (297,349) | (289,325) |
| Shade | (792,349) | (784,325) |

Native composites reproduce the previous approved-source proofs **exactly by SHA-256**. The two placement labels are technical references, not permanent narrative/save IDs. Use lossless straight-alpha PNG imports with no premultiplication, border fix, mipmaps or size cap. FP1 Sleeping Loaf remains a separate conversation illustration; do not place it onto the quilt. Astra's story contract still governs saved selection, reward and progression. Both choices should read as care, not success/failure.
