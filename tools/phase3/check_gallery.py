"""Check all local images and links in the offline review index."""
from pathlib import Path
from html.parser import HTMLParser
from urllib.parse import unquote
ROOT=Path(__file__).resolve().parents[2]
INDEX=ROOT/'docs/art-review/production-phase-iii/index.html'
class Links(HTMLParser):
 def __init__(self): super().__init__();self.links=[];self.ids=set()
 def handle_starttag(self,tag,attrs):
  d=dict(attrs)
  for key in ('src','href'):
   if key in d:self.links.append((tag,d[key]))
  if 'id'in d:self.ids.add(d['id'])
def main():
 p=Links();p.feed(INDEX.read_text(encoding='utf-8'))
 missing=[]
 for tag,url in p.links:
  if url.startswith('#'):
   if url[1:] not in p.ids:missing.append((tag,url))
  elif not (INDEX.parent/unquote(url.split('#')[0])).exists():missing.append((tag,url))
 print({'images':sum(t=='img' for t,u in p.links),'links':len(p.links),'broken':len(missing)})
 for x in missing[:30]:print('BROKEN',x)
 assert not missing
if __name__=='__main__':main()
