import urllib.request,xml.etree.ElementTree as E,zipfile,io
from pathlib import Path
base='https://dl.google.com/android/repository/'
root=E.fromstring(urllib.request.urlopen(base+'repository2-1.xml').read())
out=Path('.tools/android-sdk');out.mkdir(parents=True,exist_ok=True)
for package in root.findall('remotePackage'):
 name=package.attrib['path']
 if name not in ['platform-tools','build-tools;35.0.0','platforms;android-35']:continue
 target=out/Path(name.replace(';','/'))
 if target.exists():continue
 archives=package.find('archives')
 for archive in archives.findall('archive'):
  host=archive.findtext('host-os')
  if host not in [None,'windows']:continue
  url=archive.find('complete').findtext('url')
  print('Downloading',name,url,flush=True)
  data=urllib.request.urlopen(base+url).read()
  with zipfile.ZipFile(io.BytesIO(data)) as z:
   top=z.namelist()[0].split('/')[0]
   temp=out/('_unpack_'+name.replace(';','_'))
   z.extractall(temp)
   target.parent.mkdir(parents=True,exist_ok=True)
   (temp/top).rename(target)
   temp.rmdir()
  print('Installed',target,flush=True)
  break
