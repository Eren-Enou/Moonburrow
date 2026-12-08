# Balancing model

`python tools/balance.py` reads the actual catalogue. No network/packages required. Chosen-family tier-I spawning makes costs deterministic. Tier N costs 2^(N−1) tier-I units; each merge consumes two equal ingredients to make one successor. Harvest yields 1/2/4/8 Dust, exactly preserving ingredient mass, so merging purely for Dust is not an exploit or an advantage.

| Offering | Forages | Merges | Stored tiles | Core UI taps incl. summon |
|---|---:|---:|---:|---:|
| Clover Biscuit | 2 | 1 | 1 | 8 |
| Dreamcap Tea | 3 | 1 | 2 | 11 |
| Midnight Macaron | 6 | 4 | 2 | 20 |
| Ghostlight Elixir | 6 | 4 | 2 | 20 |
| Lunar Incense | 6 | 4 | 2 | 20 |
| Ember Truffle | 4 | 2 | 2 | 14 |
| Rose Curio | 6 | 4 | 2 | 20 |
| Eclipse Charm | 16 | 13 | 3 | 50 |

Total: 49 forages, 29 merges, 20 stored tiles, 8 crafts, 8 summons = 114 domain actions or 163 core UI taps. A merge uses two taps; storing uses selection plus Store. Navigation, trail selection, reading, scrolling, purchases and dialogue are extra. This is an exact action model, **not measured human timing**. Button alpha estimate: 30–90 seconds with guidance. Additional friends: roughly 30 seconds to several minutes each. The compressed alpha may take only 6–15 relaxed minutes; this is not an approved replacement for the original 2–5 hour release collection target.

The original targets also include meaningful interaction within 15 seconds, first merge within 60 seconds, offering within 3 minutes, familiar within 5 minutes, decoration within 10 minutes and second familiar within 15 minutes. They remain provisional and require actual playtesting. The alpha establishes reachability, not those time-based acceptance results. On December 7 the developer chose **“Play the current alpha before deciding”** about the compact route versus the 2–5 hour target. Release pacing remains open; this response does not approve brevity or a changed target. A stable 0.1.8 Windows copy and observation prompts are in PLAYTEST_GUIDE.md, with exact feedback in playtest_feedback.json. Do not stretch the current 49-forage route to hours merely by inflating quantities. More meaningful goals/content must justify a longer target; no timers or pressure.

Discovery rewards preserve provisional values: common 15, uncommon 25, rare 50, legendary 100; total 330. Decorations cost 15/35/75 for each three-item collection; six collections total 750. Special 150-price additions can be defined later. Milestones at 0/1/3/5/8 friends award 0/10/25/50/**350** Dust, total 435. Entire roster plus milestones yields 765 Dust: enough to purchase the entire 750-Dust initial catalogue, leaving 15, assuming no other spend.

## Evidence-led adjustment

Initial final milestone was 100 Dust, yielding 515 overall and a 235-Dust deficit. Progression test needed 470 extra domain actions (235 forage/harvest pairs), roughly 705 extra UI taps before decor navigation. That is much more repetition than the core familiar collection. Increased **only the final collection milestone** to 350; no new systems, scarcity, timers, energy or currencies. This makes completing the constellation a meaningful decoration reward. Early Button yields 25 Dust including first milestone, so the first 15-Dust decoration needs no extra harvesting. Future shipped saves must not silently replay already-claimed rewards when changing balance; this tuning occurred before release.

## Remaining concerns

The board is readily solvable: chosen families and pantry storage mean board management has little tension. Unrestricted harvest is intentionally available; inflating prices to counter it would create busywork. After recipes are known, perfect play has one obvious merge route. Novelty presently comes from discovery, familiar personality and decorating. Do not claim the merge loop is proven enjoyable from reachability tests.

Human review should test whether the 50-tap Eclipse goal feels satisfying, whether players understand storing vs harvesting, and whether decoration choices feel rewarding. Consider one focused improvement only if observed: smaller recipe costs, clearer ingredient goals or a deliberate batch action. Do not implement all suggested solutions or add a new progression system merely to extend playtime. Longer sessions should come from choosing the room's look and spending time with the collection.

## Proposed creative progression (not implemented)

Bible v4 reframes several-hour play as a combination of discovery, self-chosen creative projects and time spent making/arranging designs. Its 3–6 hour aspiration is unmeasured; it does not approve artificial inflation of the existing 114-action route. Record early creative-session observations before increasing content targets or recipe costs.

The first proposed earned cosmetic uses existing materials and unlocks permanently for both pilot bases; equip/recolor/duplicate never charges again. One optional pinned project makes its next step visible. Start the creator early, not after completing the roster. Fresh and complete legacy players both need worthwhile routes: the physical complete fixture has 16 Dust after all decor purchases. Do not require a large harvest grind or replay claimed milestone rewards to fund expansion. If new rewards are needed, use distinct once-only chapter IDs and verify the economy through normal actions.

Evaluate time spent choosing, making and enjoying versus repeated resource taps in voluntary human trials. One genuinely different acquisition activity is preferable to multiple visually recolored trails with identical decisions. Alternative material access should prevent a disliked activity becoming a required chore. Proposed scope and acceptance are in EXPANSION_RECONCILIATION.md and EXPANSION_ACCEPTANCE.md.
