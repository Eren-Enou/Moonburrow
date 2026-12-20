from common import *
import itertools,shutil

def main():
 z=package();draft=json.loads(member(z,'content/morel.draft.json'));p=json.loads(member(z,'content/presentation.json'));s=draft['scenes'][0]
 cases=[];rows=[]
 for index,values in enumerate(itertools.product(*[[o['id']for o in c['options']]for c in s['categories']])):
  arrangement={c['id']:{'option':value,'color':''}for c,value in zip(s['categories'],values)}
  for phase in ['dormant','emerge','develop','mature']:
   expected=list(s['base'])
   for c,value in zip(s['categories'],values):expected+=next(o for o in c['options']if o['id']==value).get('layers',[])
   outcome=p['outcome_by_shelter'][arrangement['shelter']['option']]
   expected+=p['phase_layers'][outcome if phase=='mature'else phase]
   expected=[{'art':l['art'],'at':l.get('at',[0,0]),'order':l.get('order',0)}for l in expected if not l['art'].endswith('/empty.png')]
   expected.sort(key=lambda l:l['order'])
   cases.append({'id':f'G{index+1:02}-{phase}','arrangement':arrangement,'phase':phase,'expected':expected,'render':index==0 or(index in [9,18]and phase=='mature')})
 dump(STAGE/'morel-jobs.json',{'tale':draft['tales'][0]['id'],'scene':s['id'],'cases':cases,'stage_phases':p['stage_picture']})
 shutil.copyfile(Path(__file__).with_name('morel_check.gd'),APP/'morel-art-check.gd')
 folder=OUT/'morel';folder.mkdir(parents=True,exist_ok=True)
 log=STAGE/'morel-selector.log'
 with log.open('w',encoding='utf-8')as f:r=subprocess.run([str(engine()),'--headless','--audio-driver','Dummy','--path',str(APP),'--script','res://morel-art-check.gd','--',str(STAGE/'morel-jobs.json'),str(OUT/'morel-selectors.json'),str(folder)],stdout=f,stderr=subprocess.STDOUT,timeout=120)
 text=log.read_text(encoding='utf-8',errors='replace');assert r.returncode==0 and 'SCRIPT ERROR'not in text and 'ERROR:'not in text,text[-4000:]
 for path in folder.glob('G*.png'):
  if not __import__('re').fullmatch(r'G\d{2}-(dormant|emerge|develop|mature)',path.stem):continue
  im=Image.open(path);save(folder/(path.stem+'-363.png'),im.resize((363,round(im.height*363/im.width)),Image.Resampling.LANCZOS))
 print(text.strip()[-500:])

if __name__=='__main__':main()
