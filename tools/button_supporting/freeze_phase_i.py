"""Keep the complete Phase I table package immutable in this workstream."""
from inspect_brief import *
def main():
 paths=subprocess.check_output(['git','ls-tree','-r','--name-only','86d1643','--','art-source/button_table','assets/tales/button_table','docs/art-review/button-table','tools/button_table','docs/BUTTON_TABLE_ART_STATUS.md'],cwd=ROOT,text=True).splitlines()
 hashes={p:sha(ROOT/p)for p in paths};dump(REVIEW/'protected-phase-i.json',{'baseline':'86d16438805581b8afcb115ad69a1e86aa2dcb68','scope':'Complete Phase I package, including source masters, registered layers, coordinates, recipes, tools and documented evidence; local text hashes may depend on Git newline settings.','sha256':hashes})
 print('Protected',len(hashes),'Phase I files')
if __name__=='__main__':main()
