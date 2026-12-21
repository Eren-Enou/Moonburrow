"""Build the offline, source-pinned creative review delivery ZIP."""
from __future__ import annotations

from collections import defaultdict
from html import escape
from html.parser import HTMLParser
from pathlib import Path, PurePosixPath
import hashlib
import json
import re
import shutil
import sys
import tempfile
import zipfile
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / ".tools/button-python"))
from PIL import Image

DESTINATION = ROOT.parent / "Moonburrow-Studio/zips/Moonburrow-Creative-Review-01.zip"
ART_COMMIT = "58dc7a6902e0e79f19b5766e0a39b3afa3ed567b"
FILES: dict[str, dict] = {}
PANELS: dict[str, list[tuple[str, str]]] = defaultdict(list)


def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def add(stage: Path, group: str, source: str, dest: str | None = None,
        caption: str | None = None) -> str:
    original = ROOT / source
    if not original.is_file():
        raise FileNotFoundError(original)
    target = PurePosixPath(dest or source)
    if target.is_absolute() or ".." in target.parts:
        raise ValueError(target)
    relative = target.as_posix()
    if relative in FILES:
        raise ValueError(f"duplicate package path: {relative}")
    output = stage.joinpath(*target.parts)
    output.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(original, output)
    record = {"source": source.replace("\\", "/"), "sha256": sha(original),
              "bytes": output.stat().st_size}
    if original.suffix.lower() in {".png", ".jpg", ".jpeg"}:
        with Image.open(output) as image:
            record["size"] = list(image.size)
            record["mode"] = image.mode
    FILES[relative] = record
    if caption:
        PANELS[group].append((relative, caption))
    return relative


def study(stage: Path, group: str, folder: str, names: list[str]) -> None:
    for name in names:
        add(stage, group, f"docs/art-review/{folder}/{name}",
            f"familiar/{group}/{name}", name.replace("-", " ").replace("_", " "))


def collect(stage: Path) -> None:
    # Wisp: approved native registration and all three A/E lighting comparisons.
    for position in ("left", "centre", "right"):
        add(stage, "wisp", f"docs/art-review/wisp-moonwater-v2/WISP-V2-{position}.png",
            f"familiar/wisp/approved-{position}-native.png", f"Approved V2 {position}, native resolution")
        for variant, label in (("A-current", "Current A"), ("E-visible-halo", "Candidate E")):
            add(stage, "wisp", f"docs/art-review/wisp-light-candidates/{variant}/{position}-640.png",
                f"familiar/wisp/{variant}-{position}-640.png", f"{label}, {position}, 640 px")
    study(stage, "wisp", "wisp-light-candidates", ["all-candidates-640.png",
          "E-visible-halo/centre-detail-4x.png"])

    # Morel: approved bare/soil/lichen and all attempted moss alternatives.
    add(stage, "morel", "assets/art-prepared/morel-modular-v2/tray.png",
        "familiar/morel/approved-tray-1280x801.png", "Approved tray, native registration")
    study(stage, "morel", "morel-moss-candidates", [
        "ground-comparison-640.png", "D-comparison-640.png",
        "dormant-A-bare-base-640.png", "dormant-B-rim-moss-base-640.png",
        "dormant-D-moss-only-D-review-640.png", "dormant-Woodland-soil-base-640.png",
        "dormant-Silvery-lichen-base-640.png", "mature-A-bare-base-640.png",
        "mature-B-rim-moss-base-640.png", "mature-D-moss-only-D-review-640.png",
        "mature-Woodland-soil-base-640.png", "mature-Silvery-lichen-base-640.png",
        "dormant-B-rim-moss-detail-4x.png", "mature-D-detail-4x.png"])

    # Velvet: original/prepared/candidate role boundaries, native ornament states,
    # phone-size review, fold study, and the exact source-space fabric masks.
    for silhouette, code in (("moth", "A"), ("rose", "B"), ("crescent", "C")):
        for suffix in ("original", "legacy-candidate-sage", "roles",
                       "bridge-inspection", "decoration-inspection", "all24"):
            add(stage, "velvet", f"docs/art-review/production-2026-12-19/velvet/{silhouette}-{suffix}.png",
                f"familiar/velvet/{silhouette}-{suffix}.png", f"{silhouette.title()}: {suffix.replace('-', ' ')}")
        for suffix in ("display-320-each", "ivory-before-after-sage-rose", "bridge-4x"):
            add(stage, "velvet", f"docs/art-review/velvet-fold-study/{silhouette}-{suffix}.png",
                f"familiar/velvet/{silhouette}-fold-{suffix}.png", f"{silhouette.title()}: fold {suffix.replace('-', ' ')}")
        add(stage, "velvet", f"assets/art-prepared/hex-velvet-v1/VELVET-06{code}.png",
            f"familiar/velvet/references/VELVET-06{code}-approved.png", f"Approved VELVET-06{code} source, 640×320")
        add(stage, "velvet", f"art-source/velvet-material-v3/masks/{code}-fabric.png",
            f"familiar/velvet/references/{code}-fabric-coverage.png", f"Existing {silhouette} fabric coverage mask")
        for ornament in ("none", "amethyst", "pearl", "rose"):
            add(stage, "velvet",
                f"docs/art-review/production-2026-12-19/velvet/native/{silhouette}__ivory__{ornament}.png",
                f"familiar/velvet/ornaments/{silhouette}-{ornament}-native.png",
                f"{silhouette.title()} ivory + {ornament}, native composition")
            add(stage, "velvet",
                f"docs/art-review/production-2026-12-19/velvet/mobile/{silhouette}__ivory__{ornament}-363.png",
                f"familiar/velvet/ornaments/{silhouette}-{ornament}-363.png",
                f"{silhouette.title()} ivory + {ornament}, phone-size proof")

    # Cinder's quilt placements remain proposals; sleeping pose is independent.
    study(stage, "cinder", "cinder-nook-study", ["quilt-hearth-native.png",
          "quilt-shade-native.png", "quilt-hearth-640.png", "quilt-shade-640.png",
          "sleeping-nook-native.png", "sleeping-nook-640.png"])

    # Selene's player is a synthetic example, not a canonical portrait.
    study(stage, "selene", "selene-frame-study", ["empty-native.png",
          "snapshot-native.png", "empty-480.png", "snapshot-480.png"])

    # Nyx: technical touch treatments and earlier Cup composition exploration.
    study(stage, "nyx", "nyx-presentation-study", ["stars-only-native.png",
          "connected-native.png", "waking-3-of-5-native.png", "stars-only-640.png",
          "connected-640.png", "waking-3-of-5-640.png"])
    study(stage, "nyx", "production-phase-iii/nyx", ["cup-default.png",
          "cup-quiet.png", "cup-accessible.png", "cup-default-363.png"])

    # The current editor, candidate editor, catalogue boards, and a visual
    # example for each of the six outstanding painted replacements.
    add(stage, "keeper", "docs/art-review/keeper-current-audit/shipping/keeper-editor.png",
        "department/keeper/current-editor.png", "Current shipping Keeper editor")
    add(stage, "keeper", "docs/art-review/production-phase-iii/application/painted/keeper-editor.png",
        "department/keeper/provisional-painted-editor.png", "Provisional painted Keeper editor")
    for name in ("face-board", "hair-board", "skin-makeup-board", "blush-before", "blush-corrected-existing"):
        add(stage, "keeper", f"docs/art-review/production-phase-iii/keeper/{name}.png",
            f"department/keeper/{name}.png", f"Keeper {name.replace('-', ' ')}")
    for identifier, label in ((49, "fangs"), (58, "elf ears"), (59, "Celestial drape"),
                              (60, "Mosswild collar"), (61, "prismatic backdrop"),
                              (62, "moss backdrop")):
        add(stage, "keeper", f"docs/art-review/production-phase-iii/keeper/portraits/{identifier}.png",
            f"department/keeper/holdout-{identifier}.png", f"Current stand-in: {label}, synthetic portrait")
    for name in ("heads", "placement", "paint_mouth", "paint_ears", "paint_clothing"):
        add(stage, "keeper", f"docs/art-review/production-2026-12-19/atelier/{name}.png",
            f"department/keeper/references/{name}.png", f"Registration reference: {name}")
    for brief in ("mouth_fangs", "ears_elf", "celestial_drape", "mosswild_collar", "back_prism", "back_moss"):
        add(stage, "keeper", f"docs/art-review/production-phase-iii/astra-briefs/{brief}.md",
            f"department/keeper/briefs/{brief}.md")
    for stem in ("mouth_fangs_color", "mouth_fangs", "mouth_fangs_detail",
                 "ears_elf_color", "ears_elf_ink", "celestial_drape_color",
                 "celestial_drape_ink", "celestial_drape_details",
                 "mosswild_collar_color", "mosswild_collar_ink", "mosswild_collar_details",
                 "back_prism", "back_moss"):
        add(stage, "keeper", f"assets/keepers/pilot-v1/{stem}.svg",
            f"department/keeper/references/pilot-v1/{stem}.svg")


SECTIONS = [
    ("wisp", "Wisp · lantern luminosity", "Approved V2 remains unchanged; E is exploratory.",
     "Compare A and E in all three positions. E is the first candidate that plainly reads as lit at 640 px, but its air halo may exceed the restrained painting; Eren chooses brightness after Astra's narrative.",
     "The current A stays usable, though its candle remains quiet in the water scene.",
     "No new original painting requested."),
    ("morel", "Morel · Soft moss", "A is approved; B, C and D are rejected technical studies.",
     "Retain A unless Eren wants the option to look distinct from Woodland soil. B carries a brown streak, C a wood-rim artifact, and D is too faint.",
     "Soft moss remains a bare-looking foundation; the 108 supported garden states still work.",
     "If distinction is essential, Astra paints one cropped straight-alpha moss ground on the 1280×801 tray perspective, order 10 beneath growth and shadows, centered around x≈610–680/y≈450–520."),
    ("velvet", "Velvet · ivory material and folds", "Material v3 awaits Eren; the added fold test is rejected.",
     "Inspect all three silhouettes, mixed botanical edges, metallic rim and every ornament. The material separation improves the old tint, but the fold-only adjustment is invisible at phone size; keep runtime ivory until Eren approves a complete replacement.",
     "Ivory retains its current pale sage/grey cast and shallow cloth depth; other dyes remain intact.",
     "Astra supplies three 640×320 8-bit grayscale cloth fold/value maps at the exact source registration, or matching painted ivory cloth layers. See the dedicated production brief below."),
    ("cinder", "Cinder · quilt placement", "Both placements are review proposals; approved nook and quilt preserved.",
     "Prefer hearth for physical grounding and light. Shade is a distinct second placement, but the same warm quilt highlight needs Eren's judgment. Keep FP1 Sleeping Loaf separate.",
     "No quilt scene is promoted. A sleeping-on-quilt scene would still lack a painted contact/occlusion treatment.",
     "Only if sleeping on the quilt is required: Astra paints that specific contact/occlusion treatment or a staged illustration."),
    ("selene", "Selene · gallery and remembered Keeper", "Fixed gallery approved; portrait composite exploratory.",
     "Keep the empty gallery route. A saved Keeper snapshot can occupy the right arch without fixing the player's appearance. Eren decides whether the left arch intentionally stays empty.",
     "The empty painted gallery remains complete; no permanent player portrait is assumed.",
     "No new portrait painting or editor is requested."),
    ("nyx", "Nyx · constellation presentation", "Approved sky preserved; star/line studies exploratory.",
     "Use spaced stars for the interaction prototype. Waking states read at 640 px; the connected version is still too geometric for final storybook art. The Cup study is a separate creative reference, with closer stars.",
     "No final constellation overlay enters the game. The accepted prototype remains a technical feasibility study.",
     "Eren/Astra decide the final Cup, Ears and Lamp shapes, mark-making and meaning before production art."),
    ("keeper", "Keeper's Atelier · coherent painted catalogue", "Shipping pilot unchanged; painted catalogue provisional.",
     "The painted face/hair is a better material match for the game, but six flat stand-ins break a complete switch. Preserve the Larger face and personalized hairstyles. Review all six paintings together before catalogue promotion.",
     "The current creator remains usable but flatter than the painted familiars and rooms.",
     "Astra delivers the six individually briefed paintings below at the existing 1024×1280 registration."),
]

BRIEFS = [
    ("mouth_fangs", "Playful fangs", "Transparent mouth layers", "paint_mouth.png", "Two small points; lips tint separately from fixed white teeth.", ["mouth_fangs_color", "mouth_fangs", "mouth_fangs_detail"]),
    ("ears_elf", "Woodland ears", "Transparent ear layers", "paint_ears.png", "Skin-tintable ear pigment; separate fixed ink; preserve hair clearance.", ["ears_elf_color", "ears_elf_ink"]),
    ("celestial_drape", "Celestial drape", "Transparent clothing layers", "paint_clothing.png", "Recolorable cloth; fixed gold embroidery and crescent clasp.", ["celestial_drape_color", "celestial_drape_ink", "celestial_drape_details"]),
    ("mosswild_collar", "Mosswild collar", "Transparent clothing layers", "paint_clothing.png", "Separate cloth, moss, pin and strap pigments.", ["mosswild_collar_color", "mosswild_collar_ink", "mosswild_collar_details"]),
    ("back_prism", "Prismatic daydream", "Opaque full-frame painting", "placement.png", "No portrait baked into the backdrop.", ["back_prism"]),
    ("back_moss", "Woodland dusk", "Opaque full-frame painting", "placement.png", "Quiet low-contrast woodland behind the face.", ["back_moss"]),
]


def figure(path: str, caption: str) -> str:
    p = escape(path)
    return f'<figure><a href="{p}"><img loading="lazy" src="{p}" alt="{escape(caption)}"></a><figcaption>{escape(caption)} · open for original pixels</figcaption></figure>'


def index_html() -> str:
    html = ['<!doctype html><html lang="en"><meta charset="utf-8">',
      '<meta name="viewport" content="width=device-width,initial-scale=1">',
      '<title>Moonburrow Creative Review 01</title>',
      '<style>body{margin:0;background:#191620;color:#eee4d4;font:17px/1.55 system-ui}main{max-width:1320px;margin:auto;padding:24px}h1,h2,h3{color:#ead2a6;font-family:Georgia,serif}h1{font-size:2.5rem}section{border-top:1px solid #625369;margin-top:48px;padding-top:16px}a{color:#e6caa4}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:16px}figure{margin:0;padding:10px;border:1px solid #5b4d65;border-radius:10px;background:#2c2435}img{display:block;width:100%;height:auto}figcaption{font-size:14px;margin-top:8px}nav{display:flex;flex-wrap:wrap;gap:12px}nav a{padding:6px 10px;background:#33283e;border-radius:6px}.note{background:#302737;border-left:3px solid #d9bc8d;padding:14px}.brief{padding:14px;border:1px solid #625369;border-radius:10px;margin:14px 0}code{overflow-wrap:anywhere}ul{padding-left:1.3em}</style><main>',
      '<h1>Moonburrow · Creative Review 01</h1>',
      '<p>Offline art decision gallery for Astra and Eren · December 20, 2026</p>',
      '<p class="note"><strong>Review only.</strong> All files are inside this package. Approved source art and the playable game are unchanged. Rejected studies are labelled; technical proofs are not artistic or Android acceptance. Open an image to view its full stored resolution.</p>',
      '<nav>' + ''.join(f'<a href="#{key}">{escape(title.split(" · ")[0])}</a>' for key, title, *_ in SECTIONS) + '<a href="#briefs">Six artwork briefs</a><a href="#velvet-map">Velvet map contract</a></nav>']
    for key, title, status, recommendation, unchanged, required in SECTIONS:
        html.extend([f'<section id="{key}"><h2>{escape(title)}</h2>',
          f'<p><strong>Status:</strong> {escape(status)}</p>',
          f'<p><strong>Decision and recommendation:</strong> {escape(recommendation)}</p>',
          f'<p><strong>If unchanged:</strong> {escape(unchanged)}</p>',
          f'<p><strong>Original artwork needed:</strong> {escape(required)}</p>',
          '<div class="grid">' + ''.join(figure(p, c) for p, c in PANELS[key]) + '</div></section>'])
    html.append('<section id="briefs"><h2>Keeper · six individual Astra briefs</h2><p>All components use the existing 1024×1280 top-left canvas (512×640 logical coordinates), upper-left light and the unchanged face/hair registration. Component exteriors need genuine straight alpha; backdrop paintings are opaque. Return editable source, flattened review PNG, separated paint/material masks, layer order and SHA-256. These are replacement paintings for established IDs, not new design slots.</p>')
    for identifier, label, transparency, template, material, svg_stems in BRIEFS:
        brief = f'department/keeper/briefs/{identifier}.md'
        template_path = f'department/keeper/references/{template}'
        refs = ' · '.join(f'<a href="department/keeper/references/pilot-v1/{stem}.svg">{stem}.svg</a>' for stem in svg_stems)
        html.append(f'<div class="brief"><h3>{escape(label)} · <code>{identifier}</code></h3><p>{escape(transparency)}. {escape(material)}</p><p><a href="{brief}">Full individual brief</a> · <a href="{template_path}">Registered template</a> · original SVG references: {refs}</p></div>')
    html.append('<p>Shared references: <a href="department/keeper/references/heads.png">four head outlines</a> · <a href="department/keeper/references/placement.png">placement</a>. Source files above are copied byte-for-byte; they remain historical visual references.</p></section>')
    html.append('<section id="velvet-map"><h2>Velvet · 640×320 ivory fold/value map contract</h2><p>Three individual 8-bit grayscale maps, one each for <code>VELVET-06A</code> moth, <code>06B</code> rose and <code>06C</code> crescent, registered to the supplied approved 640×320 source paintings without translation or rescaling. White means the existing ivory highlight; darker values show artist-intended cloth folds and cool shadow. Keep the map neutral outside the supplied fabric coverage mask, or provide equivalent aligned grayscale plus alpha. Eye openings, metallic rims, botanical infill and embroidery remain excluded. Preserve painted texture and directional brushwork.</p><p>State whether the value map multiplies the current warm ivory RGB (0.96, 0.93, 0.85) or supply a matching painted ivory cloth layer with straight alpha. Return editable source, the aligned raster map or layer, material notes and SHA-256. Eren reviews the three full-mask proofs against sage and dusty rose before any runtime selection. The existing candidate mask boundaries also need Eren&#39;s review.</p><p>Source and fabric masks are in the Velvet section above. <a href="department/velvet/IVORY_FOLD_MAP_BRIEF.md">Full production brief</a>.</p></section>')
    html.append('<section><h2>Package provenance</h2><p>Source: Moonburrow-Art <code>art/technical-production-phase-iii@'+ART_COMMIT+'</code>. Each included file has its original relative source path, SHA-256, byte count and image dimensions in <a href="manifest.json">manifest.json</a>. This export omits automated test captures, app source, caches and runtime allowlists.</p></section></main></html>')
    return '\n'.join(html) + '\n'


class Links(HTMLParser):
    def __init__(self) -> None:
        super().__init__()
        self.urls: list[str] = []
        self.ids: set[str] = set()
    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        values = dict(attrs)
        if values.get("id"):
            self.ids.add(values["id"])
        for key in ("src", "href"):
            if values.get(key):
                self.urls.append(values[key])


def verify_extracted(folder: Path) -> dict:
    parser = Links()
    parser.feed((folder / "index.html").read_text(encoding="utf-8"))
    broken = []
    for url in parser.urls:
        if url.startswith("#"):
            if url[1:] not in parser.ids:
                broken.append(url)
        elif ":" in url or url.startswith("/") or ".." in PurePosixPath(url).parts or not (folder / url).is_file():
            broken.append(url)
    manifest = json.loads((folder / "manifest.json").read_text(encoding="utf-8"))
    mismatched = [path for path, record in manifest["files"].items()
                  if not (folder / path).is_file() or sha(folder / path) != record["sha256"]]
    markdown_links = 0
    for document in folder.rglob("*.md"):
        for url in re.findall(r"!?\[[^\]]*\]\(([^)]+)\)", document.read_text(encoding="utf-8")):
            markdown_links += 1
            if url.startswith(("http:", "https:")):
                continue
            resolved = (document.parent / url).resolve()
            if not resolved.is_relative_to(folder.resolve()) or not resolved.is_file():
                broken.append(f"{document.relative_to(folder)}: {url}")
    svg_count = 0
    for svg in folder.rglob("*.svg"):
        ET.parse(svg)
        svg_count += 1
    if broken or mismatched:
        raise RuntimeError(f"broken links={broken[:5]}, mismatched files={mismatched[:5]}")
    return {"html_links": len(parser.urls), "html_images": sum('/' in url and url.lower().endswith(('.png', '.jpg', '.jpeg', '.svg')) for url in parser.urls),
            "markdown_links": markdown_links, "valid_svg_xml": svg_count,
            "broken_links": len(broken), "file_hash_mismatches": len(mismatched), "package_files": len(manifest["files"]) + 2}


def build() -> dict:
    if DESTINATION.exists():
        raise FileExistsError(f"Preserve existing creative delivery: {DESTINATION}")
    with tempfile.TemporaryDirectory(prefix="moonburrow-creative-stage-", dir=ROOT / ".tools") as temp:
        stage = Path(temp)
        collect(stage)
        report = ROOT / "docs/art-review/creative-review-01/IVORY_FOLD_MAP_BRIEF.md"
        (stage / "department/velvet").mkdir(parents=True, exist_ok=True)
        shutil.copyfile(report, stage / "department/velvet/IVORY_FOLD_MAP_BRIEF.md")
        FILES["department/velvet/IVORY_FOLD_MAP_BRIEF.md"] = {"source": str(report.relative_to(ROOT)).replace("\\", "/"),
                "sha256": sha(report), "bytes": report.stat().st_size}
        (stage / "index.html").write_text(index_html(), encoding="utf-8")
        manifest = {"package": DESTINATION.name, "purpose": "creative review only",
                    "art_branch": "art/technical-production-phase-iii", "art_commit": ART_COMMIT,
                    "files": dict(sorted(FILES.items()))}
        (stage / "manifest.json").write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        # Validate from a distinct extracted directory, not the staging tree.
        temporary_zip = stage / "package.tmp.zip"
        with zipfile.ZipFile(temporary_zip, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as archive:
            for path in sorted(p for p in stage.rglob("*") if p.is_file() and p != temporary_zip):
                relative = path.relative_to(stage).as_posix()
                info = zipfile.ZipInfo(relative, date_time=(2026, 12, 20, 0, 0, 0))
                info.compress_type = zipfile.ZIP_DEFLATED
                info.external_attr = 0o100644 << 16
                archive.writestr(info, path.read_bytes(), compress_type=zipfile.ZIP_DEFLATED, compresslevel=6)
        with tempfile.TemporaryDirectory(prefix="moonburrow-creative-verify-", dir=ROOT / ".tools") as independent:
            with zipfile.ZipFile(temporary_zip) as archive:
                if archive.testzip() is not None:
                    raise RuntimeError("ZIP CRC check failed")
                archive.extractall(independent)
            validation = verify_extracted(Path(independent))
        DESTINATION.parent.mkdir(parents=True, exist_ok=True)
        with DESTINATION.open("xb") as output:
            output.write(temporary_zip.read_bytes())
    return {"path": str(DESTINATION), "bytes": DESTINATION.stat().st_size,
            "sha256": sha(DESTINATION), **validation}


if __name__ == "__main__":
    print(json.dumps(build(), indent=2))
