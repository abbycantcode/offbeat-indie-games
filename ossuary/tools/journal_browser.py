"""Close a real Chrome process, reopen its profile and continue a saved run."""
import sys, tempfile, json
from pathlib import Path
from playwright.sync_api import sync_playwright
touch='mobile' in sys.argv
live='live' in sys.argv
url='https://ossuary.xf1l-labs.si/' if live else 'http://127.0.0.1:8152/'
size=(844,390) if touch else (1280,720)
prefix=('public-' if live else '')+('mobile-' if touch else 'desk-')
shots=Path(__file__).resolve().parents[1]/'.cache/checks'
shots.mkdir(parents=True,exist_ok=True)
errors=[]
def problem(msg):
 print('ERROR',msg[:250])
 errors.append(msg)
def saved():
 return p.evaluate("JSON.parse(JSON.parse(localStorage.getItem('ossuary.journey.v1')).data)")
def shot(name):
 p.screenshot(path=shots/(prefix+name+'.jpg'),quality=90)
def launch():
 global p
 ctx=pw.chromium.launch_persistent_context(profile,channel='chrome',headless=True,has_touch=touch,is_mobile=touch,viewport=dict(zip(('width','height'),size)),args=['--ignore-gpu-blocklist','--use-angle=vulkan','--enable-gpu','--disable-background-timer-throttling','--disable-renderer-backgrounding','--disable-backgrounding-occluded-windows'])
 p=ctx.pages[0]
 p.on('pageerror',lambda e:problem(str(e)))
 p.on('console',lambda e:problem(e.text) if e.type=='error' or 'SCRIPT ERROR' in e.text else None)
 p.on('response',lambda r:problem(str(r.status)+' '+r.url.split('?')[0]) if r.status>=400 else None)
 p.goto(url,timeout=50000)
 return ctx
def press(sel):
 b=p.locator(sel)
 if touch:b.tap(timeout=3500)
 else:b.click(timeout=3500)
def key(k):
 if touch and k=='e':press('#cinema[data-mode=arrival] #cut:visible,[data-key="e"]:visible')
 elif touch:press('[data-key="'+k+'"]')
 else:p.keyboard.press(k)
def until(cond,timeout=44000):
 p.wait_for_function('()=>window.rail&&rail.state&&('+cond+')',timeout=timeout)
def pause():
 if touch:press('#pause')
 else:key('Tab')
 p.wait_for_selector('#resume',timeout=2500)
 assert 'AUTOSAVED' in p.inner_text('#savedStatus').upper()
def wait(ms):p.wait_for_timeout(ms)
def run():
 print(url,size)
 ctx=launch()
 assert not p.locator('#continue').is_visible()
 press('#begin')
 until('rail.live && rail.state.phase==="ride"')
 wait(440)
 key('e')
 until('rail.state.phase==="dock"',66000)
 key('e');until('rail.state.walk')
 wait(500)
 key('b');until('rail.state.pair',3000)
 key('p');until('rail.state.cans===1',3000)
 if touch:
  key('attack');until('rail.state.mag===0',3000)
  until('rail.state.hp<100',19000)
 key('1');until('rail.state.weapon===1',3000)
 key('c');until('rail.state.crouch',3000)
 wait(210)
 s=saved()
 assert s['walking'] and s['pair'] and s['weapon']==1 and s['mag']==(0 if touch else 2) and s['cans']==1 and s['crouch']
 print('PASS station autosave',s['name'],s['hp'],s['mag'],s['reserve'],s['cans'])
 ctx.close()
 ctx=launch()
 p.wait_for_selector('#continue',timeout=3800)
 wait(300);shot('continue')
 print('Reopened',p.inner_text('#continue'))
 assert 'CISTERN' in p.inner_text('#continue').upper()
 press('#begin');press('#keep')
 assert saved()['cans']==1
 press('#continue');until('rail.live && rail.state.walk')
 wait(240)
 shot('resumed')
 pause()
 shot('saved')
 now=saved()
 for k in ['hp','mag','reserve','cans','weapon','pair','scrap','meds','stock','choir','stage','walls','pharmacy','hull','fuel','charge','crouch']:
  if k in ('hull','fuel','charge'):
   # JSON parsers may round the last binary digit of a continuous meter.
   assert abs(now[k]-s[k])<1e-10,(k,s[k],now[k])
  else:assert now[k]==s[k],(k,s[k],now[k])
 print('PASS full browser restart retained loadout, supplies, hull, station, loot and sleepers')
 press('#quit');press('#continue')
 until('rail.live && rail.state.walk')
 wait(350)
 key('2');until('rail.state.weapon===0')
 pause();press('#quit')
 assert saved()['weapon']==0
 print('PASS save and quit, warm continue')
 press('#begin');press('#overwrite')
 until('rail.state.phase==="ride" && rail.state.mag===6')
 assert saved()['cans']==2 and not saved()['walking'] and saved()['distance']==-192
 print('PASS confirmed replacement')
 assert not errors,errors
 print('PASS no JS, WebGL, WASM or HTTP errors')
 ctx.close()
with tempfile.TemporaryDirectory() as profile, sync_playwright() as pw:
 try:run()
 except Exception:
  if not p.is_closed():shot('save-fail')
  raise
