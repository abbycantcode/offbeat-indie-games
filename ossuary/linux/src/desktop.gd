extends "res://line_world.gd"

var pad=preload("res://controls.gd").new()
var arrival=preload("res://arrival.gd").new()
var reel=preload("res://reel.gd").new()
var archive=preload("res://archive.gd").new()
var mix=preload("res://mixer.gd").new()
var hud=preload("res://display.gd").new()
var budget=preload("res://budget.gd").new()
var mode="title"
var back="title"
var actions=[]
var look=Vector2.ZERO
var scroll_delay=0.
var prefs=archive.prefs
var verification=false
var exiting=false


func _ready():
	verification=OS.get_environment("OSSUARY_CHECK")=="1" and OS.has_feature("editor")
	get_tree().auto_accept_quit=false
	Input.joy_connection_changed.connect(controller_changed)
	super._ready()
	web=archive
	archive.read_save(self)
	add_child(mix)
	mix.setup(prefs)
	add_child(art)
	art.install(self)
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.setup(self)
	configure(false)
	open_menu("title")
	if "--reel" in OS.get_cmdline_user_args():reel.start(self,true)

func publish_state(state):
	for fx in event_queue:
		mix.dispatch(fx,self)
		world_event(fx)
	hud.queue_redraw()
	art.salvage.set_paused(solving)
	if hud.state.get("panel",false)!=solving:
		capture(not solving)
		hud.selection=0
	hud.state=state.duplicate(true)
	if phase in ["won","dead"]:
		if phase=="won" and mode!="won":
			mix.clips.push_back("crew" if tags.size()==6 else "clear")
			mix.speaking=maxf(mix.speaking,2.55 if prefs.motion and prefs.arrivals else .3)
		open_menu(phase)

func controller_changed(device,connected):
	if connected or device!=pad.device:return
	pad.reset()
	pad.device=-1
	if mode=="play" and pad.enabled:
		_manual_save([])
		open_menu("pause")
	pad.enabled=false

func capture(on):
	pad.reset()
	look=Vector2.ZERO
	actions.clear()
	if not verification:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if on else Input.MOUSE_MODE_VISIBLE

func open_menu(to):
	arrival.finish(self)
	mode=to
	art.salvage.set_paused(mode not in ["play","reel"] or solving)
	hud.selection=0
	hud.menu_time=0.
	hud.items.clear()
	if to=="title":
		phase="title"
		writing=false
		mix.hush()
		art.reset()
		hud.state={}
		get_viewport().disable_3d=true
	elif to=="play":
		get_viewport().disable_3d=false
	capture(mode=="play" and not solving)
	hud.queue_redraw()

func launch(what):
	mix.hush()
	art.reset()
	open_menu("play")
	hud.state={}
	hud.fade=1.
	hud.location=0.
	night=0.
	shine=0.
	if what=="continue":
		if not restore_journal(archive.journey.duplicate(true)):
			archive.invalidSave()
			open_menu("title")
			return
	elif what=="retry":retry()
	else:setup()
	writing=true
	if walking:art.salvage.stage(stage)
	capture(not solving)
	animate_city(distance,tide,noise/100.,online,stage,0.)
	update_cam(.016)
	hand_tick(0.,0.,0.)
	write_journal()
	report()

func configure(persist=true):
	if not verification:
		var screen_mode=DisplayServer.WINDOW_MODE_FULLSCREEN if prefs.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode()!=screen_mode:DisplayServer.window_set_mode(screen_mode)
	get_viewport().msaa_3d=Viewport.MSAA_2X if prefs.quality==2 else Viewport.MSAA_DISABLED
	if prefs.quality==3:budget.start(self)
	else:
		get_viewport().scaling_3d_scale=[.68,.87,1.][prefs.quality]
		art.quality(prefs.quality)
	mix.set_levels()
	if persist:archive.configure()

func save_stop(exit):
	if writing and phase in ["ride","dock"]:
		write_journal()
		if archive.error!="":
			open_menu("failed")
			return
	if exit:shutdown()
	else:open_menu("title")

func _notification(what):
	if not is_node_ready():return
	if what==NOTIFICATION_WM_CLOSE_REQUEST:save_stop(true)
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="play" and not verification:
		_manual_save([])
		open_menu("pause")

func _input(e):
	if not is_node_ready():return
	var key=e.keycode if e is InputEventKey and e.pressed and not e.echo else 0
	var pad_key=pad.read(e,self)
	if pad_key:key=pad_key
	if key==KEY_F11:
		prefs.fullscreen=not prefs.fullscreen
		configure()
		return
	if arrival.active:
		if key or (e is InputEventMouseButton and e.pressed):
			arrival.finish(self)
			if mode=="won" or key not in [KEY_E,KEY_ESCAPE,KEY_TAB,KEY_M,KEY_F1,KEY_J]:return
		else:return
	if mode=="reel":
		if key in [KEY_ESCAPE,KEY_ENTER,KEY_SPACE]:reel.stop()
		return
	if mode!="play":
		hud.menu_input(e,key)
		return
	if solving:
		if key in [KEY_ESCAPE,KEY_TAB,KEY_E,KEY_ENTER]:
			actions.append("ok" if unlocked else "leave")
		elif key==KEY_R:actions.append("reset")
		elif key>=KEY_1 and key<=KEY_4:actions.append("pin"+str(key-KEY_1))
		else:hud.panel_input(e)
		return
	if key in [KEY_ESCAPE,KEY_TAB,KEY_M]:
		_manual_save([])
		open_menu("pause")
	elif key==KEY_J:
		back="pause"
		open_menu("log")
	elif key==KEY_F1:
		back="pause"
		open_menu("guide")
	elif key:
		var command={KEY_SPACE:"jump",KEY_CTRL:"c",KEY_X:"swap",KEY_C:"c",KEY_E:"e",KEY_F:"f",KEY_R:"r",KEY_1:"1",KEY_2:"2",KEY_3:"3",KEY_G:"g",KEY_H:"h",KEY_B:"b",KEY_P:"p",KEY_Q:"q"}
		if command.has(key):actions.append(command[key])
	elif e is InputEventMouseMotion:
		look+=e.screen_relative*lerpf(.00038,.004,float(prefs.sensitivity)/100.)*Vector2(1.,-1. if prefs.invert else 1.)
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_LEFT:actions.append("attack")
		if e.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP] and walking and scroll_delay<=0.:
			actions.append("swap")
			scroll_delay=.15

func _process(delta):
	var dt=minf(delta,.1)
	scroll_delay-=dt
	if not verification and prefs.quality==3 and mode=="play" and not solving and not arrival.active:
		budget.sample(self,delta)
	if mode=="reel":
		reel.tick(dt)
		if exiting:return
		mix.mix(self,dt,mode)
		hud.tick(dt)
		return
	if arrival.active:
		arrival.tick(self,dt)
		mix.mix(self,dt,mode)
		hud.tick(dt)
		return
	if mode=="play":
		var keys=actions.duplicate()
		actions.clear()
		var packet={"a":keys,"dx":look.x,"dy":look.y,"x":int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),
			"y":int(Input.is_physical_key_pressed(KEY_W))-int(Input.is_physical_key_pressed(KEY_S)),"run":Input.is_key_pressed(KEY_SHIFT),
			"fire":Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT),"aim":Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)}
		look=Vector2.ZERO
		if not solving:pad.apply(packet,prefs,dt)
		var before=phase
		var leaving=walking
		var prev_speed=speed
		hud_timer=0.
		advance_frame(packet,dt)
		if before=="ride" and phase=="dock":
			cooldown=0.
			mix.sound("brake",.62)
			hud.location=3.8
		if leaving!=walking:
			art.strikes.reset()
			hud.transition=.31
			if walking:art.salvage.stage(stage)
			else:art.salvage.clear()
		if prev_speed>5. and speed<.1:art.jolt=.35
		if not solving:art.tick(self,dt)
		if before=="ride" and phase in ["dock","won"]:
			if phase=="dock":_manual_save([])
			arrival.start(self)
	mix.mix(self,dt,mode)
	hud.tick(dt)

func shutdown():
	if exiting:return
	exiting=true
	set_process(false)
	set_process_input(false)
	mix.stop_all()
	await get_tree().create_timer(.19).timeout
	get_tree().quit()
