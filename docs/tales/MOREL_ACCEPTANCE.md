# Morel: what has been shown to work, and how (December 20, 2026)

Game code `cfe4b4f` on `feat/wisp-morel-integration`. Four kinds of evidence are kept apart. A blank means nobody has done it.

| | Automated | Looked at, desktop | Moto G, Playtests 53 and 54 | Accepted by a person |
|---|---|---|---|---|
| 27 arrangements in 4 phases (108) | `garden_test`; drawn, 108 different pictures | Claude: all nine sheets | Five arrangements | |
| Three outcomes | `garden_test`, 324 tellings | Claude | All three | |
| Named, or left unnamed | `garden_test` | Named | Both | |
| The first garden stays as it was | `garden_test`, `redesign_test` | Claude | Yes, after a restart | |
| Redesign, preview, keep | `garden_test`, `redesign_test` | Earlier drafts | Yes | |
| Cancel a redesign | `garden_test`, `redesign_test` | | Yes, and after a restart | |
| Save and reload at every step | `garden_test` | Not visual | At the second phase and at the end | |
| A save that fails | `garden_test` | | | |
| Double taps | `tale_walk_test` | Not visual | Yes, on every page but two | |
| Everything fits the page | `tale_walk_test`, three shapes | Claude: all 17 pages | Yes; the fault in 53 is gone | |
| Smoothness | | | Good, with one unexplained 452 ms pause | |
| Sound | | | | |
| Art: registration, light, continuity | Layers match the package (Codex, `7f8593e`) | Waits for Codex (MSG-0008) | | |

**Open:** "Soft moss" draws nothing, as the package says, and so looks like "Woodland soil". For Astra and Eren to decide; Codex is asked for a candidate (MSG-0009, MSG-0010).

**Pictures:** `python tools/viewport_review.py moto-g --script tools/garden_sheets.gd --out DIR` and `--script tests/tale_walk_test.gd --screens morel_garden`. This set: `handoffs/claude/morel-8e2ace5` in Moonburrow-Studio (not in git).

**Still to do:** Codex's look at the art; sound on the phone; the developer reads it. Playtest 54 is installed for that.
