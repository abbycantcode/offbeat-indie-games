"""Play a noisy encounter using only the browser's ordinary controls."""
from playthrough import *
try:
 begin()
 key('e')
 if not m:p.mouse.move(mx,360)
 until('rail.state.phase==="dock"',40000)
 key('e');until('rail.state.walk')
 # Drag very slightly towards the first moving silhouette as it comes into view.
 turn(-.027)
 until('rail.state.target>0',1200)
 if m:
  r=p.locator('[data-key="attack"]').bounding_box()
  touch('Start',r['x']+r['width']/2,r['y']+r['height']/2)
 else:p.mouse.down()
 until('rail.state.kills>0',2300)
 if m:touch('End')
 else:p.mouse.up()
 info();shot('encounter')
 assert state()['incoming']==2 and state()['alert']
 until('rail.state.alive===3',4100)
 shot('reinforcements')
 info()
 assert not logs,logs
 print('PASS loud kill and two arrivals',w,h)
except Exception:
 shot('missed');info()
 raise
finally:
 b.close();pw.stop();server.shutdown()
