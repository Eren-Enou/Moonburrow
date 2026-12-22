"""Check the exported archive after independent extraction."""

import hashlib
import json
import tempfile
from html.parser import HTMLParser
from pathlib import Path
from zipfile import ZipFile

ARCHIVE = Path(__file__).resolve().parents[3] / "Moonburrow-Studio/zips/Moonburrow-Creative-Review-04.zip"


class Links(HTMLParser):
    def __init__(self):
        super().__init__()
        self.refs = []

    def handle_starttag(self, tag, attrs):
        self.refs.extend(value for key, value in attrs if key in ("src", "href") and value)


with ZipFile(ARCHIVE) as archive, tempfile.TemporaryDirectory(prefix="moonburrow-review-04-") as extracted:
    assert archive.testzip() is None
    archive.extractall(extracted)
    root = Path(extracted)
    links = Links()
    links.feed((root / "index.html").read_text(encoding="utf-8"))
    missing = [ref for ref in links.refs if not (root / ref).is_file()]
    assert not missing, missing
    manifest = json.loads((root / "MANIFEST.json").read_text(encoding="utf-8"))
    for name, data in manifest.items():
        file = root / name
        assert file.stat().st_size == data["bytes"]
        assert hashlib.sha256(file.read_bytes()).hexdigest() == data["sha256"]
    print("extracted files", len(archive.namelist()), "links", len(links.refs), "missing", len(missing))
    print("archive bytes", ARCHIVE.stat().st_size)
    print("sha256", hashlib.sha256(ARCHIVE.read_bytes()).hexdigest())
