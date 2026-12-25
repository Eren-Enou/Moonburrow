# Post-release backlog

Improvements Eren deferred when accepting Moonburrow 1.0.0 (`release/1.0.0` @ `63952ca`, signed APK SHA-256 `8fbb6ae8f23f9e7cca3176179ba95f23c49e142b8549b554496fd828dab92742`) on December 24, 2026. **They are deferred improvements, not release blockers, and not commitments to a future update.** Application development for 1.0.0 is concluded.

## Polish noted by Eren (December 24)

| Item | What Eren saw | What is known |
|---|---|---|
| A less intrusive scroll indicator | The fade and gold chevron over the last 46 units of a scrolling page obscure parts of buttons and labels on many screens, not only the Grimoire | Verified the same evening with `tools/scroll_cue_audit.gd` on all 75 review screens at Moto G and Galaxy FHD: the cue shows on 70 screens and at rest overlaps 130–154 controls (101–106 buttons). It takes no touches, disappears at the end of every page, and every covered control scrolls fully into view clear of it. Functional, not a defect; the visual intrusion is the issue (`scripts/ui/more_below.gd`). |
| An improved Atelier layout and a larger working portrait | The nine category buttons take much of the height, leaving a small preview | The editor's categories are a 3×3 grid above the choices (`scripts/ui/keeper_view.gd`) |
| More prominence for the introduction's painting | The floating island is one of the strongest paintings and could fill more of the screen | Must still fit the shortest supported screen with the words and the button (`tests/screen_fit_test.gd`) |
| An improved foraging board layout | Empty space between the board and its controls makes it feel less refined than the narrative areas | |
| More visually distinct first-look presets | The six first looks share hairstyle and face, so they read as outfits rather than characters | The looks are wardrobe data; the painted catalogue offers 14 hairstyles and nine eyes, mouths and noses to draw from |

## Also deferred at release

- Sharper (above 512 px) Keeper copies for the S26 Ultra (KNOWN_ISSUES.md).
- Test-teardown leak warnings in five test processes (not the app).
- The unused first music file `moonlit_refuge.wav`, still in the project.
