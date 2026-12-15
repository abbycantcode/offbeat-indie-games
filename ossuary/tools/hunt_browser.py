"""Crouch into a room, light the blind Fold and escape a close encounter."""
from salvage_browser import *
def look(angle):
 for i in range(5):
  err=(state()['local'][2]+angle+math.pi)%(2*math.pi)-math.pi
  if abs(err)<.04:return
  turn(err)
 raise AssertionError('Could not face the corner')
try:
 reach_door()
 assert state()['lamp']
 wait(.36);shot('cast')
 light(False)
 key('c');until('rail.state.crouch')
 cross(3.5,1.5)
 cross(2.5,1.5)
 look(-.16)
 wait(.32);shot('shadow')
 assert not state()['stalk']
 print('PASS quiet approach',state()['alive'],state()['hp'])
 key('c');until('!rail.state.crouch')
 light(True)
 until('rail.state.stalk',3600)
 shot('ambush')
 print('PASS exposure wakes Fold',state()['light'])
 until('rail.state.danger',6500)
 shot('windup')
 until('rail.state.hp<100',4200)
 print('PASS indoor damage',state()['hp'])
 key('p');until('!rail.state.stalk',2000)
 if m:key('attack')
 else:p.mouse.down();p.mouse.up()
 until('rail.state.nest',2600)
 shot('nest')
 assert state()['alive']>=2 and state()['stalk']
 print('PASS lure and disturbed nest',state()['alive'])
 assert not logs,logs
 print('PASS corner encounter',w,h)
except Exception:
 info();shot('hunt-failed')
 raise
finally:
 b.close();pw.stop();server.shutdown()
