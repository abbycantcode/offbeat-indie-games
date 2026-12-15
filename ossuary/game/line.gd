extends "res://journal.gd"

func _ready():
	construct()
	build_halls()
	infest()
	if OS.has_feature("web"):
		web=JavaScriptBridge.get_interface("rail")
		install_journal()
	setup()
	phase="title" if web else "ride"
	update_cam(.016)

func _process(delta):
	var packet={}
	if web:
		if not ready_sent:
			web.boot()
			ready_sent=true
		if not web.live:return
		packet=JSON.parse_string(web.read())
	else:
		packet={"x":int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),"y":int(Input.is_key_pressed(KEY_W))-int(Input.is_key_pressed(KEY_S)),"a":[],"dx":0.,"dy":0.}
	advance_frame(packet,delta)

# Both front ends drive the same simulation and checkpoint sequence.
func advance_frame(packet,delta):
	var dt=minf(delta,.1)
	if "continue" in packet.a:
		if not restore_journal(packet.get("journey")):
			web.invalidSave()
			return
		writing=true
		animate_city(distance,tide,noise/100.,online,stage,0.)
		update_cam(.016)
		hand_tick(0.,0.,0.)
		write_journal()
		report()
		return
	if "start" in packet.a:
		setup()
		writing=true
	if "retry" in packet.a:
		retry()
		writing=true
	if phase not in ["ride","dock"]:return
	if solving:
		for act in packet.a:
			if solving:handle_panel(act)
		if not packet.a.is_empty():
			tick_journal(dt,true)
			report()
		return
	cooldown-=dt
	hit=maxf(0.,hit-dt*1.9)
	note_time-=dt
	invuln-=dt
	alert_cd-=dt
	pressed=packet.get("fire",false)
	sighted=packet.get("aim",false) and walking and weapon!=1 and busy==""
	sprint=packet.get("run",false)
	tactile=packet.get("touch",false)
	var turn=packet.dx*(1.-focus*.29)
	var tilt=packet.dy*(1.-focus*.29)
	if walking:
		yaw=wrapf(yaw-turn,-PI,PI)
		pitch=clampf(pitch-tilt,-1.25,1.19)
	else:
		yaw=clampf(yaw-turn,-.61,.61)
		pitch=clampf(pitch-tilt,-.27,.29)
		yaw*=exp(-dt*2.7)
		pitch*=exp(-dt*2.7)
	for act in packet.a:
		handle(act)
	if solving:
		tick_journal(dt,true)
		report()
		return
	if phase=="dock":
		if walking:
			walk(Vector2(packet.x,-packet.y),dt)
			platform_tick(dt)
			wing_tick(dt)
		if phase=="dock":pursuit(dt)
	elif phase=="ride":
		transit(dt)
	if not walking and busy=="heal":job_tick(dt)
	if phase in ["ride","dock"]:
		var rate=1./(138.-5.*stage) if walking else 1./(100.-6.*stage)
		if inside():rate=.0038
		if boss_active or boss_down:rate=0.
		tide=clampf(tide+dt*(-.067 if speed>1. else rate),0.,1.)
		if tide>=1. and invuln<=0.:
			invuln=1.2
			damage(11)
	hull=clampf(hull,0.,100.)
	animate_city(distance,tide,noise/100.,online,stage,dt)
	update_cam(dt)
	hand_tick(dt,turn,tilt)
	update_burst(dt)
	tick_journal(dt,not packet.a.is_empty())
	hud_timer-=dt
	if web and (hud_timer<=0. or not event_queue.is_empty() or not packet.a.is_empty() or phase in ["won","dead"]):
		report()
		hud_timer=.045

func update_cam(dt):
	show_track(not inside())
	light_tick(dt)
	cab.visible=walking
	cab_light.visible=walking
	var transform_base=stations[stage].node.transform if walking else train.transform
	var bob=sin(gait*2.)*.023*gait_mix if walking else sin(elapsed*23.)*speed*.001
	var eye=Vector3(pos.x,eye_height+altitude+bob+landing,pos.z) if walking else Vector3(0,2.37+bob,.39)
	camera.transform=transform_base.translated_local(eye).rotated_local(Vector3.UP,yaw).rotated_local(Vector3.RIGHT,pitch+pitch_impulse+(-.084 if not walking else 0.)+hit*.05*sin(elapsed*45.))
	camera.rotate_object_local(Vector3.BACK,hit*.06*sin(elapsed*39.)+((.005*sin(gait)*gait_mix-.019*strafe)*(1.-focus) if walking else .003*sin(elapsed*5.)))
	camera.fov=lerpf(camera.fov,(48. if sighted and weapon!=1 else 70.+clampf(move_speed-4.3,0.,1.6)*2.) if walking else 60.,1.-exp(-dt*12.))

func report():
	var marker=Vector2.ZERO
	var dist=stage*192.-distance
	var action="Brake" if throttle else "Engage drive"
	var goal="Reach "+NAMES[stage]
	if walking:
		var p=guide()
		dist=p.distance_to(pos)
		var location=stations[stage].node.transform*(mother.crown if boss_active else p+Vector3.UP*(1.3 if not has_fuse else 2.2 if not online else 1.55))
		marker=camera.unproject_position(location)/get_viewport().get_visible_rect().size
		if camera.is_position_behind(location):
			marker=Vector2(-.5 if camera.to_local(location).x<0 else 1.5,.5)
		goal="Salvage the fuse" if not has_fuse else "Restore the relay" if not online else "Return to the cab"
		action=("Scavenge" if not has_fuse else "Fit fuse" if not online else "Board") if dist<=2.24 else ""
		if needs_aux():
			goal="Open the airlock" if stage==3 else "Vent the furnace"
			if action!="":action="Override"
	elif phase=="dock":
		action="Leave cab"
		goal="Restore station power"
	elif stage==TERMINUS:goal="Return to West Bank"
	var state={"phase":phase,"station":stage,"name":NAMES[stage],"walk":walking,"crouch":crouch,"x":marker.x,"y":marker.y,"distance":dist,"goal":goal,"action":action,"aux":aux,"noise":noise,"speed":speed,"charge":charge,"fuel":fuel,"hull":hull,"tide":tide,"scrap":scrap,"cans":cans,"alert":alerted,"hit":hit,"note":note if note_time>0. else "","events":event_queue}
	add_combat_state(state)
	add_wing_state(state)
	publish_state(state)
	event_queue.clear()

func publish_state(state):
	web.draw(JSON.stringify(state))
