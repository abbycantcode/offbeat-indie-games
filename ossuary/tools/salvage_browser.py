"""Use the movement controls to visit all three side caches at Cistern."""
from playthrough import *

def cross(u,v,stop=.35):
 for _ in range(15):
  x,y,a=state()['local']
  distance=math.hypot(u-x,v-y)*4.6
  angle=(math.atan2(u-x,v-y)+a+math.pi)%(2*math.pi)-math.pi
  if distance<stop+.27:return
  if abs(angle)>.07:
   turn(angle)
   continue
  walk_for(min(1.55,max(.095,(distance-stop)/4.28)))
 raise AssertionError((u,v,state()['local']))

def claim(token,u,v):
 cross(u,v,1.8)
 until('rail.state.loot==="'+token+'"',1400)
 shot('case-near-'+token)
 old=state()
 key('e')
 until('rail.state.found==='+str(old['found']+1),1400)
 wait(.33)
 assert not state()['loot']
 if token=='A':assert state()['reserve']==old['reserve']+10
 if token=='T':assert state()['tags']==1 and state()['memo']
 if token=='F':
  assert state()['tide']<old['tide'] and state()['light']>old['light']
  print('PASS filter recharges lamp',old['light'],state()['light'])
 print('PASS',token,state()['note'],state()['memo'])
 if token=='T':shot('record')

def reach_door():
 begin()
 key('e')
 if not m:p.mouse.move(640,360)
 until('rail.state.phase==="dock"',55000)
 key('e');until('rail.state.walk');wait(.47)
 steer(running=True)
 key('e');until('rail.state.goal==="Restore the relay"')
 wait(.37);key('p')
 steer(running=True)
 key('e');until('rail.state.token==="P"')
 for i in range(18):
  s=state()
  if s['interior']:break
  delta=aim_error(s)
  if abs(delta)>.075:turn(delta)
  else:walk_for(min(.92,max(.14,(s['distance']-.4)/4.28)))
 assert state()['interior']

if __name__=="__main__":
 try:
  reach_door()
  wait(.34);shot('new-wing')
  cross(3.5,1.5)
  claim('A',1.235,1.5)
  key('p');wait(.4)
  cross(2.5,1.5)
  cross(2.5,3.5)
  claim('T',1.235,3.5)
  if state()['cans']:key('p');wait(.35)
  cross(2.5,3.5)
  cross(2.5,1.5)
  cross(4.5,1.5)
  cross(4.5,2.5)
  claim('F',6.765,2.5)
  if state()['cans']:key('p');wait(.35)
  cross(4.5,2.5)
  cross(4.5,4.5,1.6)
  until('rail.state.loot==="P"')
  shot('case-near-P')
  key('e');until('rail.state.panel');wait(.2)
  if m:click('disconnect')
  else:key('Escape')
  until('!rail.state.panel')
  wait(.46)
  assert p.evaluate('rail.live') and not state()['cleared']
  solve(0)
  assert state()['found']==3 and state()['cleared']
  wing(0)
  key('p')
  face(-2.88)
  steer(running=True)
  key('e')
  until('rail.state.phase==="ride"')
  assert state()['station']==1 and state()['tags']==1
  wait(.45)
  key('e')
  until('rail.state.speed>5')
  wait(2.75)
  shot('outbound')
  until('rail.state.phase==="dock"',55000)
  assert state()['name']=='The Mill'
  print('PASS return to cab and ride to The Mill with crew tag')
  assert not logs,logs
  print('PASS all side rooms, disconnect, resume, solve',w,h)
 except Exception:
  shot('salvage-failed');info()
  raise
 finally:
  b.close();pw.stop();server.shutdown()
