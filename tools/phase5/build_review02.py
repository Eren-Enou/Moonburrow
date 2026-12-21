"""Build a small, offline Phase V art decision gallery and portable review ZIP."""
from pathlib import Path
from html import escape
from html.parser import HTMLParser
import hashlib, shutil, tempfile, zipfile
ROOT=Path(__file__).resolve().parents[2]
PHASE=ROOT/'docs/art-review/phase-v-2026-12-21'
GALLERY=ROOT/'.tools/phase5-review02-staging'
ZIP=Path(r'C:\Users\Aaron\CoderViber2\Moonburrow-Studio\zips\Moonburrow-Creative-Review-02.zip')
ART=ROOT/'docs/art-review'

ITEMS=[
 ('Wisp — approved E', 'Approved treatment; Claude integration pending. All three registered positions remain available.',
  [('Left','wisp/E-left-native.png'),('Centre','wisp/E-centre-native.png'),('Right','wisp/E-right-native.png'),('Mobile centre','wisp/E-centre-640.png')]),
 ('Cinder — both approved', 'Hearth expresses warmth; shade expresses quiet comfort. Same approved quilt and contact shadow. Sleeping Loaf remains separate.',
  [('Hearth','cinder/hearth-native.png'),('Shade','cinder/shade-native.png'),('Hearth mobile','cinder/hearth-640.png'),('Shade mobile','cinder/shade-640.png')]),
 ('Selene — surface and paired review', 'Right Keeper snapshot direction approved. Recommend restrained painted-surface treatment for review. Paired Selene-left route needs separate Eren approval. Keeper in this proof is synthetic.',
  [('Neutral portrait','selene/right-neutral-native.png'),('Surface treatment','selene/right-surface-native.png'),('Paired exploratory','selene/paired-surface-native.png'),('Surface mobile','selene/right-surface-480.png'),('Paired mobile','selene/paired-surface-480.png'),('Neutral edge','selene/right-neutral-edge-2x.png'),('Surface edge','selene/right-surface-edge-2x.png')]),
 ('Nyx — Cup treatment review', 'Nine-node Cup trail is exploratory on the current NYX-02 prototype sky. Final Starfall is a separate canvas. Review mark-making and intended sky before Ears/Lamp.',
  [('Current rigid prototype','_reference/nyx-connected.png'),('Unselected','nyx/cup-unselected-native.png'),('Awakening','nyx/cup-awakening-native.png'),('Complete','nyx/cup-complete-native.png'),('Complete mobile','nyx/cup-complete-480.png')]),
 ('Keeper Atelier — complete catalogue pending', 'Six Astra paintings remain pending. The existing blush correction is a candidate for the consolidated review, not an isolated runtime promotion.',
  [('Blush before','_reference/blush-before.png'),('Localized blush correction','_reference/blush-corrected.png')]),
]
REFERENCES={
 '_reference/nyx-connected.png':ART/'nyx-presentation-study/connected-native.png',
 '_reference/blush-before.png':ART/'production-phase-iii/keeper/blush-before.png',
 '_reference/blush-corrected.png':ART/'production-phase-iii/keeper/blush-corrected-existing.png',
}
DOCS=[('Velvet map requirements',PHASE/'VELVET_INTAKE.md','velvet-intake.md'),
      ('Keeper intake',PHASE/'ATELIER_INTAKE.md','atelier-intake.md'),
      ('Selene report',PHASE/'selene/REPORT.md','selene-report.md'),
      ('Nyx report',PHASE/'nyx/REPORT.md','nyx-report.md'),
      ('Claude handoff',PHASE/'CLAUDE_HANDOFF.md','claude-handoff.md')]

def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()

def build():
    GALLERY.mkdir(parents=True,exist_ok=True)
    used=set()
    for _,_,images in ITEMS:
        for _,relative in images:
            if relative in used:continue
            source=REFERENCES.get(relative,PHASE/relative)
            if not source.is_file():raise FileNotFoundError(source)
            dest=GALLERY/relative;dest.parent.mkdir(parents=True,exist_ok=True)
            shutil.copyfile(source,dest);used.add(relative)
    for _,source,name in DOCS:
        dest=GALLERY/'notes'/name
        dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(source,dest)
    cards=[]
    for title,description,images in ITEMS:
        figures=''.join(f'<figure><a href="{escape(path)}"><img src="{escape(path)}" alt="{escape(label)}" loading="lazy"></a><figcaption>{escape(label)}</figcaption></figure>' for label,path in images)
        cards.append(f'<section><h2>{escape(title)}</h2><p>{escape(description)}</p><div class="grid">{figures}</div></section>')
    notes=''.join(f'<li><a href="notes/{escape(name)}">{escape(label)}</a></li>' for label,source,name in DOCS)
    html='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Moonburrow Creative Review 02</title><style>body{font:16px/1.5 Georgia,serif;background:#211b2b;color:#f5e9d7;margin:auto;max-width:1200px;padding:24px}a{color:#f0ce91}section{border-top:1px solid #806d76;margin-top:32px}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:14px}figure{margin:0;background:#30283a;padding:10px}img{display:block;width:100%;height:auto}figcaption{padding:6px 0}</style><h1>Moonburrow Creative Review 02</h1><p>Phase V art decisions and meaningful changes. Click an image for the original-resolution file. Review proofs are distinct from production resources; mobile and Android acceptance remain separate.</p>'''+''.join(cards)+'''<section><h2>Pending source and handoff notes</h2><p>Velvet: three artist-painted 640 × 320 fold/value maps. Atelier: six painted components. Morel foundation A is retained; experimental B/C/D are rejected.</p><ul>'''+notes+'</ul></section></html>'
    (GALLERY/'index.html').write_text(html,encoding='utf-8')
    # The repository index reuses existing proof files; the portable ZIP has
    # its own copies. Avoid committing duplicate multi-megabyte paintings.
    repo_html=html
    for relative,source in REFERENCES.items():
        from os.path import relpath
        repo_relative=Path(relpath(source,PHASE)).as_posix()
        repo_html=repo_html.replace(relative,repo_relative)
    for _,source,name in DOCS:
        repo_html=repo_html.replace('notes/'+name,source.relative_to(PHASE).as_posix())
    (PHASE/'index.html').write_text(repo_html,encoding='utf-8')
    # Rebuild the ZIP deterministically, then validate every relative link after independent extraction.
    ZIP.parent.mkdir(parents=True,exist_ok=True)
    with zipfile.ZipFile(ZIP,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as archive:
        for path in sorted(GALLERY.rglob('*')):
            if path.is_file():
                entry=zipfile.ZipInfo(path.relative_to(GALLERY).as_posix(),date_time=(2026,12,20,0,0,0))
                entry.compress_type=zipfile.ZIP_DEFLATED
                archive.writestr(entry,path.read_bytes(),compress_type=zipfile.ZIP_DEFLATED,compresslevel=6)
    class Links(HTMLParser):
        def __init__(self):super().__init__();self.links=[]
        def handle_starttag(self,tag,attrs):
            for key,value in attrs:
                if key in ('href','src') and value:self.links.append(value)
    repo_links=Links();repo_links.feed(repo_html)
    repo_missing=[link for link in repo_links.links if not (PHASE/link).is_file()]
    if repo_missing:raise RuntimeError('Broken repository links: '+str(repo_missing))
    with tempfile.TemporaryDirectory(prefix='moonburrow-review02-') as temp:
        with zipfile.ZipFile(ZIP) as archive:archive.extractall(temp)
        links=Links();links.feed((Path(temp)/'index.html').read_text(encoding='utf-8'))
        missing=[link for link in links.links if not (Path(temp)/link).is_file()]
        if missing:raise RuntimeError('Broken offline links: '+str(missing))
        print(f'validated {len(repo_links.links)} repository links and {len(links.links)} ZIP links after independent extraction')
    print(f'{ZIP}\nbytes={ZIP.stat().st_size}\nsha256={sha(ZIP)}')
if __name__=='__main__':build()
