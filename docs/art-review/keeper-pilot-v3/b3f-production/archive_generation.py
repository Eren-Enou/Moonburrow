"""Preserve selected built-in generations and exact prompts, without repainting."""
from pathlib import Path
import hashlib,json,shutil,sys

ROOT=Path(__file__).resolve().parents[4]
OUT=ROOT/'assets/keepers/pilot-v3/production-v1/source'
def main():
 entries=json.loads(Path(sys.argv[1]).read_text(encoding='utf-8'))
 OUT.mkdir(parents=True,exist_ok=True)
 prov=OUT/'provenance.json'
 data=json.loads(prov.read_text())if prov.exists()else{'tool':'built-in image_gen','status':'candidate; B3f foundation approved for development only','personal_material':'none','files':[]}
 prompt_file=ROOT/'docs/keeper_v3_art_prompts.json';prompts=json.loads(prompt_file.read_text(encoding='utf-8'))
 for e in entries:
  dest=OUT/(e['id']+'.png')
  raw=Path.home()/'.codex/generated_images/01a25276-5c27-7111-8e5f-048f4683ca19'/e['file']
  digest=hashlib.sha256(raw.read_bytes()).hexdigest()
  if dest.exists()and hashlib.sha256(dest.read_bytes()).hexdigest()!=digest:raise ValueError('Use a new source version: '+e['id'])
  shutil.copy2(raw,dest);prompts[e['id']]=e['prompt']
  record={k:v for k,v in e.items()if k!='prompt'};record.update(file=dest.relative_to(ROOT).as_posix(),tool_output=e['file'],sha256=digest)
  data['files']=[x for x in data['files']if x['id']!=e['id']]+[record]
 prov.write_text(json.dumps(data,indent=2)+'\n',encoding='utf-8')
 prompt_file.write_text(json.dumps(prompts,indent=2)+'\n',encoding='utf-8')
 print('Archived',len(entries),'sources; preserved total',len(data['files']))

if __name__=='__main__':main()
