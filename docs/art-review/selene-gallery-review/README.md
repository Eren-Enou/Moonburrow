# Selene gallery registration review

December 17, 2026. **Creative review candidate, not an approved integration package.** This completes the inherited untracked study on `art/selene-gallery-review`; approved paintings are untouched. No additional painting generation, live catalogue changes or personal saves.

- [Natural / Romantic](SELENE-natural-romantic.png)
- [Gothic / Alternative](SELENE-gothic-alternative.png)
- [Romantic / Natural, swapped](SELENE-romantic-natural.png)
- [Registration](registration.json), [portrait provenance](portrait-provenance.json), [checks](validation.json), [rebuild](reproducibility.json)

Four fresh synthetic appearances come from the actual painted catalogue and CPU renderer at engineering commit `ce249a8796864cd3a9e442170808c7eebd9aa6a1`. They use the catalogue's existing Natural, Romantic, Gothic and Alternative looks, not player records. That catalogue remains provisional playtest art with six older stand-ins; these images do not close Atelier acceptance.

The native approved gallery is **1586 × 992**, preserved outside the two numeric arched-interior masks and the small crescent/shadow support. Mask bounds: left `(319,133,784,740)`, right `(900,133,1365,740)`; these are crop bounds `(left,top,right,bottom)`, exclusive right/bottom, not sprite centers. Portraits are aspect-filled within those interiors. The approved crescent is cropped to its connected silhouette, reduced uniformly to 96 × 78, top-left `(791,773)`, contact y=851. Its small separate contact shadow is a proposed treatment requiring review.

36 independent static/provenance checks pass; all 17 review PNGs reproduce byte-identically through the full isolated Godot import/CPU pipeline. Six 363/533px previews are nominal desktop downscales. Godot's CPU image-loading warnings are expected for this authoring helper and do not establish export compatibility. No actual application UI, GPU, Android, saved snapshot persistence, texture residency or human artistic acceptance was tested.

Next creative decision: accept or revise the portrait fit, arch clipping, relative scale and crescent/contact treatment. No new saved IDs, frame choices, portrait scoring or story text are proposed. These composites must not be shipped as player-specific textures.

After review, engineering should render the existing immutable Keeper snapshot through the same catalogue contract as the Atelier, clip under the preserved painted arches, and retain legacy part compatibility. Keep review PNGs, numeric masks and provenance outside the shipping asset catalogue until an explicit runtime allowlist is prepared. Reconcile the approved narrative and whether one or two portraits are required; the paired study does not authorize story mechanics.

Reproduce while holding only the art lease:

```powershell
python tools/agent_session.py run --agent codex -- python tools/selene_gallery_review_check.py --rebuild
```

The recipe requires the existing ignored `.tools/button-python` environment, pinned Git objects, approved sources in `.tools/central-art-repository` and Godot 4.5.2 in the existing shared tools directory. It stages only an isolated synthetic project in `.tools/selene-gallery-review/application`.
