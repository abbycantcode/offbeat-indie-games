"""Walk up to the first web. The host may or may not detach on this run."""
from salvage_browser import *
try:
 print('Origin',url,'viewport',w,h)
 reach_door()
 assert state()['lamp'] and 'contact' in state()
 wait(.2)
 shot('slough')
 wait(.6)
 if state()['tearing']:
  shot('peeling')
  until('rail.state.alive===3',3600)
  print('PASS light released a sleeper')
 else:print('First host stayed on wall')
 cross(3.5,1.86,.63)
 until('rail.state.contact===2',2200)
 shot('contact')
 start=state()['hp']
 until('rail.state.hp<'+str(start),2500)
 print('Contact HP',start,'->',state()['hp'])
 until('rail.state.contact===3',7800)
 shot('ramp')
 print('PASS contact ramp',state()['hp'])
 if m:
  rect=p.locator('#stick').bounding_box()
  x,y=rect['x']+rect['width']/2,rect['y']+rect['height']/2
  touch('Start',x,y);touch('Move',x,y+49)
 else:p.keyboard.down('s')
 until('rail.state.contact===0',3200)
 if m:touch('End')
 else:p.keyboard.up('s')
 assert state()['phase']=='dock' and state()['hp']>0
 print('PASS clear of roots')
 check_requests()
 assert not logs,logs
 print('PASS no JS/WASM/WebGL or network errors',len(requests),'requests')
except Exception:
 shot('slough-failure');info();raise
finally:
 b.close();pw.stop();server.shutdown()
