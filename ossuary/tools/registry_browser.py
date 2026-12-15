"""Check the local build from staged snapshots of the changed campaign locations."""
from playthrough import *

fixtures=Path(__file__).resolve().parents[1]/'.cache'/'west-bank'

def load_scene(name):
    if name!='registry':
        p.reload()
    raw=(fixtures/(name+'.json')).read_text()
    p.evaluate('data => {journal.record(data);journal.preview()}',raw)
    click('continue')
    until('rail.state.phase==="won"||rail.live',45000)

try:
    load_scene('registry')
    until('rail.state.panel',4500)
    assert state()['room']=='Registry' and state()['values']==[7,8,0]
    shot('registry')
    hit_pin(0)
    until('rail.state.values[0]===8')
    if m:click('restart')
    else:key('r')
    until('rail.state.values[0]===7')
    for index in [0,0,0,1,2,2,2]:
        hit_pin(index)
    until('rail.state.cleared')
    assert state()['values']==[0,9,3]
    print('PASS registry reset, wrap and release')
    click('disconnect')
    until('!rail.state.panel')
    wait(.5)
    shot('inside-registry')
    load_scene('intake')
    until('rail.state.boss')
    assert state()['room']=='Intake Hall'
    assert 'kiln host' in p.locator('#bossHUD').inner_text().lower()
    shot('intake-closed')
    until('rail.state.open')
    shot('intake-open')
    print('PASS intake checkpoint and host')
    for name,phrase in [('bank0','first train'),('bank6','six names')]:
        load_scene(name)
        if state()['phase']=='ride':key('e')
        until('rail.state.phase==="won"')
        assert state()['name']=='West Bank'
        assert phrase in state()['note']
        wait(.45)
        shot(name)
        print('PASS',name,state()['note'])
    assert not logs,logs
    check_requests()
    print('PASS',w,h)
except Exception:
    shot('registry-failure')
    info()
    raise
finally:
    b.close()
    pw.stop()
    server.shutdown()
