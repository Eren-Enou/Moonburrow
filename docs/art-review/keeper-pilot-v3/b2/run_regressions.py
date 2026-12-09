"""Use the unchanged shared suite/Phase B isolation helper, preserve B evidence."""
from pathlib import Path
import importlib.util

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[3]
spec=importlib.util.spec_from_file_location('art_host_checks',HERE.parent/'run_isolated_checks.py')
module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
module.OUT=HERE
module.STAGE=ROOT/'.tools/art-work/v3/b2/host-regression'

if __name__=='__main__':module.main()
