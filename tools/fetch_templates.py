import io,urllib.request,zipfile,os
from pathlib import Path
URL='https://github.com/godotengine/godot-builds/releases/download/4.5.2-stable/Godot_v4.5.2-stable_export_templates.tpz'
class RemoteZip(io.RawIOBase):
 def __init__(self,url):
  self.url=url;self.pos=0;self.size=1353063159
 def seekable(self):return True
 def seek(self,offset,whence=0):
  self.pos=offset if whence==0 else self.pos+offset if whence==1 else self.size+offset
  return self.pos
 def tell(self):return self.pos
 def read(self,n=-1):
  if n<0:n=self.size-self.pos
  if n==0:return b''
  end=min(self.size-1,self.pos+n-1)
  req=urllib.request.Request(self.url,headers={'Range':f'bytes={self.pos}-{end}'})
  with urllib.request.urlopen(req,timeout=60) as r:
   if r.status!=206:raise RuntimeError(f'Server ignored bounded range request: {r.status}')
   data=r.read(n)
  self.pos+=len(data)
  return data
out=Path(os.environ['APPDATA'])/'Godot/export_templates/4.5.2.stable'
out.mkdir(parents=True,exist_ok=True)
with zipfile.ZipFile(RemoteZip(URL)) as z:
 for name in ['android_debug.apk','android_release.apk','windows_debug_x86_64.exe','windows_release_x86_64.exe']:
  entry=next(i for i in z.infolist() if i.filename.endswith('/'+name))
  p=out/name
  if p.exists():continue
  print(f'Downloading {name} ({entry.compress_size//1048576} MB compressed)',flush=True)
  p.write_bytes(z.read(entry))
  print(f'Installed {p}',flush=True)
