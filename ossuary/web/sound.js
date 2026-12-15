'use strict'
const mix=(()=>{
 let ctx,out,muted=false,voice,paused=false,captionTimer
 const voices={
  vale0:'This is Vale. The things on the platform are blind. I dropped a bolt… and every head turned.',
  vale1:'I can hear my daughter in the vents. She’s been dead for nine years.',
  vale2:'If the board at West Bank still says hold, keep driving. I’ll try the manual release.',
  platform:'If the voice on the platform sounds like me, keep walking. I’m at West Bank.',
  mill:'See those coats up there? Nobody came back to collect them. Not one.',
  bone:'My brother’s in row nine. Third drawer from the door. I wrote his name on the back.',
  ward:'Last night somebody asked for water. That ward’s been empty for twelve years.',
  glass:'I left a peach tree under the broken pane. Tell me it’s still there.',
  kiln:'If the floor starts to shake, get clear of the roots. I’ll keep this channel open.',
  home:'There you are. I can see your headlights through the rain.',
  clear:'That’s it. The line is open. Come inside.',
  crew:'You brought all six tags back. Leave mine on the hook. I’m taking the morning shift.'
 }
 const bank={},loops={},queue=[]
 const paths='rain wind hymn engine drive step static relay click hurt tin lever breath clack cantor interlock report cut crack thud seal mend slide snarl warden switcher drawer ratchet canvas stretcher matriarch warning collapse hiss rake split skitter tear choir brake howl pulse shiver storm strike undertow'.split(' ').concat(Object.keys(voices))
 const ambience=['rain','wind','hymn','engine','drive','undertow']
 function load(){
  if(ctx){if(ctx.state==='suspended')ctx.resume().catch(()=>{});return}
  ctx=new AudioContext()
  out=ctx.createGain()
  out.connect(ctx.destination)
  gain()
  for(const name of paths)fetch('sound/'+name+'.mp3').then(r=>r.arrayBuffer()).then(a=>ctx.decodeAudioData(a)).then(b=>{
   bank[name]=b
   if(ambience.includes(name)){
    loops[name]=play(name,0,true)
    scene()
   }
   if(voices[name])radio()
  }).catch(()=>{bank[name]=null;radio()})
 }
 function gain(){
  if(out)out.gain.setTargetAtTime(muted?0:Number(document.getElementById('volume').value)/100,ctx.currentTime,.035)
  document.getElementById('audio').classList.toggle('muted',muted)
 }
 function play(name,volume=.62,loop=false,rate=1,pan=0){
  if(!bank[name])return
  const src=ctx.createBufferSource(),g=ctx.createGain()
  src.buffer=bank[name];src.loop=loop;src.playbackRate.value=rate
  g.gain.value=volume;src.connect(g)
  if(pan&&ctx.createStereoPanner){
   const stereo=ctx.createStereoPanner()
   stereo.pan.value=pan;g.connect(stereo);stereo.connect(out)
  }else g.connect(out)
  src.start()
  return {g,src}
 }
 function scene(){
  if(!ctx)return
  const s=window.rail?.live?window.rail.state:null
  const film=document.body.classList.contains('transmission')
  const levels={rain:s?.interior?.028:s?.walk?.18:s?.13:0,wind:s?.28:.115,hymn:film?.32:s?.boss?.57:s?.alert?.27:0,drive:s?.speed/19||0,engine:s?.aux?.61:0,undertow:s?.interior?.39:s?.061:0}
  for(const key in loops){
   loops[key].g.gain.setTargetAtTime(levels[key]*(voice?.48:1),ctx.currentTime,.19)
   if(key==='drive')loops[key].src.playbackRate.setTargetAtTime(.54+(s?.speed||0)/22,ctx.currentTime,.13)
  }
 }
 function clearCaption(){
  document.getElementById('caption').textContent=''
  document.getElementById('filmCaption').textContent=''
 }
 function radio(){
  if(voice||!queue.length||paused||!(queue[0] in bank))return
  const name=queue.shift()
  play('static',.27)
  voice=play(name,.96)||{}
  scene()
  if(document.getElementById('subs').checked){
   for(const id of ['caption','filmCaption'])document.getElementById(id).textContent=voices[name]
  }
  captionTimer=setTimeout(()=>{
   voice=null;clearCaption();scene();radio()
  },Math.max(4100,(bank[name]?.duration||4)*1000+560))
 }
 function cue(n){
  if(voices[n]){queue.push(n);radio();return}
  play(n,{step:.31,choir:.39,report:.45,warden:.8,clack:.41,lever:.55,click:.29,cantor:.86}[n]||.65,false,['step','clack','choir','report','crack','thud'].includes(n)?.9+Math.random()*.18:1)
  if(n==='report')play('strike',.35,false,.9+Math.random()*.18)
  if(n==='snarl'||n==='warden')play('howl',.38,false,n==='warden'?.73:1.11)
  if(n==='collapse'||n==='split')play('shiver',.49)
 }
 function hush(){
  clearTimeout(captionTimer);queue.length=0
  voice?.src?.stop();voice=null;paused=false;clearCaption();scene()
 }
 function hold(value){
  paused=value
  if(voice?.src&&value){
   voice.src.stop();voice.src=null
  }
  if(!value)radio()
 }
 return {load,gain,scene,cue,hush,hold,effect:(id,volume,rate,pan)=>play(id,volume,false,rate,pan),mute(){load();muted=!muted;gain()}}
})()
