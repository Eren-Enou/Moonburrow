# Moonburrow — Keeper's Atelier Creative Direction Amendment

I want to make an important adjustment to the intended direction of the Keeper's Atelier and character customization systems.

Review this amendment alongside:

- `docs/PERSONAL_DESIGN_BIBLE_v4.md`
- `docs/ATELIER_CONTRACTS.md`
- Previous personal art direction documents
- Existing architecture and development roadmap
- `AGENTS.md`
- Current implementation and development logs

This amendment supersedes previous design decisions where they conflict with the character creation direction described below. It does not replace the broader Moonburrow vision or invalidate existing development work.

## 1. Revised creative direction

The intended player has a significant personal interest in creating original characters, drawing, painting, experimenting with alternative fashion, designing fantasy characters, and using Picrew-style character creators to represent herself and people she knows.

The current rabbit-focused customization direction captures her interest in animals but does not adequately capture her interest in personal expression and character creation.

Moonburrow should support two distinct but interconnected forms of character customization:

### Keeper Creation — Primary Creative System

A humanoid, Picrew-inspired character creation experience focused on personal expression, original character design, fashion, fantasy and artistic experimentation.

### Familiar Creation — Companion Creative System

An animal-focused customization experience involving rabbits and potentially other species, with interchangeable markings, colors, accessories and magical characteristics.

Both systems are important, but humanoid character creation should become the primary focus of the Keeper's Atelier.

Do not interpret this as removing rabbits or reducing the importance of animal companionship. These systems should complement each other.

## 2. Keeper character art direction

The humanoid character creator should use expressive, stylized, illustrated characters rather than realistic human rendering.

The intended aesthetic should draw from:

- Anime-inspired character illustration.
- Alternative and gothic fashion.
- Pastel goth.
- Witchy and celestial fantasy.
- Whimsical and theatrical character design.
- Woodland and mushroom-inspired fantasy.
- Colorful, iridescent and psychedelic accents.
- Cute and unsettling aesthetic combinations.
- Expressive original character artwork.
- Androgynous, feminine and masculine presentation options.

Do not restrict the entire system to a single gothic or witch aesthetic. The player should be able to create characters with dramatically different visual identities.

All artwork must be original and visually compatible with Moonburrow's established artistic identity.

Picrew is a reference for the creative experience and modular customization approach, not a source of artwork to copy.

## 3. Initial portrait format

Prioritize a bust-length or shoulder-up portrait creator for the initial implementation.

Do not immediately pursue full-body animated humanoid characters, complex skeletal animation or extensive clothing physics.

The portrait format should provide:

- Large, expressive faces.
- Clearly visible hairstyles.
- Visible upper-body clothing.
- Detailed accessories.
- Fantasy anatomy options.
- Customizable expressions.
- Decorative backgrounds and framing.

This should allow substantial creative depth while maintaining a manageable asset production scope.

Full-body characters and animated sanctuary representations can be investigated later.

## 4. Modular customization architecture

Establish a reusable layered portrait composition system.

Potential layers include:

- Background.
- Rear magical effects.
- Rear hair.
- Rear accessories.
- Wings or other rear fantasy features.
- Body and neck.
- Clothing.
- Head and face.
- Ears.
- Facial markings.
- Eyes.
- Eyebrows.
- Nose.
- Mouth.
- Makeup.
- Front hair and fringe.
- Horns.
- Headwear.
- Glasses.
- Piercings.
- Jewelry.
- Foreground accessories.
- Foreground magical effects.
- Decorative portrait elements.

The exact rendering order should be data-driven and support appropriate overrides.

Avoid hardcoding every combination or generating complete character portraits for every possible configuration.

Character appearances should be assembled from reusable, independently replaceable components.

Establish explicit art contracts covering:

- Canvas dimensions.
- Character proportions.
- Pose and orientation.
- Facial feature alignment.
- Attachment anchors.
- Layer ordering.
- Transparent padding.
- Color masks.
- Line art consistency.
- Lighting and shading.
- Compatibility and exclusion rules.
- Thumbnail rendering.
- Asset provenance.
- Versioning and migration.

Determine actual anchor coordinates from validated pilot artwork rather than inventing coordinates before production.

## 5. Hair customization — High priority

Hair customization is particularly important to the intended player.

Support an architecture capable of:

- Independent front and rear hairstyles.
- Interchangeable fringes.
- Short, medium and long hairstyles.
- Straight, wavy and curly hairstyles.
- Alternative hairstyles.
- Primary hair color.
- Secondary hair color.
- Split-dye hairstyles.
- Colored streaks.
- Highlights.
- Multicolored hair.
- Gradients where artistically appropriate.

The intended player frequently experiments with colorful hair and alternative personal presentation.

Hair coloring should preserve the underlying illustration's line art, shading and texture rather than simply applying a flat color tint.

Do not require a large number of individually painted color variants when reusable masks can achieve an attractive result.

## 6. Facial customization

Support expressive facial customization through reusable components.

Potential categories include:

- Natural and fantasy skin tones.
- Face shapes.
- Eye shapes.
- Independent eye colors.
- Heterochromia.
- Eyebrows.
- Nose variations.
- Mouth shapes.
- Facial expressions.
- Freckles.
- Beauty marks.
- Blush.
- Eyeliner.
- Eyeshadow.
- Lip colors.
- Decorative facial markings.

Prioritize visual quality and meaningful variation over artificially large option counts.

Avoid gender-locking appearance components.

The player should be able to freely create feminine, masculine, androgynous and fantastical characters.

## 7. Clothing and fashion

Develop a wardrobe architecture capable of supporting multiple aesthetic collections.

Potential collections include:

### Midnight

Black lace, striped clothing, chokers, dark accessories, gothic silhouettes and alternative fashion.

### Velvet

Pastel goth, pink and black combinations, bows, soft fabrics and cute alternative fashion.

### Mosswild

Woodland clothing, mushroom accessories, floral elements, natural colors and forest fantasy.

### Celestial

Moon and star motifs, magical robes, celestial jewelry and luminous details.

### Carnival

Theatrical clothing, playful patterns, unusual color combinations and whimsical accessories.

### Iridescence

Holographic accessories, colorful gradients, translucent elements and vibrant fantasy fashion.

### Hearth

Comfortable casual clothing, oversized sweaters, cozy accessories and relaxed personal expression.

These collections are proposed creative directions rather than mandatory immediate production quotas.

Clothing should be freely selectable regardless of the character's other appearance choices, subject only to genuine visual compatibility requirements.

## 8. Fantasy features and accessories

Character creation should extend beyond ordinary human appearance.

Establish support for:

- Elf ears.
- Rabbit ears.
- Cat ears.
- Horns.
- Halos.
- Wings.
- Magical markings.
- Unusual skin colors.
- Fangs.
- Fantasy eyes.
- Glasses.
- Piercings.
- Earrings.
- Chokers.
- Necklaces.
- Hair clips.
- Bows.
- Witch hats.
- Floral accessories.
- Mushroom accessories.
- Celestial ornaments.

Accessories should be reusable across multiple saved characters.

Where compatibility issues exist, provide explicit compatible variants or meaningful fallback behavior.

Do not silently produce visibly broken combinations.

## 9. The Sketchbook — Original character collection

The player must not be restricted to creating a single protagonist or avatar.

The Keeper's Atelier should allow the player to create and maintain an independent collection of original characters.

Each character should have:

- A stable independent instance ID.
- A customizable name.
- A saved appearance definition.
- A generated portrait preview.
- Optional personal notes.
- Independent editing.
- Duplication.
- Deletion with confirmation.

Investigate support for:

- Multiple saved outfits.
- Character personalities.
- Assigned familiar companions.
- Favorite characters.
- Character-specific decorative backgrounds.
- Portrait frames.
- Local portrait export.

The player should be able to create representations of herself, people she knows, fictional characters and entirely original creations.

The Sketchbook should feel like a personal creative collection rather than another completion checklist.

Do not assign quality scores, rarity rankings or objective value to player-created characters.

## 10. Integration with Moonburrow

The Atelier should not become an isolated character creator disconnected from the rest of the game.

Connect creative expression with the existing progression systems.

Examples include:

- Discovering woodland regions unlocks woodland fashion.
- Discovering magical familiars unlocks related accessories.
- Crafting celestial materials unlocks celestial cosmetics.
- Discovering mushrooms unlocks mushroom-inspired clothing and decorations.
- Exploring unusual regions unlocks new backgrounds and portrait effects.
- Sanctuary milestones unlock creative collections.
- Familiar companionship unlocks matching Keeper accessories.

These are examples of meaningful interconnected progression, not mandatory individual recipes.

Cosmetic ownership must be permanent and reusable across saved characters.

Equipping, removing, recoloring and experimenting with owned cosmetics should not consume resources.

Provide a generous starter wardrobe so that the player can create attractive, expressive characters immediately.

Do not lock fundamental personal expression behind excessive merge gameplay.

The player should collect because she wants more creative possibilities, not because the initial creator is deliberately restrictive.

## 11. Familiar customization remains important

Preserve the existing authored familiar collection, identities, lore and progression.

Continue developing the animal customization architecture where it remains appropriate.

Familiar customization should eventually support:

- Independent custom animal designs.
- Fur and feather colors.
- Markings.
- Ear variations.
- Accessories.
- Magical traits.
- Names.
- Personalities.
- Companion assignment.
- Sanctuary display.

Humanoid characters and familiars should remain distinct entities with appropriate appearance definitions and rendering requirements.

Reuse common infrastructure where genuinely beneficial, including:

- Cosmetic ownership.
- Saved character instances.
- Draft editing.
- Undo and cancellation.
- Appearance validation.
- Color channels.
- Asset registries.
- Attachment metadata.
- Save migration.
- Thumbnail generation.

Do not force humanoid and animal characters into identical art contracts where their anatomy and rendering requirements differ.

Preserve the previously established individual approval requirement for the optional cockatiel tribute.

## 12. Art cohesion and production strategy

Art quality and visual cohesion are now major development priorities.

Before generating or producing a large character asset catalogue, establish a small coordinated pilot art set.

The pilot should demonstrate:

- A consistent humanoid base.
- Multiple hairstyles.
- Independent hair color channels.
- Multiple facial expressions.
- Several compatible outfits.
- Alternative fashion accessories.
- At least one fantasy feature.
- Multiple visually distinct finished characters.

Use the pilot to evaluate:

- Whether components align correctly.
- Whether characters remain attractive across combinations.
- Whether color masks preserve artistic quality.
- Whether the illustration style complements existing Moonburrow artwork.
- Whether the creator is readable and comfortable on the physical Android device.
- Whether the system provides meaningful creative freedom.
- Whether the assets can be efficiently expanded without sacrificing consistency.

Produce representative assembled character previews and an art review contact sheet for my evaluation before committing to substantial production.

Maintain consistent art direction across asset batches.

Do not treat independently attractive images as evidence that the assembled system will look cohesive.

Preserve original source assets and provenance where available. Do not incorporate the intended player's personal artwork directly into generated derivatives or distributed game assets without appropriate permission.

## 13. Initial playable vertical slice

The initial humanoid Atelier slice should demonstrate a complete creative workflow.

Suggested pilot content:

- One carefully established humanoid portrait base.
- Four to six hairstyles or coordinated hair combinations.
- Independent primary and secondary hair colors.
- Four eye styles.
- Multiple eye and skin colors.
- Several expressions.
- Four outfits.
- Six accessories.
- Three fantasy features.
- Three portrait backgrounds.

These quantities are provisional. Adjust them based on artistic quality, technical feasibility and actual creative variety.

The player should be able to:

1. Open the Keeper's Atelier.
2. Create a humanoid character.
3. Customize appearance through multiple categories.
4. Preview changes immediately.
5. Save the character to the Sketchbook.
6. Create a second visually distinct character.
7. Edit either character independently.
8. Duplicate a character.
9. Cancel changes without modifying the committed character.
10. Unlock at least one additional cosmetic through existing gameplay.
11. Equip that cosmetic on multiple characters without additional cost.
12. Close and restart the application without losing characters or ownership.
13. Display a saved character portrait within the sanctuary through an appropriate integration.

Validate this workflow before expanding the asset catalogue.

## 14. Technical implementation and testing

Review the current Atelier implementation and determine which existing work can be reused.

Do not discard functioning systems or perform unnecessary architectural rewrites.

Maintain:

- Existing save compatibility.
- Atomic persistence.
- Stable content identifiers.
- Independent character instances.
- Existing familiar collection progress.
- Existing decoration ownership.
- Existing progression and economy.
- Android lifecycle correctness.
- Accessibility and reduced-motion behavior.
- Offline functionality.

Continue using the physical Moto G Android device for runtime testing.

Test:

- Touch responsiveness.
- Portrait rendering.
- Layer alignment.
- Color isolation between characters.
- Memory consumption.
- Texture reuse.
- Thumbnail performance.
- Repeated character editing.
- Application suspension and resumption.
- Process termination and save restoration.
- Android Back behavior.
- In-place application updates.
- Compatibility with existing saves.

Do not claim that artistic quality or creative enjoyment has been validated solely through automated tests.

Those require human review.

## 15. Revised development priorities

Reconcile this amendment with the existing roadmap and establish the following general priority order:

1. Preserve the validated existing game.
2. Establish the revised humanoid Atelier architecture.
3. Establish a coherent pilot character art direction.
4. Complete the humanoid character creation vertical slice.
5. Implement independent saved character collections.
6. Connect cosmetic acquisition with existing gameplay.
7. Validate the experience on physical Android hardware.
8. Present assembled artwork and the playable creative experience for review.
9. Expand the wardrobe and appearance catalogue following review.
10. Continue familiar customization and sanctuary development.
11. Integrate characters, companions, decorating and exploration.
12. Polish and prepare the Christmas release.

Do not interpret this amendment as authorization to pursue every proposed feature simultaneously.

Maintain December 25 as the intended gift delivery date, December 20 as the proposed feature freeze, and December 24 as the final release preparation target.

If scope becomes incompatible with the delivery date, prioritize a smaller, cohesive and enjoyable humanoid creator over a larger but visually inconsistent implementation.

## 16. Documentation and development autonomy

Update the relevant design documents, Atelier contracts, asset production plans, architecture and development roadmap to reflect this amendment.

Document:

- Existing work that remains reusable.
- Design decisions that have changed.
- New technical requirements.
- Art production requirements.
- Implementation priorities.
- Risks and dependencies.
- Proposed Christmas release scope.
- Features intentionally deferred.
- Decisions requiring my review.

Continue maintaining incremental validated Git commits and pushes, accurate development logs and repeatable testing evidence.

You retain substantial autonomy over routine implementation, technical decisions, original content and testing.

Complete or safely checkpoint any active testing or implementation work before making substantial architectural changes.

Do not wait for individual approval of routine engineering decisions. However, establish an explicit review gate for the coordinated humanoid art direction before mass-producing character components.

## Final objective

Moonburrow should evolve into a magical creative sanctuary where the player can create characters, express herself, collect companions, explore magical environments and decorate spaces that feel personally meaningful.

The character creator should not merely be a feature added to a rabbit collection game.

It should become one of the primary reasons the intended player wants to return to Moonburrow.

The objective is not the maximum number of assets, customization combinations or implemented systems.

The objective is to create a visually cohesive, expressive and enjoyable creative experience tailored to someone who genuinely loves creating characters.