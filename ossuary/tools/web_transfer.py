"""Replay a save recorded on dfe07478 in a disposable Chrome profile.
The fixture contains game data from an automated test run.
"""
from playthrough import *
import json
entry=Path(__file__).resolve().parent/'fixtures'/'journey-v1.json'
try:
 data=entry.read_text()
 original=json.loads(json.loads(data)['data'])
 p.evaluate("value=>localStorage.setItem('ossuary.journey.v1',value)",data)
 p.reload()
 click('continue')
 until('rail.live && rail.state.phase==="ride"')
 wait(.36)
 assert abs(original['distance']+state()['distance'])<.01
 print('PASS restored previous public position',original['distance'])
 key('e')
 until('rail.state.distance<129')
 shot('new-siding')
 until('rail.state.phase==="dock"',50000)
 p.wait_for_selector('#cinema[data-mode=arrival]',timeout=3000)
 wait(1.25)
 shot('new-arrival')
 if m:click('cut')
 else:key('e')
 until('rail.state.walk')
 wait(.45)
 shot('new-deck')
 assert state()['alive']==2
 if m:key('attack')
 else:p.mouse.click(610,331)
 until('rail.state.mag===5',3000)
 key('r')
 until('rail.state.job==="reload"')
 wait(.96)
 shot('new-reload')
 until("rail.state.mag===6",4200)
 print('PASS disembark, shoot, reload after migration',w,h)
 if m:
  click('pause')
  click('crewLog')
 else:key('j')
 p.wait_for_selector('#ledger',timeout=4000)
 assert p.evaluate("document.querySelectorAll('#crewList li').length")==6
 shot('crew-ledger')
 if m:p.locator('#ledger .back').tap()
 else:key('Escape')
 click('resume')
 until('rail.live && rail.state.walk',5000)
 print('PASS six crew entries and resume',w,h)
 check_requests()
 assert not logs,logs
finally:
 b.close();pw.stop();server.shutdown()
