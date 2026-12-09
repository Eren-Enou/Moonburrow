# Current facial customization inventory

December8,2026. This describes the isolated production candidate, not the live v1 SVG catalogue. The developer accepts the B3f anatomical family for continued development and requests a small **additive** proportion experiment after the current hairstyle work. Do not replace/restart the four heads or existing facial parts. Makeup expansion should follow this inventory and feature review.

| Area | Current distinct options | What is independent / what is coupled |
|---|---|---|
|Head shape|4: oval, rounded, heart, tapered|Same skull/pose/anchors; softly different lower face/neck. No head/face scaling or positioning sliders.|
|Eyes|5: elegant almond, rounded approachable, relaxed sleepy, soft expressive gaze, alternative winged liner|Eye SHAPE is a selected pair. Left/right IRIS COLORS are independent. Iris size, sclera, lashes, lid contour and liner belong to the selected painting; no separate left/right shape or lid/liner control.|
|Brows|3: soft arch, steady bold/straight, asymmetric lift|Brow shape is a pair. Color follows hair_primary; no independent brow color, thickness, height or rotation slider.|
|Noses|2: soft, broader soft|Simplified painted bridge/underside marks, both relatively subtle. Follow skin color; no independent nose color or position control. Shipped nose_angular is still a replacement gap.|
|Mouths|4: warm closed smile, open cheerful smile, calm/reserved, crooked smirk|Lip color independent of skin; painted teeth/oral details remain fixed. Shape, fullness, opening and expression are coupled in each painting. Shipped mouth_fangs is still missing.|
|Skin/warmth|Free skin color plus authored base shading/source warmth|Cheek planes and subtle warmth are baked into replaceable BASE layers. No player shading/strength slider.|
|Markings|3 distinct treatments: soft blush, freckles, beauty marks|4 selectable IDs because the shipped freckles ID and pilot freckles_b3f share the same painting. One markings slot: these cannot currently stack. Pigment colors/strength are fixed. Shipped star_marks remains missing.|
|Human ears|1 registered human pair|Required ears part; follows skin. Woodland/elf ears remain a replacement gap. Mooncat ears/horns use head_feature and are separate costume/fantasy options.|

Expressions arise from freely combining brows, eye pair and mouth; there is no separate mood/morph system. Existing mild asymmetry comes from the painted brow/eye/mouth constructions, not a procedural face generator. Five eye treatments do not mean five independent eyeliner options. Bold winged liner is currently baked into its eye part.

## What to test before more makeup

The requested small experiment should compare current features with modestly taller eyes, more visible nose definition, slightly fuller/wider lips and localized source-painted shading. Hold head/hair/clothing/colors/anchors fixed. Use separate candidate IDs/files/catalogue, preserve all current assets, and show single changes as well as a restrained combination across several bases/eye styles. Never present an experimental preset as an approved replacement.

Primary open questions are feature-to-face proportion and expression readability, not a shortage of head shapes. After review, prioritize useful eye/mouth distinctions, then decide whether independently stackable blush/freckles/liner/lipstick require additional data/UI controls. Avoid producing many makeup decals before that decision. No anatomy overhaul, broad masculine-jaw priority or hidden gender restrictions.

## Additive experiment now available

The separate [proportion experiment](proportions/REPORT.md) adds four eye-size candidates (three restrained styles plus a larger almond), two stronger-definition nose variants, two fuller lip variants and one localized shading option. These are nine additional candidate IDs; they do not replace or increase the number of original painted expression designs. The production catalogue and defaults above are unchanged. The shading option uses the existing nonstacking markings slot. No independent eyeliner, contour strength, lip-size slider or makeup-layer architecture has been added.

## New B3g study — separate, not live

After this checkpoint was completed at bdae262, the developer preferred Larger and authorized the next bounded facial/makeup exploration. The separate [B3g report](../b3g-facial-options/REPORT.md) and [updated option inventory](../b3g-facial-options/FACIAL_OPTIONS_INVENTORY.md) distinguish new nose/lip paintings, proportion-derived variants and independent cosmetic proof choices. The table above remains the original production candidate inventory, not a claim that B3g cosmetics have shipped.

## Live v1 differs from this candidate

The fetched app branch37f5961 still uses the original procedural/SVG creator: one head, four eye choices (soft/almond/round/dreamy), three brows, two noses (soft/angular), four mouths (smile/calm/smirk/fangs), two markings (freckles/stars), human/elf ears. It retains independently colored irises and lip color. The painted candidate has not been switched on; its four head shapes, alternative winged eye, new open smile, warm glazes and proportion options are not yet phone UI features. Conversely the painted candidate still lacks the live angular nose, fangs, star markings and elf ears. These must be authored before claiming complete replacement coverage. Neither catalogue currently provides freely stackable makeup layers or independent eyeliner shapes.
