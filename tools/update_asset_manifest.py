from pathlib import Path
import json,struct,hashlib
D=json.loads(Path('content/catalog.json').read_text(encoding='utf8'))
ingredient_art=json.loads(Path('docs/ingredient_art_prompts.json').read_text(encoding='utf8'))
offering_art=json.loads(Path('docs/offering_art_prompts.json').read_text(encoding='utf8'))
decoration_art=json.loads(Path('docs/decoration_art_prompts.json').read_text(encoding='utf8'))
supporting_art=json.loads(Path('docs/supporting_art_prompts.json').read_text(encoding='utf8'))
# Preserve human approval only for the exact same asset ID and file path.
previous_approvals={}
manifest=Path('docs/ASSET_MANIFEST.md')
if manifest.exists():
 for line in manifest.read_text(encoding='utf8').splitlines():
  if not line.startswith('| '):continue
  columns=[value.strip() for value in line.strip().strip('|').split('|')]
  if len(columns)==11:previous_approvals[(columns[0],columns[6])]=columns[10]
# Recorded provisional approvals are scoped to the exact reviewed source bytes.
scoped_approvals={}
approval_records=Path('docs/art_approvals.json')
if approval_records.exists():
 for record in json.loads(approval_records.read_text(encoding='utf8'))['approvals']:
  for asset in record['assets']:
   path=Path(asset['path'].removeprefix('res://'))
   unchanged=path.exists() and hashlib.sha256(path.read_bytes()).hexdigest()==asset['sha256']
   scoped_approvals[(asset['id'],asset['path'])]=record['approval_status'] if unchanged else 'Source changed; provisional review superseded; final release pending'
style='Original gothic-cute celestial storybook gouache, delicate plum ink, midnight/plum/amethyst/moss/rose/moon-gold/ivory palette; darker Gothic architectural mood approved as direction, not final image approval. Clear mobile silhouette, no text, no logos, no watermark.'
rows=[]
def add(id,cat,desc,use,size,alpha,path,prompt,status='Prompt prepared',approval='Pending',ref='Darker sanctuary candidate v2; shared style'):
 if (id,path) in scoped_approvals:approval=scoped_approvals[(id,path)]
 elif approval=='Pending':approval=previous_approvals.get((id,path),approval)
 rows.append([id,cat,desc,use,size,alpha,path,prompt,ref,status,approval])
add('env_burrow','Environment','Dark moonlit Gothic burrow interior','Home','1080x1200','No',D['presentation']['environment'],'Exact prompt: art_generation_prompts.json environment_v2_prompt','Generated / imported; desktop composition checked; final approval pending')
def add_support(id,category,description,use,alpha,path):
 record=supporting_art['assets'][id]
 assert record['path']==path, f'Generation record does not match catalogue: {id}'
 width,height=struct.unpack('>II',Path(path.removeprefix('res://')).read_bytes()[16:24])
 add(id,category,description,use,f'1024px max import; source {width}x{height}',alpha,path,'Exact prompt: supporting_art_prompts.json '+record['prompt_key'],record['implementation_status'],record['approval_status'])
add_support('env_wilds','Environment','Moonlit Astral Wilds foraging clearing','Forage background','No',D['presentation']['forage_environment'])
add_support('env_altar','Environment','Quiet candlelit summoning alcove','Discovery stage','No',D['presentation']['discovery_environment'])
for f in D['familiars']:
 add('familiar_'+f['id'],'Familiar',f['description'],'Home / discovery / Grimoire','512x512 import; source 1254x1254','Yes',f['art'],'Exact prompt: art_generation_prompts.json '+f['id']+'_prompt','Generated / imported; alpha and desktop composition checked; all-eight design review provisional; phone edge/readability and final release pending')
for i in D['ingredients']:
 asset_id='ingredient_'+i['id'];record=ingredient_art.get('assets',{}).get(asset_id,{})
 if record and record['path']==i['art']:
  add(asset_id,'Ingredient',i['name'],'Board / pantry recipes','256x256 import; source 1254x1254','Yes',i['art'],'Exact prompt: ingredient_art_prompts.json '+record['prompt_key'],record['implementation_status'],record['approval_status'])
 else:
  add(asset_id,'Ingredient',i['name'],'Board / pantry recipes','256x256','Yes',i['art'],'Single '+i['name']+', '+i['family']+' family tier '+str(i['tier'])+', distinct tier silhouette, centered isolated cutout, generous padding; '+style,'Imported SVG prototype; painted prompt prepared' if i['art'].endswith('.svg') else 'Candidate reference; generation record and review required')
for r in D['recipes']:
 asset_id='offering_'+r['id'];record=offering_art.get('assets',{}).get(asset_id,{})
 if record and record['path']==r['art']:
  add(asset_id,'Offering',r['name'],'Cauldron / altar','256x256 import; source 1254x1254','Yes',r['art'],'Exact prompt: offering_art_prompts.json '+record['prompt_key'],record['implementation_status'],record['approval_status'])
 else:
  add(asset_id,'Offering',r['name'],'Cauldron / altar','256x256','Yes',r['art'],'Single '+r['name']+', '+r['description']+' Category '+r['category']+', centered isolated cutout; '+style,'Imported SVG prototype; painted prompt prepared' if r['art'].endswith('.svg') else 'Candidate reference; generation record and review required')
for d in D['decorations']:
 asset_id='decor_'+d['id'];record=decoration_art.get('assets',{}).get(asset_id,{})
 if record and record['path']==d['art']:
  width,height=struct.unpack('>II',Path(d['art'].removeprefix('res://')).read_bytes()[16:24])
  add(asset_id,'Decoration',d['name'],'Shop / '+d['category']+' slot',f'512px max import; source {width}x{height}','Yes',d['art'],'Exact prompt: decoration_art_prompts.json '+record['prompt_key'],record['implementation_status'],record['approval_status'])
 else:
  add(asset_id,'Decoration',d['name'],'Shop / '+d['category']+' slot','512x512','Yes',d['art'],'Single '+d['name']+', '+d['collection']+' collection, front-facing shallow room perspective, isolated cutout, suitable for '+d['category']+' slot; '+style,'Imported SVG prototype; painted prompt prepared')
add_support('logo','UI','Moonburrow wordmark','Engine boot / introduction','Yes',D['presentation']['logo'])
add_support('splash','UI','Floating island beneath an endless moon','Opening illustration','No',D['presentation']['splash'])
add('app_icon','UI','Crescent and rabbit emblem','Application / legacy Android launcher','512x512 source; density-specific export','Yes','assets/ui/icon-main-v2.svg','Original repo-native vector crescent/rabbit, midnight/plum/gold/ivory; tools/create_launcher_icons.py','Imported v2 candidate; 48/64/96px desktop review passes; final launcher approval pending',ref='Original v1 emblem; darker Gothic palette')
for layer in ['foreground','background','monochrome']:
 add('app_icon_'+layer,'UI','Adaptive '+layer+' layer','Android launcher','432x432; 108dp layer','No' if layer=='background' else 'Yes','assets/ui/icon-'+layer+'-v2.svg','Original native SVG; tools/create_launcher_icons.py','Imported v2 candidate; safe-area/alpha checks and desktop mask previews pass; native device review pending',ref='Original emblem; 66dp safe circle; alpha-only monochrome')
for id in ['home','forage','craft','grimoire','decor','settings']:
 add('nav_'+id,'UI icon',id.capitalize()+' icon','Navigation','64x64','Yes','assets/ui/'+id+'.svg','Original simple native SVG '+id+' symbol, ivory/gold, strong small-scale silhouette; no raster generation needed','Imported original SVG; desktop navigation checked; final approval pending')
add('music_refuge','Audio','Moonlit Refuge: original 80-second sanctuary waltz candidate','Background music','22050Hz mono PCM16 source; QOA import','N/A','assets/audio/music/moonlit-refuge-v2.wav','Original 32-bar score at 72 BPM in 3/4; music box, organ, pluck and bass; tools/create_sanctuary_music.py; no external samples','Integrated v2 candidate; source headroom/join/coverage and decoded playback/pause/wrap pass; final mix/device listening pending',ref='Developer: Continue with this musical direction; direction approved, final approval pending')
add('ambience_astral_air','Audio','Astral Air: quiet non-tonal night breeze','Independent ambience channel','24s; 22050Hz mono PCM16 source; QOA import','N/A','assets/audio/ambience/astral-air-v1.wav','Original periodic filtered noise; seed 25122026; 85/1100Hz filters and integer-period gain envelopes; tools/create_ambience.py','Integrated provisional candidate; separate volume, loop/pause/mute/save compatibility checked; physical mix review pending',ref='Original synthesis, no external samples; no final release approval')
add('sfx_procedural','Audio','Six distinct original synthesized interaction cues','Interface/merge/craft/discovery/place/familiar','22050Hz mono PCM16','N/A','scripts/ui/audio.gd','Original sine-envelope tones; placement uses a soft octave harmonic and familiar greeting uses a short pitch glide; no external assets','Implemented; distinct-clip/headroom/mute/shutdown checks pass; listening review pending',ref='Original synthesis, no source samples')
add('vfx_celestial','Procedural VFX','Six-star bursts, thin rings, Dust badges and short transitions','Merge/craft/placement/rewards/navigation','Native design-space geometry; no texture','Yes','scripts/ui/effects.gd','Original Godot geometry and tweens; three concurrent groups maximum, passive input, reduced-motion bypass; no raster generation','Implemented; responsive action/cancellation/reduced-motion tests pass; human motion review pending',ref='Original native geometry, no external assets')
add('ui_silhouette','UI shader','Uniform outline mask for undiscovered familiar portraits','Grimoire / unknown profiles','Reuses source texture alpha; no new texture','Yes','scripts/ui/silhouette.gdshader','Original native CanvasItem shader; replace RGB with #62516F while preserving texture/inherited alpha','Integrated; rendered interior-color checks and mystery/profile workflows pass; flat unknown Morel silhouette observed on physical Mali GPU; final human readability pending',ref='Native shader; provisional source artwork remains replaceable and unchanged')
text='# Asset manifest\n\n'+style+'\n\nAll current art/audio/direction approvals are provisional for development and integration, not final release approval. Routine creative iteration is autonomous within the established aesthetic. Exact feedback and source hashes are in art_approvals.json; recorded approvals are not carried across changed source bytes. See ART_DIRECTION.md and AUDIO_DIRECTION.md for current production conventions. Proposed expansion production is tracked separately in [ASSET_PRODUCTION_PLAN.md](ASSET_PRODUCTION_PLAN.md); that plan does not list available assets. Generation or importing does not imply final approval. Original SVG assets are kept for comparison and fallback. The initial lighter burrow candidate `assets/environments/burrow-painted-v1.png` is archived after the user requested darker/more gothic; v2 is active. Generated images use the built-in image_gen tool, exact prompts in [art_generation_prompts.json](art_generation_prompts.json), [ingredient_art_prompts.json](ingredient_art_prompts.json), [offering_art_prompts.json](offering_art_prompts.json), [decoration_art_prompts.json](decoration_art_prompts.json), and [supporting_art_prompts.json](supporting_art_prompts.json). Source files are retained at project paths.\n\nReference sizes define intended use; Godot import size limits can reduce runtime resolution. Transparent PNGs must pass alpha and in-game edge/readability inspection before final approval. Do not silently promote imported candidates to final assets. Ingredient, offering, decoration and supporting-art generation/integration records are in their corresponding prompt JSON files; regenerating this manifest preserves existing human approvals only when both asset ID and path are unchanged.\n\n'
text+='| Asset ID | Category | Description | Use | Required dimensions | Transparency | Path | Generation prompt | Visual reference | Implementation status | Approval |\n'
text+='|'+'---|'*11+'\n'
for row in rows:text+='| '+' | '.join(str(v).replace('|','/') for v in row)+' |\n'
Path('docs/ASSET_MANIFEST.md').write_bytes(text.encode('utf8'))
print(f'Manifest: {len(rows)} individually tracked assets')
