"""Run the main-menu film and make sure the test journal is untouched."""
from playthrough import *
try:
 click('options');wait(.25);shot('film-options')
 p.locator('#settings .back').click()
 wait(.3);shot('film-menu')
 if 'previous' in sys.argv:
  prev=(Path(__file__).resolve().parent/'fixtures'/'journey-v1.json').read_text()
  p.evaluate("value=>localStorage.setItem('ossuary.journey.v1',value)",prev)
  p.reload()
  p.wait_for_selector('#continue')
  shot('film-continue')
 data=p.evaluate("localStorage.getItem('ossuary.journey.v1')")
 click('film')
 p.wait_for_selector('#cinema[data-mode=reel]',timeout=55000)
 wait(2.5);shot('transmission')
 if 'short' in sys.argv:
  if m:click('cut')
  else:key('Escape')
 else:
  wait(10.35);shot('rosette')
  wait(8.15);shot('fight')
  p.wait_for_selector('#cinema[data-mode=credits]',timeout=48000)
  wait(1.4);shot('film-end')
 p.wait_for_selector('#begin',timeout=15500)
 assert data==p.evaluate("localStorage.getItem('ossuary.journey.v1')") and not p.evaluate("rail.live")
 print('PASS Transmission returned to menu, preserved save',w,h)
 if data:click('continue')
 else:click('begin')
 until('rail.live && rail.state.phase==="ride"')
 wait(.7);shot('post-film')
 assert not logs,logs
 check_requests()
 print('PASS gameplay after film')
finally:
 b.close();pw.stop();server.shutdown()
