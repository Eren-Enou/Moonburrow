# Writing for the household

`content/household.json` holds the ordinary life of the sanctuary. All of it is
**provisional** except that Button's approved personality
(docs/tales/BUTTON_A_PLACE_AT_THE_TABLE.md) decides how Button may speak. Any
line can be replaced or removed without touching code or saves: nothing here is
ever written to a save.

| Part | When it is heard | Shape |
|---|---|---|
| `everyday` | In turn, with the lines in `companions.json`, when a friend is tapped or speaks up on their own | a list per familiar; a line is text, or `{"text", "if"}` for one that belongs to a later time (Velvet's greetings, after her tale) |
| `notices` | Once a session, while its conditions hold | `familiar`, `if` (at least one), `text` |
| `moments` | Two friends who are both here, at most three unprompted lines or exchanges per visit to Home | `id`, `lines` (2 or 3, each `by` and `text`, 140 characters at most), optional `if`, and `follow`: what either adds if the player turns to them next |
| `looks` | When the friend is tapped after a Keeper has changed since they last saw them this visit: one of `changed` in turn, or `again` for a look they have already seen that Keeper in. Once per change; a new or unchanged Keeper is not remarked on | per familiar: `changed` (a list), `again`, optional `if` |
| `manners` | How each keeps still: `breath` (seconds), `rise`, and perhaps `sway` (degrees) or `fade` | small and slow; the validator refuses more |

`if` is a list, and all of it must hold. Any journal idea works (`placed`,
`hung`, `light`, `keepers`, `outfits`, `explored`, `secrets`, `story`,
`wearing` and the rest of `MoonJournal.KINDS`), and also `decor` (that treasure
is out now), `project` (finished), `tale` (finished), `found` (any of `ids`)
and `familiar` (lives here).

What a friend says about a treasure when it is touched is in
`companions.json` (`decor`), so one line serves both.

Rules: no line may mention how long the player was away, what they have not
done, or what anyone needs. `tests/household_test.gd` checks the commonest
slips, repeated lines and length; docs/WORLD_GUIDE.md has the voices.
