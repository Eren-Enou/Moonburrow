# Cinder · Something Worth Keeping

> **Second dialogue pass, December 23, 2026:** the developer approved a second editorial pass, which changed 7 lines of this tale. This document is kept as it was first approved. The game's words are in `content/tales.json`; what changed, and why, is in [DIALOGUE_PASS_2.md](DIALOGUE_PASS_2.md).

*December 22, 2026 · Eren approved the script, both quilt placements, optional truffle, quiet route and fixed quilt memory. Prepared for Moonburrow Studio intake. No integration or device acceptance claimed.*

Verified against [game d679701](https://github.com/Eren-Enou/Moonburrow/blob/d679701/content/tales.json), [world guide](https://github.com/Eren-Enou/Moonburrow/blob/d679701/docs/WORLD_GUIDE.md) and [art 886127f](https://github.com/Eren-Enou/Moonburrow/blob/886127f/docs/art-review/release-readiness-2026-12-22/TECHNICAL_ART_HANDOFF.md). The live catalogue ends with Wisp. Keep existing save and reward handling. Check proposed IDs against Claude’s current registry before binding. Never promote fixture IDs, overwrite existing saves or migrate a workshop preview into a memory.

## Approved direction

Keep the two ends of one quilt. Hearth gives warmth, shade gives relief from glare. The quiet route lets Cinder hear the bench creak as the Keeper sits down. Both end with the Keeper accepting the invitation, and the hind foot from the opening tells us the inspection is over. Keep the confirmed arrangement as the memory. No later redecorating.

## Player script

Quoted lines belong to Cinder unless attributed. Use the narration between them as written.

**Journal offer:** Cinder is inspecting the warm corner. The corner has not been informed.  
**Start button:** Hear the verdict  
**Decline** · Not now. Return to Home with offer intact.  
**Available:** whenever Cinder is already home. No second familiar, preset light, treasure, crafting, or story progress is required.

### Opening

Cinder is lying beside the hearth, with one hind foot on the bare floor.

“Draft.”

The fringe on an old quilt stirs. Cinder tucks the foot in, then puts it back exactly where it was.

“Still a draft. I checked twice.”

### I · Inspect the corner

**Beat 1.** Cinder noses a folded plum quilt out from under the bench. One corner has been mended with two different threads.

“I am deciding which things are worth keeping. The floor has made a poor start.”

**Question.** “What do you notice?”

| Keeper response | Cinder’s reply |
|---|---|
| “The draft comes under the bench.” | “From the left. I’ve been disagreeing with it since supper.” |
| “The corner of the quilt is mended.” | “Twice. First repair was too neat to hold.” |
| “You’ve already picked a spot.” | “I am testing it. There’s a difference. Mostly in the paperwork.” |

**Next.** Cinder taps the warm end with a forepaw, then the end in the bench’s shadow.

“Both good. Annoying.”

### II · Give the quilt a place

**Signature interaction.** “Put the quilt at one end. I’m inspecting from down here.” Preview either of two positions in the fixed nook, then confirm. The player is placing the quilt, not assigning a seat to Cinder. Cinder is not visible in the live arrangement. Cinder appears in the standalone close-up in Act IV. keep the quilt placement out of that close-up so it fits either choice.

| Option | Preview response | Line when confirmed |
|---|---|---|
| **By the hearth** | “Warms through. Useful quality.” | The fold nearest the hearth warms first. Cinder nudges the loose corner out toward your feet. |
| **In the shade** | “Doesn’t glare. That’s a point in its favor.” | In the shade, Cinder opens both eyes for a moment, then nudges the loose corner out toward your feet. |

Either placement works. Switching does not move the bench, resize art, change the sanctuary or spend a decoration. Changes save as the player tries them. the finished picture remembers the confirmed placement. Confirm with **Leave it here**.

### III · An Ember Truffle, if one is handy

**Prompt/hint.** There’s time for an Ember Truffle, or just for sitting.  
**Optional actions:** **Share an Ember Truffle** (one brewed truffle). **Just sit** is always available. The pass route does not consume anything. The observation in Act I has no bearing on this choice.

- **If actually shared:** Cinder takes the truffle with one eye shut. A few crumbs land on the quilt. “Now it’s broken in.”
- **If skipped:** You sit. The bench gives a small, familiar creak. Cinder lets out a long breath.

  “Good. I was hoping to hear that.”

### IV · Two ends

**Beat 1.** You shift your weight. Cinder catches one corner of the quilt under a paw.

“You can use that end. It’s warmer than it looks.”

**Question.** Cinder makes room without moving very much. What do you do?

| Keeper response | Cinder’s reply | Journal choice line |
|---|---|---|
| “I’ll sit for a bit.” | “Good. I won’t keep you awake.” | You stayed, and the corner went quiet. |
| “Should I fetch the other quilt?” | “One’s enough. It has two ends.” | Cinder made a case for one quilt and two ends. |
| “Still inspecting?” | “Mm. No further remarks.” | Cinder issued one last verdict, with both eyes shut. |

*Switch to the separate Sleeping Loaf pose.* The fringe has stopped moving. Cinder’s breathing lifts one stitch and lets it fall.

### Ending · Something Worth Keeping

Cinder has fallen asleep with one paw on the mended corner. The loose end rests against your feet.

“Keep that,” Cinder mumbles, without opening an eye.

You draw the free end over your knees.

One hind foot slips out onto the bare floor.

This time Cinder leaves it there.

**Finish**

### Persistent Journal memory

**Heading:** Something Worth Keeping  
**Picture:** the confirmed nook arrangement. Use the same arrangement in the ending and memory.  
**Base text:** Cinder kept a paw on the mended corner. There was room under the other end.

- **Confirmed hearth end:** You put the quilt by the hearth, where the folds warmed first.
- **Confirmed shadow end:** You put the quilt in the shade, where the light stayed out of Cinder’s eyes.
- **Only if offered and consumed:** Cinder left Ember Truffle crumbs on the new arrangement, which made it official.
- Append the Act IV choice line if one is present. No guess about a missing scene choice or optional treat on an old/incomplete record.

### Home afterwords

Rotate through the applicable lines after completion. no relationship score, affection counter, or repeat reward.

- Always: Cinder pats the quilt with one paw. “Still here. Good.”
- Hearth end: “The warm end’s spoken for. Not by me. By both of us.”
- Shadow end: “Best shade in the burrow. Don’t put that on a sign.”
- If an Ember Truffle was shared: “That isn’t a crumb. It’s a small repair.”
- If Button lives here: Button offers a second quilt. “That would mean making a decision,” says Cinder.
- If Nyx lives here: Nyx is at the darker end. Cinder pretends there isn’t a darker end.


## Grimoire · Something Worth Keeping

Cinder says the good quilt has two ends. One was left for the Keeper.

---

## Claude · Implementation contract

Source is the definitive familiar package’s `CINDER.md` and `cinder_draft.json`, reconciled with the [engineering contract](https://github.com/Eren-Enou/Moonburrow/blob/d679701/docs/tales/ENGINEERING_CONTRACTS.md). This revision replaces the quiet response and closing action. The December 22 manifest supersedes provisional dimensions, art paths and anchors. Keep the draft identifiers below subject to registry confirmation.

| Stage in order | Behaviour and Journal hint |
|---|---|
| `cinder_inspect` · conversation | Inspect the warm corner with Cinder. Save `cinder_notice` as `draft / mend / spot` in table order. Immediate replies only. |
| `cinder_place_quilt` · arrange | Choose an end of the bench for the quilt. Scene `cinder_resting_nook`, category `quilt`, default `hearth_end` or alternative `shadow_end`. Resume the latest preview. Show only the matching confirmation. |
| `cinder_shared_truffle` · optional give | Share an Ember Truffle or just sit. Use `remembers: true` and only `ember_truffle`. Keep Craft optional. Just sit stays visible even with stock. With none, never block sitting. Only a successful spend of one records that recipe in picks, advances the gift path and enables crumbs. A failed spend stays here. |
| `cinder_stay` · conversation | See what Cinder thinks of the other end. Save `cinder_company` as `sit / fetch / inspect` in table order. Append its remember line once. |

Tale `cinder_keeping` requires only Cinder home. Finish once for note `cinder_kept_quilt`. Set ending_scene to the confirmed nook. No new light or redesign. No treat flag for sitting, no invented memory on a partial save. Retelling uses recorded choices and never spends or rewards again.

**Art.** CINDER-00 H3 for speech, CINDER-01 FP1 Sleeping Loaf as a separate pose only. Approved CINDER-02 / 03 use `assets/tales/cinder_nook/` on 1280 × 801. Draw nook.png at origin, contact_shadow.png at order 10, quilt.png at 20. Hearth uses (297,349) then (289,325). Shade uses (792,349) then (784,325). Copy the fixture’s transforms only. No on-quilt rabbit, crumbs layer or baked character. [Manifest](https://github.com/Eren-Enou/Moonburrow/blob/886127f/docs/art-review/phase-v-2026-12-21/cinder/manifest.json).

**Acceptance.** Exercise 3 observations × 2 placements × 2 sitting/sharing paths × 3 replies = 36 combinations. Repeat sitting at zero and positive stock. Test inventory change, double tap, interrupted write, Back, reload after each preview and after spending, repeat Finish and retell. Verify exact inventory delta, matching memory, no cameo without the friend and no crumb text on a quiet visit. Check the actual Moto G selection, shadow, label fit, pose transition and Journal with audio muted.
