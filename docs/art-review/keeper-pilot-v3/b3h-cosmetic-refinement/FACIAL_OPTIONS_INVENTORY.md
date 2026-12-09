# Facial options retained in the B3h art candidate

December 9, 2026. These are options in the isolated raster pilot, not a claim that they are available in the live app. Every original source and semantic ID remains. The exact definitions are in styles/catalog.json; historical material versions remain in their original catalogues too.

| Area | Available options / stable IDs | Notes |
|---|---|---|
| Heads | keeper_bust_v1, keeper_bust_b3_round, keeper_bust_b3f_heart, keeper_bust_b3f_tapered | Oval, rounded, heart and tapered adult heads. No regenerated anatomy. |
| Original eyes | eyes_almond, eyes_round, eyes_dreamy, eyes_soft, eyes_liner_prod | Natural lid/lash ink is already part of these paintings. Makeup off means no **additional** cosmetics. |
| Proportion eyes | eyes_almond_taller_exp, eyes_round_taller_exp, eyes_dreamy_taller_exp, eyes_almond_larger_exp | All nine eye IDs have automatic cosmetic fits. Larger remains the preferred direction. |
| Brows | brows_soft, brows_bold, brows_playful | Independent of eyes, hair and cosmetics. |
| Earlier noses | nose_soft, nose_broad_b3; nose_soft_defined_exp, nose_broad_b3_defined_exp | Two earlier forms plus additional definition treatments. |
| Added nose forms | nose_straight_b3g, nose_round_b3g, nose_sculpted_b3g | Original source versions retained. |
| Refined nose materials | nose_straight_polished_b3h, nose_round_polished_b3h, nose_sculpted_polished_b3h | The same three form families with transparent painterly value accents. These are material refinements, not three unrelated new nose shapes. |
| Earlier mouths | mouth_smile, mouth_beam_b3, mouth_calm, mouth_smirk | Smile, beam, calm and smirk. |
| Proportion mouths | mouth_smile_fuller_exp, mouth_calm_fuller_exp | Existing wider/fullness experiments retained. |
| Added mouth forms | mouth_cupid_b3g, mouth_plush_b3g, mouth_asymmetric_b3g | Cupid, plush and asymmetrical forms. |
| Refined mouth materials | mouth_cupid_polished_b3h, mouth_plush_polished_b3h, mouth_asymmetric_polished_b3h | Matte painterly versions of those forms; historical grainier originals stay selectable. |
| Local shading | shading_local_b3g, skin_aware_planes_b3h | Original glaze and optional skin-channel value planes. The latter follows natural/fantasy skin colors. |
| Complexion treatment | Original fixed-RGB washes or eight source-derived skin-tinted alternatives | Art-only reversible comparison/export choice. Same head silhouette/alpha; no persisted profile is proposed. |
| Proportion presets | Current, Balanced, Larger on each of four heads | All 12 original recipes retained, not silently rewritten around new makeup. |

The current inventory is nine eyes, three brows, ten nose entries and twelve mouth entries. Counts include material/proportion variants and should not be advertised as ten wholly different nose anatomies or twelve independent lip expressions.

## Independent cosmetics

The bounded style library offers classic/dramatic/gothic liner, soft/smoky shadow, wispy/dramatic lashes, soft blush and lip pigment. A cosmetic style has one stable ID, independent color and amount; eye-specific textures are implementation resources, not saved choices. Lip pigment uses each selected mouth's own value/coverage. Natural rose/nude, plum and teal demonstrate coloration, not four newly painted lip shapes or finishes.

The current review adapter follows the app's existing cosmetics object contract. It does not add makeup to the live app or migrate saves. None/zero leaves underlying facial color/shape intact. Current UI reference amounts are .35, .65 and 1; fractional values remain continuous.

## What still merits expansion after this review

More source anatomy is not currently necessary to test a useful independent makeup system. Evaluate contact, edge softness, color behavior and small-size readability first. Future deliberate additions could include a genuinely angular nose, fangs, freckles, distinct lip contours and facial markings; they are not supplied merely by this cosmetic study. The previously documented missing shipped angular-nose/fang IDs remain gaps, not aliases to these forms. No extra head, hair or clothing production is authorized by this inventory.
