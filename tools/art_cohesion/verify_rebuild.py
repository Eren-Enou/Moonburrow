"""Regenerate all prepared art and prove the pixel files remain identical."""
from common import *
from prepare import OUT,DERIVED

def main():
 paths=list(OUT.rglob('*.png'))+list(DERIVED.rglob('*.png'))+[ROOT/'assets/art-prepared/atelier-corrections-v1/blush_soft_b3h.png'];before={p:sha(p)for p in paths}
 for script in ['prepare.py','compose.py','fix_blush.py','assess.py']:
  subprocess.run([sys.executable,str(Path(__file__).with_name(script))],cwd=ROOT,check=True)
 assert all(sha(p)==digest for p,digest in before.items()),[p.name for p,digest in before.items()if sha(p)!=digest]
 for r in json.loads((REVIEW/'inbox-inventory.json').read_text(encoding='utf-8'))['records']:assert sha(ROOT/r['preserved'])==r['sha256']
 dump(REVIEW/'rebuild-check.json',{'passed':True,'reproduced_pngs':len(paths),'runtime_candidate_pngs':65,'blush_correction_pngs':1,'source_originals_unchanged':56,'method':'Rerun complete preparation including seeded invitation extraction, all recolors/projection/shadows, and bounded blush correction; compare every recorded PNG byte hash before/after. Original sources unchanged. No new generation.'});print('REBUILD:',len(paths),'PNG files reproduce exactly')

if __name__=='__main__':main()
