from playthrough import *
try:
 p.add_init_script("delete window.DecompressionStream")
 p.reload()
 click("options");p.check("#low")
 p.locator("#settings .back").click()
 begin()
 assert any(r.endswith('/inflate.js') for r in requests)
 key('f')
 until('rail.state.noise>75')
 shot('cantor');info()
 until('rail.state.hull<90')
 until('rail.state.tide>.84',160000)
 shot('tide');info()
 until('rail.state.phase==="dead"',66000)
 assert p.locator('#again').is_visible()
 shot('dead')
 click('again')
 until('rail.live&&rail.state.phase==="ride"')
 assert state()['hull']==100 and state()['tide']<.05
 wait(.4);key('e');until('rail.state.speed>1')
 info();shot('retried')
 assert not logs,logs
 print("PASS browser exposure, fallback decoder, retry")
finally:
 b.close();pw.stop();server.shutdown()
