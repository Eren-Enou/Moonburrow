# Consequential decisions

## 2026-12-07 — Engine and renderer

Context: empty repository, Android and local Windows iteration. Decision: Godot 4.5.2 standard, Compatibility rendering, native Control UI, portrait 540×960 design canvas. Rationale: stable documented Android support and simple 2D needs. Alternatives: experimental releases, .NET, web wrappers. Consequences: Android SDK 35/JDK 17 tooling, matching export templates, GLES compatibility. Reversible before release with full regression tests. Official references: https://godotengine.org/download/archive/4.5.2-stable/ and https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_android.html.

## 2026-12-07 — Pantry boundary and chosen trails

Context: unlimited foraging risks randomness and repetitive board clearing. Decision: explicit Store transfer and selectable ingredient families; recipes consume pantry ingredients only. Rationale: understandable ownership, testable crafting, guaranteed progress without timers. Alternatives: direct board consumption, random family drops. Consequences: less board pressure and fewer hard decisions; human playtest required. Reversible domain implementation; stable existing ingredient/save IDs must remain.

## 2026-12-07 — Small data model

Context: release deadline and future content growth. Decision: JSON catalogue and separate domain/persistence/presentation classes rather than a generic framework. Rationale: inspectable content and simple extensions. Alternatives: dozens of Resource subclasses, a single global manager. Consequences: validation must be strengthened alongside schema growth; screen presenter is deliberately simple. Reversible using content conversion without renaming IDs.

## 2026-12-07 — Safe failure for saves

Context: gift progress should never disappear silently. Decision: validated temporary write, verified previous-file backup, damaged-file preservation before recovery, future/corrupt unrecoverable saves locked against writing. Alternatives: discard unknown content, silently reset. Consequences: developer recovery needed for unsupported IDs/corruption; demo session may remain playable but is clearly unsaved. Safe-write tests pass on this Windows filesystem, mobile interruption tests remain required.

## 2026-12-07 — Distribution identity

Context: private installable APK needed early. Decision: `org.moonburrow.sanctuary`, version 0.1.0/code 1, ARM32+ARM64, min API 24, target API 35, vibration only. Debug key lives in ignored `.tools/`. No release key invented or committed. Consequences: permanent release signing must be supplied/backed up before gifting, and future builds must keep package and signer. Package choice becomes difficult to change after release.

## 2026-12-07 — Remove demonstrated decoration grind

Context: full-collection simulation showed a 235-Dust shortfall, requiring 470 repetitive forage/harvest domain actions after 114 actions to collect the familiars. Decision: final eight-familiar milestone awards 350 rather than 100 Dust. Rationale: finishing the familiar constellation should fund the complete initial decoration catalogue, a meaningful completion reward rather than a new grind. Alternatives: batch harvesting, cheaper decor, new reward systems. Consequences: total discovery/stage Dust 765 versus 750 catalogue cost; early prices and recipe costs unchanged. Reversible before release. After shipping, never silently re-award or revoke a claimed milestone; use an explicit migration/compensation policy if necessary.

## 2026-12-07 — Darker Gothic artwork and bounded texture imports

Context: user reviewed first painted sanctuary and requested darker/more Gothic. Decision: preserve v1, generate a v2 with deeper charcoal/plum, pointed Gothic tracery, dark lace and restrained warm candle pools; keep floor readable. Integrate eight transparent storybook familiar candidates. Rationale: follow explicit art steering while keeping customizable layers independent. Consequences: every generated candidate still needs approval and in-game review, existing SVGs remain prototypes. Familiar textures capped at 512px in Godot imports; environment capped at 1024px, source PNGs preserved. Reversible by changing content references/import settings; no save changes.
