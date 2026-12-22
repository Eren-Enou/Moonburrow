"""Make reproducible review sheets from Claude's unchanged live Godot captures.

Usage: python tools/release_tale_contact_sheets.py STUDIO_HANDOFF_DIR OUTPUT_DIR
"""
from pathlib import Path
import sys

from PIL import Image, ImageDraw


def main() -> None:
    studio, output = map(Path, sys.argv[1:3])
    output.mkdir(parents=True, exist_ok=True)
    groups = {
        "nyx": ["sky_choose", "sky_preview_cup", "sky_cup_1", "sky_cup_2", "sky_cup_3",
                "sky_preview_ears", "sky_ears_1", "sky_ears_2", "sky_ears_3",
                "sky_preview_lantern", "sky_lantern_1", "sky_lantern_2", "sky_lantern_3",
                "evening_lantern", "journal_nyx", "home_lantern", "memory_lantern", "grimoire_nyx"],
        "cinder": ["inspect", "journal_under_way", "place_hearth_end", "placed_hearth_end",
                   "place_shadow_end", "placed_shadow_end", "stay", "stay_answered",
                   "ending", "memory", "journal_finished", "grimoire_cinder"],
        "selene": ["opening_plate", "journal_gather", "cast", "kept_named", "kept_empty",
                   "view_choice", "seated_beat", "exhibit_named_beside", "exhibit_unnamed_floor",
                   "exhibit_empty_floor", "ending_named", "ending_empty", "memory_named",
                   "memory_empty", "grimoire_selene"],
    }
    roots = {"nyx": "nyx-8fcc4f2", "cinder": "cinder-5c2d952", "selene": "selene-5a64b49"}
    thumb_w, thumb_h = 270, 600
    pad, caption = 16, 34
    for tale, names in groups.items():
        for start in range(0, len(names), 8):
            subset = names[start:start + 8]
            sheet = Image.new("RGB", (4 * (thumb_w + pad) + pad, 2 * (thumb_h + caption + pad) + pad), "#241b2d")
            draw = ImageDraw.Draw(sheet)
            for idx, name in enumerate(subset):
                path = studio / roots[tale] / "moto-g" / (name + ".png")
                with Image.open(path) as source:
                    im = source.convert("RGB")
                    im.thumbnail((thumb_w, thumb_h), Image.Resampling.LANCZOS)
                x = pad + (idx % 4) * (thumb_w + pad)
                y = pad + (idx // 4) * (thumb_h + caption + pad)
                sheet.paste(im, (x + (thumb_w - im.width) // 2, y))
                draw.text((x, y + thumb_h + 5), name, fill="white")
            dest = output / f"{tale}-{start//8 + 1}.png"
            sheet.save(dest, optimize=True)
            print(dest)

    legacy = [
        ("Button · earlier Godot", "tales-current/button_table_10.png"),
        ("Hex · earlier Godot", "tales-current/hex_spell_10.png"),
        ("Velvet · earlier Godot", "tales-current/velvet_masquerade_08.png"),
        ("Morel · earlier Godot", "tales-current/morel_garden_12.png"),
        ("Wisp · earlier Godot", "wisp-lanterns-3/moto-g/afloat_centre.png"),
        ("Sanctuary · earlier Godot", "rc-160e7ec/desktop-moto-g/home.png"),
        ("Journal · earlier Godot", "rc-160e7ec/desktop-moto-g/journal.png"),
        ("Grimoire · earlier Godot", "rc-160e7ec/desktop-moto-g/grimoire.png"),
        ("Atelier · earlier Godot", "after-f797765/keeper_editor.png"),
        ("Opening · earlier Godot", "rc-160e7ec/desktop-moto-g/intro.png"),
        ("Crafting · earlier Godot", "screens-current/craft.png"),
        ("Collections · earlier Godot", "screens-current/collections.png"),
    ]
    for start in range(0, len(legacy), 8):
        sheet = Image.new("RGB", (4 * (thumb_w + pad) + pad, 2 * (thumb_h + caption + pad) + pad), "#241b2d")
        draw = ImageDraw.Draw(sheet)
        for idx, (label, rel) in enumerate(legacy[start:start + 8]):
            with Image.open(studio / rel) as source:
                im = source.convert("RGB")
                im.thumbnail((thumb_w, thumb_h), Image.Resampling.LANCZOS)
            x = pad + (idx % 4) * (thumb_w + pad)
            y = pad + (idx // 4) * (thumb_h + caption + pad)
            sheet.paste(im, (x + (thumb_w - im.width) // 2, y))
            draw.text((x, y + thumb_h + 5), label, fill="white")
        dest = output / f"established-{start//8 + 1}.png"
        sheet.save(dest, optimize=True)
        print(dest)

    art = Path(__file__).resolve().parents[1]
    source = art / "art-source/atelier-phase-vi/intake"
    study = art / "docs/art-review/phase-vi-2026-12-21/atelier-clothing-study"
    atelier = [
        ("Live vector Keeper", studio / "screens-current/keeper_look.png", (137, 375, 583, 936)),
        ("Celestial Drape study", study / "celestial_drape-mobile-256.png", None),
        ("Mosswild Collar study", study / "mosswild_collar-mobile-256.png", None),
        ("Elven ears template", source / "ears_elf.png", None),
        ("Fangs V1 template", source / "mouth_fangs.png", None),
        ("Prismatic V3 template", source / "back_prism3.png", None),
        ("Mosswild backdrop template", source / "back_moss.png", None),
    ]
    cell_w, cell_h = 256, 320
    sheet = Image.new("RGB", (4 * (cell_w + pad) + pad, 2 * (cell_h + caption + pad) + pad), "#241b2d")
    draw = ImageDraw.Draw(sheet)
    for idx, (label, path, crop) in enumerate(atelier):
        with Image.open(path) as source_image:
            im = source_image.convert("RGB")
            if crop:
                im = im.crop(crop)
            im = im.resize((cell_w, cell_h), Image.Resampling.LANCZOS)
        x = pad + (idx % 4) * (cell_w + pad)
        y = pad + (idx // 4) * (cell_h + caption + pad)
        sheet.paste(im, (x, y))
        draw.text((x, y + cell_h + 5), label, fill="white")
    dest = output / "atelier-live-vs-sources.png"
    sheet.save(dest, optimize=True)
    print(dest)

    # Exact, unscaled S26 viewport crop. The one current visual polish request
    # concerns raster density inside this right frame, not its approved source.
    with Image.open(studio / "selene-5a64b49/s26-ultra/kept_named.png") as screenshot:
        detail = screenshot.crop((250, 1665, 1190, 2265))
        dest = output / "selene-raster-detail.png"
        detail.save(dest, optimize=True)
        print(dest)


if __name__ == "__main__":
    main()
