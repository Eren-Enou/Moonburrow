# B3f production checkpoint — modular hair and facial options

December 8, 2026. This is a complete bounded art/review milestone, not a complete live replacement catalogue or release approval. The developer accepted B3f as the working anatomical foundation and subsequently expressed satisfaction with hairstyle development. All art approvals remain provisional for integration. Live v1, historical candidates, saves, signing and Claude's checkout/device remain untouched.

Start with the [offline gallery](index.html), [eleven named portraits](hairstyle-review.png), [same-color construction comparison](hair-structure-review.png) and [additive facial experiment](proportions/REPORT.md). Individual 1024×1280 actual modular composites are under portraits/, named 01–10 in the order below; 11 is a separate general-purpose bob. These are not finished concept portraits substituted for a creator.

## Implemented

Four preserved B3f feminine adult anatomical bases, five eye treatments, refined mouths and subtle warmth/contact work. The separate proportion experiment does not overwrite these assets. See the [facial inventory](FACIAL_FEATURE_INVENTORY.md) for what the live and candidate creators actually support and what remains coupled.

Ten original, reusable hairstyle constructions from the written personal aesthetic: Moonwater Waves, Copper Reverie, Rose Tousle, Velvet Sweep, Hearth Layers, Carnival Buns, Dreamtide Half-Up, Wildflower Shag, Ribbon Waves, Astral Cascade. General-purpose waves, cropped/shaggy hair and coils remain; a soft bob, blunt fringe and parted front piece broaden semantic replacement coverage. Clothes, features and colors remain interchangeable across all four bases without gender locks.

Each whole hairstyle is presently a rear_hair choice containing registered rear and foreground contributions; it is not yet a freely recombinable front/rear salon library. Independently selectable front_parted and fringe_blunt are also painted pieces and are exercised across the whole-hair family. Four other shipped front/fringe IDs still need real parts. No silent saved-ID migration is proposed as a shortcut.

Source-painted directional dye guides replace straight UV bars in the **art-owned CPU proof**: solid, split, streaks and gradient retain the four existing saved names. Forty-eight registered numerical masks support fourteen whole hairstyles and two additional front/fringe pieces. Hair source alpha remains coverage; mask R is only the secondary-color weight. The no-mask fallback remains the existing UV behavior. New cat ears, a velvet choker and a crescent keepsake are also modular; keepsake ownership remains moon_pendant rather than becoming free.

## Actual technical evidence

| Evidence | Result | Scope |
|---|---|---|
|Shared component pack review|35 checks, zero failures; 134 active layers / 48 parts / 4 bases|Existing shared contract; optional mask fields require separate checks|
|Recipe validator|470 valid recipes, zero failures|Catalogue fit/anchors/slots, not aesthetic approval|
|Mask arithmetic|59 checks, zero failures|CPU endpoints, ramps, alpha, fallback, dark/pale/saturated colors and fractional-scale last row|
|Source/continuity audit|548 assertions pass; 48 masks|Hashes, frames, exact grayscale, mask ranges/references, sources, existing IDs/ownership/palettes and shipped combinations|
|Repeat preparation|186 files byte-identical|134 layers + 48 masks + four catalogue/manifest/recipe files; generated originals preserved|
|Imported-pixel test|105 Texture2D inputs, including 42 hair masks, observed at 409×512|Actual import pixels through CPU composition; remaining six front/fringe masks have source checks but are not included in this imported whole-hair deck|
|Proportion preservation|1,837 existing files unchanged; 163 experiment layers checked|Nine additive candidate parts, unchanged heads/defaults; separate report|
|Host regressions|See host-checks.json for final run and exact outcomes|Unchanged art-branch application baseline in copied tracked inputs, isolated user directory; not the latest parallel gameplay branch|

The exact original 24 randomized recipes and 28 controlled recipes are preserved. [All 24 before/after](frozen-before-after.png), [current originals](random-mask.png) and [all 28 controls](controls-mask.png) are available without aesthetic filtering. The additional 24-draw hair deck uses seed 2026120805; only the hairstyle selection pool expands, with original face/colors/clothes/extras retained. This deck is separate and never replaces the original deck.

Additional actual composites include [56 dye tests](hair-dyes.png), [132 hair/base/outfit combinations](hair-cross.png), [112 fringe/base/hair combinations](fringe-cross.png), [56 accessory/base/hair combinations](accessory-cross.png), [128px whole-frame tests](hair-128.png), [eleven sanctuary-frame mockups](hair-room.png) and [established painted context](painted-quality-context.png). Full source portraits and imported dye tests are linked in the gallery. These are desktop evidence, not phone screenshots.

## Artistic assessment

Hair silhouette, strand rhythm, layered depth and painted color movement are materially stronger than the earlier UV-striped candidate. The eleven same-color samples establish that these are different constructions rather than palette swaps. The new hair fits the four heads and three outfits without attaching to a single authored face. Velvet Sweep deliberately covers one eye; glasses correctly disappear beneath opaque locks instead of drawing over them.

The complete additional random deck has no obvious detached scalp or unusable anatomy in the inspected overview, but its quality distribution remains uneven. Muted or complementary hair/cloth combinations read more coherently than saturated skin/lip clashes; pale faces plus white lips lose expression; glasses sometimes crowd the relaxed eyes. These are visible in the deck, not removed. A valid recipe is not necessarily an attractive recipe. No new aesthetic exclusions were introduced between shipped parts, and broad skin/dye freedom remains available.

Known refinements: bulky buns/puffs can swallow small cat ears; some full wigs plus blunt fringe look dense; fine jewelry/embroidery disappears at small scale; warm fixed glazes shift fantasy skin; masks extracted from painted guides need close review at abrupt lock boundaries. The face remains relatively quiet beside intricate hair and clothes, which motivated the bounded additive proportion experiment. The larger-eye candidate is an option, not a newly imposed style.

The selected Astral Cascade source corrects a cropped first generation; rejected source material remains honestly archived. Earlier hair-first.png is an intermediate review before the long-front-depth correction, not the final hairstyle comparison. Sources and exact prompts are preserved; these are AI-generated illustrations with documented registration/extraction, not claimed hand painting or personal-art reproduction.

## Replacement and integration remain open

Current missing shipped IDs: front_swept, front_short, fringe_wisps, fringe_curl, ears_elf, nose_angular, mouth_fangs, star_marks, mosswild_collar, celestial_drape, crescent_piercing, back_prism. Twelve gaps remain, down from twenty at accepted B3f. Ten of sixteen wardrobe looks still reference missing parts. audit.json records the exact per-look gaps; the component files must be authored semantically, not filled with renamed aliases.

App branch 37f59614485c91d75105baf3bf288bb651c9ba1f was fetched/read without integration. Its KEEPER_ART_INTEGRATION.md acknowledges the proposed masks but explicitly says they are ignored by the live renderer; unsupported_fields now detects this. It also confirms order95 is accepted by the app, with older pipeline documentation still needing reconciliation. Its older 23667f9 art snapshot reported eighteen gaps; the current audit's twelve reflect subsequent real additions. No claim that masks are implemented or a live swap is ready.

The [mask interface request](HAIR_DYE_INTERFACE.md) remains the coordination point for Claude's additive shader/validator work. Before replacement: finish all twelve IDs, preserve every shipped palette/slot/pattern/ownership/combination, run the latest app replacement guard, obtain coordinated art approval, and prove GPU/export/native phone behavior, old Keeper/outfit/wardrobe retention and memory. No art-only host result closes these gates. No merge or device work was performed here.

## Next bounded work

The developer has reviewed the facial comparison and prefers Larger, with Current/Balanced/Larger retained. The next authorized bounded phase explores defined/varied noses, fuller distinctive lips, localized shading and independently selectable/recolorable makeup with intensity where practical, using the existing heads/hair/clothes. Finish this package/regressions first; do not regenerate approved assets unnecessarily. For replacement coverage, mosswild_collar, celestial_drape, crescent_piercing and back_prism offer the most direct wardrobe benefit; then complete the remaining hair/fantasy facial IDs. Maintain independently replaceable sources, stable IDs and the exact unfiltered decks. Do not enable the cockatiel tribute or imply gift acceptance.

Preparation/review commands, source conventions and environment are in [TEMPLATE.md](TEMPLATE.md). Historical checkpoint reports retain their original counts; this report is the current bounded result.
