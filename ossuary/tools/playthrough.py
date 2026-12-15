from playwright.sync_api import sync_playwright
import time,sys,math
pw=sync_playwright().start()
b=pw.chromium.launch(channel="chrome",headless=True,args=['--ignore-gpu-blocklist','--use-angle=vulkan','--enable-gpu','--disable-background-timer-throttling','--disable-renderer-backgrounding','--disable-backgrounding-occluded-windows'])
m="mobile" in sys.argv
w,h=(844,390) if m else (1280,720)
p=b.new_page(viewport={'width':w,'height':h},has_touch=m,is_mobile=m,device_scale_factor=1)
cdp=p.context.new_cdp_session(p)
logs=[]
def message(e):
 if e.type in ('error','warning'):logs.append(e.text)
 print(e.type,e.text[:300])
p.on("console",message)
requests=[]
p.on("request",lambda r:requests.append(r.url))
p.on("response",lambda r:logs.append((r.status,r.url)) if r.status>=400 else None)
p.on("pageerror",lambda e:(print('UNCAUGHT',e),logs.append(str(e))))
from pathlib import Path
import threading, http.server, functools
folder=Path(__file__).resolve().parents[2]/'dist'
class Handler(http.server.SimpleHTTPRequestHandler):
 def log_message(self,*args):pass
server=http.server.ThreadingHTTPServer(('127.0.0.1',0),functools.partial(Handler,directory=str(folder)))
threading.Thread(target=server.serve_forever,daemon=True).start()
url='https://ossuary.xf1l-labs.si/' if 'live' in sys.argv else 'http://127.0.0.1:%d/'%server.server_port
p.goto(url)
def check_requests():
 # Pages may add Cloudflare's analytics script on the custom hostname.
 external=[r for r in requests if not r.startswith((url,'blob:'))]
 if 'live' in sys.argv:
  assert all(r.startswith('https://static.cloudflareinsights.com/beacon.min.js/') for r in external),external
  print('Public requests',len(requests),'Cloudflare Insights scripts',len(external))
 else:
  assert not external,external
  print('Same-origin requests only',len(requests))
def state():return p.evaluate('rail.state')
def shot(name):
 folder=Path(__file__).resolve().parents[1]/'.cache'/'checks'
 folder.mkdir(parents=True,exist_ok=True)
 p.screenshot(path=folder/(('mobile-' if m else 'desk-')+name+'.jpg'),quality=91)
def key(k):
 if m and k=='e':p.locator('#cinema[data-mode=arrival] #cut:visible,[data-key="e"]:visible').first.tap(timeout=2600)
 elif m:p.locator('[data-key="'+k+'"]').tap(timeout=2000)
 else:p.keyboard.press(k)
def click(id):
 if m:p.locator('#'+id).tap()
 else:p.locator('#'+id).click()
def wait(t):p.wait_for_timeout(t*1000)
def until(q,t=35000):p.wait_for_function('()=>rail.state&&('+q+')',timeout=t)
def info():
 print(p.evaluate('''()=>[innerWidth,innerHeight,document.pointerLockElement?.id,document.fullscreenElement?.tagName,rail.live,rail.state]'''))
def begin():
 click('begin')
 until('rail.live')
 wait(.5)
def fps():
 print(p.evaluate("""()=>new Promise(r=>{let t=performance.now(),n=0;function calc(now){n++;if(now-t>1400)r(1000*n/(now-t));else requestAnimationFrame(calc)}requestAnimationFrame(calc)})"""))
def touch(event,x=0,y=0):
 cdp.send('Input.dispatchTouchEvent',{'type':'touch'+event,'touchPoints':[] if event=='End' else [{'x':x,'y':y,'id':1}]})
mx=640
heading=.48
def turn(rad):
 global mx,heading
 heading+=rad
 if m:
  pixels=rad/(.000029*90*2.42)
  while abs(pixels)>1:
   u=max(-275,min(275,pixels));x=460 if u>0 else 730
   touch('Start',x,137)
   touch('Move',x+u,137)
   touch('End')
   pixels-=u
 else:
  mx+=round(rad/(.000029*90))
  p.mouse.move(mx,360,steps=3)
 wait(.16)
def face(rad):
 turn((rad-heading+math.pi)%(math.pi*2)-math.pi)
def forward(go,run=False):
 if m:
  if go:
   rect=p.locator('#stick').bounding_box()
   x,y=rect['x']+rect['width']/2,rect['y']+rect['height']/2
   touch('Start',x,y)
   touch('Move',x,y-(76 if run else 45))
  else:touch('End')
 elif go:
  if run:p.keyboard.down('Shift')
  p.keyboard.down('w')
 else:
  p.keyboard.up('w');p.keyboard.up('Shift')
def steer(time_limit=29,running=False):
 start=time.time();blocked=0
 while time.time()-start<time_limit:
  s=state()
  if s['phase']=='dead':raise RuntimeError('Fell while '+s['goal'])
  if s['action']:return
  diff=math.atan((s['x']-.5)*2*w/h*math.tan(math.radians(35)))
  if abs(diff)<.075:
   forward(True,running)
   wait(min(1.44,max(.16,(s['distance']-1.37)/(5.94 if running else 4.28))))
   forward(False);wait(.14)
   now=state()
   if s['distance']-now['distance']<.5 and not now['action']:
    # If a column interrupts the route, step around its outside edge.
    blocked+=1
    if s['goal']=='Return to the cab':
     face(-math.pi*.5);walk_for(1.04 if blocked<3 else .58)
     face(math.pi)
    else:
     turn(.94 if blocked%2 else -1.1);walk_for(.59)
  else:turn(diff)
  now=state()
  print('aim',round(diff,2),round(now['x'],3),round(now['distance'],2),now['action'],now['hp'])
 raise RuntimeError('Could not reach '+state()['goal'])
def walk_for(sec):
 forward(True);wait(sec);forward(False);wait(.12)
def manual():
 click('guide');shot('manual')
 p.locator('#manual .back').click()
 click('options');shot('options')
 p.locator('#settings .back').click()
def hit_pin(index):
 if not m and state()['station']%2:p.locator('[data-pin="'+str(index)+'"]').click()
 elif m:p.locator('[data-pin="'+str(index)+'"]').tap()
 else:key(str(index+1))
 wait(.095)
def solve(stage):
 key('e')
 until('rail.state.panel',1800)
 wait(.25)
 assert not p.evaluate('!!document.pointerLockElement')
 shot('puzzle'+str(stage))
 if stage==0:
  hit_pin(0)
  if m:click('restart')
  else:key('r')
  until('rail.state.values.every(v=>!v)',900)
 order=[int(n)-1 for n in state()['chart']]
 solution=[[1,3],[0,0,1],[0,0,0,1,2,2,2],order,[1,2,3],[0,0,2]][stage]
 for pin in solution:hit_pin(pin)
 until('rail.state.cleared',1600)
 print('Panel solved',stage,state()['room'],state()['found'],'finds')
 shot('solved'+str(stage))
 if m or stage%2:click('disconnect')
 else:key('e')
 until('!rail.state.panel',1600)
 wait(.24)
 assert m or p.evaluate('!!document.pointerLockElement')
def aim_error(s):
 return math.atan((s['x']-.5)*2*w/h*math.tan(math.radians(35)))
def fight():
 global heading
 key('e')
 until('rail.state.boss',1600)
 heading=0
 wait(.65);shot('kiln-host')
 start=time.time();phases=set();held=False;seen=set()
 def fire_hold(down):
  if m:
   if down:
    rect=p.locator('[data-key=attack]').bounding_box()
    touch('Start',rect['x']+rect['width']/2,rect['y']+rect['height']/2)
   else:touch('End')
  elif down:p.mouse.down()
  else:p.mouse.up()
 while time.time()-start<70:
  s=state()
  if s['phase']=='dead':raise RuntimeError('Lost boss fight')
  phases.add(s['cycle'])
  if s['slain']:break
  if s['attack'] not in seen:
   seen.add(s['attack'])
   shot('intake-'+s['attack'].replace(' ','-'))
  down=s['open'] and s['mag']>0 and not s['job']
  if held!=down:
   held=down
   fire_hold(held)
  if not held and not s['job'] and s['mag']==0:
   key('r')
  if not held and s.get('attack')=='Pulse' and .29<s.get('impactIn',0)<.63 and not s['job'] and not s['jump']:
   key('jump' if m else 'Space')
  elif not held and abs(aim_error(s))>.11:turn(aim_error(s))
  print('Intake Hall',s['cycle'],s['attack'],s['bossHP'],s['hp'],s['mag'])
  wait(.18)
 if held:fire_hold(False)
 assert phases=={1,2,3} and state()['slain']
 print('PASS Kiln Host',phases,state()['hp'])
 shot('silence')
 face(math.pi)
def light(toggle):
 if m:key('lamp')
 else:key('f')
 until('rail.state.lamp==='+str(toggle).lower(),1500)
def wing(stage):
 start=time.time()
 entered=False;stalls=0
 while time.time()-start<105:
  s=state()
  if s['phase']=='dead':raise RuntimeError('Fell in '+s['goal'])
  if s['interior'] and not entered:
   entered=True
   if not s["cleared"]:
    shot('wing'+str(stage))
    assert 0<=s['alive']-[2,3,3,4,4,5][stage]<=[2,2,3,3,4,4][stage]
    if stage==0:
     assert s['lamp']
     light(False);wait(.4);shot('noLight')
     percent=state()['light']
     wait(.41);assert state()['light']==percent
     light(True);wait(.45);shot('beam')
     print('PASS light switch and charge hold',percent)
    print('Interior',stage,'Fold count',s['alive'],'cell',s['light'])
   if m:
    assert p.evaluate('''()=>{const map=document.getElementById("routeMap").getBoundingClientRect();return [...document.querySelectorAll("#actions button:not([hidden])")].every(b=>{const r=b.getBoundingClientRect();return r.left>=map.right||r.right<=map.left||r.bottom<=map.top||r.top>=map.bottom})}''')
  if entered and not s['interior'] and s['cleared']:return
  if s['action']:
   if s['loot']=='P':
    solve(stage)
    if stage>0 and s['cans'] and stage!=5:
     key('p');wait(.1)
     if state()['hp']<80 and s['small']+s['large']:
      key('h');wait(2.15)
   elif s['loot']:
    shot('find'+str(stage)+'-'+s['loot']);key('e');wait(.4);print('Found',s['loot'],state()['note'])
   elif s['action']=='Face the Kiln Host':fight()
   else:raise ValueError(s['action'])
   continue
  angle=aim_error(s)
  if s['interior'] and stage<5 and s.get('stalk') and s['cans']>=2 and not s['cleared'] and not s['job']:
   key('p');wait(.13)
  print('Wing',stage,s['token'],round(s['distance'],2),round(angle,2),[round(n,2) for n in s.get('local',[])])
  if abs(angle)>.083:
   turn(angle)
   continue
  run=s['distance']>5
  forward(True,run)
  wait(min(1.15,max(.125,(s['distance']-.58)/(5.94 if run else 4.28))))
  forward(False);wait(.15)
  now=state()
  if abs(s['distance']-now['distance'])<.16 and not now['action']:
   stalls+=1
   turn(1.12 if stalls%2==1 else -1.15);walk_for(.34)
  else:stalls=0
 raise RuntimeError('Wing route stalled')
def run():
 global heading
 if m:
  p.set_viewport_size({'width':375,'height':812});wait(.35);shot('portrait')
  assert p.locator('#rotate').is_visible()
  p.set_viewport_size({'width':w,'height':h});wait(.4)
 wait(.4);shot('title');manual()
 begin();shot('cab');info()
 assert p.evaluate("!!document."+('fullscreenElement' if m else 'pointerLockElement'))
 if m:click('pause')
 else:p.keyboard.press('Tab')
 wait(.24);assert p.locator('#resume').is_visible()
 click('resume');wait(.23)
 for stage in range(7):
  wait(.4)
  key('e');until('rail.state.speed>0')
  if not m and stage==0:p.mouse.move(mx,360)
  if stage==0:
   wait(2)
   key('e');until('rail.state.speed===0')
   key('e');fps()
  if stage>0:
   key('f');until('rail.state.aux');wait(5.6)
   shot('coal'+str(stage));key('f');until('!rail.state.aux')
  shot('ride'+str(stage))
  until('rail.state.phase!="ride"',65000);info()
  if stage==6:
   assert state()['phase']=='won'
   shot('ending')
   break
  key('e');until('rail.state.walk')
  wait(.47);shot('station'+str(stage))
  if stage==0:
   key('c');until('rail.state.crouch');key('c');until('!rail.state.crouch')
  heading=.48
  assert state()['alive']==[2,3,5,6,7,8][stage]
  assert state()['warden']==[0,0,1,1,1,2][stage]
  assert state()['choir']==(stage>=2)
  if stage==2:
   key('3');until('rail.state.weapon===3',1800)
   wait(.4);shot('choir')
   assert state()['rounds']==30
   assert p.locator('[data-key="3"]').is_visible()
   if m:key('aim')
   else:p.mouse.down(button='right')
   until('rail.state.focus>.90',1700);shot('choir-aim')
   if 'salvo' in sys.argv:
    if m:
     rect=p.locator('[data-key=attack]').bounding_box()
     touch('Start',rect['x']+rect['width']/2,rect['y']+rect['height']/2)
    else:p.mouse.down()
    until('rail.state.rounds<=19',4100)
    if m:touch('End')
    else:p.mouse.up()
    wait(.19)
    shot('choir-used')
    assert state()['aim'] and 0<state()['rounds']<=19
    print('PASS automatic while focused',state()['rounds'])
   if m:key('aim')
   else:p.mouse.up(button='right')
   until('rail.state.focus<.1',1700)
   print('PASS Choir available and aiming')
   if 'salvo' in sys.argv:
    key('r');until('rail.state.job==="reload"',1900)
    until('rail.state.rounds===30',5400)
    print('PASS Choir reload',state()['stockpile'])
    assert not logs,logs
    check_requests()
    return
   key('2');until('rail.state.weapon===0');wait(.24)
   face(.79);walk_for(1.12)
  steer(running=True)
  shot('chest'+str(stage))
  key('e');until('rail.state.goal!=="Salvage the fuse"',2500)
  wait(.23);key('p');wait(.13)
  shot('log'+str(stage))
  if state()['small']+state()['large']<3:
   before=state()['stock']
   key('g');until('rail.state.job==="collect"',1600)
   until('rail.state.stock==='+str(before-1),4300)
   if stage==0:
    key('g');until('rail.state.stock===0',4500)
  if stage in (3,5):
   steer(running=True);shot('override'+str(stage))
   key('e');until('rail.state.goal==="Restore the relay"',2200)
   wait(.38)
   if stage==3:
    face(-.26);walk_for(1.6)
  steer(running=True)
  key('e');until('rail.state.token==="P"||rail.state.token==="K"',2600)
  wait(.29);shot('switch'+str(stage))
  s=state()
  if s['hp']<76 and s['small']+s['large']:
   key('h');until('rail.state.job==="heal"',2000)
   until('!rail.state.job',4600)
   print('Healed at the relay',s['hp'],state()['hp'])
  wing(stage)
  if state()['cans']>0:key('p')
  face(-2.88)
  steer(running=True);shot('board'+str(stage));key('e')
  until('rail.state.phase==="ride"')
  assert state()['station']==stage+1
  if state()['hp']<76 and state()['small']+state()['large']:
   key('h');wait(2.15)
 assert not logs,logs
 check_requests()
 print('PASS',w,h)
if __name__=="__main__":
 try:
  run()
 except Exception:
  shot('failure');info()
  raise
 finally:
  b.close();pw.stop();server.shutdown()
