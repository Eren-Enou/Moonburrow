"""Build and verify the self-contained Phase VI artistic review archive."""

from __future__ import annotations

import hashlib
import html
import json
import os
from html.parser import HTMLParser
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[2]
STUDIO = ROOT.parent / "Moonburrow-Studio"
OUT = STUDIO / "zips/Moonburrow-Creative-Review-04.zip"
T = ROOT / "docs/art-review/phase-v-2026-12-21"
VI = ROOT / "docs/art-review/phase-vi-2026-12-21"
SOURCES: dict[str, Path] = {}
sections: list[str] = []


def add(path: str, source: Path) -> str:
    if not source.is_file():
        raise FileNotFoundError(source)
    if path in SOURCES:
        raise ValueError(path)
    SOURCES[path] = source
    return path


def picture(path: str, source: Path, caption: str) -> str:
    add(path, source)
    return f'<figure><a href="{html.escape(path)}"><img src="{html.escape(path)}" alt="{html.escape(caption)}"></a><figcaption>{html.escape(caption)}</figcaption></figure>'


def link(path: str, source: Path, label: str) -> str:
    add(path, source)
    return f'<a href="{html.escape(path)}">{html.escape(label)}</a>'


nyx = T / "nyx-starfall-silhouette-v2"
sections.append('<section><h2>Nyx — Ears and Lantern V2 decision</h2><p><b>Awaiting Eren.</b> Prefer V2 for both silhouettes: the ears read more like uneven rabbit ears, and the taller, narrower chamber reads more like a lantern. Starfall, Cup, B/C illumination and three awakening groups are unchanged. Leaving V1 retains the crown/handbag ambiguity. No V2 overlay is in the runtime allowlist.</p>' +
    ''.join(picture(f"nyx/{n}", nyx / n, n.replace('-', ' ')) for n in (
        "ears-v1-v2-four-stages-363.png", "ears-v1-v2-four-stages-480.png", "ears-completed-native.png",
        "lantern-v1-v2-four-stages-363.png", "lantern-v1-v2-four-stages-480.png", "lantern-completed-native.png")) +
    '<p>' + link("nyx/README.md", nyx / "README.md", "Measurements and acceptance limits") + '</p></section>')

wisp_before = STUDIO / "handoffs/claude/wisp-lanterns-3"
wisp_after = STUDIO / "handoffs/claude/wisp-lanterns-4"
sections.append('<section><h2>Wisp — pose continuity resolved in engineering</h2><p><b>Technical correction accepted at d679701.</b> The left comparison shows the earlier duplicate lantern; the new preview and confirmed passages use lantern-free H5 while the single lantern floats. FP3 returns at retrieval. Registered water light and enlarged painting remain intact. The screenshots are desktop Godot at phone layout sizes, not Android acceptance.</p>' +
    picture("wisp/before-afloat-left.png", wisp_before / "moto-g/afloat_left.png", "Before: Wisp still holds a duplicate lantern") +
    ''.join(picture(f"wisp/after-{n}.png", wisp_after / "moto-g" / f"{n}.png", "After: " + n.replace('_', ' ')) for n in (
        "preview_left", "afloat_left", "preview_right", "afloat_right")) +
    picture("wisp/journal.png", wisp_before / "moto-g/journal_under_way.png", "Readable in-progress Journal") +
    picture("wisp/grimoire.png", wisp_before / "moto-g/grimoire_wisp.png", "Readable Grimoire note") +
    picture("wisp/memory.png", wisp_before / "moto-g/memory_left.png", "Readable selected-placement memory") +
    picture("wisp/retrieval-fp3.png", wisp_before / "walk-moto-g/wisp_lanterns_13.png", "FP3 returns at retrieval") +
    '<p>' + link("wisp/technical-review.md", ROOT / "docs/art-review/wisp-approved-2026-12-21/INTEGRATED_D679701_REVIEW.md", "Focused acceptance review") + '</p></section>')

atelier = VI / "atelier-clothing-study"
intake = ROOT / "art-source/atelier-phase-vi/intake"
prepared = ROOT / "assets/art-prepared/atelier-phase-vi-review/background"
sections.append('<section><h2>Keeper Atelier — incomplete painted catalogue</h2><p><b>Awaiting Eren and Astra source completion.</b> The two garments read well at 256 px, but their flattened full-template sources do not contain separate dye-safe cloth, metal, moss or leather layers. The Mosswild collar edge retains gray guide contamination. Preferred fang V2 and a separate lipstick mask are absent. Recommend accepting the visual direction for continued source preparation, not promoting the six-part catalogue. Keeping the current live catalogue preserves working saved appearances.</p>' +
    ''.join(picture(f"atelier/{n}", atelier / n, n.replace('-', ' ')) for n in (
        "celestial_drape-on-approved-template.png", "celestial_drape-mobile-256.png", "celestial_drape-coverage-study.png",
        "mosswild_collar-on-approved-template.png", "mosswild_collar-mobile-256.png", "mosswild_collar-coverage-study.png")) +
    picture("atelier/back_prism_v3-registered.png", prepared / "back_prism_v3.png", "Prismatic Twilight V3 registered, review only") +
    picture("atelier/back_moss-registered.png", prepared / "back_moss.png", "Mosswild backdrop registered, review only") +
    '<p>' + link("atelier/intake-report.md", VI / "ATELIER_SOURCE_INTAKE.md", "Source provenance, technical limits and missing files") + '</p></section>')

sections.append('<section><h2>Astra: original-resolution candidate and registration references</h2><p>These are the preserved 1122 × 1402 RGB source candidates. Full-template face and gray guide are references only; none is a transparent Keeper component. The required registered component canvas is 1024 × 1280. The preferred fang V2 and separate lipstick mask are still missing.</p>' +
    ''.join(picture(f"atelier/source/{n}", intake / n, n.replace('_', ' ')) for n in (
        "celestial_drape.png", "mosswild_collar.png", "ears_elf.png", "mouth_fangs.png", "mouth_fangs_lips.png", "back_prism3.png", "back_moss.png")) +
    ''.join('<p>' + link(f"atelier/briefs/{n}.md", ROOT / "docs/art-review/production-phase-iii/astra-briefs" / f"{n}.md", n + " source brief") + '</p>' for n in (
        "celestial_drape", "mosswild_collar", "ears_elf", "mouth_fangs", "back_prism", "back_moss")) +
    ''.join('<p>' + link(f"atelier/reference/{n}.png", ROOT / "docs/art-review/production-2026-12-19/atelier" / f"{n}.png", n + " 1024 × 1280 registration guide") + '</p>' for n in (
        "paint_clothing", "paint_ears", "paint_mouth", "paint_hair")) + '</section>')

velvet = ROOT / "docs/art-review/velvet-fold-study"
sections.append('<section><h2>Velvet — painted fold/value maps outstanding</h2><p><b>Awaiting Astra source.</b> Three independently painted 640 × 320 grayscale fold/value maps are needed for Moth, Rose and Crescent. The prior automated fold reconstruction is rejected. Current ivory remains in runtime; accepting no replacement leaves weak ivory fabric depth. Existing mask silhouettes, embroidery, metal and ornaments stay unchanged.</p>' +
    ''.join(picture(f"velvet/{n}-comparison.png", velvet / f"{n}-ivory-before-after-sage-rose.png", n + " ivory, original and sage comparison") for n in ("moth", "rose", "crescent")) +
    '<p>' + link("velvet/creative-request.md", ROOT / "docs/art-review/velvet-ivory-correction/CREATIVE_REQUEST.md", "Fold map and protected material request") + '</p></section>')

cinder = T / "cinder"
selene = T / "selene"
sections.append("<section><h2>Cinder and Selene — existing approved directions</h2><p>Cinder hearth and shade placements remain approved and technically registered; Sleeping Loaf stays a separate illustration. Selene's right Keeper snapshot surface is approved, the empty route remains available, and the full-body paired image is exploratory pending Astra's dedicated left portrait. Their narrative contracts and live integration belong to Claude/Astra, with no new art decision requested here.</p>" +
    ''.join(picture(f"cinder/{n}", cinder / n, n.replace('-', ' ')) for n in ("hearth-native.png", "hearth-640.png", "shade-native.png", "shade-640.png")) +
    ''.join(picture(f"selene/{n}", selene / n, n.replace('-', ' ')) for n in ("right-surface-native.png", "right-surface-480.png", "paired-surface-native.png", "paired-surface-480.png")) +
    '<p>' + link("selene/portrait-brief.md", T / "selene-portrait-intake/ASTRA_BRIEF.md", "Dedicated Selene left portrait brief") + '</p></section>')

header = '''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Moonburrow Creative Review 04</title><style>body{background:#17131f;color:#f0e8df;font:18px/1.5 system-ui,sans-serif;max-width:1100px;margin:auto;padding:2rem}h1,h2{color:#e1c58d}section{border-top:1px solid #675975;padding:1.5rem 0}figure{margin:1.5rem 0;background:#211b2b;padding:1rem}img{display:block;max-width:100%;height:auto;margin:auto}a{color:#dfc6ee}figcaption{font-size:.9rem;color:#d1c5d3;margin-top:.5rem}</style><h1>Moonburrow Creative Review 04</h1><p>December 21, 2026 · Technical art review for Eren and Astra. Open this file after extracting the ZIP. All image links are inside the package. Original-resolution images can be opened by clicking them. Mobile previews are identified in captions. Review candidates and approved artwork are labelled separately.</p><p><b>Decisions:</b> Eren: Nyx Ears/Lantern V2 silhouettes; complete Keeper painted catalogue only after source and technical review. Astra: supply V2 fang, lipstick coverage and separated garment/ear material layers; three Velvet fold maps. Claude's Wisp pose correction is technically accepted at d679701. No candidate in this package is newly authorized for runtime.</p>'''
index = header + "\n".join(sections) + "</html>\n"


class Links(HTMLParser):
    def __init__(self) -> None:
        super().__init__()
        self.refs: list[str] = []

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        self.refs.extend(v for k, v in attrs if k in {"href", "src"} and v)


def info(name: str) -> ZipInfo:
    z = ZipInfo(name, date_time=(2026, 12, 21, 0, 0, 0))
    z.compress_type = ZIP_DEFLATED
    return z


def main() -> None:
    parser = Links()
    parser.feed(index)
    assert all(ref in SOURCES for ref in parser.refs), set(parser.refs) - set(SOURCES)
    temp = OUT.with_name(OUT.name + ".tmp")
    if temp.exists():
        raise FileExistsError(temp)
    manifest = {name: {"sha256": hashlib.sha256(source.read_bytes()).hexdigest(), "bytes": source.stat().st_size}
                for name, source in sorted(SOURCES.items())}
    with ZipFile(temp, "w", compression=ZIP_DEFLATED, compresslevel=6) as archive:
        archive.writestr(info("index.html"), index.encode("utf-8"))
        archive.writestr(info("MANIFEST.json"), (json.dumps(manifest, indent=2) + "\n").encode("utf-8"))
        for name, source in sorted(SOURCES.items()):
            archive.writestr(info(name), source.read_bytes())
    with ZipFile(temp) as archive:
        assert archive.testzip() is None
        names = set(archive.namelist())
        extracted_index = archive.read("index.html").decode("utf-8")
        check = Links()
        check.feed(extracted_index)
        assert all(ref in names for ref in check.refs)
        for name, item in manifest.items():
            assert hashlib.sha256(archive.read(name)).hexdigest() == item["sha256"]
    os.replace(temp, OUT)
    print(OUT)
    print("files", len(manifest) + 2, "bytes", OUT.stat().st_size)
    print("sha256", hashlib.sha256(OUT.read_bytes()).hexdigest())


if __name__ == "__main__":
    main()
