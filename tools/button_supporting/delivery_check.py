"""Validate published local links, inventory and preservation before handoff."""
from build_foods import *
import re,subprocess

def main():
 protected();html=(REVIEW/'index.html').read_text();links=set(re.findall(r'(?:href|src)="([^"]+)"',html));checked=[]
 for link in links:
  assert '://'not in link,'gallery must remain offline'
  p=(REVIEW/link).resolve();assert p.is_relative_to(ROOT)and p.is_file(),link;checked.append(link)
 manifest=json.loads((REVIEW/'render-manifest.json').read_text());inventory=json.loads((REVIEW/'asset-manifest.json').read_text())
 assert len(list((REVIEW/'combinations').glob('*.jpg')))==108
 assert len(list((REVIEW/'mobile').rglob('*.jpg')))==48
 assert len(list(REVIEW.glob('sheet-*.jpg')))==12
 assert len(inventory['candidate_assets'])==8
 for r in inventory['candidate_assets']:assert sha(ROOT/r['file'])==r['sha256']
 for name in ['validation.json','godot-import-check.json','rebuild-check.json']:assert json.loads((REVIEW/name).read_text())['passed'],name
 assert len(json.loads((REVIEW/'godot-import-check.json').read_text())['composites'])==108
 # Every prior protected file remains both byte-identical and unchanged in Git.
 changed=subprocess.check_output(['git','diff','86d1643','--name-only','--','assets/tales/button_table','art-source/button_table','tools/button_table','docs/art-review/button-table','docs/BUTTON_TABLE_ART_STATUS.md'],cwd=ROOT,text=True)
 assert not changed,changed
 dump(REVIEW/'delivery-check.json',{'passed':True,'gallery_links_checked':len(checked),'full_gatherings':108,'contact_sheets':12,'literal_previews':48,'candidate_pngs':8,'protected_phase_i_files':312,'scope':'Offline link/artifact/inventory/preservation checks; no live integration or physical-device acceptance.'});print('DELIVERY:',len(checked),'local links;108 gatherings;8 candidates; Phase I unchanged')

if __name__=='__main__':main()
