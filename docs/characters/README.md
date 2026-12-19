# The eight familiars: character reference

For anyone writing, painting or building something with a familiar in it. One file each, always the same eleven sections, so a missing answer is visible instead of being quietly invented.

| Familiar | Narrative | Distinctive activity |
|---|---|---|
| [Button](BUTTON.md) | **Approved** (December 9, 2026) | Setting a table: approved, in the game, art pending |
| [Hex](HEX.md) | **Approved** (December 11, 2026) | The stone and the workbench: approved, in the game, art pending |
| [Velvet](VELVET.md) | Production candidate (Dec 13), not final | A mask made together: production candidate, placeholder art |
| [Morel](MOREL.md) | [The Garden That Dreamed](../tales/MOREL_THE_GARDEN_THAT_DREAMED.md), authorized for development Dec 19 | A small garden that grows, and goes on living |
| [Wisp](WISP.md) | None (brief only) | Reflections: prototype |
| [Selene](SELENE.md) | None (brief only) | A moon picture: prototype |
| [Cinder](CINDER.md) | None (brief only) | A resting nook: prototype |
| [Nyx](NYX.md) | None (brief only) | A constellation: prototype |

## What the marks mean

- **[approved]** The developer has said so. Keep to it exactly.
- **[in the game]** A line or fact in a playtest build, or a rule in the world guide or a brief, written during development. Players may know it, so do not contradict it carelessly, but the developer has not confirmed it as character. It may change.
- **[provisional]** The developer's current direction, not yet final.
- **[undecided]** Nobody has decided. **Do not decide it in passing.** Write around it, or ask.

Nothing here is a wish list: an idea that is in neither the game nor the developer's words belongs in a proposal document, not in a character file.

## Keeping it true

- When the developer approves something, change its mark, add the date and link the document that says so.
- When a tale is finished, add what it left behind under "Approved shared memories", and only what the player can really have seen.
- The text in `content/*.json` is the source for **[in the game]**. If a line there changes, look here.
- `python tests/test_character_docs.py` checks that every file exists with all eleven sections in order and that every statement carries a mark. It does not judge what they say.
