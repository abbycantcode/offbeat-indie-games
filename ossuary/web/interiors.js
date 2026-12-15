'use strict'
// Panel controls are HTML for keyboard focus, pointer lock release and multi-touch.
const instructions=[
 'Open valves totalling exactly 9 bar.',
 'Point all three dials up. Each turn also moves the dial on its right.',
 'Find row 09, drawer 3. Wheels turn from 9 back to 0.',
 'Call each bed in the order on the night chart.',
 'Light every pod. Each switch also flips its neighbours.',
 'Give every chamber two bars. Each valve sends one bar to the next, looping back to I.'
]
const pinDrawing=[
 '<circle cx="24" cy="24" r="18"/><circle cx="24" cy="24" r="5"/><path d="M24 6v13m0 10v13M6 24h13m10 0h13"/>',
 '<circle cx="24" cy="24" r="19"/><path d="M24 33V10m-6 6 6-6 6 6M5 24h3m32 0h3M24 40v3"/>',
 '<rect x="8" y="4" width="32" height="40" rx="3"/><text x="24" y="34" fill="currentColor" stroke="none" text-anchor="middle" font-size="29"></text>',
 '<path d="M5 34h38V23H21v-4H11M5 12v28m38-6v6M28 13h12M34 7v12"/>',
 '<path d="M24 41C2 34 19 13 24 5c5 8 22 29 0 36ZM24 24v17m-6-13 6 5 6-5"/>'
]
let instrumentState=''
function exitPanel(){
 if(!active||!rail.state?.panel)return
 lock()
 send(rail.state.cleared?'ok':'leave')
}
function showPanel(s){
 const i=s.station,v=s.values,ok=s.cleared
 const current=[i,v.join(','),ok,s.feedback].join('|')
 if(current===instrumentState)return
 instrumentState=current
 const panel=$('interlock')
 panel.classList.toggle('solved',ok)
 text('ident','0'+(i+1)+'   /   '+s.room)
 text('circuit',ok?'Online':'Interlock')
 text('problem',ok?(i===5?'Intake Hall open':'Line restored'):s.goal)
 $('console').setAttribute('aria-label',$('problem').textContent)
 text('clue',ok?(i===5?'The Kiln Host guards the last track. Enter the intake hall when ready.':'The cab is unlocked. Search the remaining rooms or follow the diamond back.'):instructions[i])
 const labels=[['1 bar','3 bar','4 bar','6 bar'],['I','II','III'],['Row ×10','Row ×1','Drawer'],['Bed 1','Bed 2','Bed 3','Bed 4'],['I','II','III','IV'],['I','II','III','IV']][i]
 const lit=(k)=>[v[k]===1,v[k]===0,v[k]===s.file_number[k],v.includes(k),v[k]===1,v[k]===2][i]
 const pins=$('instrument')
 if(pins.dataset.station!==String(i)){
  pins.dataset.station=i
  pins.replaceChildren()
  labels.forEach((label,k)=>{
   const button=document.createElement('button')
   button.dataset.pin=k
   button.innerHTML='<kbd>'+(k+1)+'</kbd>'+(i===5?'<span class="heat"><b></b><b></b><b></b><b></b></span>':'<svg viewBox="0 0 48 48">'+pinDrawing[i]+'</svg>')+'<span>'+label+'</span>'
   button.onclick=()=>send('pin'+k)
   pins.appendChild(button)
  })
 }
 Array.from(pins.children).forEach((el,k)=>{
  el.classList.toggle('lit',lit(k))
  el.disabled=ok
  el.setAttribute('aria-pressed',String(lit(k)))
  if(i===2){
   el.querySelector('svg text').textContent=v[k]
   el.setAttribute('aria-label',labels[k]+' '+v[k])
  }
  if(i===1){
   el.querySelector('svg').style.transform='rotate('+v[k]*90+'deg)'
   el.setAttribute('aria-label',labels[k]+' '+['up','right','down','left'][v[k]])
  }
  if(i===5){
   el.querySelectorAll('b').forEach((b,n)=>b.classList.toggle('filled',n<v[k]))
   el.setAttribute('aria-label',labels[k]+' '+v[k]+' bars')
  }
 })
 let status=s.feedback
 if(!ok){
  if(i===0)status='Pressure   '+v.reduce((sum,val,n)=>sum+val*[1,3,4,6][n],0)+' / 9 bar'
  if(i===1)status='Aligned   '+v.filter(n=>!n).length+' / 3'
  if(i===2)status='Row  '+v[0]+v[1]+'  /  Drawer  '+v[2]
  if(i===3){
   const order=s.chart.split('')
   status=(s.feedback?'Miss  /  ':'Chart  /  ')+order.map((n,k)=>k===v.length?'['+n+']':n).join(' · ')
  }
  if(i===4)status='Lit   '+v.filter(Boolean).length+' / 4'
  if(i===5&&!status)status='Flow   I → II → III → IV → I'
 }
 text('signal',status)
 $('restart').hidden=ok
 $('restart').querySelector('span').textContent='Reset'
 $('restart').onclick=()=>send('reset')
 $('disconnect').innerHTML=ok?'<kbd>E</kbd> Continue':'<kbd>Esc</kbd> Disconnect'
 $('disconnect').onclick=exitPanel
}
function drawSurvey(s){
 const g=$('routeMap').getContext('2d')
 g.clearRect(0,0,224,224)
 // All plans are seven bays across, with the platform along the lower edge.
 const [u,v,a]=s.local
 for(const [x,z,token] of s.map){
  const left=7+x*30,top=187-z*30
  g.fillStyle='rgba(93,151,141,.51)'
  g.fillRect(left,top,29,29)
  if(token!=='.'&&!(token==='P'&&s.cleared)){
   g.fillStyle=token===s.token?'#ffae58':'#cef8e3'
   g.font='bold 22px Code,monospace'
   g.textAlign='center'
   g.fillText(({A:'+',F:'F',T:'T',S:'↓',P:'◇',X:'X',K:'#'})[token],left+15,top+22)
  }
 }
 g.save()
 g.translate(7+30*u,217-30*v);g.rotate(-a)
 g.beginPath();g.moveTo(0,-15);g.lineTo(-10,12);g.lineTo(0,7);g.lineTo(10,12);g.closePath()
 g.lineWidth=4;g.strokeStyle='#102524';g.stroke();g.fillStyle='#fff6ce';g.fill()
 g.restore()
}
function drawWing(s){
 if(s.panel&&$('console').hidden){
  clearInput()
  if(document.pointerLockElement)document.exitPointerLock()
 }
 body.classList.toggle('operating',s.panel)
 $('console').hidden=!s.panel
 if(s.panel){showPanel(s);return}
 instrumentState=''
 setKey('lamp',s.walk,'Flashlight',s.light+'%')
 const torch=$('torch')
 torch.classList.toggle('lit',s.lamp)
 torch.classList.toggle('low',s.light<=17)
 torch.setAttribute('aria-pressed',String(s.lamp))
 torch.style.setProperty('--charge',s.light+'%')
 $('routeMap').hidden=!s.map
 if(s.map){
  drawSurvey(s)
  text('awareness',s.contact?'Roots  −'+s.contact+' HP/s  ·  Move':s.tearing?'Wall breaking':s.danger?'Evade':s.rush>0?'Nest stirred':s.stalk?'They heard you':s.guards?'Root damage −'+s.guards+'  ·  '+s.found+'/3 finds':s.found+'/3 finds  ·  '+s.tags+'/6 tags')
 }
 $('awareness').classList.toggle('infected',!!(s.contact||s.tearing))
 $('memo').hidden=!s.memo
 if(s.memo)text('memo',s.memo)
 $('bossHUD').hidden=!s.boss
 if(s.inArena){
  $('awareness').hidden=true
  $('enemyLife').hidden=true
  btns.p.hidden=true
 }
 if(!s.boss)return
 text('phaseNum',['','I','II','III'][s.cycle]+'  /  III')
 $('bossTrack').firstElementChild.style.width=s.bossHP*100/s.maxBoss+'%'
 $('bossTrack').setAttribute('aria-valuenow',s.bossHP)
 const danger=s.warn&&s.impactIn>0&&!s.safe
 $('bossHUD').classList.toggle('warning',danger)
 let cue=s.attack
 if(s.warn){
  if(!s.impactIn)cue='Shell closed'
  else if(s.attack==='Pulse')cue=s.impactIn>.64?'Pulse  ·  Ready':'Jump now'
  else cue=s.safe?'Spores  ·  Clear':'Spores  ·  Move away'
 }
 text('telegraph',cue)
}
