const [out]=process.argv.slice(7);
const evaluate=async expression=>(await send('Runtime.evaluate',{expression,awaitPromise:true,returnByValue:true})).result.value;
async function shot(name){
  await delay(220);
  const im=await send('Page.captureScreenshot',{format:'jpeg',quality:91,captureBeyondViewport:false});
  writeFileSync(out+'/'+file+'-'+name+'.jpg',Buffer.from(im.data,'base64'));
}
await send('Emulation.setEmulatedMedia',{features:[{name:'prefers-reduced-motion',value:'reduce'}]});
await evaluate('document.fonts.ready');
await evaluate('document.querySelector(".seal").focus()');
async function enter(){
  for(const type of ['keyDown','keyUp']) await send('Input.dispatchKeyEvent',{type,key:'Enter',code:'Enter',windowsVirtualKeyCode:13});
  await delay(1400);
}
await enter();
if(!await evaluate('location.hash==="#letter" && document.title==="For Daelyn" && document.querySelector("[data-stage=moonburrow]").hidden'))throw Error('Letter transition');
await shot('letter');
await evaluate('scrollTo(0,document.querySelector(".paper").offsetHeight*.45)');
await shot('middle');
await evaluate('document.querySelector(".signature").scrollIntoView({block:"center"})');
await shot('foot');
await evaluate('document.querySelector(".key").focus(); document.querySelector(".key").scrollIntoView({block:"center"})');
await shot('key');
if(!await evaluate('document.activeElement.matches(".key") && document.documentElement.scrollWidth<=innerWidth'))throw Error('Focus or overflow');
await enter();
if(!await evaluate('location.hash==="#moonburrow" && document.title==="Moonburrow"'))throw Error('Reveal transition');
await send('Page.navigate',{url:new URL('card.html',url).href});
await delay(500);
await evaluate('document.fonts.ready');
if(!await evaluate('document.querySelector(".foot svg").getBoundingClientRect().width>110'))throw Error('Missing QR');
await shot('card');
socket.close();
