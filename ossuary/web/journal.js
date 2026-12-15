'use strict'
// One atomic, origin-local record. The JSON is kept verbatim so the engine
// can round-trip precise meter values. A checksum catches partial edits.
const journal=(()=>{
 const key='ossuary.journey.v1'
 let entry=null,previous=null,error='',dirty=false
 function checksum(s){
  let hash=2166136261
  for(let i=0;i<s.length;i++)hash=Math.imul(hash^s.charCodeAt(i),16777619)
  return hash>>>0
 }
 function read(){
  entry=null;error='';dirty=false;previous=null
  try{previous=localStorage.getItem(key)}
  catch{error='Storage unavailable. Progress will not be saved.';return}
  if(previous===null)return
  try{
   const record=JSON.parse(previous)
   if(typeof record.data!=='string'||record.sum!==checksum(record.data))throw Error()
   const d=JSON.parse(record.data)
   if(d.version!==1||!Number.isInteger(d.stage)||d.stage<0||d.stage>6||
      typeof d.name!=='string'||!['ride','dock','dead'].includes(d.phase)||
      !Number.isInteger(d.hp)||d.hp<0||d.hp>100||!d.checkpoint)throw Error()
   entry=d
  }catch{error='Save unreadable. Start a new journey to replace it.'}
 }
 function record(data){
  dirty=true
  try{
   if(localStorage.getItem(key)!==previous){
    error='A different journey is saved in another tab.'
    return
   }
   const raw=JSON.stringify({sum:checksum(data),data})
   localStorage.setItem(key,raw)
   previous=raw
   dirty=false;error=''
  }catch{error='Could not save. Check browser storage.'}
 }
 function finish(){
  try{if(localStorage.getItem(key)===previous)localStorage.removeItem(key)}catch{}
  entry=null;previous=null;dirty=false
 }
 function preview(){
  read()
  const available=!!entry
  $('home').classList.toggle('has-save',available)
  $('continue').hidden=!available
  $('continue').classList.toggle('chosen',available)
  $('begin').classList.toggle('chosen',!available)
  for(const b of [$('film'),$('guide'),$('options')])b.classList.remove('chosen')
  $('begin').textContent=available?'New journey':'Begin journey'
  if(available){
   const name=entry.boss_active?'Intake Hall':entry.stage===6?'West Bank':entry.name
   const line=entry.phase==='dead'?'Retry':entry.phase==='ride'?'To':''
   $('saveInfo').textContent=[line+' '+name,entry.phase==='dead'?'Checkpoint':entry.hp+' HP'].join('  ·  ').trim()
  }
  $('saveWarn').hidden=!error
  $('saveWarn').textContent=error
 }
 function invalid(){entry=null;error='Unable to restore this journey.';$('continue').hidden=true
  $('begin').classList.add('chosen');$('saveWarn').hidden=false;$('saveWarn').textContent=error}
 return {preview,record,finish,invalid,get entry(){return entry},get error(){return error},
  get exists(){return previous!==null},get dirty(){return dirty}}
})()
