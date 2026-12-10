# S26 Ultra presentation review — December 9, 2026

The developer confirmed the **primary visual target**: Samsung Galaxy S26 Ultra (SM-S948U), 6.9-inch AMOLED, 1440×3120, 19.5:9, up to 120 Hz. The **Moto G stays the compatibility and performance target**.

**Update, same evening: the developer approved the six recommendations and they are in** (`07d0091`, Playtest 36). What changed and what it measured is in the next section; the report after it is as first written. Nothing has run on a real S26 Ultra. The Moto G has since run it (ANDROID_QA.md): its real cutout is about 77 pixels, the spacing holds, and memory stays at 219–258 MiB.

## What was done

| # | Change | Result in the preview |
|---|---|---|
| 1 | Pages and dialogs keep clear of the safe area the phone reports (`scripts/ui/safe_area.gd`), read again every second in case it changes | Titles sit below an assumed cutout of 130 pixels. No cutout, no change. The real size and the real phone's answer are unconfirmed |
| 2 | Larger layer copies for painted Keeper packs, used only where a portrait is drawn large (KEEPER_ART_INTEGRATION.md §5) | Tried on the v3 pilot art in a throwaway copy: 2.8× enlargement becomes 1.4×, visibly sharper. **The live Keepers look as before** until painted art is approved and brought in |
| 3 | The six place paintings in use import at their own size | 1.1× for four of them, 1.3× Ruins, and 2.2× for the dimmed forest behind the board (was 3.1×). About 2–3 MiB more each |
| 4 | The sanctuary gets the height a tall screen has to spare, up to the full width | A quarter larger on both phones; unchanged at 16:9. With the assumed cutout, and the Journal button showing, the lowest strip of floor on the S26 Ultra is a short scroll away |
| 5 | Button's table at 1280 × 800 in the game | Specification updated; the placeholders already import at that size (0.8×) |
| 6 | Navigation icons import larger; the scrollbar is slim, lilac and stands clear of the buttons | Icons 0.95×; no side effects at the Moto G's size |

The app file grew from 75.3 to 80.1 MB.

This is the report as first written, before the changes.

## How it was reviewed

An Android emulator cannot run on this PC (no hypervisor driver is installed; KNOWN_ISSUES.md). Instead:

```powershell
python tools/agent_session.py run --agent claude -- python tools/viewport_review.py s26-ultra
```

This draws the real app with the PC's graphics card, in a window of the phone's exact pixel size, on a hidden Windows desktop. Pictures of 21 screens and `report.json` (art enlargement, anything past the side edges, darkness) land in `.tools/viewport-review/`. Other profiles: `s26-ultra-fhd`, `moto-g`, `short-16x9`, or any `WIDTHxHEIGHT`. The phone sizes exist only in this tool; the game still lays itself out from whatever window it gets.

**Checked against a real phone:** the `moto-g` profile was compared with a real Moto G capture of Moonwater Shallows (playtest 31) at full pixel size; no difference was seen apart from which icon was showing.

**What it cannot show:** the panel's colour and brightness, the camera hole's exact place, frame rate, Samsung's own display settings, touch. Those need the real phone.

## Result

The layout carries over well. The S26 Ultra is 540×1170 in the game's units; the Moto G is 540×1200, so the two are nearly the same shape. Nothing is cut off at the sides on any profile. The real differences are **sharpness** and the **camera hole**.

Samsung phones usually ship set to 1080×2340 rather than full resolution. "Enlarged" below is at 1440×3120; at 1080×2340 it is three quarters of that.

| Area | Finding | Matters? |
|---|---|---|
| Layout | Same proportions as the Moto G. No clipping or overflow | No change needed |
| Camera hole and corners | **The game does not read the safe area at all.** Dialog titles are centred near the top edge (about 36–64 units down), where a centred camera hole would be. Estimated position: to be confirmed on the phone | **Yes** |
| Keeper portraits | Drawn 1163 px wide from 409 px art: **enlarged 2.8×**, visibly soft. On the Moto G, 1.4× | **Yes, the largest difference** |
| Exploration paintings | Framing and crops are the same as on the Moto G. Enlarged 1.4× (Moonlit Meadow 1.6×, Moon Altar Ruins 1.8×) | Some |
| Sanctuary room | Enlarged 1.15×. The room uses only about four fifths of the width, with empty bars beside it | Some |
| Familiar Tale scenes | Placeholder art is 640×400, enlarged 1.7×. Layout is fine | When painted art arrives |
| Familiars, treasures, finds, treats | 0.3–1.35×: sharp | No change needed |
| Navigation icons | Enlarged 1.7×: slightly soft lines | Small, cheap |
| Text | Drawn at full resolution, so crisp. Contrast 6.4:1 or better for the text measured, 5.6:1 on disabled buttons. The main text sizes are comfortable at this width (73 mm) | No change needed |
| Dark artwork | Rooms and places have detail well above black: under 1% of the Home screen is near-black. Dialogs are roughly 60–75% near-black (#0A0812), chosen by the game, not lost detail | Check on the phone |
| Memory | No limit is in sight on this phone. The Moto G (4 GB) sets the budget; it uses about 235–265 MiB | Guides the fixes |
| Motion | Animation is time-based, so 120 Hz shows the same movement more smoothly. Four times the Moto G's pixels, on a much faster GPU. Not measured | Check on the phone |

## Recommended adjustments, in order

1. **Keep clear of the camera hole.** Read the phone's own safe area and add it to the page and dialog margins. Phones without a cutout look exactly as now. Small change, testable here; the Moto G may gain a little top space too.
2. **Sharper Keeper portraits, for the painted set.** Codex's painted layers are already 1024×1280; the import step shrinks them to 410×512. Ship a second, larger copy (1024 on the long side) and use it only where a portrait is drawn large: the viewer, and the saved picture. The choice would follow the drawn size, so the Moto G keeps today's files.
   - Cost: about 102 MiB for one full-screen Keeper of 32 layers, instead of 26, one at a time; plus a larger download: all 334 painted files are 41 MiB at full size, so at most about that much.
   - The current vector Keepers are about to be replaced, so leave them.
3. **Stop shrinking the place paintings.** Raise their import limit to their own size (up to 1402 px). Nothing is repainted. Enlargement drops from about 1.4× to 1.1× (Meadow 1.6× to 1.2×, Ruins 1.8× to 1.3×). About 2–3 MiB more per painting in memory, on both phones, so re-measure the Moto G.
4. **Let the sanctuary fill the width on tall screens.** About a quarter larger in each direction if it fills the column; it still fits above the fold on the S26 Ultra and the Moto G. Shorter screens keep today's size. Best done with 3, or the room becomes 1.4× enlarged.
5. **Ask for Button's table at 1280×800 in the game**, not 960×600. The master is already specified at that size (BUTTON_ART_SPEC.md), so nothing changes for the artist.
6. **Small finish:** import the navigation icons at a larger scale; give the scrollbar the game's own colours and a small gap (it is plain grey and touches the buttons). Both show on every phone.

**Not recommended:** regenerating paintings, changing text sizes, lightening the dark art before it is seen on the real screen, or any layout made only for this phone.

## To check on the real phone

Nothing has been installed on it. When that becomes possible:
- the camera hole over dialog titles and the Forage header;
- near-black dialogs while scrolling (AMOLED screens can smear), and the room at low brightness at night;
- whether it runs at 60 or 120 Hz, and warmth or battery over 15 minutes (the game redraws constantly, even when still);
- "Save as a picture" in Samsung Gallery.

A partial stand-in: the Moto G can be told to use a 1080×2340 screen for a while (`adb shell wm size`). That changes a setting on the phone, so it needs the developer's yes.
