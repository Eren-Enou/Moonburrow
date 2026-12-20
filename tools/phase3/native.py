from common import *
import importlib.util,shutil

def main():
 visual=STAGE/'visual-application'
 if not visual.exists():
  shutil.copytree(APP,visual,ignore=shutil.ignore_patterns('.godot'))
  archive=git('archive','--format=zip','81cd9aa','scripts','content','project.godot')
  with zipfile.ZipFile(io.BytesIO(archive))as z:z.extractall(visual)
  config=(visual/'project.godot').read_text(encoding='utf-8').replace('[application]','[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="Moonburrow-Technical-Art-PhaseIII-Visual"',1)
  (visual/'project.godot').write_text(config,encoding='utf-8')
 spec=importlib.util.spec_from_file_location('existing_viewport_helper',visual/'tools/viewport_review.py');m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
 m.ROOT=visual;m.DESKTOP='MoonburrowPhaseIIIReview';m.GODOT=engine()
 # Font import artifacts are disposable fixture caches, never production inputs.
 # Reuse the exact engine/source-matching cache to avoid the known cold font bug.
 imported=ENGINEERING/'.godot/imported';dest=visual/'.godot/imported';dest.mkdir(parents=True,exist_ok=True)
 for font in ['nunitosans.ttf','cormorantgaramond.ttf']:
  assert sha(visual/'assets/fonts'/font)==sha(ENGINEERING/'assets/fonts'/font)
  for p in imported.glob(font+'-*'):
   if p.suffix in ['.fontdata','.md5']:shutil.copyfile(p,dest/p.name)
 log=STAGE/'native-import.log'
 code=m.run_hidden([engine(),'--editor','--import','--path',visual,'--audio-driver','Dummy','--log-file',log],120)
 assert code==0,(code,log.read_text(encoding='utf-8',errors='replace')[-1500:])
 shutil.copyfile(Path(__file__).with_name('ui_capture.gd'),visual/'phase3-ui.gd')
 for mode in ['live','painted']:
  folder=OUT/'application'/mode;folder.mkdir(parents=True,exist_ok=True);log=STAGE/f'ui-{mode}.log'
  code=m.run_hidden([engine(),'--path',visual,'--rendering-driver','opengl3','--audio-driver','Dummy','--log-file',log,'--script','res://phase3-ui.gd','--',str(folder),mode],150)
  text=log.read_text(encoding='utf-8',errors='replace');assert code==0 and 'SCRIPT ERROR'not in text and 'ERROR:'not in text,(code,text[-2400:])
 dump(OUT/'application-captures.json',{'source_commit':'81cd9aa','working_copy_rendered':False,'reason':'Uncommitted intake fails startup validation; see engineering handoff. Visual fixture uses committed presentation without altering engineering.','renderer':'actual native Godot UI through existing hidden-desktop helper; Windows desktop, not Android','custom_user_data':'Moonburrow-Technical-Art-PhaseIII-Visual','fixtures':'synthetic complete-v1 state and synthetic Keeper; no personal save access','images':[{'file':p.relative_to(OUT).as_posix(),'sha256':sha(p),'frame':list(Image.open(p).size)}for p in sorted((OUT/'application').rglob('*.png'))]})
 print('Isolated actual-UI captures complete, live and provisional painted catalogues.')

if __name__=='__main__':main()
