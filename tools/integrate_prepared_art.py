"""Copy the prepared art named in docs/art_integration/selection.json into the game.

Each file is read from the pinned art commit (never from a working tree, and
never by merging the art branch), checked against that branch's own manifest,
traced to its approved source in the central artwork repository's inventory,
and written to its runtime path with the import settings the art branch
validated (lossless, straight alpha, no alpha-border processing), except where
selection.json's "imports" gives the game's own rule. A file listed under
"derived" is then moved within its frame by tools/authoring/shift_picture.gd,
every pixel kept. A record of every file goes to docs/art_integration/provenance.json.

    python tools/integrate_prepared_art.py            copy, check, record
    python tools/integrate_prepared_art.py --check    check the game's copies only

The central inventory is read from a clone of the art repository in
.tools/moonburrow-art (git clone --filter=blob:none). Nothing here creates art.
"""
from __future__ import annotations

import csv
import hashlib
import io
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SELECTION = ROOT / "docs/art_integration/selection.json"
PROVENANCE = ROOT / "docs/art_integration/provenance.json"
CENTRAL = ROOT / ".tools/moonburrow-art"
GODOT = ROOT / ".tools/godot/Godot_v4.5.2-stable_win64_console.exe"


def git(*args: str, cwd: Path = ROOT) -> bytes:
    return subprocess.run(["git", *args], cwd=cwd, check=True, capture_output=True).stdout


def sha(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def import_settings(text: str, destination: str, rules: dict[str, dict[str, str]]) -> str:
    """The art branch's validated [params], for a file at its new path, with the
    game's own rule where selection.json gives one. Godot fills in the rest
    (uid, imported path) the first time it imports it."""
    params = text[text.index("[params]"):]
    for prefix, settings in rules.items():
        if destination.startswith(prefix):
            for key, value in settings.items():
                params = re.sub(r"(?m)^%s=.*$" % re.escape(key), f"{key}={value}", params)
    return '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://%s"\n\n%s' % (destination, params)


def central_inventory(commit: str) -> dict[str, str]:
    if not (CENTRAL / ".git").exists():
        sys.exit("Clone the art repository first: git clone --filter=blob:none --no-checkout https://github.com/Eren-Enou/moonburrow-art.git .tools/moonburrow-art")
    rows = csv.DictReader(io.StringIO(git("show", commit + ":ART_INVENTORY.csv", cwd=CENTRAL).decode("utf-8")))
    found: dict[str, str] = {}
    for row in rows:
        found.setdefault(row["sha256"], row["file"])
    return found


def main() -> int:
    only_check = "--check" in sys.argv
    selection = json.loads(SELECTION.read_text(encoding="utf-8"))
    commit = git("rev-parse", selection["art_commit"]).decode().strip()
    rules, derived = selection.get("imports", {}), selection.get("derived", {})
    # A manifest is a path at the main art commit, or [commit, path].
    manifests = {key: json.loads(git("show", (f"{commit}:{where}" if isinstance(where, str) else f"{where[0]}:{where[1]}"))) for key, where in selection["manifests"].items()}
    inventory = central_inventory(selection["central_commit"])
    # What the art branch says each prepared file is.
    expected: dict[str, str] = {entry["path"]: entry["sha256"] for entry in manifests["hex_velvet"]["files"]}
    for entry in manifests["button_table"]["assets"]:
        expected["assets/tales/button_table/" + entry["file"]] = entry["sha256"]
    sources: dict[str, dict] = {}
    for record in manifests["hex_velvet_records"]["records"]:
        sources[record["asset_id"]] = {"source": record["source"], "sha256": record["source_sha256"]}
    phase_sources: dict[str, dict] = {}
    for entry in manifests.get("phase_ii", {}).get("files", []):
        expected[entry["file"]] = entry["sha256"]
        if entry.get("source_record"): phase_sources[entry["source_record"]["asset_id"]] = {"source": entry["source_record"]["source_path"], "sha256": entry["source_record"]["source_sha256"]}
    button_sources = [entry for entry in manifests["button_sources"] if isinstance(entry, dict)] if isinstance(manifests["button_sources"], list) else next(value for value in manifests["button_sources"].values() if isinstance(value, list))
    records, problems = [], []
    recorded = {entry["runtime"]: entry["sha256"] for entry in json.loads(PROVENANCE.read_text(encoding="utf-8"))["files"]} if PROVENANCE.exists() else {}
    for group in selection["groups"]:
        at = git("rev-parse", group["art_commit"]).decode().strip() if "art_commit" in group else commit
        for asset_id, source_path, destination in group["files"]:
            data = git("show", f"{at}:{source_path}")
            digest = sha(data)
            if expected.get(source_path) != digest:
                problems.append(f"{source_path}: {digest} is not what the art branch's manifest records ({expected.get(source_path)})")
            # The approved painting it was prepared from.
            if group["group"] == "button_table":
                stem = Path(source_path).stem
                origin = next((entry for entry in button_sources if Path(entry.get("path", entry.get("file", ""))).name.startswith(stem.replace("table_base", "table_base-revised"))), {})
                approved = {"source": "art-source/button_table/" + origin.get("path", origin.get("file", "")), "sha256": origin.get("sha256", "")}
            elif group["group"] == "phase_ii":
                approved = phase_sources.get(asset_id, {})
            else:
                approved = sources.get(asset_id.split(" ")[0], {})
            central = inventory.get(approved.get("sha256", ""), "")
            if not central:
                problems.append(f"{asset_id}: its source is not in the central artwork repository's inventory")
            target = ROOT / destination
            settings = import_settings(git("show", f"{at}:{source_path}.import").decode("utf-8"), destination, rules)
            change = derived.get(destination)
            if not only_check:
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(data)
                # Unchanged settings keep the file Godot completed (its uid).
                kept = ROOT / (destination + ".import")
                params = lambda text: text.replace("\r\n", "\n").partition("[params]")[2].strip()
                if not kept.exists():
                    kept.write_text(settings, encoding="utf-8", newline="\n")
                elif params(kept.read_text(encoding="utf-8")) != params(settings):
                    # Changed settings keep Godot's header too (uid, imported path).
                    header = kept.read_text(encoding="utf-8").replace("\r\n", "\n").partition("[params]")[0]
                    kept.write_text(header + "[params]\n\n" + params(settings) + "\n", encoding="utf-8", newline="\n")
                if change:
                    subprocess.run([str(GODOT), "--headless", "--path", str(ROOT), "--script", "tools/authoring/shift_picture.gd", "--", "res://" + destination, *map(str, change["shift"])], check=True, capture_output=True)
            final = sha(target.read_bytes()) if target.exists() else ""
            if only_check and (not target.exists() or (not change and final != digest)):
                problems.append(f"{destination}: missing or different from {source_path} at {at[:7]}")
            if change and only_check and final != recorded.get("res://" + destination):
                problems.append(f"{destination}: not the shifted copy provenance.json records")
            records.append({
                "runtime": "res://" + destination,
                "asset_id": asset_id,
                "sha256": final,
                **({"prepared_sha256": digest, "derived": change} if change else {}),
                "derivative": {"branch": group.get("art_branch", selection["art_branch"]), "commit": at, "path": source_path},
                "approved_source": {"central_repository": selection["central_repository"], "central_commit": selection["central_commit"], "path": central, "sha256": approved.get("sha256", ""), "art_branch_path": approved.get("source", "")},
                "manifest": (lambda where: where if isinstance(where, str) else where[1])(selection["manifests"][group["manifest"]]),
                "import": {key: value for key, value in re.findall(r"^(mipmaps/generate|process/fix_alpha_border|process/premult_alpha|compress/mode|process/size_limit)=(.*)$", settings, re.M)},
                "status": "integrated for development, provisional; not final release approval",
            })
    if problems:
        print("\n".join(problems))
        return 1
    if not only_check:
        PROVENANCE.write_text(json.dumps({"about": "Written by tools/integrate_prepared_art.py from selection.json. One record per runtime file.", "art_commit": commit, "art_commits": sorted({record["derivative"]["commit"] for record in records}), "files": records}, indent=2) + "\n", encoding="utf-8", newline="\n")
    print(("Checked" if only_check else "Integrated") + f" {len(records)} files from {commit[:7]}; every one traced to the central inventory.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
