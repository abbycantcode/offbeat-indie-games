'use strict'
const $=id=>document.getElementById(id),body=document.body,canvas=$('world')
const mobile=matchMedia('(pointer:coarse)').matches||navigator.maxTouchPoints>0
body.classList.toggle('touch',mobile)
let view='home',from='home',loaded=false,booted=false,active=false,drag=false,stickId=null,lookId=null,stickMid
let nextAction='start',started=false
let sx=0,sy=0,dx=0,dy=0,lastX=0,lastY=0,actions=[],keys={}
let reelPlaying=false,filmMode=''
const reduceMotion=matchMedia('(prefers-reduced-motion: reduce)')
$('motion').checked=!reduceMotion.matches
function film(mode,u=0,opacity=0,name=''){
 const box=$('cinema'),arriving=mode==='arrival'
 if(mode!==filmMode){
  filmMode=mode
  box.hidden=!mode
  box.dataset.mode=mode
  body.classList.toggle('transmission',!!mode&&!arriving)
  body.classList.toggle('arriving',arriving)
  text('cut',arriving?(name==='West Bank'?'Skip':mobile?'Leave cab':'E   Leave cab'):mobile?'Skip':'Esc   Skip')
  const stop=$('stopName')
  const index=name==='West Bank'?6:rail.state?.station||0
  stop.querySelector('small').textContent=arriving?'0'+(index+1)+'   /   '+((index+1)*192).toString().padStart(4,'0')+' M':'WEST BANK    /    LAST DEPARTURE'
  stop.querySelector('strong').textContent=name
  mix.scene()
 }
 if(!mode)return
 box.style.setProperty('--fade',mode==='credits'?Math.max(0,(u-.78)/.22):opacity)
 box.style.setProperty('--travel',u)
}
function send(key){if(active)actions.push(key)}
function clearInput(){
 fireId=aimId=null;zoom=fast=false;btns.attack.classList.remove('pressed')
 keys={};dx=dy=sx=sy=0;lookId=stickId=null;drag=false;actions=[]
 $('stick').firstElementChild.style.transform=''
}
function size(){
 const max=$('low').checked?760:mobile?960:1440
 const ratio=Math.min(1.25,devicePixelRatio,max/innerWidth,950/innerHeight)
 canvas.width=Math.round(innerWidth*ratio);canvas.height=Math.round(innerHeight*ratio)
 $('weather').width=innerWidth;$('weather').height=innerHeight
}
function show(name){
 view=name
 document.querySelectorAll('section').forEach(s=>s.hidden=s.id!==name)
 body.classList.toggle('panel',['settings','manual','ledger','loading','ending','stop','replace','discard'].includes(name))
 body.classList.toggle('play',name==='game')
 body.classList.toggle('paused',from==='stop'&&name!=='game')
 $('hud').hidden=name!=='game'
}
function lock(){
 canvas.focus({preventScroll:true})
 if(mobile){if(!document.fullscreenElement&&!document.webkitFullscreenElement)fullscreen();return}
 if(!document.pointerLockElement){
  try{canvas.requestPointerLock?.()?.catch(()=>{})}catch{}
 }
}
function fullscreen(){
 try{
  if(document.fullscreenElement||document.webkitFullscreenElement){
   if(document.exitFullscreen)document.exitFullscreen()?.catch(()=>{})
   else document.webkitExitFullscreen?.()
  }else if(document.documentElement.requestFullscreen)document.documentElement.requestFullscreen()?.catch(()=>{})
  else document.documentElement.webkitRequestFullscreen?.()
 }catch{}
}
function play(action){
 clearInput()
 if(action){mix.hush();$('caption').textContent='';$('notice').textContent='';actions.push(action)}
 active=true
 show('game')
 mix.load();mix.hold(false);mix.scene()
}
function release(){
 active=false
 clearInput()
 if(document.pointerLockElement)document.exitPointerLock()
 mix.scene()
}
function title(){
 reelPlaying=false
 film('')
 release()
 from='home'
 started=false
 journal.preview()
 show('home')
 mix.hush()
 $('cabin').hidden=true
 $('damage').style.opacity='0'
}
function saveNow(){
 if(started&&rail.saveNow)rail.saveNow()
 $('savedStatus').textContent=journal.error||'Autosaved on this device'
 $('savedStatus').classList.toggle('failed',!!journal.error)
}
function pause(){
 if(!active)return
 if(reelPlaying){send('skip');mix.hush();return}
 mix.hold(true)
 saveNow()
 release()
 from='stop'
 const s=rail.state
 $('status').textContent=s?s.name+'   /   '+s.goal:'The Ossuary Line'
 show('stop')
}
function start(action){
 nextAction=action
 started=false
 reelPlaying=action==='reel'
 mix.load()
 if(!reelPlaying)lock()
 else rail.state=null
 if(booted){play(action);return}
 show('loading')
 $('bar').value=7
 if(loaded)return
 loaded=true
 const game=new Engine({canvas,executable:'line',canvasResizePolicy:0,focusCanvas:false,ensureCrossOriginIsolationHeaders:false,gdextensionLibs:[],onProgress(n,t){if(t)$('bar').value=Math.min(96,7+89*n/t)}})
 game.startGame().catch(e=>{
  $('loading').querySelector('p').textContent='Unable to start WebGL 2. '+(e.message||e)
  $('reload').hidden=false
  release()
 })
}
function bind(id,fn){$(id).onclick=fn}
bind('begin',()=>journal.exists?show('replace'):start('start'))
bind('continue',()=>{if(journal.entry)start('continue')})
bind('overwrite',()=>start('start'))
bind('keep',title)
bind('stay',()=>show('stop'))
bind('leave',title)
journal.preview()
window.addEventListener('storage',()=>{if(view==='home')journal.preview()})
bind('reload',()=>location.reload())
bind('film',()=>start('reel'))
bind('cut',()=>send(reelPlaying?'skip':'e'))
bind('guide',()=>show('manual'))
bind('crewLog',()=>show('ledger'))
bind('manualPause',()=>show('manual'))
bind('options',()=>show('settings'))
bind('setPause',()=>show('settings'))
bind('resume',()=>{if(!rail.state?.panel)lock();play()})
bind('pause',pause)
bind('quit',()=>{
 saveNow()
 if(journal.dirty)show('discard')
 else title()
})
bind('return',title)
bind('again',()=>{lock();play(rail.state.phase==='won'?'start':'retry')})
bind('audio',mix.mute)
bind('full',fullscreen)
bind('rotateTap',fullscreen)
$('volume').oninput=mix.gain
$('low').onchange=size
document.querySelectorAll('.back').forEach(b=>b.onclick=()=>show(from))
document.querySelectorAll('nav').forEach(nav=>{
 for(const b of nav.children)b.onpointerenter=()=>{
 
  for(const el of nav.children)el.classList.toggle('chosen',b===el)
 }
})
let aimId=null,aimStart=0,wasZoom=false,fast=false,fireId=null,zoom=false,fireX=0,fireY=0
for(const b of document.querySelectorAll('[data-key]')){
 const action=b.dataset.key
 b.onclick=e=>{
  if(e.detail!==0||!active)return
  if(action==='aim')zoom=!zoom
  else send(action)
 }
}
window.addEventListener('keydown',mix.load,{once:true})
window.addEventListener('pointerdown',e=>{
 mix.load()
 const b=e.target.closest('button')
 if(b&&!b.dataset.key)mix.cue('click')
 if(!active||rail.state?.panel)return
 if(b&&!b.dataset.key)return
 const action=b?.dataset.key
 if(action){
  e.preventDefault()
  b.setPointerCapture(e.pointerId)
  if(action==='aim'){
   aimId=e.pointerId;aimStart=performance.now();wasZoom=zoom;zoom=true
   return
  }
  if(action!=='attack'){send(action);return}
 }
 if(reelPlaying)return
 if(!mobile){drag=true;lock();mouseButtons(e.buttons);return}
 if(action==='attack'&&rail.state?.walk){
  fireId=e.pointerId
  fireX=e.clientX;fireY=e.clientY
  send('attack')
  btns.attack.classList.add('pressed')
  return
 }
 if(!mobile)return
 if(rail.state?.walk&&e.clientX<innerWidth*.38&&stickId===null){
  stickId=e.pointerId
  const r=$('stick').getBoundingClientRect()
  stickMid=[r.left+r.width*.5,r.top+r.height*.5,r.width*.37]
  stick(e)
 }else if(lookId===null){
  lookId=e.pointerId
  lastX=e.clientX;lastY=e.clientY
 }
},true)
// A mouse has one pointer, even with multiple buttons depressed. Keep the
// two button lifetimes independent while the user holds focus and fires.
function mouseButtons(mask){
 if(mobile||!active||!rail.state?.walk||rail.state.panel)return
 zoom=!!(mask&2)
 if(mask&1){
  if(fireId!=='mouse')send('attack')
  fireId='mouse'
 }else fireId=null
}
for(const event of ['mousedown','mouseup']){
 window.addEventListener(event,e=>{
  if(!e.target.closest('button'))mouseButtons(e.buttons)
 },true)
}
function stick(e){
 const ax=(e.clientX-stickMid[0])/stickMid[2],ay=(e.clientY-stickMid[1])/stickMid[2],l=Math.max(1,Math.hypot(ax,ay))
 fast=ay<-.82&&l>1.72
 sx=ax/l;sy=-ay/l
 $('stick').firstElementChild.style.transform='translate('+sx*stickMid[2]+'px,'+-sy*stickMid[2]+'px)'
}
function end(e){
 if(e.pointerId===aimId){
  zoom=e.type!=='pointercancel'&&performance.now()-aimStart<230?!wasZoom:false
  aimId=null
 }
 if(e.pointerId===fireId){fireId=null;btns.attack.classList.remove('pressed')}
 if(!mobile)mouseButtons(e.type==='pointercancel'?0:e.buttons)
 drag=false
 if(e.pointerId===stickId){sx=sy=0;fast=false;stickId=null;$('stick').firstElementChild.style.transform=''}
 if(e.pointerId===lookId)lookId=null
}
window.addEventListener('pointerup',end,true)
window.addEventListener('pointercancel',end,true)
window.addEventListener('pointermove',e=>{
 if(!active||rail.state?.panel)return
 if(mobile){
  if(fireId===e.pointerId){
   dx+=(e.clientX-fireX)*1.96;dy+=(e.clientY-fireY)*1.76
   fireX=e.clientX;fireY=e.clientY
  }
  if(stickId===e.pointerId)stick(e)
  if(lookId===e.pointerId){
   dx+=(e.clientX-lastX)*2.42;dy+=(e.clientY-lastY)*2.12
   lastX=e.clientX;lastY=e.clientY
  }
 }else if(document.pointerLockElement||drag){
  if(e.button>=0)mouseButtons(e.buttons)
  dx+=e.movementX;dy+=e.movementY
 }
},true)
document.addEventListener('pointerlockchange',()=>{if(!document.pointerLockElement&&!mobile&&active&&!rail.state?.panel)pause()})
window.addEventListener('keydown',e=>{
 const k=e.key.toLowerCase()
 if(active&&reelPlaying){if(['escape','enter',' '].includes(k)){e.preventDefault();send('skip')}return}
 if(active&&rail.state?.panel){
  if(e.altKey||e.metaKey||e.ctrlKey)return
  e.preventDefault()
  if(e.repeat)return
  if(['e','enter','escape'].includes(k))exitPanel()
  else if(k==='r')send('reset')
  else if(/^[1-4]$/.test(k))send('pin'+(Number(k)-1))
  return
 }
 if(k==='escape'&&!e.repeat){
  if(active)pause()
  else if(view==='replace')title()
  else if(view==='discard')show('stop')
  else if(['manual','settings','ledger'].includes(view))show(from)
  return
 }
 if(active){
  if(e.metaKey||e.altKey)return
  if(k==='j'&&!e.repeat){rail.crew();e.preventDefault();return}
  keys[k]=true
  if(!e.repeat){
   if(k==='tab')pause()
   if(['e','f','q','r','c','1','2','3','g','h','p','b'].includes(k))send(k)
   if(k===' ')send('jump')
   if(k==='control')send('c')
   if(k==='x')send('swap')
  }
  e.preventDefault()
 }else{
  const nav=$(view)?.querySelector('nav')
  if(!nav)return
  if(k==='enter'&&document.activeElement.tagName!=='BUTTON'){nav.querySelector('.chosen').click();e.preventDefault()}
  if(k==='arrowdown'||k==='arrowup'){
   const buttons=[...nav.children].filter(b=>!b.hidden),idx=buttons.indexOf(nav.querySelector('.chosen'))
   const b=buttons[(idx+(k==='arrowup'?-1:1)+buttons.length)%buttons.length]
   b.onpointerenter();b.focus();e.preventDefault()
  }
 }
},true)
window.addEventListener('keyup',e=>{delete keys[e.key.toLowerCase()]},true)
window.addEventListener('wheel',e=>{if(active&&rail.state?.walk&&!rail.state.panel&&Math.abs(e.deltaY)>5)send('swap')})
window.addEventListener('blur',pause)
window.addEventListener('pagehide',pause)
document.addEventListener('visibilitychange',()=>{if(document.hidden)pause()})
function resize(){size();if(innerWidth<innerHeight)pause()}
window.addEventListener('resize',resize)
window.addEventListener('contextmenu',e=>e.preventDefault())
size()
const btns=Object.fromEntries([...document.querySelectorAll('[data-key]')].map(b=>[b.dataset.key,b]))
function icon(k,id){
 const use=btns[k].querySelector('use')
 if(use.getAttribute('href')!=='#'+id)use.setAttribute('href','#'+id)
}
function setKey(k,show,label='',amount=null){
 const b=btns[k]
 b.hidden=!show
 if(!show)return
 if(label){
  b.setAttribute('aria-label',label)
  const el=b.querySelector('span')
  if(el&&el.textContent!==label)el.textContent=label
 }
 if(amount!==null){
  const el=b.querySelector('small')
  if(el.textContent!==String(amount))el.textContent=amount
 }
}
function combat(s){
 const w=s.walk,knife=s.weapon===1,waiting=s.job!==''
 if(!w||knife)zoom=false
 $('slots').hidden=!w
 $('awareness').hidden=!w
 const vital=$('vitals')
 vital.classList.toggle('low',s.hp<=35)
 vital.classList.toggle('injured',s.hp<100)
 text('health',s.hp)
 vital.querySelector('b').style.width=s.hp+'%'
 vital.querySelector('i').setAttribute('aria-valuenow',s.hp)
 text('awareness',s.danger?'Evade':s.rush>0?'More incoming':s.alive+' hostile'+(s.alive===1?'':'s')+(s.warden?'  /  '+s.warden+' Warden'+(s.warden>1?'s':''):''))
 text('mag',s.mag);text('reserve',' / '+s.reserve)
 btns[1].classList.toggle('selected',knife)
 btns[2].classList.toggle('selected',s.weapon===0)
 const choir=s.weapon===3
 btns[3].hidden=!s.choir
 btns[3].classList.toggle('selected',choir)
 btns[3].classList.toggle('empty',s.rounds===0)
 $('slots').classList.toggle('expanded',s.choir)
 text('rounds',s.rounds);text('stockpile',' / '+s.stockpile)
 btns[2].classList.toggle('empty',s.mag===0)
 setKey('b',w&&s.weapon===0)
 btns.b.classList.toggle('selected',s.pair)
 btns.b.setAttribute('aria-pressed',String(s.pair))
 btns.b.querySelector('span').textContent=s.pair?'Burst':'Single'
 btns.b.querySelector('kbd').textContent=mobile?(s.pair?'2':'1'):'B'
 const supply=s.small+s.large
 setKey('h',w||supply>0,'Use syringe',supply)
 btns.h.classList.toggle('active',s.job==='heal')
 btns.h.classList.toggle('potent',s.large>0)
 setKey('e',!!s.action,s.action)
 setKey('f',s.phase==='ride',s.aux?'Battery':'Fire coal')
 setKey('patch',!w&&s.hull<100&&s.scrap>0,'Patch · '+s.scrap)
 setKey('p',w,'Throw lure',s.cans)
 setKey('c',w,'Toggle crouch')
 setKey('r',w&&!knife,'Reload')
 setKey('g',w&&s.near,'Collect syringe',s.stock)
 setKey('jump',w)
 setKey('attack',w,knife?'Slash':'Shoot')
 setKey('aim',w&&!knife)
 btns.c.classList.toggle('active',s.crouch)
 btns.r.classList.toggle('active',(choir?s.rounds===0:s.mag<(s.pair?2:1))||s.job==='reload')
 btns.aim.classList.toggle('active',s.aim)
 icon('e',s.phase==='ride'?(s.action==='Brake'?'stopper':'go'):'hand')
 icon('f',s.aux?'power':'coal')
 icon('attack',knife?'blade':'fire')
 const ret=$('reticle')
 ret.style.setProperty('--cross',1+s.kick*1.6+s.slash*.4+(s.jump>.1?.42:0))
 ret.classList.toggle('locked',s.target>0)
 ret.classList.toggle('optic',s.focus>.8&&!knife&&!waiting)
 $('impact').hidden=!(w&&s.mark>0)
 $('impact').classList.toggle('critical',s.critical)
 text('impact',(s.critical?'Crown  ':'')+s.power)
 $('enemyLife').classList.toggle('warden',s.big)
 $('shotFX').classList.toggle('toxic',s.fumes)
 $('shotFX').style.opacity=s.fumes?.55:s.kick*s.kick
 $('confirm').hidden=!(w&&s.mark>0)
 $('confirm').classList.toggle('kill',s.fatal)
 $('enemyLife').hidden=!(s.target>0&&w)
 $('enemyLife').firstElementChild.style.width=100*s.target+'%'
 $('progress').hidden=!waiting
 if(waiting){
  const name={heal:'Healing',collect:'Taking syringe',reload:'Reloading'}[s.job]
  $('progress').querySelector('span').textContent=name+'  '+Math.floor(s.progress*100)+'%'
  $('progress').style.setProperty('--pct',s.progress*100+'%')
 }
}
function text(id,str){
 if($(id).textContent!==str)$(id).textContent=str
}
function update(s){
 const w=s.walk, pct=Math.round(s.tide*100)
 body.classList.toggle('walking',w)
 body.classList.toggle('danger',s.noise>62||s.alert||s.tide>.8||s.rush>0)
 $('cabin').hidden=w
 $('damage').style.opacity=s.hit
 $('needle').style.transform='rotate('+(-124+s.speed*16)+'deg)'
 $('radioLamp').style.opacity=s.aux?'1':'0'
 text('platform','0'+(1+s.station)+'  /  '+(s.room||s.name)+(w?'':'    ·    '+Math.ceil(s.distance)+' m'))
 text('goal',s.goal)
 text('hull','Hull '+Math.ceil(s.hull)+'%')
 text('tide','Tide '+pct+'%')
 text('speed',Math.round(s.speed*3.6)+' km/h')
 text('battery',Math.ceil(s.charge)+'% cell   /   '+s.fuel.toFixed(1)+' coal')
 text('noise',(s.aux?'AUX':'BAT')+'  ·  Noise '+Math.round(s.noise)+'%')
 text('pack',(s.alert?'Hunted':s.crouch?'Crouched':s.running?'Running':'Quiet')+'  ·  '+s.kills+' down')
 text('notice',s.note)
 $('marker').hidden=!w||s.boss||!!s.action&&(!s.loot||s.loot===s.token)
 $('reticle').hidden=!w
 if(w){
  const m=$('marker')
  m.style.left=Math.min(93,Math.max(7,s.x*100))+'%'
  const inSight=Math.abs(s.x-.5)<.067
  const ceiling=inSight?(s.focus>.4?32:s.target>0?38:42):68
  m.style.top=Math.min(ceiling,Math.max(25,s.y*100))+'%'
  m.querySelector('span').textContent=(s.x<.07?'◀ ':'')+Math.ceil(s.distance)+' m'+(s.x>.93?' ▶':'')
 }
 combat(s)
 drawWing(s)
 mix.scene()
 for(const n of s.events)mix.cue(n)
 if(s.phase==='dead'||s.phase==='won'){
  release()
  if(s.phase==='won')mix.cue(s.tags===6?'crew':'clear')
  from='ending'
  $('ending').querySelector('h2').textContent=s.phase==='won'?'West Bank':'Line severed'
  $('ending').querySelector('p').textContent=s.note
  text('again',s.phase==='won'?'New journey':s.boss?'Retry intake':'Retry leg')
  show('ending')
 }
}
window.rail={
 get live(){return active},
 film,endCinema:title,cue:mix.cue,effect:mix.effect,silence:mix.hush,
 pauseGame:pause,
 resumeGame(){if(view==='stop')play()},
 guide(){pause();show('manual')},
 crew(){pause();show('ledger')},
 ledger(json){
  const rows=JSON.parse(json)
  text('recovered',rows.filter(row=>row[1]).length+' / 6 tags recovered')
  $('crewList').replaceChildren(...rows.map(([stop,who,record])=>{
   const row=document.createElement('li')
   for(const value of [stop,who||'Missing',record]){
    const el=document.createElement('span')
    el.textContent=value
    row.append(el)
   }
   return row
  }))
 },
 record(data){journal.record(data)},
 finishRun(){journal.finish()},
 invalidSave(){title();journal.invalid()},
 boot(){booted=true;play(nextAction);if(innerWidth<innerHeight)pause()},
 read(){
  const f=Number($('sens').value)*.000029
  const key=k=>keys[k]?1:0
  const packet=JSON.stringify({quality:$('low').checked?0:1,motion:$('motion').checked,arrivals:$('arrivals').checked,journey:actions.includes('continue')?journal.entry:undefined,fire:fireId!==null,aim:zoom,touch:mobile,run:fast||!!key('shift'),x:sx+key('d')-key('a'),y:sy+key('w')-key('s'),a:actions,dx:dx*f+(key('arrowright')-key('arrowleft'))*.038,dy:dy*f+(key('arrowdown')-key('arrowup'))*.03})
  dx=dy=0;actions=[]
  return packet
 },
 draw(json){const s=JSON.parse(json);started=true;this.state=s;update(s)}
}
const ctx=$('weather').getContext('2d')
const drops=Array.from({length:mobile?110:270},(_,i)=>[Math.random(),Math.random(),Math.random(),i%6===0])
let prev=0
function rain(now){
 requestAnimationFrame(rain)
 if(now-prev<32)return
 const dt=Math.min(.075,(now-prev)/1000);prev=now
 const w=innerWidth,h=innerHeight
 ctx.clearRect(0,0,w,h)
 if(reduceMotion.matches||!$('motion').checked||filmMode)return
 if(active&&rail.state?.interior){
  const s=rail.state
  if(s.panel)return
  const amount=Math.floor((mobile?34:60)*(1+s.bloom))
  for(let i=0;i<amount;i++){
   const d=drops[i],r=d[2]
   d[0]=(1+d[0]+dt*(.004+.006*r)*Math.cos(i+now*.0006))%1
   d[1]=(1+d[1]-dt*(.006+.012*r))%1
   const illumination=s.lamp?Math.max(0,1-Math.hypot((d[0]-.5)*w/h,d[1]-.52)*3):0
   const alpha=(.14+.11*Math.sin(i+now*.001)+illumination*.66)*(.32+.68*r)
   ctx.fillStyle='rgba(235,225,176,'+alpha+')'
   const length=(.65+r*1.9)*Math.min(1.4,h/625)
   ctx.fillRect(d[0]*w,d[1]*h,length,length*1.2)
  }
  return
 }
 ctx.beginPath()
 for(const d of drops){
  const scale=d[2]
  if(d[3]){
   d[1]=(d[1]+1-dt*(.012+.023*scale))%1;d[0]=(d[0]+dt*.009)%1
   const x=d[0]*w,y=d[1]*h
   ctx.fillStyle=(active?'rgba(147,255,218,':'rgba(255,171,84,')+(.39+Math.sin(now*.002+x)*.33)+')'
   ctx.fillRect(x,y,scale*2.6+.65,scale*2.6+.65)
  }else{
   d[0]=(1+d[0]-.071*dt)%1;d[1]=(d[1]+dt*(.62+scale*.9))%1
   ctx.moveTo(d[0]*w,d[1]*h);ctx.lineTo(d[0]*w-1.4,d[1]*h+4+scale*17)
  }
 }
 ctx.strokeStyle=active?'#d3f6ff21':'#d5f3f31c';ctx.lineWidth=.72;ctx.stroke()
}
requestAnimationFrame(rain)
