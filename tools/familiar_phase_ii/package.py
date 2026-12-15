"""Build a review gallery and explicit, non-integrating candidate allowlist."""
from common import *
import html,os,zipfile

def main():
 prepared=json.loads((REVIEW/'prepared-assets.json').read_text(encoding='utf-8'))['records']
 hexes=json.loads((REVIEW/'hex-solutions.json').read_text(encoding='utf-8'))['candidates']
 known={r['output']:r for r in prepared+hexes}
 entries=[]
 for p in sorted(OUT.glob('*.png')):
  rel=p.relative_to(ROOT).as_posix();r=known.get(rel)
  entries.append({'file':rel,'sha256':sha(p),'frame':list(Image.open(p).size),'import_sha256':sha(Path(str(p)+'.import')),'classification':'hex-artistic-candidate' if r in hexes else 'approved-source-technical-candidate' if r else 'velvet-current-contract-adaptation','source_record':r,'lineage_document':'hex-solutions.json' if r in hexes else 'prepared-assets.json' if r else 'velvet-contract.json','application_integration':'not integrated','release_approval':False})
 manifest={'format':1,'snapshots':json.loads((REVIEW/'snapshots.json').read_text(encoding='utf-8')),'files':entries,'velvet_source_lineage':{'existing_components':'assets/art-prepared/hex-velvet-v1/','masks':'art-source/cohesion-2026-12-13/derived/','central_checksum_map':'central-reconciliation.json','procedure':'tools/familiar_phase_ii/velvet.py'},'reuse_previous_manifest':'docs/art-review/cohesion-2026-12-13/integration-manifest.json','excluded':['review FP3 poses','Morel mature Dream Garden','archive/reference source material','Nyx diagnostic constellation diagrams','all proof/contact-sheet/mobile files','all Atelier catalogue fragments'],'install_policy':'Selection required. Do not bulk-copy all42 or replace existing content automatically. Hex edits, Velvet framing/anchors and all registration proposals require review. No new saved IDs.'}
 # Retain a discoverable previous manifest path rather than claiming one exists.
 previous=ROOT/manifest['reuse_previous_manifest']
 if not previous.exists():manifest['reuse_previous_manifest']='docs/ART_COHESION_STATUS.md'
 reconciliation=json.loads((REVIEW/'central-reconciliation.json').read_text(encoding='utf-8'))
 manifest['reused_source_mapping']=[r for r in reconciliation['records']if r['previously_prepared_source_id']]
 manifest['velvet_input_checksums']=[{'file':p.relative_to(ROOT).as_posix(),'sha256':sha(p)}for folder in[ROOT/'assets/art-prepared/hex-velvet-v1',ROOT/'art-source/cohesion-2026-12-13/derived']for p in sorted(folder.glob('VELVET-*'))if p.is_file()and p.suffix=='.png']
 dump(REVIEW/'integration-manifest.json',manifest)
 sheet=Image.new('RGB',(6*240,7*260),'#211b29');draw=ImageDraw.Draw(sheet)
 for i,r in enumerate(entries):
  x=i%6*240;y=i//6*260;tile=Image.new('RGBA',(240,230),'#c6bbc4'if i%2 else'#3b2e46');im=Image.open(ROOT/r['file']);im.thumbnail((230,220),Image.Resampling.LANCZOS);tile.alpha_composite(im,((240-im.width)//2,(230-im.height)//2));sheet.paste(tile.convert('RGB'),(x,y));draw.text((x+3,y+233),Path(r['file']).stem[:33],fill='#eee8ee')
 save(REVIEW/'candidate-contact-sheet.jpg',sheet)
 parts=['<!doctype html><meta charset="utf-8"><title>Moonburrow Phase II review</title><style>body{background:#211b29;color:#eee;font:16px system-ui;max-width:1500px;margin:32px auto}section{display:flex;flex-wrap:wrap;gap:16px}figure{margin:0;width:340px}img{max-width:100%;height:auto;background:repeating-conic-gradient(#665969 0% 25%,#c4b9c2 0% 50%) 0/24px 24px}figcaption{padding:8px}a{color:#e7bde0}h2{margin-top:48px}</style><h1>Technical Artwork Preparation Phase II</h1><p>December15,2026. Approved original paintings are distinct from technical preparation, new artistic decisions and application integration. No live integration or Android verification.</p><p><a href="REPORT.md">Report</a> · <a href="CLAUDE_HANDOFF.md">Claude handoff</a> · <a href="integration-manifest.json">Exact candidate allowlist</a></p>']
 def section(title,items):
  parts.append('<h2>'+html.escape(title)+'</h2><section>')
  for label,p in items:
   url=os.path.relpath(p,REVIEW).replace('\\','/');parts.append('<figure><a href="'+url+'"><img loading="lazy" src="'+url+'"></a><figcaption>'+html.escape(label)+'</figcaption></figure>')
  parts.append('</section>')
 section('20 approved-source derivatives — proposed registration',[(r['asset_id']+' · '+r['source_approval'],ROOT/r['output'])for r in prepared])
 section('Three bounded Hex edits — artistic review required',[(r['asset_id'],ROOT/r['output'])for r in hexes])
 proofs=json.loads((REVIEW/'technical-proofs.json').read_text(encoding='utf-8'))['records']
 section('13 technical demonstrations — Nyx constellations are diagnostic diagrams only',[(r['id'],REVIEW/r['path'])for r in proofs])
 section('All72 Velvet combinations — no exclusions',[(r['id'],REVIEW/r['path'])for r in json.loads((REVIEW/'velvet-contract.json').read_text(encoding='utf-8'))['records']])
 section('Nominal mobile widths — desktop previews, not phone screenshots',[(p.stem,p)for p in sorted((REVIEW/'mobile').glob('*.png'))])
 (REVIEW/'index.html').write_text('\n'.join(parts),encoding='utf-8',newline='\n')
 # Temporary archive contains only candidate PNG/import pairs plus the manifests.
 archive=STAGE/'phase-ii-candidates.zip'
 with zipfile.ZipFile(archive,'w',zipfile.ZIP_DEFLATED)as z:
  for r in entries:
   for rel in[r['file'],r['file']+'.import']:z.write(ROOT/rel,rel)
  for name in['integration-manifest.json','velvet-scene-candidate.json','hex-solutions.json']:z.write(REVIEW/name,'review/'+name)
 dump(REVIEW/'package-evidence.json',{'archive':'ignored .tools/familiar-phase-ii/phase-ii-candidates.zip','sha256':sha(archive),'candidate_textures':len(entries),'archive_members':len(entries)*2+3,'policy':'Review bundle only; not a deployment script. No source archives, reference/proof PNGs, history, code, saves or signing material.'})
 print('Packaged',len(entries),'candidate textures; gallery and explicit allowlist written')

if __name__=='__main__':main()
