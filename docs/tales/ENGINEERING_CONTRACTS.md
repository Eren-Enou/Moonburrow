# What the last four tales need: engineering contracts (December 20, 2026)

For Astra (story), Codex (technical art) and whoever builds them. **Nothing here is story canon.** No ids, rewards, lines or requirements below are agreed; where a name appears it is a description. A tale is built when both lists for it are delivered and Eren has approved them. Until then no player can reach any of it.

Checked against the code on `feat/wisp-morel-integration`. Earlier notes: [FAMILIAR_FEASIBILITY.md](FAMILIAR_FEASIBILITY.md); how to write a tale: [TALE_AUTHORING.md](../TALE_AUTHORING.md).

## What exists and is tested, for all four

| Needed | Already there | Tested by |
|---|---|---|
| Conversation, choices, replies, leaving and resuming at any answer | `conversation`, `choose` | `tales_test`, `tale_walk_test` |
| Placing something, seeing it at once, changing it, "Not now" keeping the place | `arrange` with a `canvas` and pieces at registered points | `garden_test` (Wisp's three places), `painted_scenes_test` |
| Try, preview, keep or cancel after the tale | `redesign` | `redesign_test`, `garden_test` |
| A Keeper as they were that day, unchanged by later edits | `keeper` part, `ending_keeper` | `tale_keeper_test` |
| A part that can be passed by | `optional` on `gather`, `give`, `keeper`, `name` | `tale_framework_test` |
| Giving something brewed | `give` (spends one) | `tales_test` |
| Beginning only after something else | `requires`: a friend, finds, an earlier tale, story pages, what is grown, a Keeper changed, and every journal condition | `tale_framework_test` |
| A pose for a part or a single beat | `pose` | `tale_expression_test` |
| Remembering, telling again, remarks afterwards | every tale | `tale_retelling_test` |
| One double tap is one tap; the way on is on the screen | every tale, by itself | `tale_walk_test` |

**So a tale without a new kind of interaction is content, not code.** Only Nyx might need code, and only if the story has the player trace something.

## What every delivery must have

**Astra:** the lines in order, one beat at a time; each question with every reply; what a "Not now" offer says; the ending; what the Journal says of each choice; two or three remarks for later days; the reward, from what exists (a note, a colour, a look, a light) or a request for a new one; whether any part may be passed by; what must come before. Names for names and ids are engineering's to propose and Eren's to confirm, because they are in saves for good.

**Codex:** each picture at its shipping size with a manifest: path, canvas, top-left corner of each piece, draw order, SHA-256, and which choice draws which piece. Straight alpha, lossless, no mipmaps. A contact shadow as its own piece where something rests on something. Nothing in the bottom of a painting that a button would hide: pictures stand **above** the controls, never behind them.

Limits the Moto G sets: an arranging page has room for a picture about 225 units high (a wide one) with three rows of three choices; four choices make one row; a fifth starts a second row and costs 80 units. Labels of up to about 16 letters stay on one line in a row of three.

## Wisp

**Built (December 21):** Astra's *Where the Lanterns Go*, approved by Eren, is `wisp_lanterns` in content/tales.json; `tests/wisp_tale_test.gd` tells all 27 ways, closing and reopening after every step. Codex's far-bank glint stays a review study, not in the game: the beat is text-led. The scene below is unchanged.

**Scene:** the whole scene, in the light Eren chose (candidate E, with a halo, December 20). Lantern, reflection, glow and halo move together between three places; each choice is seen at once and can be changed until confirmed; "Not now" keeps the place; it comes back after the game closes. `tests/fixtures/wisp_moonwater_technical.json` runs it with stand-in lines, in tests only.

- **Astra:** the approved narrative. What each of the three places means, or that they differ only in look; what is said of each; whether the lantern can be moved again on later visits (`redesign`) or rests where it was left; title, reward, requirement.
- **Codex:** nothing more for the scene. `MB-0001` (the five files) waits for Eren's merge; E's four pieces are in `assets/tales/wisp_lanterns/luminosity_e/`.
- **Engineering, once the words are in:** content, the saved ids, the picture test on the final ids, a phone check of the tall painting. The painting is 1188 × 1320 and takes nearly half the screen, so a prompt on that page should be three short lines at most.

## Cinder

**Built (December 22):** Astra's *Something Worth Keeping*, approved by Eren, is `cinder_keeping`; `tests/cinder_tale_test.gd` tells all 36 ways, closing and reopening after every step.

**Ready:** two places for a quilt are one category with two options over the existing nook; a sleeping pose is a `pose`.

- **What "inventory-based" can mean today.** *Something brewed, spent*: `give`, optional if wanted. *Something owned, not spent*: a `gather` condition on a treasure kept or placed; optional too. *Something foraged, spent*: **does not exist**. Nothing in the game takes a foraged thing outside brewing, so the story should not need it.
- **Cinder inside the scene:** a layer in the scene like any other piece, at a registered point. It cannot walk or blink. If Cinder should be drawn in the nook, Codex must supply Cinder as a piece for that canvas; the conversation portrait is a different picture and should not be pasted in.
- **Seen working:** the quilt and shadow in both places, with stand-in words, in tests only (`tests/familiar_drafts_test.gd`). Eren approved both places on December 20; the pictures are in `assets/tales/cinder_nook/`.
- **Later visits:** `redesign` if the quilt may move; otherwise the memory is enough.
- **Astra:** the narrative; what each place for the quilt means; whether anything is given, and whether it may be passed by.
- **Codex:** done; the quilt and shadow at both places are approved and in the game's assets. Cinder drawn on the quilt would need its own contact art.

## Selene

**Built (December 22):** Astra's *A Moon of Many Faces*, approved by Eren with the empty gallery and the right-hand Keeper snapshot, is `selene_moon_gallery`: the fixed scene `selene_gallery` (SELENE-04 V1, the right arch mask and Codex's frame-study rim, all byte-identical to the approved files), the saved Keeper drawn into the right opening through Codex's surface recipe (92% portrait, warm/cool cast, 1.2 px softened mask) on a display copy, the rim only when a Keeper hangs there. SELENE-00 H4 for speech, SELENE-03 FP2 for the seated beat. `tests/selene_tale_test.gd` tells all 36 ways, closing and reopening after every step, with unnamed, long and brace-filled names, an empty sketchbook, a decline, and the source design renamed, redrawn and deleted after it was hung.

**Ready:** the player's Keeper as they were, drawn by the same code as the Atelier; every Keeper offered from the Sketchbook; no Keeper yet leads to the Atelier or, if the part is optional, past it. The painted gallery with an empty frame is the right picture for a player without one.

- **Not decided:** where the portrait stands. *Beside* the gallery picture costs nothing and works today. *Inside* a painted frame works too since December 20: a scene piece `{"keeper": "<the keeper part>", "at", "size", "order"}` draws whoever was brought, as they were that day, cut off at the opening's edges; with nobody brought it draws nothing and the painted frame stays empty. `tests/familiar_drafts_test.gd` runs it in the approved gallery with Codex's proposed opening (900,133, 465 × 607) and rim, in tests only. The opening is a rectangle: an oval or leaning frame needs its rim painted over the portrait as a separate piece.
- **Known risk:** portraits are drawn from part ids. Snapshots taken with today's Atelier must still draw after a painted catalogue replaces it. Shipped ids are never removed, so this holds as long as Codex's replacements keep the same ids.
- **Astra:** the narrative; whether one portrait or several; what is said when there is none; what is chosen (a frame? a place? a title?) and what stays changeable.
- **Codex:** the gallery at shipping size; the frame's opening in canvas pixels, if the portrait goes inside, and the frame's rim as its own piece if it is not a plain rectangle; each choice as its own piece.

## Nyx

**Built (December 22):** Astra's *When the Stars Remember*, approved by Eren with Ears V2 and Lantern V2 (NYX-00-H5 for speech), is `nyx_stars`: a new `stars` stage over the approved Starfall and its prepared trails and stars (`assets/tales/nyx_starfall/`). `tests/nyx_tale_test.gd` tells all 18 ways, closing and reopening after every step, and checks touch reach, double taps and leaving at every group. Not built: the Journal does not list a waiting tale's unmet needs (waiting tales are not shown at all), and screen readers get only the "Group N of M" label.

**Ready:** coming last is a matter of `requires` (story pages, other tales, friends). Stars placed at fixed points are an arranging scene; what they make together is an `effect` of the scene.

- **Not in the game:** drawing a constellation with a finger. The hard part is solved in the workshop prototype (`prototypes/nyx_constellation.gd`, December 20): stars are joined by tapping or by drawing, the page does not scroll under a drawing finger, and there is no way to fail. Its fourth sky is the approved NYX-02 with Codex's five proposed places and stars. A tale would need it as one new kind of part, with its own phone check. **That part will not be written on a guess**: choosing stars may be all the story needs.
- **A caution for the story:** a requirement on every other tale makes Nyx the one thing a player may never see. The notes suggest the five story pages and no more.
- **Astra:** the narrative; what comes before; whether the player chooses, places or traces; how many outcomes, and that none is the right one.
- **Codex:** star pieces and lines for each outcome on the landscape Starfall (NYX-02), with their points. A lit and an unlit star and five places are proposed (December 20); which stars, and how many outcomes, waits for the story. The game draws the lines.

## Order

Wisp, then Cinder, then Selene, then Nyx: least new work first, and Nyx last because the story wants it last. Wisp needs only words.
