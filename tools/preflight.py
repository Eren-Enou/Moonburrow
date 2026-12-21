#!/usr/bin/env python3
"""Refuse to build Moonburrow from something that would not work.

Called by tools/release_signing.ps1 for every build; also useful by hand.

  python tools/preflight.py source            before anything is copied
  python tools/preflight.py stage DIR         the copied, imported project
  python tools/preflight.py apk FILE --stage DIR   the finished package
  python tools/preflight.py package DIR       another checkout's art, read only
  python tools/preflight.py stamp             run_checks.ps1: the suite passed
  python tools/preflight.py stamped           does that still describe this tree?

`source` needs no Godot and takes a few seconds. `stage` starts the copied game
headless: its own content rules, every picture, an old save and a new one. It
exists because of Playtest 30, which was built from tracked files while new
art was untracked: the content named pictures that were not there, the game
refused it, and the phone showed a blank screen.

Never reads signing material. Prints paths inside the repository only.
"""
from __future__ import annotations

import argparse
import fnmatch
import hashlib
import json
import pathlib
import re
import subprocess
import sys
import zipfile

from build_painted_candidate import FALLBACKS

ROOT = pathlib.Path(__file__).resolve().parents[1]
GAME = ["assets", "content", "scenes", "scripts", "project.godot", "export_presets.cfg", "THIRD_PARTY_NOTICES.txt"]
STAMP = ROOT / ".tools/checks-passed.json"
GODOT = ROOT / ".tools/godot/Godot_v4.5.2-stable_win64_console.exe"
PRESETS = {"Android": "org.moonburrow.sanctuary"}
STAGED = {"qa": "org.moonburrow.sanctuary.qa", "playtest": "org.moonburrow.sanctuary.playtest"}
ART = (".png", ".svg", ".webp", ".jpg")
IMPORTED = ART + (".wav", ".ogg", ".ttf", ".otf")
SECRETS = (".p12", ".pfx", ".jks", ".keystore", ".dpapi", ".key", ".pem")
# How every picture in the game is imported. Lossless and as drawn: a dye mask
# or a soft edge is data, and phone texture compression damages both.
PICTURE_RULES = {"importer": '"texture"', "type": '"CompressedTexture2D"', "compress/mode": "0", "mipmaps/generate": "false",
                 "process/premult_alpha": "false", "process/normal_map_invert_y": "false", "process/hdr_as_srgb": "false"}
# Except pictures drawn at several sizes, some much smaller than painted.
SMOOTHED = ("assets/tales/hex_workbench/",)
# The provisional painted Atelier, and what is not painted yet.
PAINTED = "content/keeper_portraits_painted.json"
WAITING = sorted(FALLBACKS)
REFERENCE = re.compile(r'res://[A-Za-z0-9_./\-]+\.[a-z0-9]+')


class Report:
    def __init__(self):
        self.errors, self.notes, self.checks = [], [], 0

    def check(self, condition, message):
        self.checks += 1
        if not condition:
            self.errors.append(message)
        return bool(condition)

    def note(self, message):
        self.notes.append(message)

    def finish(self, name):
        for message in self.notes:
            print("  note: " + message)
        for message in self.errors[:40]:
            print("  STOP: " + message)
        if len(self.errors) > 40:
            print(f"  … and {len(self.errors) - 40} more")
        print(f"PREFLIGHT {name}: {self.checks} checks; {len(self.errors)} problems")
        return 1 if self.errors else 0


def git(*arguments, root=ROOT):
    return subprocess.run(["git", *arguments], cwd=root, capture_output=True, check=True).stdout.decode("utf-8", "replace")


def tracked(root=ROOT, where=GAME):
    return [name for name in git("ls-files", "-z", "--", *where, root=root).split("\0") if name]


def import_settings(path):
    return dict(line.split("=", 1) for line in path.read_text(encoding="utf-8").splitlines() if "=" in line and not line.startswith("["))


def export_rules(root=ROOT):
    text = (root / "export_presets.cfg").read_text(encoding="utf-8-sig")
    return re.search(r'(?m)^exclude_filter="([^"]*)"', text)[1].split(","), re.search(r'(?m)^include_filter="([^"]*)"', text)[1].split(",")


def presets(text):
    """{preset name: {key: raw value}} of export_presets.cfg."""
    result, current = {}, None
    for block in re.split(r"(?m)^(?=\[preset\.\d+\]$)", text):
        values = dict(line.split("=", 1) for line in block.splitlines() if "=" in line and not line.startswith("["))
        if "name" in values:
            result[values["name"].strip('"')] = values
    return result


def check_references(report, root, names, excluded):
    """Every file the content, scripts and scenes name is there, spelled the
    same (Windows forgives capitals, a phone does not), and will be exported."""
    known, folded = set(names), {name.lower(): name for name in names}
    for name in names:
        if not name.endswith((".json", ".gd", ".tscn", ".tres", ".godot")):
            continue
        # The playtest's own entry names missing art on purpose, to show how
        # that looks; it is never in the game itself.
        if any(fnmatch.fnmatch(name, rule) for rule in excluded) or re.fullmatch(r"(playtest|qa)_runtime/entry\.gd", name):
            continue
        for reference in sorted(set(REFERENCE.findall((root / name).read_text(encoding="utf-8")))):
            target = reference[len("res://"):]
            if target not in known:
                if target.lower() in folded:
                    report.check(False, f"{name} names {target}, but the file is {folded[target.lower()]}: capitals matter on the phone")
                else:
                    here = " (it is on this computer but not in Git: git add it)" if (root / target).exists() else ""
                    report.check(False, f"{name} names {target}, which is not there{here}")
                continue
            report.check(not any(fnmatch.fnmatch(target, rule) for rule in excluded), f"{name} names {target}, which the export leaves out")


def check_imports(report, root, names):
    known = set(names)
    masks = set()
    for catalogue in sorted((root / "content").glob("keeper_portraits*.json")):
        for part in json.loads(catalogue.read_text(encoding="utf-8"))["parts"]:
            for layer in part["layers"]:
                masks.update(path.removeprefix("res://") for path in layer.get("dye_masks", {}).values())
    for name in names:
        if name.endswith(".import"):
            report.check(name[:-7] in known, f"{name} has no file beside it")
            continue
        if not name.startswith("assets/") or not name.endswith(IMPORTED):
            continue
        if not report.check(name + ".import" in known, f"{name} has no import settings in Git: open the project once, then add {name}.import"):
            continue
        settings = import_settings(root / (name + ".import"))
        report.check(settings.get("source_file") == f'"res://{name}"', f"{name}.import belongs to another file: {settings.get('source_file')}")
        if name.endswith(ART):
            for key, wanted in (PICTURE_RULES | ({"mipmaps/generate": "true"} if name.startswith(SMOOTHED) else {})).items():
                report.check(settings.get(key, wanted) == wanted, f"{name}.import has {key}={settings.get(key)}, not {wanted}")
            if name in masks:
                report.check(settings.get("detect_3d/compress_to") == "0", f"{name} is a dye mask: detect_3d/compress_to must be 0")


def check_identity(report, root, text):
    all_presets = presets(text)
    for name, package in PRESETS.items():
        values = all_presets.get(name, {})
        for key, wanted in [("package/unique_name", f'"{package}"'), ("permissions/internet", "false"), ("user_data_backup/allow", "false"),
                            ("package/signed", "true"), ("architectures/arm64-v8a", "true"), ("custom_features", '""'), ("package/name", '"Moonburrow"')]:
            report.check(values.get(key) == wanted, f"Preset {name}: {key} is {values.get(key)}, not {wanted}")
        report.check(re.fullmatch(r"[1-9]\d*", values.get("version/code", "")), f"Preset {name} needs a whole version code")
    # The emulator preset is the game itself, for an emulator's processor.
    packages = [values["package/unique_name"] for name, values in all_presets.items() if "package/unique_name" in values and name != "Android Emulator QA"]
    report.check(len(set(packages)) == len(packages), "Two presets share one package: one would replace the other on a phone")
    for key in re.findall(r'(?m)^keystore/\w+=".+"$', text):
        report.check(False, "export_presets.cfg carries keystore settings; signing belongs outside Git")
    project = (root / "project.godot").read_text(encoding="utf-8-sig")
    report.check('run/main_scene="res://scenes/main.tscn"' in project, "The game must start at scenes/main.tscn")


def check_private(report, root, names):
    for name in names:
        report.check(not name.lower().endswith(SECRETS) and not name.endswith("export_credentials.cfg"), f"{name} looks like signing material")
    personal = json.loads((root / "content/personalization.json").read_text(encoding="utf-8"))
    report.check(personal.get("recipient") == "", "content/personalization.json names the recipient; that stays out of Git")
    report.check(personal.get("secret_familiar", {}).get("enabled") is False, "The secret familiar is switched on; it needs its own approval first")
    for name in names:
        if name.startswith("content/") and name.endswith(".json"):
            report.check("cockatiel" not in (root / name).read_text(encoding="utf-8").lower(), f"{name} mentions the cockatiel, which has not been approved")


def check_unfinished(report, root, names):
    """Not faults: what a release would still be shipping as a stand-in."""
    placeholders = {name for name in names if "/placeholder/" in name and name.endswith(ART)}
    if placeholders:
        report.note(f"{len(placeholders)} stand-in pictures are still shipped (assets/tales/placeholder)")
    tales = json.loads((root / "content/tales.json").read_text(encoding="utf-8"))["tales"]
    waiting = [tale["id"] for tale in tales if "provisional" in str(tale.get("status", ""))]
    if waiting:
        report.note("provisional tales: " + ", ".join(waiting))


def fingerprint():
    """What the suite looked at: the game and its tests, as they are on disk
    (documents and tools do not count)."""
    digest = hashlib.sha256()
    for name in sorted(tracked(where=GAME + ["tests"])):
        path = ROOT / name
        digest.update(name.encode() + b"\0" + (path.read_bytes() if path.is_file() else b"missing") + b"\0")
    for name in sorted(git("ls-files", "-o", "--exclude-standard", "-z", "--", *GAME, "tests").split("\0")):
        digest.update(b"untracked " + name.encode())
    return digest.hexdigest()


def stamped():
    if not STAMP.exists():
        return False
    return json.loads(STAMP.read_text(encoding="utf-8")).get("fingerprint") == fingerprint()


def source(arguments):
    report = Report()
    names = tracked()
    changed = [line for line in git("status", "--porcelain", "--untracked-files=all", "--", *GAME).splitlines() if line]
    for line in changed:
        kind = "is not in Git, so the build would leave it out" if line.startswith("??") else "has changes that are not committed, so the build could not be traced to a commit"
        report.check(False, f"{line[3:]} {kind}")
    report.check(names, "No game files are tracked")
    excluded, included = export_rules()
    report.check("content/*.json" in included, "The export leaves the content out")
    report.check({"docs/*", "tests/*", "tools/*"} <= set(excluded), "The export would carry documents, tests or tools")
    check_references(report, ROOT, names, excluded)
    check_imports(report, ROOT, names)
    check_identity(report, ROOT, (ROOT / "export_presets.cfg").read_text(encoding="utf-8-sig"))
    check_private(report, ROOT, names)
    check_unfinished(report, ROOT, names)
    if arguments.code and arguments.variant in STAGED:
        built = [int(found[1]) for path in (ROOT / "build/release-qa").glob(f"*-{arguments.variant}-*.apk") if (found := re.search(r"-(\d+)\.apk$", path.name))]
        report.check(not built or arguments.code > max(built), f"Version code {arguments.code} is not above the last {arguments.variant} build ({max(built, default=0)}): a phone would refuse it")
    if not stamped():
        message = "The full suite (tools/run_checks.ps1) has not passed on exactly this game"
        if arguments.accept_unverified:
            report.note(message + "; accepted by -AcceptUnverified. Not for the gift.")
        else:
            report.check(False, message)
    return report.finish("source")


def stage(arguments):
    """Start the copied project itself. The script goes in its tools folder,
    which no export includes."""
    report = Report()
    folder = arguments.folder.resolve()
    if not folder.is_relative_to(ROOT / ".tools"):
        raise SystemExit("A stage is a folder inside this repository's .tools")
    names = [path.relative_to(folder).as_posix() for path in folder.rglob("*") if path.is_file() and ".godot" not in path.relative_to(folder).parts]
    excluded, _ = export_rules(folder)
    check_references(report, folder, names, excluded)
    check_imports(report, folder, names)
    place = folder / "tools"
    place.mkdir(exist_ok=True)
    (place / ".gdignore").write_text("")
    (place / "preflight_stage.gd").write_bytes((ROOT / "tools/preflight_stage.gd").read_bytes())
    for fixture in ("content_ledger_test.gd", "fixtures/android_complete_v1.json"):
        (place / pathlib.Path(fixture).name).write_bytes((ROOT / "tests" / fixture).read_bytes())
    for script, done, fault in [("preflight_stage.gd", "STAGE: ", "The copied game did not start cleanly"),
                                ("content_ledger_test.gd", "CONTENT LEDGER: ", "The content breaks a promise to older saves, or is not in the ledger")]:
        ran = subprocess.run([str(GODOT), "--headless", "--path", str(folder), "--script", "res://tools/" + script],
                             capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=300)
        output = ran.stdout + ran.stderr
        for line in output.splitlines():
            if re.search(r"ERROR:|FAIL:|" + done, line):
                print("  " + line[:300])
        report.check(ran.returncode == 0 and done in output and "ERROR:" not in output, fault)
    if not any(fnmatch.fnmatch(PAINTED, rule) for rule in excluded) and (folder / PAINTED).exists():
        check_painted(report, folder, place)
    for name in ("preflight_stage.gd", "content_ledger_test.gd", "android_complete_v1.json", ".gdignore"):
        (place / name).unlink()
    place.rmdir()
    return report.finish("stage")


def check_painted(report, folder, place):
    """The playtest alone carries the provisional painted Atelier. All of the
    acceptance procedure, in the very copy that is exported: nothing may be
    missing but the paintings the developer knows about."""
    own = []
    for name in ("tools/keeper_candidate.gd", "tools/keeper_candidate_check.gd", "tests/fixtures/android_complete_v1.json", "tests/fixtures/keepers_before_painted.json"):
        own.append(place / pathlib.Path(name).name)
        own[-1].write_bytes((ROOT / name).read_bytes())
    # The playtest carries the live game beside it, so the live art ships too.
    waiting = ["--playtest", ",".join(WAITING)] if WAITING else []
    ran = subprocess.run([str(GODOT), "--headless", "--path", str(folder), "--script", "res://tools/keeper_candidate_check.gd", "--", "--catalog", "res://" + PAINTED,
                          "--save", str(own[2]), "--save", str(own[3]), "--also-ships", "res://content/keeper_portraits.json", *waiting],
                         capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=300)
    for line in ran.stdout.splitlines():
        if re.match(r"(PASS|FAIL|NOT RUN|VERDICT|PLAYTEST| +- )", line):
            print("  " + line[:200])
    report.check(ran.returncode == 0, "The painted Atelier does not pass its acceptance check")
    for path in own[:2] + own[3:]:
        path.unlink()


def apk(arguments):
    report = Report()
    names = tracked() if arguments.stage is None else [path.relative_to(arguments.stage).as_posix() for path in arguments.stage.rglob("*") if path.is_file() and ".godot" not in path.relative_to(arguments.stage).parts]
    root = ROOT if arguments.stage is None else arguments.stage
    excluded, _ = export_rules(root)
    with zipfile.ZipFile(arguments.file) as package:
        inside = set(package.namelist())
        report.check(package.testzip() is None, "The package is damaged")
        for name in names:
            if any(fnmatch.fnmatch(name, rule) for rule in excluded):
                report.check("assets/" + name not in inside, f"{name} should not be in the package")
            elif name.startswith("content/") and name.endswith(".json"):
                if report.check("assets/" + name in inside, f"{name} is missing from the package"):
                    report.check(package.read("assets/" + name) == (root / name).read_bytes(), f"{name} differs from its source")
            elif name.endswith(".import"):
                path = import_settings(root / name).get("path", "").strip('"').removeprefix("res://")
                report.check("assets/" + name in inside and "assets/" + path in inside, f"{name[:-7]} did not reach the package")
        for name in inside:
            report.check(not re.match(r"assets/(docs|tests|tools|test-results|\.tools)/", name) and not name.lower().endswith(SECRETS), f"The package carries {name}")
        report.note(f"{arguments.file.stat().st_size / 1e6:.1f} MB, {len(inside)} files")
    return report.finish("apk")


def package(arguments):
    """Look at art waiting in another checkout, such as the art worktree,
    without copying or changing anything there. Follow with
    tools/keeper_candidate_check.gd for the catalogue itself."""
    report = Report()
    folder = arguments.folder.resolve()
    changed = [line for line in git("status", "--porcelain", "--untracked-files=all", "--", "assets", "content", root=folder).splitlines() if line]
    for line in changed:
        report.check(False, f"{line[3:]} is not committed there, so it would not arrive")
    names = tracked(folder)
    excluded, _ = export_rules(folder)
    check_references(report, folder, names, excluded)
    check_imports(report, folder, names)
    here = set(tracked())
    new = [name for name in names if name.startswith("assets/") and not name.endswith(".import") and name not in here]
    heavy = [name for name in new if (folder / name).stat().st_size > 3_000_000]
    report.note(f"{git('rev-parse', '--short', 'HEAD', root=folder).strip()}: {len(new)} files this checkout does not have, {sum((folder / name).stat().st_size for name in new) / 1e6:.1f} MB")
    for name in heavy:
        report.note(f"{name} is {(folder / name).stat().st_size / 1e6:.1f} MB on disk")
    return report.finish("package")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    actions = parser.add_subparsers(dest="action", required=True)
    one = actions.add_parser("source")
    one.add_argument("--variant", default="")
    one.add_argument("--code", type=int, default=0)
    one.add_argument("--accept-unverified", action="store_true")
    two = actions.add_parser("stage")
    two.add_argument("folder", type=pathlib.Path)
    three = actions.add_parser("apk")
    three.add_argument("file", type=pathlib.Path)
    three.add_argument("--stage", type=pathlib.Path)
    four = actions.add_parser("package")
    four.add_argument("folder", type=pathlib.Path)
    actions.add_parser("stamp")
    actions.add_parser("stamped")
    arguments = parser.parse_args()
    if arguments.action == "stamp":
        STAMP.write_text(json.dumps({"fingerprint": fingerprint(), "head": git("rev-parse", "HEAD").strip()}) + "\n", encoding="utf-8")
        print("The suite's pass is recorded for this game.")
        return 0
    if arguments.action == "stamped":
        print("yes" if stamped() else "no")
        return 0 if stamped() else 1
    return {"source": source, "stage": stage, "apk": apk, "package": package}[arguments.action](arguments)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    raise SystemExit(main())
