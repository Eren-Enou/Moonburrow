# Selene · A Moon of Many Faces

> **Second dialogue pass, December 23, 2026:** the developer approved a second editorial pass, which changed 3 lines of this tale. This document is kept as it was first approved. The game's words are in `content/tales.json`; what changed, and why, is in [DIALOGUE_PASS_2.md](DIALOGUE_PASS_2.md).

*December 22, 2026 · Eren approved the script, viewing choices, empty gallery and right-hand Keeper snapshot routes. Prepared for Moonburrow Studio intake. No integration or device acceptance claimed.*

Verified against [game d679701](https://github.com/Eren-Enou/Moonburrow/blob/d679701/content/tales.json), [world guide](https://github.com/Eren-Enou/Moonburrow/blob/d679701/docs/WORLD_GUIDE.md) and [art 886127f](https://github.com/Eren-Enou/Moonburrow/blob/886127f/docs/art-review/release-readiness-2026-12-22/TECHNICAL_ART_HANDOFF.md). The live catalogue ends with Wisp. Keep existing save and reward handling. Check proposed IDs against Claude’s current registry before binding. Never promote fixture IDs, overwrite existing saves or migrate a workshop preview into a memory.

## Approved direction

Selene opens a gallery in her own honour, then spends the evening finding the best view for someone else. The Keeper chooses where the two of them look from. Both arches stay fixed. A saved portrait and a passing patch of moonlight each get a title and a proper opening.

## Invitation · Home

*Journal offer* · Selene is opening a gallery. She needs an opinion on the view.

Selene stands in a moonbeam, holding a small silver crescent against the wall.

“A portrait gallery,” she announces. “The moon has a different face every time I see it.”

“Naturally, it’s been studying me.”

**Visit the gallery** · **Not now**

## 1 · Look at the frames

*Show the approved empty gallery. Both arches are bare.*

“I stood in front of the left one for a good ten minutes.”

Selene steps back into the light.

“An excellent likeness. Difficult to maintain during supper.”

On the windowsill are two scraps of paper. One shows a wavering circle. The other has a tiny square with rays coming out of it.

“The Mirror Pool at Moonwater Shallows. And a piece of fallen star-glass in Moonlit Meadow.”

You pick up the square. The rays take up nearly the whole page.

“That was a preliminary study,” says Selene. “Of the rays.”

## 2 · Find the moon twice

“Where else have you seen it? We could go and look. Or we could try the window.”

**Wander** · **Stay in the gallery** · *Accept either known find immediately through the existing gather control.*

**Either find**  
You tell Selene about the reflection you found.

“It can look different without being a different moon.”

Selene regards the little square. “I suppose that one can stay.”

**Stay in the gallery**  
Selene tilts the silver crescent until a second one rises in the window glass.

“Two moons. And neither of us had to put on a coat.”

She leaves it tilted so you can see both.

## 3 · The right-hand frame

“Would you care to show me someone from your sketchbook?”

“Or shall we give the moon the whole evening?”

*Offer every saved Keeper, optional Atelier access and* **Leave the frame empty**. *Show the chosen result in the right arch. Left stays empty.*

**Saved Keeper**  
Selene studies the portrait of {keeper:gallery_keeper}.

“What a dreadful place I’ve been standing.”

She steps aside. Her shadow slips off the portrait.

**Empty frame**  
A sliver of moonlight falls across the stone inside the arch.

Selene leans forward. Her shadow covers it.

“Oh. Excuse me.”

She steps aside. The light comes back.

## 4 · The best view

“Now. Where would you put the first two visitors?”

*Choose one. The visitors are Selene and the Keeper. Keep the picture fixed.*

**Side by side**  
You stand beside Selene. One ear is exactly in your line of sight.

“An unfortunate feature of the architecture.”

The ear folds down.

**Sit on the floor**  
Selene sits, then shifts a little to make room for you.

“A very fine angle. Nobody looking down their nose could see it.”

## 5 · The first visitors

*Show Gallery Appreciation as separate conversation art for the seated line. Play one viewing beat, then one exhibit beat.*

**Side by side**  
You tip your head a little to the left.

Without looking round, Selene moves her ear another inch.

**Sit on the floor**  
From here you can see the underside of the sill. There’s a little square drawn on it, with rays.

“Another preliminary study,” says Selene.

**Saved Keeper**  
“What shall we call it?” Selene asks.

You read the name from your sketchbook. “{keeper:gallery_keeper}.”

Selene tries it softly, then once more in her very best gallery voice.

“{keeper:gallery_keeper}, by moonlight.”

**Empty frame**  
“I shall call it *The Moon at the Right-Hand Edge*.”

The light slips a little further across the stone.

“*The Moon, a Little Further In*.”

You wait.

“I can see this one’s going to keep me busy.”

*All routes*

“Which face do you think is the moon’s favourite?”

| Keeper answer | Selene’s reply | Journal |
|---|---|---|
| It made room for both. | “Yes. Though I distinctly recall being the one who moved.” | You noticed there was light enough for both frames. |
| It kept changing its mind. | “A perfectly sensible thing to do. It hasn’t finished looking.” | You watched the moonlight move before it could pick a favourite. |
| I like it best from here. | Selene looks over at you. “Then we shall reserve these places.” | You liked the gallery best from just where you were. |

## Ending · A Moon of Many Faces

Selene puts the silver crescent on the sill.

“I was going to open with a speech.”

She looks from you to the right-hand frame.

“How long have we been here?”

The moonlight has reached the other side of the sill.

“Oh,” says Selene. “I think we’re open.”

**Finish**

## Moon Journal

*Hints in stage order* · Look at Selene’s studies. → Recall a reflection or stay by the window. → Choose a Keeper or leave the frame empty. → Choose where to look from. → Attend the opening with Selene.

*Remember it* · Show the original gallery state. Choose one exhibit sentence, then the shared ending, then the saved viewing and final-answer lines once each.

- **Portrait** · Selene announced a portrait of {keeper:gallery_keeper} in her very best gallery voice.
- **Empty** · Each time the moon moved, Selene gave the painting a new title.
- **Shared** · The little silver crescent sat on the sill. The opening speech was never given.
- **Side by side** · Selene moved one ear twice so you could see.
- **Floor** · You discovered a second study of the rays under the sill.

## Grimoire · An Open Gallery

Selene saved the second frame for the moonlight. By the time she thought to open the gallery, the first two visitors had been there for ages.

## Later at Home

- **Always** · “If you and I sit very still, the moon thinks it has the gallery to itself.”
- **Side by side** · “I’ve seen to the architecture.” Selene lowers one ear.
- **Floor** · “I’ve taken a cushion to the gallery. For the visitors. I’m merely checking it.”

---

## Claude · Implementation contract

Use the definitive package’s `SELENE_A_MOON_OF_MANY_FACES-v2.md` and `selene-tale.v2.draft.json` for lineage. This revision supersedes the V2 moving-frame language, assumed self-portrait and separate portrait display. It keeps the two viewing choices and changes their subject to suit the approved fixed arches. No painting, new location, display mode, name entry, decoration or extra reward is requested.

| Order and draft key | Binding |
|---|---|
| `selene_moon_gallery` | Requires Selene home only. Decline preserves eligibility. |
| `two_faces` | Conversation. Empty establishing plate, SELENE-00 H4. |
| `find_another_moon` | Optional gather, need 1. Existing found IDs `water_mirror` or `meadow_starglass` in content/wanderings.json. Known finds count. Keep Stay available. No new find or excursion flag. |
| `gallery_keeper` | Optional keeper. Save exactly one immutable id, name and appearance at selection. Use brought and its inverse for the two reactions, exhibit beats and memory. No snapshot for empty. Never obtain the current Atelier appearance on resume. |
| `second_frame` | Preserve choose and `picks.second_frame`. Map `beside` to Side by side and `down_low` to Sit on the floor. Use matching reply, later beat, remember line and Home line. |
| `gallery_opens` | Conversation. Branch by viewpoint then by brought. Save `picks.moon_favourite` as `both / changing / floor` in table order. Historical label `floor` means “I like it best from here” on either route. Never infer a seated pose from that answer. |

Use normal safe Keeper substitution. For an unnamed portrait use the line *You point to the portrait. “That’s my Keeper.”* then “Selene clears her throat.” then “A Keeper, by moonlight.” in place of the name-reading exchange. Keep the standard unnamed fallback elsewhere. Titles in italics are spoken. Shadows and changing light are narration only.

**Picture contract.** SELENE-04 V1, 1586 × 992. Base at origin → optional centered, cover-cropped immutable Keeper in right opening (900,133), size 465 × 607 → approved rim at (880,100), orders 0 / 20 / 30. Use [the approved recipe](https://github.com/Eren-Enou/Moonburrow/blob/886127f/docs/art-review/phase-v-2026-12-21/selene/manifest.json) on a display copy only, 92% snapshot and 8% wall, warm upper left, cool lower right, confined 1.2 px edge. Empty draws the genuine plate alone. SELENE-03 FP2 is conversation art only. No left portrait, fixture flowers, sample Keeper or second thumbnail.

**Engineering boundary.** The [technical fixture](https://github.com/Eren-Enou/Moonburrow/blob/d679701/tests/fixtures/familiar_drafts_technical.json) demonstrates a scene with an arrange step. Plain choose does not create an arrangement. Reuse the existing Keeper piece and rim renderer for a fixed illustration keyed from `keepers.gallery_keeper` at selection feedback, ending and Journal. If needed, adapt the existing ending_keeper presentation locally for this tale. Do not assume an unarranged ending_scene will render or insert a dummy decision. Verify the surface treatment in game. Reuse the saved snapshot throughout. No later rehang, saved left slot or redesign. Finish once for note `selene_moon_gallery` in the notes namespace. Retelling reads the first record.

**Acceptance.** Exercise 3 reflection cases (pool, star-glass, window) × 2 exhibits × 2 viewpoints × 3 answers = 36 scenarios. Include both finds known, neither found, empty sketchbook, deliberate decline with portraits available, unnamed and long names. Verify no double substitution or clipping. Test edits, renames, deletion of the source design, older component IDs, Back, process death, repeat Finish and retell. On Moto G verify the arch crop, rim, legible faces, empty stone, seated pose and matching Journal at actual size. No blank-frame prompt to return later.
