[Christmas Eve complete artwork and integration handoff](COMPLETION.md)

# GIFT-01 • The envelope

**For Eren’s composition review.** One pressed violet, a fern and a blind-embossed leaf suggest someone prepared the envelope by hand. The plum wax and bright incised crescent give the reader one clear place to touch. The lower panel is deliberately blank in the painting. The recipient and date in the browser captures are live type.

[Full painted master](source/GIFT-01.png) · [Phone comparison](proofs/mobile-comparison.jpg) · [Desktop comparison](proofs/desktop-comparison.jpg)

## Source and fit

Claude’s Git and Studio checkpoints agree on gift/christmas-letter-2026 at 9cf0c71. Studio’s handoffs/claude/gift-letter-draft-2 includes the corresponding working page, captures and ASTRA_ART_REQUEST.md. The source HTML and its stand-ins determine the slot geometry. The approved game splash informed pigment handling and evening shadows. No recognizable scene from it appears before the reveal. The existing reveal painting, wordmark, handwriting font, accessibility labels, motion timings and navigation belong to Claude’s implementation.

The master is an original 1536 × 1024 built-in ImageGen painting. Two further reference edits provide the empty desk and paper under the wax. All three originals and the [exact prompts](prompts.md) are retained. Registration uses the painted envelope crop (278,225)–(1252,830), then fits it to the page’s 16:11 envelope. The applied crop slightly changes the paper aspect relative to the full painting. The grain and embossed folds remain clear at the tested sizes. The portrait crop includes the chamberstick at the upper left. It feels closer and brighter than the desktop view, and the right-hand sprig falls outside that crop.

## Handoff to Claude

Seven review WebPs in [slots](slots/) use your exact basenames and are ready to trial in an isolated copy of tools/gift/art after creative selection. The desk plates are opaque 3200 × 1800 and 1440 × 3200, resampled from the 1536-wide desk painting. The portrait crop has 461 × 1024 actual source pixels. Those larger file dimensions provide registration rather than new painted detail. Inspect high-density phones before final intake. Total slot transfer is 1,118,910 bytes. Keep source PNGs and proofs out of the distributed page.

- Body/back and pocket are 1600 × 1100. The back supplies the plum interior. The pocket has a true alpha opening down to (800,560). The restored paper underneath the closed flap avoids a second flap when it lifts.
- The outside and lining are 1600 × 700 on the existing hinge. The lining mirrors the alpha outline vertically and uses a plum treatment of the same painted leaf emboss. The 400 × 400 seal has true alpha around its irregular rim. Retain Claude’s 19%-wide control centered at 50% / 54.5%; no new image map is needed.
- Keep the text band starting at 66% and the current HTML recipient/date. Keep the original reduced-motion and no-script paths. The approved letter file hashes to 1ec6b25b7519132037da3b0d84d96e3179a2e754d0e269bc6ad40d4db73180ab. No personal text was submitted to ImageGen.
- Edge rendered Claude’s original and the seven substituted slots in a temporary working page at verified 412 × 915 and 1440 × 900 CSS viewports, 1× raster. At both sizes a real pointer event hit the crescent, raised the flap and reached #letter. The opening capture uses the current paper-top stand-in. These are desktop browser tests. Physical Galaxy, touch feel and 2× sharpness remain open.

Regenerate slots with register.py. Run review.py with the Studio draft directory and the Edge executable as its two arguments. It uses Node with native WebSocket support to capture the page and check the seal target. The checkout’s implementation, letter, APK and hosting remain separate from the art package.

## Following the envelope decision

GIFT-02 will use a fixed botanical head, vertically seamless paper grain and a fixed foot, leaving live text free to flow at both widths. GIFT-03 will use a genuinely transparent upright key with the bow centered at (240,216) on 480 × 1200. GIFT-04 will use the approved envelope palette on a 1240 × 1748 portrait A6 front. Reserve the lower third for the real generated QR, its quiet zone and a short live or handwritten line. The existing island card gives away the gift and should remain a post-reveal option. The key, stationery and pre-reveal card await the GIFT-01 artistic decision.

