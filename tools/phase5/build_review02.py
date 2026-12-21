"""Build a small, offline Phase V art decision gallery and portable review ZIP."""
from pathlib import Path
from html import escape
from html.parser import HTMLParser
from io import BytesIO
import hashlib, json, re, shutil, sys, tempfile, zipfile
import xml.etree.ElementTree as ET
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image
PHASE=ROOT/'docs/art-review/phase-v-2026-12-21'
GALLERY=ROOT/'.tools/phase5-review02-staging'
ZIP=Path(r'C:\Users\Aaron\CoderViber2\Moonburrow-Studio\zips\Moonburrow-Creative-Review-02.zip')
SOURCE_ZIP=ZIP.with_name('Moonburrow-Creative-Review-01.zip')
SOURCE_SHA='63fd0ac09de518b2ec3cab683856de384663379af4e7da9b24d5b4b2ca785a84'
ART=ROOT/'docs/art-review'

ITEMS=[
 ('Wisp — approved E', 'Approved treatment; Claude integration pending. All three registered positions remain available.',
  [('Left','wisp/E-left-native.png'),('Centre','wisp/E-centre-native.png'),('Right','wisp/E-right-native.png'),('Mobile centre','wisp/E-centre-640.png')]),
 ('Cinder — both approved', 'Hearth expresses warmth; shade expresses quiet comfort. Same approved quilt and contact shadow. Sleeping Loaf remains separate.',
  [('Hearth','cinder/hearth-native.png'),('Shade','cinder/shade-native.png'),('Hearth mobile','cinder/hearth-640.png'),('Shade mobile','cinder/shade-640.png')]),
 ('Selene — surface and paired review', 'Right Keeper snapshot direction approved. Recommend restrained painted-surface treatment for review. Paired Selene-left route needs separate Eren approval. Keeper in this proof is synthetic.',
  [('Neutral portrait','selene/right-neutral-native.png'),('Surface treatment','selene/right-surface-native.png'),('Paired exploratory','selene/paired-surface-native.png'),('Neutral mobile','selene/right-neutral-480.png'),('Surface mobile','selene/right-surface-480.png'),('Paired mobile','selene/paired-surface-480.png'),('Neutral edge','selene/right-neutral-edge-2x.png'),('Surface edge','selene/right-surface-edge-2x.png')]),
 ('Nyx — Cup treatment review', 'Nine-node Cup trail is exploratory on the current NYX-02 prototype sky. Final Starfall is a separate canvas. Review mark-making and intended sky before Ears/Lamp.',
  [('Current rigid prototype','_reference/nyx-connected.png'),('Unselected','nyx/cup-unselected-native.png'),('Awakening','nyx/cup-awakening-native.png'),('Complete','nyx/cup-complete-native.png'),('Unselected mobile','nyx/cup-unselected-480.png'),('Awakening mobile','nyx/cup-awakening-480.png'),('Complete mobile','nyx/cup-complete-480.png'),('Transparent trail layer','nyx/cup-trail-layer.png')]),
 ('Keeper Atelier — complete catalogue pending', 'Six Astra paintings remain pending. The existing blush correction is a candidate for the consolidated review, not an isolated runtime promotion.',
  [('Blush before','_reference/blush-before.png'),('Localized blush correction','_reference/blush-corrected.png')]),
]
REFERENCES={
 '_reference/nyx-connected.png':ART/'nyx-presentation-study/connected-native.png',
 '_reference/blush-before.png':ART/'production-phase-iii/keeper/blush-before.png',
 '_reference/blush-corrected.png':ART/'production-phase-iii/keeper/blush-corrected-existing.png',
}
DOCS=[('Decision index and recommendations',PHASE/'CREATIVE_DECISIONS.md','decisions.md'),
      ('Selene report',PHASE/'selene/REPORT.md','selene-report.md'),
      ('Nyx report',PHASE/'nyx/REPORT.md','nyx-report.md')]

def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()

def source_members(archive):
    selected={}
    for member in archive.namelist():
        if member.startswith('department/keeper/briefs/') and member.endswith('.md'):
            selected[member]='production/keeper/briefs/'+Path(member).name
        elif member.startswith('department/keeper/references/'):
            selected[member]='production/keeper/references/'+member.split('department/keeper/references/',1)[1]
        elif member in ('department/keeper/current-editor.png','department/keeper/provisional-painted-editor.png',
                        'department/keeper/face-board.png','department/keeper/hair-board.png',
                        'department/keeper/skin-makeup-board.png'):
            selected[member]='production/keeper/boards/'+Path(member).name
        elif member=='department/velvet/IVORY_FOLD_MAP_BRIEF.md':
            selected[member]='production/velvet/IVORY_FOLD_MAP_BRIEF.md'
        elif member.startswith('familiar/velvet/references/'):
            selected[member]='production/velvet/references/'+Path(member).name
        elif member.startswith('familiar/velvet/') and member.endswith('.png') and any(
            member.endswith('-'+suffix+'.png') for suffix in (
                'fold-ivory-before-after-sage-rose','fold-bridge-4x','roles',
                'original','bridge-inspection','decoration-inspection')):
            selected[member]='production/velvet/studies/'+Path(member).name
    assert len([m for m in selected if '/briefs/' in m])==6
    assert len([m for m in selected if m.startswith('familiar/velvet/references/')])==6
    assert len([m for m in selected if m.startswith('department/keeper/references/')])>=18
    return selected

def copy_sources():
    if sha(SOURCE_ZIP)!=SOURCE_SHA:raise RuntimeError('Review 01 source archive hash differs from verified handoff')
    records=[]
    with zipfile.ZipFile(SOURCE_ZIP) as archive:
        if archive.testzip():raise RuntimeError('Review 01 source archive CRC failure')
        selected=source_members(archive)
        for member,relative in sorted(selected.items()):
            data=archive.read(member)
            dest=GALLERY/relative;dest.parent.mkdir(parents=True,exist_ok=True);dest.write_bytes(data)
            record={'package_path':relative,'source_archive_path':member,
                    'sha256':hashlib.sha256(data).hexdigest(),'bytes':len(data)}
            if relative.lower().endswith('.png'):
                with Image.open(BytesIO(data)) as image:record['dimensions']=list(image.size)
            records.append(record)
    manifest={'source_archive':SOURCE_ZIP.name,'source_archive_sha256':SOURCE_SHA,
              'status':'reference copies; approved originals preserved', 'files':records}
    (GALLERY/'production/reference-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8')
    return manifest

def build():
    assert GALLERY.resolve().is_relative_to(ROOT.resolve()) and GALLERY.name=='phase5-review02-staging'
    if GALLERY.exists():shutil.rmtree(GALLERY)
    GALLERY.mkdir(parents=True,exist_ok=True)
    source_manifest=copy_sources()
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
    production_images=[
        ('Velvet moth approved source','production/velvet/references/VELVET-06A-approved.png'),
        ('Moth fabric coverage','production/velvet/references/A-fabric-coverage.png'),
        ('Moth fold comparison','production/velvet/studies/moth-fold-ivory-before-after-sage-rose.png'),
        ('Velvet rose approved source','production/velvet/references/VELVET-06B-approved.png'),
        ('Rose fabric coverage','production/velvet/references/B-fabric-coverage.png'),
        ('Rose fold comparison','production/velvet/studies/rose-fold-ivory-before-after-sage-rose.png'),
        ('Velvet crescent approved source','production/velvet/references/VELVET-06C-approved.png'),
        ('Crescent fabric coverage','production/velvet/references/C-fabric-coverage.png'),
        ('Crescent fold comparison','production/velvet/studies/crescent-fold-ivory-before-after-sage-rose.png'),
        ('Keeper head registration','production/keeper/references/heads.png'),
        ('Keeper placement','production/keeper/references/placement.png'),
        ('Outfit paint registration','production/keeper/references/paint_clothing.png'),
        ('Elf ear paint registration','production/keeper/references/paint_ears.png'),
        ('Fangs paint registration','production/keeper/references/paint_mouth.png'),
        ('Keeper face direction','production/keeper/boards/face-board.png'),
        ('Keeper hair direction','production/keeper/boards/hair-board.png'),
        ('Keeper skin and makeup','production/keeper/boards/skin-makeup-board.png')]
    figures=''.join(f'<figure><a href="{escape(path)}"><img src="{escape(path)}" alt="{escape(label)}" loading="lazy"></a><figcaption>{escape(label)}</figcaption></figure>' for label,path in production_images)
    briefs=''.join(f'<li><a href="production/keeper/briefs/{name}.md">{name}</a></li>' for name in ('celestial_drape','mosswild_collar','ears_elf','mouth_fangs','back_prism','back_moss'))
    source_links=''.join(f'<li><a href="{escape(row["package_path"])}">{escape(Path(row["package_path"]).name)}</a></li>' for row in source_manifest['files'] if row['package_path'].endswith('.svg'))
    extra='<section><h2>Astra production sources</h2><p>These are byte-exact copies from the verified Review 01 package. Use the individual briefs and exact registration references; no source has been repainted. The fold/value maps and six Keeper paintings are still pending.</p><p><a href="production/velvet/IVORY_FOLD_MAP_BRIEF.md">Velvet 640 × 320 painted-map brief</a> · <a href="production/reference-manifest.json">Reference hashes and dimensions</a></p><div class="grid">'+figures+'</div><h3>Six Keeper briefs</h3><ul>'+briefs+'</ul><h3>Current pilot SVG references</h3><ul>'+source_links+'</ul></section>'
    zip_html=html.replace('</html>',extra+'</html>')
    (GALLERY/'index.html').write_text(zip_html,encoding='utf-8')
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
    pending_zip=ZIP.with_name(ZIP.name+'.tmp')
    with zipfile.ZipFile(pending_zip,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as archive:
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
        with zipfile.ZipFile(pending_zip) as archive:
            if archive.testzip():raise RuntimeError('Review 02 archive CRC failure')
            archive.extractall(temp)
        links=Links();links.feed((Path(temp)/'index.html').read_text(encoding='utf-8'))
        missing=[link for link in links.links if not (Path(temp)/link).is_file()]
        if missing:raise RuntimeError('Broken offline links: '+str(missing))
        for record in source_manifest['files']:
            if sha(Path(temp)/record['package_path'])!=record['sha256']:
                raise RuntimeError('Reference hash mismatch after extraction: '+record['package_path'])
        for markdown in Path(temp).rglob('*.md'):
            content=markdown.read_text(encoding='utf-8')
            for link in re.findall(r'\]\(([^)]+)\)',content):
                target=link.split('#',1)[0]
                if target and not (markdown.parent/target).exists():
                    raise RuntimeError('Broken Markdown link: '+str(markdown)+' -> '+link)
        decisions=(Path(temp)/'notes/decisions.md').read_text(encoding='utf-8')
        for reference in re.findall(r'`(production/[^`]+)`',decisions):
            if not (Path(temp)/reference).exists():
                raise RuntimeError('Broken production reference: '+reference)
        for svg in Path(temp).rglob('*.svg'):
            document=ET.parse(svg)
            for element in document.iter():
                for key,value in element.attrib.items():
                    if key.endswith('href') and not value.startswith('#'):
                        raise RuntimeError('External SVG reference: '+str(svg)+' -> '+value)
        for png in Path(temp).rglob('*.png'):
            with Image.open(png) as image:image.verify()
        print(f'validated {len(repo_links.links)} repository links and {len(links.links)} ZIP links after independent extraction')
        print(f'validated {len(source_manifest["files"])} reference hashes, Markdown/decision references, SVG links and PNG integrity')
    pending_zip.replace(ZIP)
    print(f'{ZIP}\nbytes={ZIP.stat().st_size}\nsha256={sha(ZIP)}')
if __name__=='__main__':build()
