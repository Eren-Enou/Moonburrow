"""Render in a new isolated Godot project under .tools. Requires a desktop GPU."""
from pathlib import Path
import argparse
import json
import shutil
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
PACKAGE = HERE.parent
REVIEW = PACKAGE.parent
ROOT = REVIEW.parents[2]


def run(engine, project, *options):
    proc = subprocess.run([str(engine),"--path",str(project),*options],
                          text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,
                          timeout=240)
    print(proc.stdout, flush=True)
    if proc.returncode or "SCRIPT ERROR:" in proc.stdout or "ERROR:" in proc.stdout:
        raise RuntimeError("Godot did not complete verification")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("engine",type=Path)
    args = parser.parse_args()
    scratch = ROOT/".tools/ending-art-verification"
    scratch.mkdir(parents=True,exist_ok=True)
    project = Path(tempfile.mkdtemp(prefix="check-",dir=scratch))
    print("Fixture:",project,flush=True)
    (project/"project.godot").write_text('config_version=5\n[application]\nconfig/name="Ending Art Verification"\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n',encoding="utf-8")
    (project/"reference").mkdir()
    (project/"captures").mkdir()
    (project/"captures/.gdignore").touch()
    shutil.copyfile(HERE/"render.gd", project/"render.gd")
    shutil.copytree(PACKAGE/"payload/assets", project/"assets")
    entries = json.loads((PACKAGE/"manifest.json").read_text())["textures"]
    for key, record in entries.items():
        shutil.copyfile(REVIEW/"candidates"/(record["selection"]+".png"),project/"reference"/(key+".png"))
    run(args.engine,project,"--headless","--import")
    # Standard 2D, lossless, no mips, no border adjustment, no 3D auto conversion.
    # Fresh UIDs are generated on the very first run and then travel with the payload.
    for path in (project/"assets").rglob("*.webp.import"):
        source = path.read_text().replace("process/fix_alpha_border=true","process/fix_alpha_border=false").replace("detect_3d/compress_to=1","detect_3d/compress_to=0")
        path.write_text(source,encoding="utf-8")
    run(args.engine,project,"--headless","--import")
    run(args.engine,project,"--rendering-method","gl_compatibility","--resolution","64x64",
        "--position","-9900,-9900","--audio-driver","Dummy","--script","render.gd")
    for key, record in entries.items():
        relative = record["file"]+".import"
        shutil.copyfile(project/relative,PACKAGE/"payload"/relative)
    subprocess.run([__import__("sys").executable,"-B",str(HERE/"compare.py"),str(project/"captures")],check=True)


if __name__ == "__main__":
    main()
