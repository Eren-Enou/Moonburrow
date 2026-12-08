# Moonburrow 0.1.3 � painted sanctuary treasures

December 7, 2026. Development review build, Android version code 4; save schema remains version 1.

- All 18 decorations now have original painted candidates across the six existing collections, with distinct silhouettes and individual descriptions. Source PNGs, exact prompts and variant decisions are preserved; artwork approval remains pending.
- Larger Decor previews; buying, placing and tucking away retain card focus. Placed treasures provide a direct sanctuary visit action.
- Rectangular data-driven slot dimensions make rugs readable and improve wall/shelf/lighting scale. The rabbit plush now sits visibly in the foreground. Existing placement IDs remain valid.
- Added 72 purchase/place/replace/visit/remove UI workflows at four portrait sizes, with 148 captures for individual and full-room inspection. Added malformed slot-dimension validation; 46 painted sprites pass alpha/coverage/import checks (28.7 MiB estimated RGBA pixels, not profiled GPU memory).
- Prices, compatible categories, recipe/discovery conditions, saved IDs and schema remain unchanged. Supporting art, faint halo review on four decor candidates, final approvals, human pacing/audio/new-player review, Android runtime/update testing and permanent release signing remain open.

## Moonburrow 0.1.2 — painted offerings and portrait polish

December 7, 2026. Development review build, Android version code 3; save schema remains version 1.

- Eight original painted offering candidates replace the shared cup-style placeholders. Exact prompts/statuses and source PNGs are preserved; final approval is pending.
- Cauldron cards prioritize available pages, display larger offering art and pantry ingredient icons/counts, and highlight the altar action for prepared stock. Brewing brings the prepared card into view automatically; the short-viewport fallback keeps its art and action together.
- Fixed letterboxing on taller portrait windows. Old filename-based captures did not prove full window coverage; new checks verify actual pixel dimensions and logical aspect. Four tested sizes: 540×960, 360×640, 432×960 and 600×800.
- Verification includes 28 painted-sprite audits, three injected input configurations, 20 destination/layout combinations, 120 populated board tiles and 32 brew/auto-focus/altar workflows, plus existing gameplay/save/progression/restart checks.
- Recipe costs, discovery conditions, saved IDs and save schema are unchanged. Decoration and supporting environment/logo/splash art, approvals, pacing/new-player/audio review, Android runtime/update testing and permanent signing remain open.

## Moonburrow 0.1.1 — painted ingredients alpha

December 7, 2026. Development review build, Android version code 2; save schema stays at version 1.

- Added all twelve original painted ingredient candidates with distinct tier silhouettes. Source PNGs and exact built-in image_gen prompts are preserved; approval remains pending.
- Added numeric tier badges and larger icon space inside the existing touch targets. Touches on a badge still select its ingredient.
- Added populated-board review at three portrait sizes: 90 tile visibility/tier-label checks pass. Expanded alpha/coverage/import-size audit to all twenty painted familiar/ingredient sprites; estimated imported RGBA pixels total 11 MiB.
- Preserved the exact 0.1.0 debug APK in `build/update-fixture/moonburrow-0.1.0-debug.apk` for future same-signer update testing. New APK keeps package ID and signing certificate; real device update verification is still outstanding.
- No recipe/economy/save-ID changes. The original collection-duration question, final-art approval, remaining offering/decor art, audio review, phone QA and release signing remain open.

## Moonburrow 0.1.0 — initial development alpha

December 7, 2026. Private local review build, not the Christmas release.

Playable loop: persistent 5×6 foraging/merging board, explicit pantry, eight instant offering recipes, deterministic discovery of all eight rabbit familiars, Grimoire, sanctuary interactions, 18 purchasable decorations with seven compatible placement slots, Moon Dust and five one-time milestones.

Includes opening narrative, contextual first-loop guide, optional Keeper letter, enlarged text/touch targets, native illustrated bottom navigation, audio/motion/haptic settings, original synthesized music sketch/SFX, automatic versioned save with previous-save recovery, confirmation before reset, Android Back handling and credits/licenses.

The sanctuary was revised darker and more Gothic following developer feedback. Eight transparent painted familiar candidates are integrated. Ingredients, offerings and decorations still use original SVG prototypes; artwork is not final approved release content. Final audio review is also pending.

Debug Android APK and portable Windows build are produced for local review. Android artifact signature, package/permissions and packed content have been checked; no real Android installation or update has been verified. Android release signing identity remains to be supplied and preserved securely.

The alpha uses deliberately small recipe costs for a complete testable loop. Its collection is much shorter than the original provisional 2–5 hour target; release pacing awaits human playtest/developer direction. Reaching eight familiars currently awards enough Moon Dust to own the full initial decor catalogue without an additional harvesting grind.

No runtime internet, accounts, purchases, advertising, energy or absence penalties. No release has been published. See KNOWN_ISSUES.md and RELEASE_CHECKLIST.md before considering distribution as the finished gift.
