"""Publish a frozen selective package and check every resulting file byte."""
from prepare import *
import subprocess, argparse

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--game-commit',required=True)
    args=parser.parse_args()
    central=ROOT/'.tools/central-art-repository'
    branch=subprocess.check_output(['git','-C',str(central),'branch','--show-current'],text=True).strip()
    assert branch=='technical/wisp-moonwater-v2'
    prefix=Path('technical/wisp-moonwater-v2')
    review=ROOT/'docs/art-review/wisp-moonwater-v2'
    revision=subprocess.check_output(['git','rev-parse',args.game_commit],cwd=ROOT,text=True).strip()
    def frozen(path):
        return subprocess.check_output(['git','show',revision+':'+path.relative_to(ROOT).as_posix()],cwd=ROOT)
    manifest=json.loads(frozen(review/'integration-manifest.json'))
    payload={}
    for r in manifest['files']:
        p=ROOT/r['file']
        data=frozen(p)
        assert hashlib.sha256(data).hexdigest()==r['sha256']
        payload['prepared/'+p.name]=data
        data=frozen(Path(str(p)+'.import'))
        assert hashlib.sha256(data).hexdigest()==r['import_sha256']
        payload['prepared/'+p.name+'.import']=data
    for p in review.iterdir():
        if p.is_file():payload['preview/'+p.name]=frozen(p)
    for p in Path(__file__).parent.iterdir():
        if p.suffix in ('.py','.gd'):payload['recipes/'+p.name]=frozen(p)
    payload['README.md']=b'# Wisp on approved Moonwater V2\n\nCurrent development-integration package. [Claude handoff](preview/CLAUDE_HANDOFF.md), [report and previews](preview/README.md), [runtime allowlist](preview/integration-manifest.json), [approval](preview/approval.json). Five PNGs and imports are in prepared/. All three positions approved for development; final release acceptance remains separate.\n\nThis supersedes the original backdrop selection for Where the Lanterns Go. The older technical/wisp-three-position-v1 package and original paintings remain unchanged. No live app or Android testing claimed; integrate selectively.\n'
    payload['.gitattributes']=b'* text=auto eol=lf\n*.png binary\n*.jpg binary\n'
    receipt={'game_art_commit':revision,'central_branch':branch,'files':[{'path':(prefix/name).as_posix(),'sha256':hashlib.sha256(data).hexdigest()} for name,data in sorted(payload.items())],'approval':'all three V2 positions approved for development integration; final release separate','previous_package':'technical/wisp-three-position-v1 preserved unchanged'}
    payload['publication.json']=(json.dumps(receipt,indent=2)+'\n').encode()
    for name,data in payload.items():
        p=central/prefix/name
        p.parent.mkdir(parents=True,exist_ok=True)
        if p.exists():assert p.read_bytes()==data,'Refusing overwrite: '+name
        else:p.write_bytes(data)
        assert p.read_bytes()==data
    print('Frozen V2 publication checked:',len(payload),'files; game revision',revision)

if __name__=='__main__':
    main()
