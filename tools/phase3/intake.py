from common import *
import csv

def main():
 head=snapshot();z=package();members=[]
 for line in member(z,'SHA256SUMS.txt').decode().splitlines():
  expected,name=line.split(None,1);name=name.strip();blob=member(z,name);assert digest(blob)==expected;members.append({'member':name,'sha256':expected})
 intake=ZIP.parents[1]/'handoffs/astra/inbox/MB-0002-Morel-Production-Handoff'
 extracted=[]
 if intake.exists():
  for r in members:
   path=intake/r['member'];assert path.is_file()and sha(path)==r['sha256'],'Claude intake copy differs from official ZIP: '+r['member']
   extracted.append(r['member'])
 registration=json.loads(member(z,'content/registration.json'));draft=json.loads(member(z,'content/morel.draft.json'));presentation=json.loads(member(z,'content/presentation.json'))
 data=json.loads((APP/'content/tales.json').read_text(encoding='utf-8'));candidate=draft['tales'][0]
 current=next((t for t in data['tales']if t['id']==candidate['id']),None)
 expected_scene=draft['scenes'][0];scene=next((s for s in data['scenes']if s['id']==expected_scene['id']),None)
 assert scene is not None,'Authoritative Morel scene not yet imported; no false integration claim'
 rows=[];discrepancies=[]
 bypath={r['application_destination']:r for r in registration['textures']}
 for r in registration['textures']:
  p=APP/r['application_destination'].removeprefix('res://')
  if r['id']=='empty'and not p.exists():rows.append({'id':'empty','status':'Omitted sentinel; conditional acceptance requires correct explicit empty-state metadata. See actual startup-validation findings.'});continue
  assert p.exists(),str(p)
  exact=sha(p)==r['sha256'];assert exact,(r['id'],'source bytes differ')
  assert list(Image.open(p).size)==r['frame'];rows.append({'id':r['id'],'sha256':sha(p),'exact':True})
 def walk(value):
  if isinstance(value,dict):
   if 'art'in value and value['art']in bypath:
    ref=bypath[value['art']]
    if value.get('at')!=ref['at']or value.get('order',0)!=ref['layer']:discrepancies.append({'severity':'P1','resource':ref['id'],'observed':value,'expected':ref})
   for child in value.values():walk(child)
  elif isinstance(value,list):
   for child in value:walk(child)
 walk(scene)
 assert scene.get('canvas')==registration['frame']
 mapping={fx['when']['shelter']:fx.get('id',Path(fx['layers'][-1]['art']).stem)for fx in scene['effects']};assert mapping==presentation['outcome_by_shelter']
 arrangements=1
 for c in scene['categories']:arrangements*=len(c['options'])
 phases=[p['id']for p in scene['growth']]
 assert arrangements==27 and len(phases)==4
 seated=APP/'assets/familiars/poses/morel_garden.png'
 seated_status={'exists':seated.exists(),'expected_sha256':'03b8b4aac459d55c4ae03560b4716d7666c86c36601b16f94e07d426edf6246c'}
 if seated.exists():seated_status.update(sha256=sha(seated),exact=sha(seated)==seated_status['expected_sha256'])
 if not seated_status.get('exact'):discrepancies.append({'severity':'P1','resource':'seated Morel','observed':seated_status})
 dump(OUT/'morel-intake.json',{'canonical_delivery':str(ZIP),'zip_sha256':sha(ZIP),'expected_sha256':ZIP_SHA,'members':members,'claude_extracted_copy':str(intake)if extracted else None,'claude_copy_verified_members':extracted,'package_extracted_by_codex':False,'intake_owner':'Claude; no Studio state or approval changes','source_convention':'Moonburrow-Studio/zips is the shared Astra delivery directory authorized by Eren','registration':{'canvas':registration['frame'],'ground':registration['ground'],'source_commit':registration['commit']},'resources':rows,'seated_pose':seated_status,'habitat_count':arrangements,'growth_phases':phases,'mapping':mapping,'actual_tale_id':candidate['id'],'actual_scene_id':scene['id'],'discrepancies':discrepancies,'tale_present':current is not None,'snapshot_head':head,'scope':'Source/registration audit of isolated captured uncommitted implementation; gameplay/Android acceptance still unverified.'})
 print('Official ZIP/member hashes verified in place;',len(rows),'resource records; 27 habitats/four phases;',len(discrepancies),'registration/pose discrepancies.')

if __name__=='__main__':main()
