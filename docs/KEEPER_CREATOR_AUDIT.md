# Keeper creator usability audit (M3), December 9, 2026

**Method:** a walkthrough on the physical phone (720×1600) with playtest 22 (`37f5961` source), in the isolated playtest app's fresh sanctuary, by automated taps and screenshots. The main and QA saves were guarded byte-equal after every action.

**What this is not:** human usability or enjoyment acceptance. It finds layout and flow defects an automated walkthrough can see. Screenshots are kept locally in `.tools/android-playtest/p22/` and are not in Git.

## Walked on the phone

| Area | Result |
|---|---|
| First session | The opening leads to "Who keeps this island?" with four free looks and "Decide later". Choosing Celestial hangs that Keeper at home; the status line says it can be named later |
| Sketchbook | Card with portrait, name, "Hanging in the sanctuary", and Edit / Duplicate / Take down / Remove… |
| Categories | Nine tabs in a 4-column grid; the selected tab is marked with "•". The live portrait and Undo / Start over / Save / Cancel stay pinned below the scrolling options |
| Hair, Face, Extras | Text options in 2 columns, selected marked "✓". 62 px tall targets |
| Colours | Channel picker (7), dye pattern (4), swatches (3 columns with a colour chip). Changes show at once in the portrait |
| Undo | Enabled after a change; restores it |
| Name | Typing updates the title live. The soft keyboard covers the pinned preview while typing, as expected; Back closes it |
| Looks | Free looks wear at once; locked looks offer "Preview · …", which opens the player's own Keeper in the look and says how it is earned. Android Back closes it, and the draft is unchanged (Undo stays disabled) |
| Outfit rail | "Save this outfit to the rail" saves "Outfit 1" (or "<Name>'s outfit") |
| Android Back in the editor | With unsaved edits: "Keep this Keeper?" with Save and leave / Discard / Keep editing |
| Interruption: Home and back | The draft, name and scroll are kept |
| Process killed mid-edit | On the next Atelier visit: "A Keeper sketch was left open" → Resume restores the name and colours (the undo history starts fresh). Saving updates the sanctuary portrait |

## Defects found and fixed (in the next build)

| Found on the phone | Fix |
|---|---|
| **The outfit rail entry was broken.** The Wear button filled a tall box, and Remove was squeezed to a sliver about 30 px wide, with its text wrapped letter by letter and unreadable | Each rail row now shows a small portrait of the current Keeper in that outfit, then Wear (fills the row), then a one-line Remove (120 px minimum). Covered by a wardrobe_test check |
| The first-look portraits were small (190 px), and the choice sat at the top of a half-empty screen | Portraits are now 260 px, and the choice is centred as one piece (`moment`) |
| The leave dialog said "Your last saved version has not changed.", which can read as "nothing to save" | Now: "These changes are not saved yet. Your last saved Keeper stays as it was unless you save." Centred |
| The recovery prompt described the sketch but did not show it | It now shows the recovered sketch's portrait (320 px) above Resume / Discard. Covered by a keeper_sketchbook_test check |
| US spellings beside the British "Colours" tab: "What to color", "Hair color", "recolor", "Favorite offering" | Now "colour", "recolour" and "Favourite" throughout the visible text. Data keys are unchanged |

## Observed, not changed (with reasons)

- **Text-only option buttons.** Hair, face and extras options are names, not thumbnails. The live portrait answers "what does it look like" right away, and adding thumbnails for 40+ parts would multiply the portraits drawn per tab: measure first (M4). This is the main candidate if the catalogue grows past about 10 options per slot.
- **The 4×3 category grid with "Surprise me" alone on the third row.** This works, and changing the layout without a human preference signal would be a redesign.
- **The undo history is not kept across a killed process.** The draft itself is kept, which is what matters. Keeping the history would add save data for little benefit.
- **Outfit names are automatic** ("Outfit N" or "<Name>'s outfit"), with no rename. A rename needs a domain function and a text field; it is proposed in the wardrobe assessment (M5), not built.
