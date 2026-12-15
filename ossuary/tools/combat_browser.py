"""Smoke checks use the exact same browser harness as the complete route."""
from playthrough import *
def equip(n):
 if m:p.locator(f'[data-key="{n}"]').tap()
 else:key(str(n))
def fire():
 if m:key('attack')
 else:p.mouse.down();p.mouse.up()
def focus(active):
 if m:key('aim')
 elif active:p.mouse.down(button="right")
 else:p.mouse.up(button="right")
 until('rail.state.aim==='+str(active).lower(),1500)
def dual():
 def thumb(sel,i):
  r=p.locator(sel).bounding_box()
  return {'x':r['x']+r['width']/2,'y':r['y']+r['height']/2,'id':i}
 def event(op,points):
  cdp.send("Input.dispatchTouchEvent",{'type':'touch'+op,'touchPoints':points})
 stick=thumb('#stick',1)
 trigger=thumb('[data-key="attack"]',2)
 before=state()['distance']
 event('Start',[stick])
 stick['y']-=40
 event('Move',[stick])
 event('Start',[stick,trigger])
 trigger['x']+=13
 event('Move',[stick,trigger])
 until('rail.state.mag<=4',1900)
 event('End',[])
 assert state()['distance']<before-.25
 print('PASS two thumbs, moving and dragging fire together')

try:
 wait(.5);manual();begin();info();shot('ride')
 key('e')
 if not m:p.mouse.move(mx,360)
 until('rail.state.phase==="dock"',40000)
 key('e');until('rail.state.walk')
 wait(.56);shot('fps');info()
 if not m:key('q')
 else:equip(1)
 until('rail.state.weapon===1',1500);wait(.5);shot('knife')
 fire();wait(.4);shot('slash');info()
 wait(.54)
 equip(2);wait(.54)
 focus(True);wait(.26);shot('focus')
 if m:dual()
 else:
  fire()
  until('rail.state.mag===5&&rail.state.aim',2200)
  print('PASS simultaneous left and right mouse')
 shot('fire');info()
 assert state()['alert'] and state()['rush']>0
 focus(False)
 key('r');wait(.68);shot('reload')
 until('rail.state.mag===6',3000);info()
 if m:key('jump')
 else:key('Space')
 wait(.31);assert state()['jump']>0;shot('jump');info()
 wait(.65);key('c');wait(.4);assert state()['crouch'];shot('duck')
 key('c');wait(.2);key('p')
 steer()
 key('e')
 until('rail.state.near',2500);shot('aid')
 if not m:
  r=p.locator('[data-key=r]').bounding_box()
  assert r['x']+r['width']<=p.locator('#swapHint').bounding_box()['x']
  print("PASS compact action row clears weapon slots")
 key('g');wait(1.1);shot('collect')
 until('rail.state.small+rail.state.large>0',2000)
 info();shot('taken')
 if state()['hp']==100:
  fire();wait(.2)
  until("rail.state.hp<100",16000)
 key('h');wait(.9);info();shot('heal')
 until('rail.state.small+rail.state.large===0',2000)
 info();shot('recovered')
 assert not logs,logs
 print('PASS FPS browser',w,h)
except Exception:
 shot('fpsfail');info()
 raise
finally:
 b.close();pw.stop();server.shutdown()
