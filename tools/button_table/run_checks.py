"""Sequential offline preparation and review checks; stop on any failure."""
from prepare_sources import *
import subprocess
def main():
 scripts=['build_assets.py','review.py','validate.py','verify_rebuild.py','check_godot.py','make_gallery.py','delivery_check.py']
 if '--prepared'in sys.argv:scripts=scripts[1:]
 for script in scripts:
  print('BUTTON PIPELINE:',script,flush=True)
  subprocess.run([sys.executable,str(ROOT/'tools/button_table'/script)],cwd=ROOT,check=True)
 print('BUTTON PIPELINE: complete; artistic approval and app/device validation remain separate',flush=True)
if __name__=='__main__':main()
