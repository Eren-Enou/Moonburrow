"""Record bounded visual decisions and a safe, explicit integration selection."""
from common import *
from prepare import OUT,DERIVED
import csv,io,collections

def main():
 inventory=json.loads((REVIEW/'game-art-inventory.json').read_text(encoding="utf-8"));rows=[]
 reasons={
 'Gathering ingredients':'Tier silhouettes and amethyst/moss material family read at64px. Preserve the12 painted ingredients; avoid adding decorative sparkle that competes with tier labels.',
 'Crafted offerings':'Painted pastry, glass, brass and botanical materials form a coherent set at112px. Warm biscuit/truffle colour is intentional food colour, not orange lighting. No repaint justified.',
 'Familiar portraits and Grimoire':'Readable painted silhouette at118px. Preserve current approved fallback until separately reviewed new portrait registration is integrated.',
 'Sanctuary decorations':'Gouache material and muted metal/fabric palette agree. Fine lace/chain detail softens at96px but main shapes remain identifiable; retain rather than redraw for extra detail.',
 'Discoveries and secrets':'Dense framed vignette is intentional narrative art. At88px the broad motif reads better than tiny markings; retain UI names and the larger find view. Do not treat generated marks as readable instructions.',
 'Environments':'The existing moonlit paintings are cohesive; Moonwater/Mosswild/Starfall are already delivered, including smaller view copies. Keep their composition; POI clearance is an application/device check.',
 'Interface, introduction and journal':'Simple native interface symbols are deliberately clearer than miniature paintings. The gouache wordmark/intro supply the world identity; no blanket vector replacement.',
 }
 for r in inventory['records']:
  decision=r['assessment'];reason=r['reason'];g=r['group']
  legacy=('/hex_cauldron/'in r['path']or all('/editions/'in u['pointer']or'/retired_'in u['pointer']for u in r['uses']))
  if legacy:decision='DEFER';reason='Historical tale/retired-option presentation is required for existing memories. Preserve it; new Hex/Button art must not relabel old narrative or saved choices.'
  elif r['path']in['assets/familiars/hex-painted-v1.png','assets/familiars/velvet-painted-v1.png','assets/familiars/button-painted-v1.png']:
   decision='PREPARE';reason='New approved character sources are supplied. Keep this live fallback until prepared pose/grounding review; do not generate another redesign.'
  elif decision=='KEEP':reason=reasons.get(g,reason)
  rows.append({'path':r['path'],'group':g,'stages':r['stages'],'assessment':decision,'reason':Path(r['path']).name+': '+reason,'replacement_requested':False,'nominal_box':r['nominal_box']})
 dump(REVIEW/'assessments.json',{'records':rows,'counts':dict(collections.Counter(r['assessment']for r in rows)),'visual_review':'Category sheets plus literal ingredient/offering/familiar/decor/discovery boxes inspected; source-derived Hex/Velvet composites inspected separately. Automated per-path inventory is not a claim of human phone review for every image.','replacement_policy':'No mass regeneration proposed. Approved replacements/preparation and current integration defects have higher value. REFINE for HEX-03 pads and the notebook layout remains separate from the legacy reference inventory.'})
 text=io.StringIO(newline='');w=csv.DictWriter(text,fieldnames=['path','group','stages','assessment','reason','replacement_requested','nominal_box']);w.writeheader();w.writerows([{**r,'stages':';'.join(r['stages'])}for r in rows]);(REVIEW/'assessments.csv').write_text(text.getvalue(),encoding='utf-8',newline='')
 prepared_document=json.loads((REVIEW/'prepared-assets.json').read_text(encoding='utf-8'));prepared=prepared_document['records']
 for r in prepared:
  id=r['asset_id']
  r['intended_scene_or_interaction']='character pose beside dialogue/Home; specific pose use requires application mapping' if '/character/'in r['source'] else 'Hex notebook memory page; text-safe layout blocked' if id=='HEX-17-V2' else 'Velvet invitation narrative illustration' if id=='VELVET-04-V2' else 'Velvet maskmaking table art proposal; no new gameplay implemented' if id.startswith('VELVET') else 'Hex singing_stone workbench/specimen/effect contribution'
  r['rendering_convention']='sRGB source values; RGBA8 straight alpha; dimensions/registration explicit; ordinary source-over unless runtime later agrees an independent light treatment'
  if id=='HEX-14D':r['recommended_opacity']=.24
 dump(REVIEW/'prepared-assets.json',prepared_document)
 eligible=[r for r in prepared if not r['technical_status'].startswith('blocked')]
 files=[]
 for r in eligible:
  if r['asset_id'].startswith('VELVET-06'):continue # local technical sources; projected variants below are what runtime draws
  p=ROOT/r['output'];files.append({'asset_id':r['asset_id'],'path':r['output'],'sha256':sha(p),'role':'source-derived candidate','frame':r['frame'],'import_path':r['output']+'.import','artistic_status':r['artistic_status'],'integration':'review only; not activated'})
 for p in sorted((OUT/'velvet-colors').glob('*.png')):files.append({'asset_id':p.stem,'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p),'role':'prebaked fabric colour candidate; optional runtime choice avoids a new shader','frame':[640,320],'import_path':p.relative_to(ROOT).as_posix()+'.import','integration':'not activated'})
 for p in sorted((OUT/'contacts').glob('*.png')):files.append({'asset_id':p.stem,'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p),'role':'independent registered contact shadow','frame':[1280,720],'import_path':p.relative_to(ROOT).as_posix()+'.import','integration':'not activated'})
 technical=[{'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p),'role':'editable numerical fabric mask; not required for prebaked runtime variants'}for p in sorted(DERIVED.glob('VELVET-06*-fabric-mask.png'))]
 metadata={'hex_registration_proposal':json.loads((REVIEW/'hex-composites.json').read_text(encoding='utf-8'))['registration'],'velvet':{'canvas':[1280,720],'background':'VELVET-05','mask_local_frame':[640,320],'mask_position':[320,240],'projection':'already baked in all18 colored exports; do not project twice','ornament_frame':[160,160],'ornament_position':[560,376],'bridge_anchor':[640,456],'layer_order':{'background':0,'mask_shadow':10,'mask':20,'ornament_shadow':29,'ornament':30},'contacts':'full-frame; origin0,0; use matching silhouette/ornament shadows','colors':'six supplied review choices, not new approved gameplay IDs'}}
 dump(REVIEW/'integration-manifest.json',{'status':'review selection, not a release manifest','files':files,'technical_only':technical,'runtime_metadata':metadata,'excluded':[{'asset_id':r['asset_id'],'reason':r['technical_status'],'path':r['output']}for r in prepared if r not in eligible],'source_categories_excluded':['master references','concept references','placement references','superseded archives','source/native atlases','diagnostics','contact sheets','unprojected local mask technical sources'],'policy':'Copy only named reviewed files and needed metadata; never merge whole art history. Preserve approved asset IDs. No application/gameplay/save changes here.'})
 tales=json.loads((SNAPSHOT/'content/tales.json').read_text(encoding="utf-8"));familiar_rows=[]
 for familiar in ['button','hex','velvet','morel','wisp','selene','cinder','nyx']:
  found=[t for t in tales['tales']if t.get('familiar')==familiar]
  assets=[r for r in prepared if r['asset_id'].lower().startswith(familiar)]
  familiar_rows.append({'familiar':familiar,'current_tales':[{'id':t['id'],'status':t.get('status','not separately declared'),'pictures':[{'path':p,'pointer':pointer}for p,pointer,_ in paths_local(t)]}for t in found],'new_art':[{k:r[k]for k in ['asset_id','source','source_sha256','output','frame','layer_order','artistic_status','technical_status','application_integration','registration','limitations']}for r in assets],'status':'new approved artwork prepared; review/contract gates remain'if assets else'Button table/supporting delivery already preserved; new character sources await preparation'if familiar=='button'else'No new approved source collection found in supplied inbox; preserve current art and optional-story requirements, do not invent missing narrative.'})
 dump(REVIEW/'familiar-production-inventory.json',{'snapshot':inventory['snapshot'],'familiars':familiar_rows,'limits':'Sources exist only where recorded. Current static references do not prove final story approval or physical acceptance. All8 entries preserve approved vs proposed distinctions.'})
 # A useful shipping selection for the Atelier exists only after the six
 # missing paintings arrive. Consolidate what is present without old stand-ins.
 painted=json.loads((SNAPSHOT/'content/keeper_portraits_painted.json').read_text(encoding="utf-8"));missing={'celestial_drape','mosswild_collar','back_prism','back_moss','ears_elf','mouth_fangs'}
 fragment=json.loads(json.dumps(painted));fragment['parts']=[p for p in fragment['parts']if p['id']not in missing]
 correction=REVIEW/'blush-correction.json'
 if correction.exists():
  fix=json.loads(correction.read_text(encoding='utf-8'));fragment['cosmetics']['blush']['styles'][0]['art']='res://'+fix['output']
 partfile=REVIEW/'atelier-available/catalog.fragment.json';dump(partfile,fragment)
 def find_paths(v):
  if isinstance(v,dict):
   for val in v.values():yield from find_paths(val)
  elif isinstance(v,list):
   for val in v:yield from find_paths(val)
  elif isinstance(v,str)and v.startswith('res://'):yield v[6:]
 files=[]
 for path in sorted(set(find_paths(fragment))):
  if path.startswith('assets/'):
   p=SNAPSHOT/path if (SNAPSHOT/path).exists() else ROOT/path;assert p.exists(),path;files.append({'path':path,'sha256':sha(p),'origin_snapshot':inventory['snapshot']if p.is_relative_to(SNAPSHOT)else'artwork-derivative','local_artwork_identical':(ROOT/path).exists()and sha(ROOT/path)==sha(p)})
 dump(REVIEW/'atelier-available/manifest.json',{'status':'available-art consolidation fragment; NOT a replacement catalogue and NOT READY to ship','files':files,'missing_existing_ids':sorted(missing),'instruction':'Resolve six missing paintings under exact IDs, preserving current fit/brow corrections, retirements, ownership, palettes and B3j cosmetics; then assemble the whole catalogue and run Claude acceptance. Never activate this fragment alone or delete saved IDs. No old-art/source/debug/history files are selected.'})
 print('Recorded',len(rows),'asset decisions;',len(eligible),'prepared candidates eligible for review;',len(files),'available Atelier resources, six gaps explicit')

def paths_local(value):
 from audit import paths
 return list(paths(value))
if __name__=='__main__':main()
