from common import *
import shutil,morel_check

def main():
 head=git('rev-parse','HEAD',cwd=ENGINEERING).decode().strip()
 latest=STAGE/'latest-application';latest.mkdir(exist_ok=True)
 # Separate committed fixture; neither frozen earlier snapshot nor engineering is edited.
 shutil.copytree(APP,latest,dirs_exist_ok=True)
 archive=git('archive','--format=zip',head,'scripts','content','project.godot',cwd=ENGINEERING)
 with zipfile.ZipFile(io.BytesIO(archive))as z:z.extractall(latest)
 config=(latest/'project.godot').read_text().replace('[application]','[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="Moonburrow-Technical-Art-PhaseIII-Latest"',1)
 (latest/'project.godot').write_text(config,encoding='utf-8')
 morel_check.APP=latest;morel_check.OUT=OUT/'latest-morel'
 morel_check.main()
 result=json.loads((morel_check.OUT/'morel-selectors.json').read_text())
 result['scope']='Actual committed '+head+'; isolated technical selectors and in-memory records only. No Android or save acceptance claim.'
 dump(morel_check.OUT/'morel-selectors.json',result)
 dump(OUT/'latest-engineering.json',{'head':head,'branch':'feat/wisp-morel-integration','source_worktree':str(ENGINEERING),'scene_errors':result['startup_scene_errors'],'exact_selectors':sum(c['exact_selection']for c in result['selector_cases']),'total_selectors':len(result['selector_cases']),'exact_stage_bindings':sum(c['exact']for c in result['stage_phase_checks']),'memory_current_cancel_in_memory_checks':result['memory_current_cancel_in_memory_checks'],'resources':{'seated_pose_sha256':sha(latest/'assets/familiars/poses/morel_garden.png')},'earlier_snapshot':'snapshot.json and morel-selectors.json retain provisional evidence; superseded for current startup status.'})

if __name__=='__main__':main()
