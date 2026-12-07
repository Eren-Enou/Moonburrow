from pathlib import Path
paths={
'home':'<path d="M6 23 24 7l18 16M11 21v20h26V21M20 41V29h9v12"/><path d="M28 13a5 5 0 1 0 6 6 4 4 0 0 1-6-6"/>',
'forage':'<path d="M7 25C8 3 40 3 41 25Q24 33 7 25ZM19 29l-3 12q8 4 16 0l-3-12"/><circle cx="17" cy="20" r="2"/><circle cx="29" cy="15" r="2"/><circle cx="34" cy="24" r="1"/>',
'craft':'<path d="M8 22h32l-3 15q-13 13-26 0ZM10 41l-3 4m31-4 3 4M6 22h36M17 15q-6-5 0-10m14 10q6-5 0-10"/><path d="m24 27 2 5 5 1-4 3 1 5-4-3-4 3 1-5-4-3 5-1Z"/>',
'grimoire':'<path d="M24 13Q14 6 5 10v29q10-4 19 3 9-7 19-3V10q-10-4-19 3v29M11 18l7 2m-7 6 7 2m12-8 7-2m-7 10 7-2"/><path d="M24 12V5"/>',
'decor':'<path d="M7 12h34M11 12v27m26-27v27M6 41h36M8 18q16 20 32 0M24 30v9"/><path d="m24 2 2 4 5 1-4 3 1 5-4-3-4 3 1-5-4-3 5-1Z"/>',
'settings':'<path d="M7 12h34M7 24h34M7 36h34"/><circle cx="17" cy="12" r="4" fill="#201C2C"/><circle cx="32" cy="24" r="4" fill="#201C2C"/><circle cx="21" cy="36" r="4" fill="#201C2C"/>'}
for name,body in paths.items():
 Path('assets/ui/'+name+'.svg').write_text('<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48"><g fill="none" stroke="#E9DFD0" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">'+body+'</g></svg>',encoding='utf8')
