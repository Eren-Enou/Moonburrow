"""Self-contained Selene portrait intake and Nyx Starfall A/B/C review export."""
from pathlib import Path
from html import escape
from html.parser import HTMLParser
import hashlib,json,re,shutil,sys,tempfile,zipfile
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'.tools/button-python'))
from PIL import Image
PHASE=ROOT/'docs/art-review/phase-v-2026-12-21'
STAGE=ROOT/'.tools/selene-nyx-review03-staging'
ZIP=Path(r'C:\Users\Aaron\CoderViber2\Moonburrow-Studio\zips\Moonburrow-Creative-Review-03.zip')

FILES={
 'selene/ASTRA_BRIEF.md':PHASE/'selene-portrait-intake/ASTRA_BRIEF.md',
 'selene/registration.json':PHASE/'selene-portrait-intake/manifest.json',
 'selene/left-safe-16px.png':PHASE/'selene-portrait-intake/left-safe-16px.png',
 'selene/left-registration-guide-native.png':PHASE/'selene-portrait-intake/left-registration-guide-native.png',
 'selene/left-registration-guide-480.png':PHASE/'selene-portrait-intake/left-registration-guide-480.png',
 'selene/SELENE-04_v1.png':ROOT/'.tools/central-art-repository/approved/selene/SELENE-04_v1.png',
 'selene/SELENE-03_fp2.png':ROOT/'.tools/central-art-repository/approved/selene/SELENE-03_fp2.png',
 'selene/SELENE-00-H4.png':ROOT/'assets/art-prepared/familiar-phase-ii-v1/SELENE-00-H4.png',
 'selene/SELENE-05_v2.png':ROOT/'.tools/central-art-repository/approved/selene/SELENE-05_v2.png',
 'selene/arch-445.png':ROOT/'docs/art-review/selene-gallery-review/components/arch-445.png',
 'selene/right-surface-native.png':PHASE/'selene/right-surface-native.png',
 'selene/right-surface-480.png':PHASE/'selene/right-surface-480.png',
 'selene/paired-surface-native.png':PHASE/'selene/paired-surface-native.png',
 'selene/paired-surface-480.png':PHASE/'selene/paired-surface-480.png',
 'nyx/REPORT.md':PHASE/'nyx-starfall-visibility/REPORT.md',
 'nyx/manifest.json':PHASE/'nyx-starfall-visibility/manifest.json',
 'nyx/Starfall-approved.png':ROOT/'docs/art-review/production-2026-12-19/nyx/starfall-current-reference.png',
 'nyx/NYX-02-supporting.png':ROOT/'.tools/central-art-repository/approved/nyx/NYX-02_v1.png',
 'nyx/NYX-02-earlier-Cup-study.png':PHASE/'nyx/cup-complete-native.png',
 'nyx/A-B-C-states-comparison-363.png':PHASE/'nyx-starfall-visibility/A-B-C-states-comparison-363.png',
}
for treatment in ('A-baseline','B-moderate','C-diffused'):
    for state in ('unselected','awakening','complete'):
        for size in ('native','363'):
            name=f'{treatment}-{state}-{size}.png'
            FILES['nyx/'+name]=PHASE/'nyx-starfall-visibility'/name
    for role in ('trails','stars-lit'):
        name=f'{treatment}-{role}.png'
        FILES['nyx/'+name]=PHASE/'nyx-starfall-visibility'/name

def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()

class Links(HTMLParser):
    def __init__(self):super().__init__();self.links=[]
    def handle_starttag(self,tag,attrs):
        for key,value in attrs:
            if key in ('href','src') and value:self.links.append(value)

def figure(label,preview,original=None):
    original=original or preview
    return f'<figure><a href="{escape(original)}"><img src="{escape(preview)}" alt="{escape(label)}" loading="lazy"></a><figcaption>{escape(label)}</figcaption></figure>'

def build():
    assert STAGE.resolve().is_relative_to(ROOT.resolve()) and STAGE.name=='selene-nyx-review03-staging'
    if STAGE.exists():shutil.rmtree(STAGE)
    STAGE.mkdir(parents=True)
    records=[]
    for relative,source in sorted(FILES.items()):
        if not source.is_file():raise FileNotFoundError(source)
        target=STAGE/relative;target.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(source,target)
        row={'path':relative,'source':source.relative_to(ROOT).as_posix(),'sha256':sha(target),'bytes':target.stat().st_size}
        if target.suffix.lower()=='.png':
            with Image.open(target) as image:row['dimensions']=list(image.size)
        records.append(row)
    manifest={'status':'creative review only; no portrait generated, runtime resources or final outcomes approved',
              'files':records,'selene_canvas':[1586,992],'nyx_starfall_canvas':[1190,1322],
              'validation':'all copied source hashes and internal links checked after independent extraction'}
    (STAGE/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8')
    cards=[]
    cards.append('<section><h2>Selene — approved right snapshot, new left portrait request</h2><p>The right-hand surface treatment is approved. Keep the empty route and immutable Keeper snapshot. The paired proof is exploratory because Selene FP2 is full-body; Astra should paint the separately briefed head-and-shoulders portrait. No portrait replacement is in this package.</p><div class="grid">'+
        figure('Approved right-hand treatment','selene/right-surface-480.png','selene/right-surface-native.png')+
        figure('Exploratory paired proof','selene/paired-surface-480.png','selene/paired-surface-native.png')+
        figure('Left registration and safe region','selene/left-registration-guide-480.png','selene/left-registration-guide-native.png')+
        '</div><p><a href="selene/ASTRA_BRIEF.md">Dedicated Astra portrait brief</a> · <a href="selene/registration.json">Registration manifest</a> · <a href="selene/left-safe-16px.png">Exact 16 px safe mask</a> · <a href="selene/arch-445.png">Original left arch mask</a></p><p>Approved references: <a href="selene/SELENE-04_v1.png">gallery</a>, <a href="selene/SELENE-00-H4.png">H4 everyday</a>, <a href="selene/SELENE-03_fp2.png">FP2 detail</a>, <a href="selene/SELENE-05_v2.png">crescent material</a>.</p></section>')
    nyx='<section><h2>Nyx — Starfall visibility comparison</h2><p>Eren approved palette, irregular trails and progressive awakening. A is the current technical baseline; B is moderately brighter; C has brighter stars and a restrained diffused halo. Technical art recommends B for the next artistic review. These nine visual points are too close for nine independent phone targets; Claude owns the interaction mapping. No final constellation identity is assigned.</p><p><a href="nyx/REPORT.md">Assessment and touch warning</a> · <a href="nyx/manifest.json">1190 × 1322 coordinates and hashes</a> · <a href="nyx/A-B-C-states-comparison-363.png">All states at phone width</a></p>'
    for treatment in ('A-baseline','B-moderate','C-diffused'):
        nyx+=f'<h3>{escape(treatment)}</h3><div class="grid">'
        for state in ('unselected','awakening','complete'):
            nyx+=figure(f'{treatment} / {state}',f'nyx/{treatment}-{state}-363.png',f'nyx/{treatment}-{state}-native.png')
        nyx+='</div>'
    nyx+='<p><a href="nyx/Starfall-approved.png">Approved Starfall base</a> · <a href="nyx/NYX-02-supporting.png">Separate NYX-02 supporting illustration</a> · <a href="nyx/NYX-02-earlier-Cup-study.png">Earlier NYX-02 Cup study</a>. Transparent trail and star layers for each treatment are listed in the registration manifest.</p></section>'
    cards.append(nyx)
    html='<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Moonburrow Selene and Nyx Review 03</title><style>body{font:16px/1.5 Georgia,serif;background:#211b2b;color:#f5e9d7;margin:auto;max-width:1180px;padding:24px}a{color:#f0ce91}section{border-top:1px solid #806d76;margin-top:32px}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(230px,1fr));gap:14px}figure{margin:0;background:#30283a;padding:10px}img{display:block;width:100%;height:auto}figcaption{padding:6px 0}</style><h1>Moonburrow — Selene and Nyx</h1><p>Creative Review 03. Click any image for its original resolution. Review art is separate from runtime assets; mobile proofs do not establish Android acceptance.</p>'+''.join(cards)+'</html>'
    (STAGE/'index.html').write_text(html,encoding='utf-8')
    ZIP.parent.mkdir(parents=True,exist_ok=True)
    pending=ZIP.with_name(ZIP.name+'.tmp')
    with zipfile.ZipFile(pending,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as archive:
        for file in sorted(STAGE.rglob('*')):
            if file.is_file():
                entry=zipfile.ZipInfo(file.relative_to(STAGE).as_posix(),date_time=(2026,12,21,0,0,0))
                entry.compress_type=zipfile.ZIP_DEFLATED
                archive.writestr(entry,file.read_bytes(),compress_type=zipfile.ZIP_DEFLATED,compresslevel=6)
    with tempfile.TemporaryDirectory(prefix='moonburrow-review03-') as temp:
        with zipfile.ZipFile(pending) as archive:
            if archive.testzip():raise RuntimeError('ZIP CRC failure')
            archive.extractall(temp)
        extract=Path(temp);links=Links();links.feed((extract/'index.html').read_text(encoding='utf-8'))
        missing=[link for link in links.links if not (extract/link).is_file()]
        if missing:raise RuntimeError('Broken internal links: '+str(missing))
        for row in records:
            if sha(extract/row['path'])!=row['sha256']:raise RuntimeError('Hash mismatch: '+row['path'])
        for markdown in extract.rglob('*.md'):
            content=markdown.read_text(encoding='utf-8')
            for target in re.findall(r'\]\(([^)]+)\)',content):
                target=target.split('#',1)[0]
                if target and not (markdown.parent/target).exists():
                    raise RuntimeError('Broken Markdown link: '+str(markdown)+' -> '+target)
            for filename in re.findall(r'`([^`/\\]+\.(?:png|json))`',content):
                if not (markdown.parent/filename).is_file():
                    raise RuntimeError('Missing named reference: '+str(markdown)+' -> '+filename)
        for png in extract.rglob('*.png'):
            with Image.open(png) as image:image.verify()
    pending.replace(ZIP)
    print(f'{ZIP}\nbytes={ZIP.stat().st_size}\nsha256={sha(ZIP)}\nfiles={len(records)} links={len(links.links)}')
if __name__=='__main__':build()
