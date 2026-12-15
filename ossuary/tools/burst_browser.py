"""Exercise simultaneous inputs and the full reload cycle on the release."""
from playthrough import *

def pointer(selector,identifier):
 box=p.locator(selector).bounding_box()
 return {'id':identifier,'x':box['x']+box['width']*.5,'y':box['y']+box['height']*.5}
def contacts(event,points):
 cdp.send('Input.dispatchTouchEvent',{'type':'touch'+event,'touchPoints':points})
try:
 begin()
 key('e')
 if not m:p.mouse.move(mx,360)
 until('rail.state.phase==="dock"',55000)
 key('e');until('rail.state.walk')
 key('b');until('rail.state.pair&&rail.state.mag===2',1800)
 assert state()['reserve']==22
 turn(-.035)
 if m:
  left=pointer('[data-key=aim]',1)
  right=pointer('[data-key=attack]',2)
  contacts('Start',[left])
 else:p.mouse.down(button='right')
 until('rail.state.focus>.92',2000)
 assert p.locator('#reticle.optic').is_visible()
 shot('dot')
 if m:contacts('Start',[left,right])
 else:p.mouse.down(button='left')
 until('rail.state.aim&&rail.state.mag===0',2500)
 info();shot('pair')
 assert state()['rush']>0 and state()['alert']
 wait(.36)
 if m:contacts('End',[])
 else:
  p.mouse.up(button='left')
  assert state()['aim']
  p.mouse.up(button='right')
 until('!rail.state.aim',1500)
 if m:key('attack')
 else:p.mouse.down();p.mouse.up()
 wait(.18)
 assert state()['mag']==0 and state()['reserve']==22
 key('r');until('rail.state.job==="reload"',1500)
 wait(.67);shot('pairreload')
 until('rail.state.job===""&&rail.state.mag===2',2800)
 assert state()['reserve']==20
 print('PASS focus and fire, two-shot limit, manual reload',w,h)
 key('b');until('!rail.state.pair',1500)
 assert state()['mag']==2 and state()['reserve']==20
 key('p');until('rail.state.cans===1',1200)
 assert not logs,logs
 info();shot('afterpair')
 print('PASS single switch and lure',w,h)
except Exception:
 shot('burstfail');info()
 raise
finally:
 b.close();pw.stop();server.shutdown()
