"""Archive selected original generations without editing their pixels."""
from pathlib import Path
import hashlib,json,shutil

ROOT=Path(__file__).resolve().parents[4]
T=ROOT/'assets/keepers/pilot-v3/b3f/templates'
def main():
 T.mkdir(parents=True,exist_ok=True)
 entries=json.loads((ROOT/'.tools/art-work/v3/b3f_sources.json').read_text())
 prompt_file=ROOT/'docs/keeper_v3_art_prompts.json';prompts=json.loads(prompt_file.read_text())
 source_root=Path.home()/'.codex/generated_images/01a25276-5c27-7111-8e5f-048f4683ca19'
 files=[]
 for entry in entries:
  name=('template_'+entry['name'])if entry['name']!='marks'else'marks'
  dst=T/(name+'_source.png');shutil.copy2(source_root/entry['file'],dst)
  prompt_id='b3f_'+entry['name'];prompts[prompt_id]=entry['prompt']
  files.append({'file':dst.relative_to(ROOT).as_posix(),'sha256':hashlib.sha256(dst.read_bytes()).hexdigest(),'prompt_id':prompt_id,
    'tool_output':entry['file'],'method':'built-in image_gen; oval references B3 blank base; other face variants reference new oval; marks unreferenced'})
 prompt_file.write_text(json.dumps(prompts,indent=2)+'\n',encoding='utf-8')
 (T/'provenance.json').write_text(json.dumps({'tool':'built-in image_gen','approval':'experimental feminine-first candidate; not release approval',
  'personal_material':'none','model_seed':'not exposed by tool','files':files},indent=2)+'\n',encoding='utf-8')
 print('Archived5 unmodified source generations and exact prompts')

if __name__=='__main__':main()
