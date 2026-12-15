extends "res://line_world.gd"

var arrival=preload("res://arrival.gd").new()
var reel=preload("res://reel.gd").new()
var mix=preload("res://browser_mix.gd").new()
var prefs={"motion":true,"arrivals":true,"sensitivity":50,"invert":false}
var hud={"location":0.,"transition":0.,"fade":0.,"state":{}}
var look=Vector2.ZERO
var mode="title"
var quality=-1
var budget=preload("res://budget.gd").new()
var pad=preload("res://controls.gd").new()
var actions=[]
var ledger_count=-1
var idle=false
var ending=null

func _ready():
	super._ready()
	mix.game=self
	add_child(art)
	art.install(self)
	art.quality(1)
	Input.joy_connection_changed.connect(controller_change)
	print("West Bank / WebGL · ",art.relief.signature.size()," sidings · ",parts.size()," meshes")

func open_menu(to):
	mode=to
	if to=="title":
		art.reset()
		web.endCinema()

func capture(_on):
	pass # Browser input capture requires a real, user-initiated gesture.

func publish_state(state):
	if ledger_count!=tags.size():
		ledger_count=tags.size()
		var records=[]
		for i in 6:records.append([NAMES[i],TAGS[i] if i in tags else "",RECORDS[i] if i in tags else ""])
		web.ledger(JSON.stringify(records))
	for fx in event_queue:world_event(fx)
	hud.state=state
	if phase=="won" and prefs.arrivals and prefs.motion:
		ending=state.duplicate(true)
		return
	super.publish_state(state)

func finish_stop():
	arrival.finish(self)
	web.film("",0.,0.,"")
	if ending!=null:
		web.draw(JSON.stringify(ending))
		ending=null

func _process(delta):
	if not web:return
	if not ready_sent:
		web.boot()
		ready_sent=true
	if not web.live:
		if not idle:
			idle=true
			pad.reset()
			actions.clear()
			art.salvage.set_paused(true)
		return
	var dt=minf(delta,.1)
	var packet=JSON.parse_string(web.read())
	var keys=packet.a
	keys.append_array(actions)
	actions.clear()
	var fresh=keys.has("start") or keys.has("retry") or keys.has("continue") or keys.has("reel")
	if fresh:
		ending=null
		ledger_count=-1
		arrival.finish(self)
		art.reset()
		mix.hush()
		mode="play"
		night=0.
		shine=0.
		camera.fov=60.
		hud.state={}
		web.film("",0.,0.,"")
		if keys.has("reel"):reel.start(self)
	idle=false
	prefs.motion=packet.motion
	prefs.arrivals=packet.arrivals
	if quality!=int(packet.quality):
		quality=int(packet.quality)
		if quality==0:
			art.quality(0)
			get_viewport().scaling_3d_scale=1.
		else:budget.start(self)
	if quality>0 and not solving and not arrival.active:budget.sample(self,delta)
	if mode=="play" and not solving:pad.apply(packet,prefs,dt)
	art.salvage.set_paused(solving)
	if mode=="reel":
		if "skip" in keys:
			reel.stop()
			return
		reel.tick(dt)
		if mode=="reel":
			mix.tick(dt)
			web.film("credits" if reel.shot==7 else "reel",reel.u,reel.opacity,"")
		return
	if arrival.active:
		if "e" in keys or not prefs.arrivals or not prefs.motion:
			finish_stop()
			if phase=="won":return
		else:
			arrival.tick(self,dt)
			mix.tick(dt)
			if not arrival.active:finish_stop()
			else:
				var alpha=1.-smoothstep(0.,.29,minf(arrival.age,arrival.duration-arrival.age))
				web.film("arrival",arrival.age/arrival.duration,alpha,NAMES[stage])
			return
	var was_walking=walking
	var before=phase
	var prev_speed=speed
	advance_frame(packet,dt)
	if fresh and phase=="ride":mix.last_leg=stage-1
	if not web.live:return
	if was_walking!=walking or fresh:
		art.strikes.reset()
		if walking:art.salvage.stage(stage)
		else:art.salvage.clear()
	if prev_speed>5. and speed<.1:art.jolt=.35
	art.salvage.set_paused(solving)
	if not solving:art.tick(self,dt)
	mix.tick(dt)
	if not fresh and before=="ride" and phase in ["dock","won"]:
		if phase=="dock":
			cooldown=0.
			mix.sound("brake",.61)
			_manual_save([])
		arrival.start(self)
		if arrival.active:web.film("arrival",0.,1.,NAMES[stage])


func controller_change(device,connected):
	if not connected and pad.device==device:
		if pad.enabled and web and web.live:web.pauseGame()
		pad.reset()
		pad.enabled=false
		pad.device=-1

func _input(event):
	if not web:return
	if not web.live:
		if event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_START:web.resumeGame()
		return
	var key=pad.read(event,self)
	if key==0:return
	if mode=="reel":
		actions.append("skip")
	elif solving:
		if key in [KEY_ESCAPE,KEY_E]:actions.append("ok" if unlocked else "leave")
		elif key==KEY_R:actions.append("reset")
		elif key>=KEY_1 and key<=KEY_4:actions.append("pin"+str(key-KEY_1))
	elif key==KEY_ESCAPE:web.pauseGame()
	elif key==KEY_J:web.crew()
	elif key==KEY_F1:web.guide()
	else:
		var commands={KEY_E:"e",KEY_F:"f",KEY_C:"c",KEY_B:"b",KEY_Q:"q",KEY_H:"h",KEY_P:"p",KEY_SPACE:"jump",KEY_G:"g",KEY_R:"r"}
		if commands.has(key):actions.append(commands[key])
