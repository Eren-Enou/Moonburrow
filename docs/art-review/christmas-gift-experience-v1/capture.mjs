// Capture the CSS viewport exactly, including widths below Edge's window minimum.
import {writeFileSync} from 'node:fs';
import {setTimeout as delay} from 'node:timers/promises';
const [port,url,file,w,h] = process.argv.slice(2);
const pages = await (await fetch('http://127.0.0.1:'+port+'/json/list')).json();
const socket = new WebSocket(pages.find(p=>p.type==='page').webSocketDebuggerUrl);
await new Promise(resolve=>socket.addEventListener('open',resolve,{once:true}));
let id=0;
const pending=new Map();
socket.onmessage=e=>{
  const message=JSON.parse(e.data);
  if(pending.has(message.id)){
    const [ok,fail]=pending.get(message.id);
    pending.delete(message.id);
    if(message.error) fail(Error(message.error.message)); else ok(message.result);
  }
};
function send(method,params={}) {
  return new Promise((ok,fail)=>{
    const key=++id;
    pending.set(key,[ok,fail]);
    socket.send(JSON.stringify({id:key,method,params}));
  });
}
await send('Emulation.setDeviceMetricsOverride',{width:+w,height:+h,deviceScaleFactor:1,mobile:+w<600});
await send('Page.navigate',{url});
for(let i=0;i<150;i++){
  const r=await send('Runtime.evaluate',{expression:'document.readyState==="complete" && !!document.querySelector(".seal")'});
  if(r.result.value) break;
  await delay(40);
}
const metrics=await send('Runtime.evaluate',{expression:'document.fonts.ready.then(()=>[innerWidth,innerHeight])',awaitPromise:true,returnByValue:true});
if(String(metrics.result.value)!==String([+w,+h])) throw Error('Unexpected CSS viewport '+metrics.result.value);
if (url.endsWith('-opening.html')) {
  const hit=await send('Runtime.evaluate',{returnByValue:true,expression:`(() => {
    const seal=document.querySelector('.seal'), r=seal.getBoundingClientRect();
    return [r.x+r.width/2,r.y+r.height/2,seal.contains(document.elementFromPoint(r.x+r.width/2,r.y+r.height/2))];
  })()`});
  const [x,y,inside]=hit.result.value;
  if(!inside) throw Error('Seal is occluded');
  await send('Input.dispatchMouseEvent',{type:'mousePressed',x,y,button:'left',clickCount:1});
  await send('Input.dispatchMouseEvent',{type:'mouseReleased',x,y,button:'left',clickCount:1});
  await delay(2300);
}
const im=await send('Page.captureScreenshot',{format:'png',captureBeyondViewport:false});
writeFileSync(file,Buffer.from(im.data,'base64'));
if (url.endsWith('-opening.html')) {
  await delay(1700);
  const end=await send('Runtime.evaluate',{expression:'location.hash'});
  if(end.result.value!=='#letter') throw Error('Seal did not reach the letter');
}
socket.close();
