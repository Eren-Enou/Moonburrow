# Prototypes: the workshop

Six small activities, built on December 10, 2026 to find out what is feasible. **None of them is a story, none is approved, and none is in the game.** Every line of text in them is a placeholder. They exist so that the developer can try an idea before deciding about it.

Pictures: [Hex's experiments](art-review/prototypes/hex-experiments.png) · [the other five](art-review/prototypes/five-adventures.png)

## Trying them

In a terminal, from the repository (this one opens a window):

```powershell
python tools/agent_session.py run --agent claude -- python tools/workshop.py open
```

`python tools/workshop.py shots [hex|morel|wisp|selene|cinder|nyx|starfall] [--phone s26-ultra]` takes pictures on a hidden desktop instead.

## How it is kept apart

- The code is in `prototypes/`, which every export excludes. Nothing in `scripts/`, `scenes/` or `content/` mentions it (`tests/workshop_test.gd` checks both).
- What is kept in the workshop goes to its own small file, `user://workshop.json`. It never opens a Moonburrow save.
- Kept pieces made here will not carry over if an activity is built for real. They are sketches.

## One shape for all six

Each prototype is one file of about 100 to 200 lines: what can be chosen, what a kept piece must look like, and how it is drawn. The page, the picture, reduced motion, keeping, naming, the shelf of kept pieces and the saving are shared (`workshop.gd`, `prototype.gd`, `picture.gd`). A seventh would be one more file. There are no separate engines, and there need not be any.

They reuse the game's own controls, theme, name rule, catalogue art, room lights, familiar portraits and Hex's placeholder cauldron. Everything else is drawn with lines, circles and one soft light.

In all of them: nothing is spent, nothing runs out, nothing is scored, everything can be undone or begun again, every result can be kept (24 of each), and a name is offered but never required.

## The six

### Hex: experiments
Any two of **Flame, Moonwater, Crystal, Moss**; then **Whisper, Hum** or **Exclaim**.

| Pair | What happens |
|---|---|
| Flame + Moonwater | Warm rain, going up |
| Flame + Crystal | Firelight in slices |
| Flame + Moss | Slow sparks that look around |
| Moonwater + Crystal | A ripple that stays |
| Moonwater + Moss | A very small weather |
| Crystal + Moss | Flowers that ring |

The same thing happens however it is said. Whispering keeps it small and near, humming gives it a beat and a sway, exclaiming sends it out at once in all directions. Any experiment can be remembered, with a name.

- **Works well:** six pairs are few enough to try them all in one sitting and different enough to be worth it. Remembering one is cheap: two elements, a manner and a name, about 80 bytes.
- **Limits:** after eighteen tellings there is nothing left to find, so it is a scene in a story or a thing to show a friend, not an endless pastime. Sound is missing, and whisper, hum and exclaim ask for it more than anything else here does.
- **Decided December 11:** it does. The approved story, *A Most Remarkable Accident*, puts a singing stone where the cauldron was, gives the six pairs their own names, and changes Exclaim to Call. It is in the game ([notes](tales/HEX_IMPLEMENTATION_NOTES.md)); this prototype stays as it was, for the record.

### Morel: a garden on a tray
Six things to grow in seven places. Four pairs of neighbours notice each other: moonbells open toward a lantern fungus, a fern leans over a sporecap.

- **Works well:** the neighbours. They reward looking, and nothing tells you to look for them.
- **Limits:** plants drawn from simple shapes look like a diagram. It needs about six painted plants, some with a second state.
- The garden does not grow over time. If it should, it must never wither.

### Wisp: what the water remembers
Something on the bank and its reflection, which need not agree. Touch either to change it; go through, and the reflection is the one standing up.

- **Works well:** it is the most like its familiar of the six, and the cheapest to draw, since a reflection is the same picture turned over.
- **Limits:** there is little to make, so it is a mood rather than an activity. It would carry one scene, not a whole tale.
- The transition is a slow ripple and a fade. With reduced motion it is a still picture. Anything stronger should be tried by a person first.

### Selene: a picture of the moon
Four skies, four phases, three frames, and up to sixteen things put wherever you tap.

- **Works well:** the results look finished almost whatever one does, and no two are alike. Positions are saved, so the picture is really the player's.
- **Limits:** things cannot be moved, turned or resized once placed, only taken out in order. Moving is the first thing a person will ask for.
- It could be hung in the burrow through the existing frames. That needs a decision about what may hang there besides Keepers.

### Cinder: somewhere to lie down
A seat, a lamp, something within reach and a rug, all from the existing decorations, under any of the existing lights.

- **Works well:** it already looks like the finished game, because it is the finished game's art.
- **Limits:** there is no picture of Cinder asleep, so a tale about lying down shows Cinder sitting up. It also comes close to what the sanctuary already does; it needs a reason to be a place of its own.
- The workshop lends every decoration. A real version should decide whether it lends or uses only what the player owns.

### Nyx: a constellation of your own
Twenty-two stars in each of three patches of sky, and five on a fourth: the approved painting with Codex's proposed stars. Tap one, then another, or draw from star to star without lifting (December 20). Any shape is a constellation, and it can be named.

- **Works well:** the least explanation, the most personal result, and the name matters most here.
- **Limits:** a constellation is stored as star numbers, so a patch of sky can never be changed once players have kept something in it.
- Lines cannot be taken out of the middle, only the last one.
- **Drawing is proven with touch events, not with a finger.** Put down on a star, the finger draws and the page holds still; put down on open sky, it scrolls. A star is joined when the line comes within 18 of its middle; tapping allows 34. How that feels on glass is still to be tried.

### Nyx: the Starfall, waking (December 21)
The approved 1190 × 1322 Starfall with Codex's registered layers (`prototypes/nyx_starfall/`, from art `be0421e`, bytes as in its manifest). Three groups wake in turn: the rim (stars 0–2), the bowl (3–5), the handle (6–8). Only the next group listens. A tap within 84 source px of any of its stars, or of the way between two of them, wakes the whole group, as does a finger drawn onto it or the "Wake the next stars" button. Nothing can be missed or done wrong. Each group fades in over 1.1 s; under reduced motion it is simply there. One trail per awake group and exactly one star layer are drawn, as the manifest says. "Look away" puts the sky back to sleep: progress is never saved.

- **Why groups:** the nearest two of the nine stars are 75 source px apart, 30 logical px on a Moto G, too close for separate taps. 84 source px is the game's 34 logical px reach at the 480-wide size a tall scene has on that phone.
- **"Show where a touch is heard"** draws the regions, for review only.
- No identity, outcome or reward. Kept pieces only record how much is awake, in the workshop's own file.

## What merits making

A recommendation, for the developer to accept or not. It is about feasibility and fit; nobody has played these yet.

1. **Nyx's constellation.** Finished-looking as it is, needs no new art, and leaves something personal behind.
2. **Hex's experiments.** Made, December 11, with the approved story. Needs painting.
3. **Selene's picture.** Good value, once things can be moved.
4. **Morel's garden.** Charming, but waits for painted plants.
5. **Wisp's reflections.** Best as one scene inside a tale.
6. **Cinder's nook.** Needs a sleeping Cinder and a reason to exist beside the sanctuary.

**Before the December 20 freeze:** none of them has to be in the gift. If one is wanted, Nyx's is the only one that needs no new artwork, and it still needs an approved story around it.

## From here to the game

1. The developer approves the activity and the story it belongs to.
2. It becomes a stage type in the Familiar Tales framework, or a place of its own. Choices from a fixed list (Hex, Wisp, Cinder) already fit the `arrange` scene. Positions and lines (Selene, Nyx, Morel's beds) need one new kind of kept piece, which should be shared by all three.
3. The save gains one optional field, with the checks already written in each prototype's `valid`.
4. Ids are written in the ledger, and never change after that.

Not known yet, because only a phone can say: how the moving pictures perform on the Moto g, whether stars and beds are comfortable to tap, and whether any of this is a pleasure.
