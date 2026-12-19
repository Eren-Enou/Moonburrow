"""Reuse prior Cinder/Selene work; reconcile engineering and creative intake."""
from prepare import *

def cinder():
 old_review=ROOT/'docs/art-review/familiar-phase-ii'
 quilt=Image.open(ROOT/'assets/art-prepared/familiar-phase-ii-v1/CINDER-03-v1.png').convert('RGBA');quilt.thumbnail((310,220),Image.Resampling.LANCZOS)
 target=ROOT/'art-source/cinder-registration-v1';save(target/'quilt.png',quilt);(target/'.gdignore').touch()
 base_path=ROOT/'assets/art-prepared/familiar-phase-ii-v1/CINDER-02-v1.png';base=Image.open(base_path).convert('RGBA')
 cases=[]
 proof=json.loads((old_review/'technical-proofs.json').read_text())['records']
 for label,place,cx in [('left','by_the_hearth',435),('right','in_the_shade',930)]:
  # Names are documentation labels only; Claude supplies the actual approved tale IDs.
  expected=next(r for r in proof if r['id']=='CINDER-quilt-'+label)
  path=old_review/expected['path'];assert sha(path)==expected['sha256']
  full=Image.open(ROOT/f'art-source/familiar-phase-ii/proof-components/CINDER-quilt-contact-{label}.png').convert('RGBA')
  box=full.getbbox();cropped=full.crop(box);resource=target/'shadow.png'
  if resource.exists():assert np.array_equal(np.array(Image.open(resource)),np.array(cropped)),'Placements must share identical shadow pixels'
  save(resource,cropped)
  at=(cx-quilt.width//2,545-quilt.height)
  composed=base.copy();composed.alpha_composite(cropped,box[:2]);composed.alpha_composite(quilt,at)
  assert np.array_equal(np.array(composed),np.array(Image.open(path).convert('RGBA')))
  cases.append({'review_label':place,'existing_proof':path.relative_to(ROOT).as_posix(),'proof_sha256':sha(path),'quilt_at':list(at),'quilt_frame':list(quilt.size),'logical_frame_bottom':[cx,545],'visible_alpha_bbox_in_local_frame':list(quilt.getbbox()),'shadow':resource.relative_to(ROOT).as_posix(),'shadow_at':list(box[:2]),'shadow_frame':list(cropped.size),'reconstructs_existing_proof_exactly':True})
 resources=[{'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p),'frame':list(Image.open(p).size),'base_RGBA_MiB':Image.open(p).width*Image.open(p).height*4/1048576}for p in [target/'quilt.png',target/'shadow.png']]
 dump(REVIEW/'cinder-registration.json',{'status':'proposed runtime registration pending Eren composition approval','runtime_allowlist':[],'canvas':[1280,801],'origin':'top-left, x right, y down; at means texture top-left','background':base_path.relative_to(ROOT).as_posix(),'background_sha256':sha(base_path),'quilt':(target/'quilt.png').relative_to(ROOT).as_posix(),'order':{'background':0,'shadow':10,'quilt':20},'placements':cases,'resources':resources,'sleeping_pose':'assets/art-prepared/familiar-phase-ii-v1/CINDER-01-FP1.png','sleeping_pose_usage':'independent conversation illustration; never baked into quilt scene','master':'assets/art-prepared/familiar-phase-ii-v1/CINDER-00-H3.png','note':'Use current layer placement renderer; do not introduce fixture labels as saved IDs. Native quilt source pigment and alpha are reused, with the same single resampling as the existing approved-source proof.'})

def engineering():
 reference=REVIEW/'nyx/starfall-current-reference.png';reference.parent.mkdir(parents=True,exist_ok=True)
 reference.write_bytes(git('show',REV+':assets/environments/starfall-painted-v1.png'))
 central=ROOT/'.tools/central-art-repository';report={}
 for name,branch in [('morel','technical/morel-modular-v2'),('wisp','technical/wisp-moonwater-v2')]:
  manifest_path=ROOT/f'docs/art-review/{"morel-modular-v2"if name=="morel"else"wisp-moonwater-v2"}/integration-manifest.json'
  manifest=json.loads(manifest_path.read_text());tip=subprocess.check_output(['git','rev-parse','origin/'+branch],cwd=central).decode().strip()
  report[name]={'central_branch':branch,'central_tip':tip,'manifest':manifest_path.relative_to(ROOT).as_posix(),'manifest_sha256':sha(manifest_path),'resources_local':[]}
  for item in manifest['files']:
   # Existing manifests identify resources with path/file fields; retain all records.
   for key in ['path','png','file']:
    if key in item and isinstance(item[key],str)and(ROOT/item[key]).is_file():
     p=ROOT/item[key];expected=item.get('sha256');actual=sha(p)
     if expected:assert actual==expected,(p,expected,actual)
     settings={}
     import_path=Path(str(p)+'.import')
     if import_path.exists():
      text=import_path.read_text(encoding='utf-8')
      for field in ['compress/mode','mipmaps/generate','process/fix_alpha_border','process/premult_alpha','process/size_limit']:
       match=__import__('re').search('^'+__import__('re').escape(field)+'=(.*)$',text,__import__('re').M);settings[field]=match[1]if match else None
      assert settings['compress/mode']=='0'and settings['process/premult_alpha']=='false'and settings['process/fix_alpha_border']=='false'
     report[name]['resources_local'].append({'path':item[key],'sha256':actual,'import_settings':settings})
     break
 staged=[]
 for local,destination in [('moonwater','assets/tales/wisp_lanterns/moonwater.png'),('lantern','assets/tales/wisp_lanterns/lantern.png'),('reflection','assets/tales/wisp_lanterns/reflection.png'),('glow','assets/tales/wisp_lanterns/glow.png'),('wisp_fp3','assets/familiars/poses/wisp_lantern.png')]:
  blob=git('show','be9b95a:'+destination);source=ROOT/f'assets/art-prepared/wisp-moonwater-v2/{local}.png';assert blob==source.read_bytes()
  staged.append({'destination':destination,'sha256':sha(source),'exact':True})
 report['wisp']['new_engineering_work']={'branch':'studio/OBJ-0001-stage-the-approved-wisp-moonwater-v2-art','commit':'be9b95a','five_resources':staged,'integration_state':'staged and technically reviewed; Studio task MB-0001 awaiting_eren; not merged into feat/keepers-atelier','runtime_evidence':'Studio supplied evidence, not rerun or claimed as new tests here'}
 registration=json.loads(git('show','be9b95a:assets/tales/wisp_lanterns/registration.json'))
 expected={'left':{'contact':[285,730],'reflection':[218,725],'glow':[218,707],'lantern':[246,579]},'centre':{'contact':[570,730],'reflection':[503,725],'glow':[503,707],'lantern':[531,579]},'right':{'contact':[855,730],'reflection':[788,725],'glow':[788,707],'lantern':[816,579]}}
 assert registration['canvas']==[1188,1320]and registration['positions']==expected
 assert registration['base']['order']==0 and [registration['layers'][x]['order']for x in ['reflection','glow','lantern']]==[10,20,30]
 report['wisp']['new_engineering_work']['registration_checked_exact']=registration
 report['morel']['required_mapping']={'open_moonlight':'moonbloom','broad_leaf':'wildsong','curved_bark':'crystalroot'}
 integrated=[];omitted=[]
 manifest=json.loads((ROOT/'docs/art-review/morel-modular-v2/integration-manifest.json').read_text())
 for resource in manifest['files']:
  destination=resource['application_destination'].removeprefix('res://')
  exists=subprocess.run(['git','cat-file','-e','81cd9aa:'+destination],cwd=ROOT,capture_output=True).returncode==0
  if not exists:
   omitted.append(resource['id']);continue
  blob=git('show','81cd9aa:'+destination);assert hashlib.sha256(blob).hexdigest()==resource['sha256']
  integrated.append({'destination':destination,'sha256':resource['sha256'],'exact':True})
 assert len(integrated)==26 and len(omitted)==1
 report['morel']['latest_local_integration']={'branch':'feat/wisp-morel-integration','commit':'81cd9aa','asset_commit':'21f51ba','worktree':'C:/Users/Aaron/CoderViber2/Moonburrow-worktrees/wisp-morel','verified_resources':integrated,'omitted_package_resources':omitted,'note':'The omitted 1px transparent fixture sentinel is not painted content. Current engineering supports empty visual options; no art discrepancy. Feature branch is not merged/deployed. Its technical drafts are outside playable content.','engineering_blocker':'Morel production handoff MB-0002-Morel-Production-Handoff.zip absent from documented project inbox; authoritative words/IDs/defaults/reward and registration/acceptance specification needed from Eren/Astra. Wisp narrative/position semantics/IDs/reward also pending.'}
 report['morel']['preserved_contract']={'canvas':[1280,801],'habitat_arrangements':27,'growth_phases':4,'mature_outcomes':['moonbloom','wildsong','crystalroot'],'remembered_and_editable_gardens':'Separate; engineering implements persistence, no code change here'}
 dump(REVIEW/'engineering-reconciliation.json',report)

def atelier():
 data=json.loads(git('show',REV+':content/keeper_portraits_painted.json'))
 live=json.loads(git('show',REV+':content/keeper_portraits.json'))
 request=git('show',REV+':docs/KEEPER_ART_REQUESTS.md')
 (REVIEW/'atelier').mkdir(parents=True,exist_ok=True)
 (REVIEW/'atelier/current-engineering-request.txt').write_bytes(request)
 missing=['celestial_drape','back_prism','mosswild_collar','back_moss','ears_elf','mouth_fangs'];parts={p['id']:p for p in data['parts']}
 result=[]
 for id in missing:
  assert id in parts
  result.append({'id':id,'current_layers':parts[id]['layers'],'request_reference':'docs/KEEPER_ART_REQUESTS.md at '+REV,'status':'older stand-in still present; complete painted replacement required'})
 personalized=json.loads((ROOT/'docs/art-review/familiar-phase-ii/atelier-readiness.json').read_text())['personal_hairstyles']
 maskrefs=sorted(set(__import__('re').findall(r'res://[^"\s]*dye_masks/[^"\s]+',json.dumps(data))))
 templates=[]
 for template in ['paint_clothing.png','paint_ears.png','paint_mouth.png','paint_brows.png','paint_hair.png','heads.png','placement.png']:
  path='docs/art-review/keeper-painted/paint-templates/'+template
  blob=git('show',REV+':'+path);save_path=REVIEW/'atelier'/template;save_path.write_bytes(blob)
  templates.append({'source':path,'sha256':hashlib.sha256(blob).hexdigest(),'review_copy':save_path.relative_to(REVIEW).as_posix()})
 fits={id:[x.get('fit')for x in parts[id]['layers']]for id in ['rear_curls','front_parted']}
 makeup=[p['id']for p in data['parts']if any(k in p['id']for k in ['makeup','liner','lashes','shadow','blush'])]
 for id in personalized:assert id in parts
 roles=data['cosmetics'];eye_mappings=[]
 for role in ['shadow','liner','lashes']:
  for style in roles[role]['styles']:
   mapping=style.get('art_by_eyes',{});assert len(mapping)==9
   for eye,path in mapping.items():assert(STAGE/'application'/path.removeprefix('res://')).is_file()
   eye_mappings.append({'role':role,'style':style['id'],'order':roles[role]['order'],'eye_variants':list(mapping)})
 for path in maskrefs:assert(STAGE/'application'/path.removeprefix('res://')).is_file()
 blush=roles['blush']['styles'][0]['art'];app_blush=hashlib.sha256(git('show',REV+':'+blush.removeprefix('res://'))).hexdigest()
 corrected=ROOT/'assets/art-prepared/atelier-corrections-v1/blush_soft_b3h.png'
 report={'application_revision':REV,'painted_catalog_sha256':hashlib.sha256(git('show',REV+':content/keeper_portraits_painted.json')).hexdigest(),'live_catalog_sha256':hashlib.sha256(git('show',REV+':content/keeper_portraits.json')).hexdigest(),'painted_is_separate_from_live':data!=live,'missing':result,'templates':templates,'preserved_personalized_hairstyles':personalized,'dye_mask_paths':maskrefs,'current_fit_overrides':fits,'makeup_eye_mappings':eye_mappings,'corrected_blush':{'existing_candidate':corrected.relative_to(ROOT).as_posix(),'candidate_sha256':sha(corrected),'current_application_reference':blush,'application_sha256':app_blush,'same_bytes':app_blush==sha(corrected)},'status':'No catalogue edited; six replacements remain missing. Current engineering already consumes B3j makeup in provisional painted playtest; not an unintegrated package to duplicate. New brow shapes are optional creative breadth, not six-blocker replacements.'}
 dump(REVIEW/'atelier-intake.json',report)

if __name__=='__main__':cinder();engineering();atelier();print('Cinder proofs reused exactly; Wisp staged payload checked; Morel/Atelier reconciled.')
