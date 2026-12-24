# The Christmas letter: painted art needed from Astra

The letter page (GIFT_EXPERIENCE.md) is built and working with stand-ins: flat
shapes in `tools/gift/placeholder/`, each marked "stand-in". They are not the
final art and must not ship: `gift_package.py` refuses a final package while
any stand-in remains. Each painting below replaces one stand-in, with no code
change, when it is saved in `tools/gift/art/` under its slot name.

Written December 22, 2026; updated December 24 with Eren's decisions (the
reveal-safe card front, optional handwriting). Eren approves the art; Codex
checks the technical fit (sizes, edges, registration, file weight).

## Outstanding art, at a glance

| # | Slot(s) | Needed for | Status |
|---|---|---|---|
| 1 | `desk-portrait`, `desk-landscape` | The envelope, the letter and the key | In: GIFT-01, e3bcc8a, approved by Eren |
| 2 | `envelope-back`, `envelope-pocket`, `envelope-flap`, `envelope-lining`, `seal` | The envelope and its opening | In: GIFT-01, e3bcc8a, approved by Eren |
| 3 | `paper-top`, `paper-middle`, `paper-bottom` | The letter (and the letter rising from the envelope) | In: GIFT-02, a7b7bb5, awaiting Eren |
| 4 | `key` | The key | In: GIFT-03, a7b7bb5, awaiting Eren |
| 5 | `card-front` | The printed card that keeps the secret | In: GIFT-04, a7b7bb5, awaiting Eren |
| 6 | `hand-address`, `hand-greeting`, `hand-signature` | Optional handwriting in place of Pinyon Script | Not needed: the font is the current choice |

Items 1 to 5 block the final package: `gift_package.py` refuses to make it while
any of them is a stand-in. **Since December 24 none is**: Codex delivered all
twelve files (zips/GIFT-COMPLETE-a7b7bb5-claude.zip, checksums verified, and
byte-identical to `art/christmas-gift-experience-v1` @ a7b7bb5). The seven
envelope files are Eren's approved GIFT-01; the paper, key and card front
await Eren's creative decision. Item 6 never blocks it. The island painting and the
golden wordmark used by the reveal are finished and unchanged.

## The look

A painted storybook, by the same hand as the existing Moonburrow splash (the
island under the moon), but indoors, at night, by one candle. Intimate, not
festive: no Christmas trees, baubles, snow, ribbons or holly, and no glitter or
sparkles. Light comes from a single candle at the **upper left** of the desk,
warm and low; every piece is lit from that side.

| Colour | Hex | Where |
|---|---|---|
| Midnight plum | `#1d1230`, `#2b1c44` | Shadows, the envelope lining, the reveal |
| Aged ivory | `#efe4cf` | Envelope, letter paper |
| Champagne gold | `#e8c987` | Small celestial marks, edges |
| Dusty rose | `#c99aa6` | Pressed flowers, the wax seal's highlights |
| Antique brass | `#b08a4a` | The key |
| Candlelight | `#ffd9a0` | The light itself |
| Ink | `#3b2a22` | The writing on the page (set live, not painted) |

**No words are painted into any piece.** "For Daelyn", "Christmas 2026", the
letter, the signature and "A little place of your own." are typeset live, so
they stay sharp and exactly as approved. Moonburrow's name and island must not
appear in anything here: they are kept for the reveal.

## Delivery

- sRGB PNG at the sizes below (twice the size, same proportions, is welcome).
  "Transparent" means a real alpha channel with soft, clean edges, and no
  shadow cast outside the object: the page adds shadows itself.
- File names exactly as the slot (e.g. `envelope-flap.png`). Codex turns them
  into web files; the page together must stay under about 5 MB of art, because
  it will be opened on a phone, perhaps on mobile data.
- Each stand-in SVG in `tools/gift/placeholder/` is a working template: same
  size, same geometry. Painting over its outline keeps everything registered.

## The pieces

### 1. The desk: `desk-portrait` and `desk-landscape`

| Slot | Size | Alpha |
|---|---|---|
| `desk-portrait` | 1440 × 3200 | Opaque |
| `desk-landscape` | 3200 × 1800 | Opaque |

A dark writing desk seen from above, candlelit from the upper left: the candle
itself (or just its glow) near the upper-left corner, an inkwell and a pen, a
book's corner, a few pressed petals and a sprig of dried flowers, near the
edges only. The middle is calm desk surface or a leather blotter, because the
envelope sits there (middle third of the height) and later the letter scrolls
over it. Phones crop the portrait version slightly at the sides; computers
crop the landscape one slightly top and bottom. Keep anything important away
from the outer 6 %. Dark overall: text in ivory is set over its lower half.
The page adds a slow, gentle flicker of warm light over the candle's corner.

### 2. The envelope, in four layers plus the seal

All four layers share one frame and are stacked exactly on top of each other.
The envelope is seen from the back (flap side), lying on the desk.

| Slot | Size | Alpha | What |
|---|---|---|---|
| `envelope-back` | 1600 × 1100 | Opaque | The inside of the envelope: only the V-shaped opening at the top is ever seen, in shadow, when the flap is open |
| `envelope-pocket` | 1600 × 1100 | Transparent where the opening is | The side and bottom folds of the back. Fully transparent inside the triangle (0, 0) – (1600, 0) – (800, 560); opaque everywhere else |
| `envelope-flap` | 1600 × 700 | Transparent around it | The closed flap, outside face. Hinge along the **top edge** (y = 0), point at about (800, 640) |
| `envelope-lining` | 1600 × 700 | Transparent around it | The flap's inside face, **as it looks once opened**: hinge along the **bottom edge**, point at about (800, 60). Exactly the flap's outline turned upside down |
| `seal` | 400 × 400 | Transparent | The wax seal |

- **Aged ivory stationery**, heavy and slightly textured, with a fine deckle.
- **Pressed flowers and botanical detail** on the pocket's lower corners;
  restrained.
- **Subtle celestial motifs**: a few gold stars or a thin crescent on the flap,
  barely there.
- **The lining**: midnight plum paper with a fine champagne-gold pattern of
  stars or small moons. It is seen for about two seconds as the flap turns up.
- **Keep clear** on the pocket a band across the middle, from about 66 % to 92 %
  of the height (y ≈ 726 – 1010): "For Daelyn" in script and "CHRISTMAS 2026"
  in small capitals are set there live.
- **The seal**: deep plum-rose wax, its outline irregular as poured wax is,
  about 350 px across, centred in its frame, with a crescent moon pressed into
  it. Its centre sits on the flap's point, at (800, 600) in the envelope frame,
  so the flap's point must lie under the seal. When tapped, the seal lifts and
  fades; no broken pieces are needed.

**How it moves.** The seal lifts and fades (0.5 s). The flap turns up on its top
edge like a page in 3-D (0.95 s); halfway, the outside face turns away and the
lining comes into view. The letter (the top of `paper-top`) rises out of the
pocket from behind its front folds (1.1 s). Everything then fades into the
letter page.

### 3. The letter paper, in three pieces

| Slot | Size | Alpha | What |
|---|---|---|---|
| `paper-top` | 1600 × 720 | Edges may be transparent | Head of the sheet, with the botanical embellishment |
| `paper-middle` | 1600 × 800 | Edges may be transparent | Plain parchment that **repeats seamlessly top to bottom** |
| `paper-bottom` | 1600 × 720 | Edges may be transparent | Foot of the sheet |

The letter is long and its length changes with the screen, so the sheet is
built from a head, as many middles as it needs, and a foot. The left and right
edges of all three must meet exactly at the joins (same paper width and edge
line; the stand-ins use x = 40 to 1560).

- **Head**: a restrained botanical embellishment (pressed flowers, a fine vine,
  perhaps a small crescent) **in the top 400 px only**. Below that it is plain
  paper: the greeting, "Daelyn,", starts at about 480 px down.
- **Middle**: no stains, flowers or marks that would repeat visibly; just the
  paper's grain and a soft darkening towards the edges.
- **Foot**: plain in the top 300 px (the last lines and Eren's signature, at the
  right, sit there); a small flourish or sprig may sit low in the centre or
  lower left; a gentle deckled bottom edge.
- Text is set in dark ink at text widths of 9.5 % margin either side; keep the
  paper light and even enough to read comfortably for several minutes.
- `paper-top` is also the letter seen rising out of the envelope.

### 4. The key: `key`

| Slot | Size | Alpha |
|---|---|---|
| `key` | 480 × 1200 | Transparent |

A small antique brass key, upright: the bow at the top, the shaft down the
middle, the bit at the bottom pointing right. A crescent moon is engraved in
(or forms) the bow. Warm, worn brass, lit from the upper left, with no cast
shadow. **The key turns around the centre of its bow**, which must sit at
(240, 216). It is shown small (about 70 – 90 px wide) on the dark desk, with
"A little place of your own." beneath it; it tilts and catches the light when
touched, then turns a quarter as if in a lock before the warm light fills the
screen.

### 5. The card front: `card-front` (planned, Eren December 23)

| Slot | Size | Alpha |
|---|---|---|
| `card-front` | 1240 × 1748 (A6 portrait at 300 dpi) | Opaque |

The printed card goes in the parcel and is seen before the letter, so it must
keep the secret: **no Moonburrow name, no island, nothing recognisable from the
game.** The same desk-and-envelope world as the page, candlelit from the upper
left: for example the sealed envelope lying on the desk, a pressed flower
beside it. Keep these areas calm, because the card sets them live:
- **the top 25 %**: "For Daelyn" in script, in ivory;
- **the bottom 35 %**: the QR code (30 mm square, on a light tile) and
  "Point your phone's camera here."

Print at A6 with no bleed beyond the frame. The earlier card, with the island
and name, is kept as an alternative (`card-moonburrow/`) for after the letter.

### 6. Optional handwriting: `hand-address`, `hand-greeting`, `hand-signature`

Pinyon Script stays for now (Eren, December 23). If Astra or Eren later
hand-letters any of these, the page uses the image in place of the font, at
the same size, with no layout change:

| Slot | Words | Shown at |
|---|---|---|
| `hand-address` | For Daelyn | The envelope and the card |
| `hand-greeting` | Daelyn, | The top of the letter |
| `hand-signature` | Eren | The end of the letter, at the right |

Transparent PNG, dark ink (`#33231c`; the card's copy is lightened by the
page), trimmed with about 5 % clear space around it, **about 360 px tall**
with the baseline at roughly 70 % of the height. Width as the writing needs.
Shown at about 1.3 times the text size.

## Not needed

The reveal reuses the existing island painting and the golden wordmark
unchanged. No sound, no particles, no animation frames: all movement is done by
the page with the layers above.
