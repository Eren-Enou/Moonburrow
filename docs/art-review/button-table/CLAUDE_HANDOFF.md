# Button table — technical handoff for Claude

Art worktree C:\Users\Aaron\CoderViber2\Moonburrow-Art, branch **art/button-table-technical**, based on 47359be; source archive checkpoint 3bfa8e2, registration checkpoint 2f9ecf8 and final matte correction cd73e68. The final evidence commit is identified in git log. Do not resume this task in the gameplay checkout or merge the inherited Atelier experiments. No application/device/save/signing work was performed. Artistic approval of this exact package remains required before integration.

## Files and contract

The10 staged game PNGs are in assets/tales/button_table/. Every file is1280×800RGBA8,sRGB, straight alpha, full-frame top-left pivot. Base is opaque. Nine option layers are transparent. No per-layer offset, tint, scaling, runtime clipping or additive blending. Use ordinary white-modulated source-over composition.

| File | Category / existing kit option | Order |
|---|---|---:|
|table_base.png|always|0|
|cloth_rose_velvet.png|cloth / rose_velvet|10|
|cloth_moss_linen.png|cloth / moss_linen|10|
|cloth_midnight_blue.png|cloth / midnight_blue|10|
|tea_wildflower.png|tea / wildflower|20|
|tea_mismatched.png|tea / mismatched|20|
|tea_celestial.png|tea / celestial|20|
|centre_lantern.png|centre / lantern|30|
|centre_flowers.png|centre / flowers|30|
|centre_fallen_star.png|centre / fallen_star|30|

These filenames/options match the read-only inspected docs/tales/kits/button_table.json on origin/feat/keepers-atelier at f322b1f. Re-fetch and check parallel changes before staging. Scene remains button_table_setting, tale button_table. Reserve25 for future treats; none are included or enabled. Defaults remain rose_velvet/wildflower/lantern. No saved ID or schema changes are proposed.

Use the delivered .import settings, preserving existing engine UIDs if the application already has assets at these paths: lossless compress/mode0, no mipmaps, size_limit0, detect_3d/compress_to0, process/premult_alpha=false and **process/fix_alpha_border=false**. The sources already have cleaned straight-alpha edges; automatic border processing changes them. Actual imported textures were read back at1280×800 and matched PNG pixels exactly under these settings. No512px Keeper portrait import cap applies to this landscape kit.

That exact readback is not GPU filtering acceptance. Check actual scaled edges on dark/light fields; any transparent-RGB extrusion or importer adjustment needs a recorded variant and refreshed comparison, rather than a silent change to the reviewed pixels. Source image fingerprints remain stable across Git checkouts; text-file fingerprints can reflect Git newline normalization. Reproduce the local reports after checkout before comparing whole-delivery text hashes.

## Editing and provenance

art-source/button_table holds all14 immutable references and the governing work order. Revised bare base is geometry authority; V4 is appearance reference. Original tool/prompts/license were not supplied. No generated replacement art or private references were introduced. Do not overwrite source masters.

derived/coordinate-system.json is the definitive anchor/polygon/clearance specification. derived/recipes.json records each source/mask/transform, mismatched uniform scales, glass approximation, localized effects and the explicit5px stem seam repair. Each of the nine options has independent pigment.png, contact-shadow.png and illumination.png; tea additionally has seven registered subject groups/source masks. Final game overlays flatten these edit components. Raw/intermediate masks are not runtime layers.

The cloth plane is expanded to the revised tabletop and the hanging band compressed, with source hem+12px. This substantial registration change requires visual approval. Glass/light/shadows are documented technical reconstructions, not recovered hidden layers. Warm intrinsic source reflections remain. See REPORT.md for the remaining limitations.

## Reproduction and actual evidence

Acquire the art worktree writer hold under your agent identity before editing, never while another writer owns it. Do not request the device lease for these desktop scripts. Run writes/tests through `python tools/agent_session.py run --agent AGENT -- COMMAND`; keep the corresponding hold alive and release it at handoff. The Godot commands are headless with Dummy audio; no editor window.

Environment: Python3.12; pinned dependencies in tools/button_table/requirements.txt installed to ignored .tools/button-python. Godot4.5.2standard console uses the existing shared .tools/godot installation. No SDK, APK or network service is required for extraction or rendering. The only first-time network need is installing local Python packages.

Sequential commands from this artwork worktree, each through the lease wrapper:

1. `python -m pip install --target .tools/button-python -r tools/button_table/requirements.txt` (only if dependencies missing).
2. `python tools/button_table/build_assets.py` — derive from already archived sources. Optional prepare_sources.py verifies/archives a supplied inbox; it refuses differing existing masters.
3. `python tools/button_table/review.py` — render27 combinations and108 nominal-size previews from the actual10 PNGs.
4. `python tools/button_table/validate.py` — source/alpha/spatial/component/landmark/capture checks.
5. `python tools/button_table/check_godot.py` — scoped imports, exact texture readback and27 CPU composite comparisons. This writes only local art imports/cache and ignored readback fixtures.
6. `python tools/button_table/verify_rebuild.py` — reproduce101 derived/game/import files and confirm byte equality.
7. `python tools/button_table/make_gallery.py` and `python tools/button_table/delivery_check.py` — final index and frozen delivery audit.

Evidence: source-verification.json, validation.json, godot-import-check.json, rebuild-verification.json, asset-manifest.json, render-manifest.json and delivery-audit.json. index.html links all27 full PNGs and all four preview sizes. All27 remain visible; no beauty filtering. Failure studies are explicitly labeled. Nominal sizes are full-frame aspect-fit with pixel rounding, not screenshots of UI. The final boundary pass excludes opaque source fabric-shadow pixels while retaining the separately reconstructed neutral shadows.

For a single sequential run, use `python tools/button_table/run_checks.py` after installing dependencies. It prepares, renders, validates, reproduces, checks Godot and publishes the gallery/audit, stopping on failure. `--prepared` skips only initial preparation; repeat verification still proves the prepared assets match the current tools. The inspected kit's optional reference_default.png design reference is not an eleventh game asset: use the archived V4 and prepared default preview for review, and preserve composited endings rather than hardcoding a flattened default.

## Integration and acceptance still outstanding

After developer approval, stage only the selected10PNG/.import resources and their data references, not the entire experimental catalog/branch or technical source directory in a gift export. Keep source material in Git; .gdignore prevents source/review imports. Verify export packaging excludes technical sources/reviews as appropriate to the application's export preset.

Preserve any retired scene options and existing records. This supplied base is spatially different from legacy placeholder artwork. Do not place legacy SVG choices onto it and call that compatible: retain the old base for legacy compositions or implement an explicitly validated, approved compatibility treatment. No such application behavior is implemented by this package.

Then test actual dialog/ending/memory sizing on both target UI configurations; no tint, stretch or crop; all27 selections and restore; dark-field edges and celestial-on-midnight; GPU glass/alpha/glow; resource import/export; memory/residency/performance on the leased Android device. Preserve saves and signing identity. Developer review of composition/lighting/readability remains separate from automated acceptance. No new treats, tea-fill overlays or further tales are part of this delivery.
