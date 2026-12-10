# Gameplay polish, December 2026

What changed for the player, milestone by milestone, with the evidence. Nothing
here claims that the game is enjoyable: that needs people (see the playtest
priorities at the end).

## 1. Player experience

Reviewed from six points of view: a new player, someone making a character,
a collector, an explorer, a player who has finished everything, and one coming
back after a break.

| Before | Now |
|---|---|
| A new player's one task, the first wish, was below the empty room and off the screen | The wish is the first thing on Home until the first friend arrives |
| Atelier and Journal took two full rows above the sanctuary | One row; the whole room fits on a Moto G screen |
| A message ("+6 Moon Dust") followed the player from page to page | News is said once, where it happened |
| Ten finds were ten taps; each finished ingredient needed two taps to store | **Handful** forages five; **Store ✦** stores exactly what the wish needs. Both only do what tapping could, and appear after the first friend |
| With everyone home, the board did not say what it was for | One line says so |
| The cauldron listed finished recipes first and at full size | What can happen now comes first; a recipe with nothing new folds to one line |
| After a discovery the only way on was "Carry on" | "See Button at home" goes to the new friend |
| **An unfinished Keeper sketch kept for later was silently overwritten when another Keeper was opened** | The sketch is listed in the Sketchbook and on Home, and opening another Keeper asks first |
| A Keeper merely looked at in the editor was later "recovered" | Only changed sketches are kept |
| The next step of a collection could be cut off mid-word | It wraps |

Evidence: `tests/player_experience_test.gd`, and the pictures `new_home`,
`early_home`, `early_forage`, `early_craft` in `tools/viewport_review.gd`.
