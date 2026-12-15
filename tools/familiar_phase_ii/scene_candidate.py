"""Data-only candidate for the existing scene; never writes live content."""
from common import *
import copy

def main():
 data=json.loads((APP/'content/tales.json').read_text(encoding='utf-8'));scene=copy.deepcopy(next(s for s in data['scenes']if s['id']=='velvet_mask'));prefix='res://'+OUT.relative_to(ROOT).as_posix()+'/'
 scene['base']=[{'art':prefix+'VELVET-05-framed-v2.png','order':0},{'art':prefix+'VELVET-04-table-shadow-v2.png','order':3},{'art':prefix+'VELVET-04-table-layer-v2.png','order':5}]
 for option,letter in zip(scene['categories'][0]['options'],'ABC'):
  option['layers']=[{'art':prefix+'VELVET-06'+letter+'-shadow-v2.png','order':10},{'art':prefix+'VELVET-06'+letter+'-fabric-v2.png','order':20,'tint':True},{'art':prefix+'VELVET-06'+letter+'-trim-v2.png','order':30}]
 for option in scene['categories'][1]['options']:
  if option['id']=='none':option['layers']=[];continue
  letter={'pearl':'A','amethyst':'B','rose':'C'}[option['id']];option['layers']=[{'art':prefix+'VELVET-07'+letter+'-shadow-v2.png','order':39},{'art':prefix+'VELVET-07'+letter+'-registered-v2.png','order':40}]
 dump(REVIEW/'velvet-scene-candidate.json',scene)
 painted=json.loads((APP/'content/keeper_portraits_painted.json').read_text(encoding='utf-8'));missing=['celestial_drape','mosswild_collar','back_prism','back_moss','ears_elf','mouth_fangs'];parts={p['id']:p for p in painted['parts']};rows=[];central_rows=json.loads((REVIEW/'central-reconciliation.json').read_text(encoding='utf-8'))['records']
 for id in missing:rows.append({'id':id,'still_old_art':any('pilot-v1'in l.get('art','')for l in parts[id]['layers']),'matching_central_paths':[r['file']for r in central_rows if id in r['file']],'status':'approved replacement not available; do not duplicate or retire ID'})
 dye=set()
 for p in painted['parts']:
  for l in p.get('layers',[]):dye.update(l.get('dye_masks',{}).values())
 dump(REVIEW/'atelier-readiness.json',{'application_revision':json.loads((REVIEW/'snapshots.json').read_text(encoding='utf-8'))['application'],'replacement_status':rows,'personal_hairstyles':[p['id']for p in painted['parts']if p['id'].startswith('hair_')],'dye_mask_paths':sorted(dye),'fits':[{'id':p['id'],'layers':[l for l in p['layers']if'fit'in l]}for p in painted['parts']if any('fit'in l for l in p['layers'])],'proportions':painted['proportions'],'retired':[p['id']for p in painted['parts']if'retired_to'in p],'corrected_blush':{'path':'assets/art-prepared/atelier-corrections-v1/blush_soft_b3h.png','sha256':sha(ROOT/'assets/art-prepared/atelier-corrections-v1/blush_soft_b3h.png'),'preserved':True,'application_activated':False},'catalogue_unchanged_since_phase_i':sha(APP/'content/keeper_portraits_painted.json')==sha(ROOT/'.tools/art-cohesion/application/content/keeper_portraits_painted.json'),'decision':'No new incomplete fragment. Assemble a full candidate only after all six source paintings are available and approved. Preserve current IDs, ten personal styles, masks, fits, blush, proportions and retirements.'})
 print('Prepared existing-ID scene fragment; six Atelier source gaps remain explicit')

if __name__=='__main__':main()
