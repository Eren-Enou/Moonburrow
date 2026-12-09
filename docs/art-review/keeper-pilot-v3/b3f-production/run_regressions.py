"""Run the existing isolated host suite without overwriting older art evidence."""
from pathlib import Path
import importlib.util

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('host',HERE.parent/'run_isolated_checks.py')
host=importlib.util.module_from_spec(spec);spec.loader.exec_module(host)
host.OUT=HERE
host.STAGE=host.ROOT/'.tools/art-work/v3/production/host-regression'
if __name__=='__main__':host.main()
