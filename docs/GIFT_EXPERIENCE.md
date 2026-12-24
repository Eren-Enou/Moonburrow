# The Christmas letter: how the gift page works

**Status: complete draft with all twelve paintings (December 24, 2026; envelope approved, paper, key and card front awaiting Eren). Nothing published.**
Eren's decisions of December 23 are built in (below).
Branch `gift/christmas-letter-2026`. The letter is Eren's, approved at 595574e
(`tools/gift/letter.txt`), and is shown word for word. The game and the 1.0.0
candidate are untouched: everything here lives in `tools/gift/`,
`tools/gift_package.py`, its tests and these documents. Godot ignores
`tools/gift/` (`.gdignore`) and the export excludes `tools/`.

Related: GIFT_DELIVERY.md (how the gift reaches the phone),
GIFT_ART_REQUIREMENTS.md (the paintings needed from Astra).

## The four stages

One page (`page/index.html`), plain HTML, CSS and a short script, with every
font and picture beside it. Nothing is fetched from anywhere else: no
analytics, no tracking, no sound. The address bar keeps the place, so reloading
or the Back button never loses it.

| Stage | Address | What she sees |
|---|---|---|
| 1. The envelope | (none) | A sealed ivory envelope on a dark, candlelit desk: "For Daelyn", "CHRISTMAS 2026", a crescent-moon wax seal. No name of the game, no island. The tab says "For Daelyn" |
| 2. The letter | `#letter` | The letter on ivory paper: "Daelyn," and "Eren" in a handwritten script, the paragraphs in Cormorant Garamond. She scrolls at her own pace; nothing moves by itself |
| 3. The key | (below the letter) | After a long pause of desk below the signature, a small brass key and "A little place of your own." |
| 4. The reveal | `#moonburrow` | The island and the golden wordmark, as on the original download page; the tab becomes "Moonburrow". "Download Moonburrow", the Samsung steps (folded, under a clear heading with an open/close button), the help, the checksum, and "Read the letter again" |

## Transitions

| From → to | What happens | Time |
|---|---|---|
| Envelope → letter | Touch the seal: it lifts and fades (0.5 s). The flap turns up on its hinge, showing the plum lining (0.95 s, from 0.3 s). The letter rises from the pocket (1.1 s, from 1.3 s). The envelope fades (0.7 s), and the letter page settles in (0.9 s) | about 3.7 s |
| Key → reveal | Touch the key: it turns a quarter, as in a lock, and brightens (0.8 s). Warm candlelight spreads from the key and fills the screen (0.95 s). It fades to night as the island appears (2.2 s), then the wordmark rises (from 0.9 s) and then the button (from 1.7 s) | about 4 s |
| Reveal → letter | "Read the letter again": straight to the top of the letter | at once |
| Back from the reveal | Returns to the key, where she left | at once |

At rest:
- The envelope is still.
- After 6 seconds without a touch, "Touch the seal" fades in beneath the
  envelope. At the same moment the seal warms once and then stays still: it
  does not pulse.
- The candle's light on the desk breathes very slightly (opacity 0.9 to 1,
  over 7 seconds).
- When touched or focused, the key lifts, tilts and catches the light.

**Reduced motion** (the phone's setting): there is no flap, rise, turn, glow,
flicker or bloom. Every change is a quarter-second fade.

**Without scripts**: the envelope is skipped. The letter, the key (a plain link)
and the download follow one another on one page.

## Captures and what they showed

Captures are made with the page open in headless Edge, at a phone's size
(412 × 915 CSS px, at 2× density, as a Galaxy S-series) and at 1440 × 900.
They cover every stage and several moments inside each transition: 23 frames
each size, plus one with scripts off. **They are desktop renderings in
Chromium's phone emulation, not a test on a phone.** Opening the page on a real
Galaxy phone in Samsung Internet and in Chrome is still to do.

Found and fixed in the captures:
- The download button's text had the same gold as the button. A link-colour rule
  outranked the button's own. Fixed.
- The draft label listed every stand-in and ran over the text at the bottom of
  the screen. It now reads "Draft · stand-in art".
- On a computer the letter's lines ran to about 66 characters. The sheet is now
  680 px wide with 23 px type: about 60 characters a line (counted in the
  captures), and 31 to 39 on a phone.

Checked and as intended:
- The opening plays in order: the flap passes behind the rising letter at its
  midpoint.
- Back and rereading work.
- Reduced motion and the no-scripts view both read cleanly.
- Every paragraph break of the letter is kept.

## Tests (tests/test_android_gift.py)

- The letter on the page is the approved text: every paragraph, in order, every
  character.
- A changed `letter.txt` is refused, because its SHA-256 is pinned.
- Stand-in art is accepted only with `--draft`; the final package refuses it and
  writes nothing.
- The page fetches nothing from anywhere else.
- It has no audio.
- It keeps its reduced-motion rules.
- Moonburrow's name appears only in the reveal.
- The stages come in order.
- The earlier safeguards still hold: only the game itself, signed with the
  permanent key, not debuggable, vibration only; a new folder each time;
  https only.

## Eren's decisions (December 23), as built

1. **Privacy**: the final package needs an unlisted address, with one random
   part of 24 or more characters and no word that names the game or the
   people. `gift_package.py --new-address` makes one. The page still works with
   no connection and no host at all.
2. **Printed card**: `card/` is now reveal-safe: "For Daelyn", the QR code and
   "Point your phone's camera here.", on the `card-front` painting (a stand-in
   for now). The earlier island card is kept as `card-moonburrow/`.
3. **Handwriting**: Pinyon Script stays. Transparent handwriting images
   (`hand-address`, `hand-greeting`, `hand-signature`) replace the font in
   place, with no layout change, whenever they exist (GIFT_ART_REQUIREMENTS.md).
4. **Samsung steps**: still folded. The heading is larger and carries a gold
   round button that turns over when open, and a line under the heading says
   "Four short steps. Touch to open them." ("Touch here to fold them away."
   once open).
5. **The seal's hint**: kept at 6 seconds. The repeating glow is gone; the seal
   warms once, with the hint.
6. **Apostrophes**: shown as typographic ’ on the page. `letter.txt` keeps its
   own characters and its pinned hash; the test checks that the page equals the
   source, word for word, with only that substitution.
7. **Direct access**: the address ending `#moonburrow` goes straight to the
   download, for later updates.

## Recordings

`recording-mobile.mp4` (77 s) and `recording-desktop.mp4` (69 s) in the draft
folder are each one uninterrupted visit:
1. the envelope at rest, until the hint appears;
2. the seal and the opening;
3. the whole letter, read at an even pace;
4. the signature, then the key and its turn;
5. the candlelight, then the island;
6. the folded Samsung steps, opened;
7. the help, down to "Read the letter again".

They are frames from headless Edge at about 13 a second, joined at their real
timing. Motion therefore looks a little less smooth than in a browser. They are
not a recording from a phone.

## Building the draft

```
python tools/gift_package.py --apk <Playtest 59 APK> --url https://example.com/for-daelyn/ --out <new folder> --draft
```

Open `page/index.html` in a browser. The final package (no `--draft`) is made
only with the final 1.0.0 APK, all paintings in `tools/gift/art/`, the real
address, and Eren's authorization.
