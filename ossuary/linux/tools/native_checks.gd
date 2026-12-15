extends SceneTree
var g
var errors=0

func _initialize():
	call_deferred("run")

func check(label,ok):
	if not ok:errors+=1
	print("PASS " if ok else "FAIL ",label)

func advance(n):
	for i in n:g._process(1./60.)

func press(code):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	g._input(e)
	advance(1)

func joy(button):
	var e=InputEventJoypadButton.new()
	e.device=7
	e.button_index=button
	e.pressed=true
	g._input(e)
	advance(1)
	e.pressed=false
	g._input(e)

func axis(code,value):
	var e=InputEventJoypadMotion.new()
	e.device=7
	e.axis=code
	e.axis_value=value
	g._input(e)
	advance(1)

func point(pos):
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	e.position=pos
	g._input(e)
	advance(1)

func visit(p):
	g.pos=p+Vector3.BACK*1.12
	advance(23)
	press(KEY_E)

func run():
	if OS.get_environment("OSSUARY_CHECK")!="1" or OS.get_environment("XDG_DATA_HOME").is_empty():
		quit(2)
		return
	g=load("res://desktop.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	await process_frame
	await process_frame
	check("Native title with no journey",g.mode=="title" and g.archive.journey==null)
	check("Bank includes all recordings",g.mix.bank.size()>=55 and g.mix.bank.has("home"))
	check("All 12 radio lines have audio",g.mix.LINES.size()==12 and g.mix.LINES.keys().all(func(k):return g.mix.bank.has(k) and g.mix.bank[k].get_length()>1.))
	check("Mechanical cues available",["ratchet","drawer","stretcher","canvas","interlock"].all(func(k):return g.mix.bank.has(k)))
	check("Loaded all station sets",g.wings.size()==6 and g.parts.has("Ivy") and g.parts.has("Receiver"))
	check("Seven relief cars and pooled rooftop flocks",g.art.relief.signature.size()==7 and g.art.relief.flocks.all(func(f):return f.node.multimesh.instance_count==19))
	check("Automatic rendering on new profiles",g.prefs.quality==3 and g.budget.step==0)
	var scale=g.get_viewport().scaling_3d_scale
	for i in 72:g.budget.sample(g,.028)
	check("Sustained frame loss backs off 3D resolution",g.budget.step==1 and g.get_viewport().scaling_3d_scale<scale)
	g.budget.sample(g,.32)
	check("One stall does not change quality",g.budget.step==1)
	for i in 800:g.budget.sample(g,.012)
	check("Stable headroom restores image quality",g.budget.step==0 and is_equal_approx(g.get_viewport().scaling_3d_scale,scale))
	g.hud.change("quality",1)
	check("Performance always available",g.prefs.quality==0 and not g.art.rich)
	g.hud.change("quality",-1)
	var prefs=load("res://archive.gd").new()
	check("Automatic quality persists",prefs.prefs.quality==3 and g.art.rich)
	joy(JOY_BUTTON_DPAD_DOWN)
	check("Pad menu navigation",g.pad.enabled and g.hud.selection==1)
	joy(JOY_BUTTON_DPAD_UP)
	press(KEY_ENTER)
	check("Begin by keyboard",g.mode=="play" and g.archive.journey!=null)
	advance(61)
	press(KEY_E)
	advance(190)
	check("Accelerates and tunes radio",g.speed>7. and g.mix.transmission=="platform")
	press(KEY_F)
	advance(30)
	check("Switches motor",g.aux and g.noise>0.)
	joy(JOY_BUTTON_BACK)
	check("Controller manual",g.mode=="guide")
	joy(JOY_BUTTON_B)
	check("Guide to pause",g.mode=="pause")
	joy(JOY_BUTTON_START)
	check("Pad resumes",g.mode=="play")
	press(KEY_ESCAPE)
	var at=g.distance
	advance(10)
	check("Pause freezes journey",g.mode=="pause" and g.distance==at)
	g.hud.choose("settings")
	g.hud.choose("master",-1)
	var restored=load("res://archive.gd").new()
	restored.read_save(g)
	check("Saved preferences and verified snapshot on disk",restored.prefs.master==69 and restored.journey!=null and restored.journey.distance==at and restored.error.is_empty())
	press(KEY_ESCAPE)
	g.save_stop(false)
	check("Save to title",g.mode=="title")
	g.hud.choose("reel")
	g.mix.rumble=.005
	advance(335)
	check("Cinematic keeps thunder on its cue sheet",is_equal_approx(g.mix.rumble,.005))
	check("Transmission enters station",g.mode=="reel" and g.reel.shot==1)
	press(KEY_ESCAPE)
	check("Skipping preserves save",g.mode=="title" and g.archive.journey.distance==at)
	g.hud.choose("new")
	check("Confirm overwrite",g.mode=="confirm")
	press(KEY_ESCAPE)
	await process_frame
	await process_frame
	point(Vector2(124,398))
	check("Resume by pointer at rest",g.mode=="play" and g.distance==at and g.speed==0. and not g.aux)
	advance(25)
	press(KEY_E)
	for frame in 1400:
		advance(1)
		if g.phase=="dock":break
	check("Brakes at Cistern",g.phase=="dock" and not g.walking)
	check("Arrival starts with the cab secured",g.arrival.active and g.hud.location==0. and g.archive.journey.phase=="dock")
	var before=g.tide
	var eye=g.camera.position
	advance(10)
	check("Camera moves without spending Tide",before==g.tide and g.camera.position.distance_to(eye)>.01)
	press(KEY_ESCAPE)
	check("Pause interrupts arrival and restores camera",g.mode=="pause" and not g.arrival.active and not g.cab.visible)
	press(KEY_ESCAPE)
	var codes=[[1,3],[0,0,1],[0,0,0,1,2,2,2],[],[1,2,3],[0,0,2]]
	for stage in 6:
		if stage!=0:
			g.distance=stage*192.-.012
			advance(28)
			check("Station arrival "+str(stage),g.arrival.active)
		if stage==3:joy(JOY_BUTTON_X)
		else:press(KEY_E)
		check("Disembark platform "+str(stage),g.stage==stage and g.walking and not g.arrival.active)
		g.invuln=150.
		var board=g.art.relief.boards[stage]
		var toward=board.basis.z.normalized()
		check("Photo board blocks shots "+str(stage),g.blocked(board.position+toward*.34,-toward,.48))
		if stage!=1:
			var exhibit=g.art.MARKS[stage]
			var edge=g.legal(exhibit)
			var ground_ray=g.blocked(exhibit+Vector3(.0,.21,.86),Vector3.FORWARD,1.)
			check("Exhibit blocks movement and low trace "+str(stage),exhibit.distance_to(edge)>.48 and ground_ray)
		if stage==0:
			var angle=g.yaw
			var e=InputEventMouseMotion.new()
			e.screen_relative=Vector2(40,0)
			g._input(e)
			advance(29)
			check("Mouse look",g.yaw<angle)
			press(KEY_F)
			check("Lamp drains",g.lamp_on and g.torch_cell<48.)
			press(KEY_P)
			check("Physical lure",g.art.lure.visible and g.cans==1)
			press(KEY_SPACE)
			advance(15)
			check("Jump",g.altitude>1.)
			advance(55)
			press(KEY_C)
			check("Crouch",g.crouch)
			point(Vector2(640,360))
			advance(4)
			check("Fire and ejection",g.mag==5 and g.art.pool_index==1)
			press(KEY_R)
			advance(59)
			check("Hand brings charge into view",g.art.strikes.offhand.visible and g.art.strikes.charge.visible and g.art.strikes.arm.visible)
			advance(91)
			check("Second hand clears on completion",not g.art.strikes.offhand.visible and not g.art.strikes.arm.visible)
			check("Reload",g.mag==6 and g.reserve==17)
			press(KEY_B)
			advance(25)
			point(Vector2(640,360))
			advance(18)
			check("Burst",g.pair and g.mag==0)
			press(KEY_B)
			press(KEY_1)
			advance(35)
			check("Blade selected",g.weapon==1)
			var still=g.yaw
			axis(JOY_AXIS_RIGHT_X,.12)
			check("Drift rejected",g.yaw==still)
			axis(JOY_AXIS_RIGHT_X,.65)
			advance(8)
			axis(JOY_AXIS_RIGHT_X,0.)
			check("Analog look",g.yaw<still-.1)
			var origin=g.pos
			axis(JOY_AXIS_LEFT_Y,-1.)
			advance(16)
			axis(JOY_AXIS_LEFT_Y,0.)
			check("Analog walk",g.pos.distance_to(origin)>.18)
			joy(JOY_BUTTON_Y)
			check("Pad cycle",g.weapon==0)
			advance(34)
			axis(JOY_AXIS_TRIGGER_LEFT,.75)
			check("Trigger focus",g.sighted)
			axis(JOY_AXIS_TRIGGER_LEFT,0.)
			axis(JOY_AXIS_TRIGGER_RIGHT,.9)
			check("Trigger held",g.pressed)
			axis(JOY_AXIS_TRIGGER_RIGHT,.1)
			check("Trigger released",not g.pressed)
			g.controller_changed(7,false)
			check("Unplug pauses safely",g.mode=="pause" and not g.pad.enabled)
			press(KEY_ESCAPE)
		if stage==2:
			press(KEY_3)
			advance(30)
			point(Vector2.ZERO)
			check("Choir unlocked and fires",g.choir_mag==29)
		visit(g.stations[stage].cache.position)
		check("Fuse secured "+str(stage),g.has_fuse)
		if stage==0:
			press(KEY_G)
			advance(139)
			g.hp=20
			press(KEY_H)
			advance(139)
			check("Collect and heal",g.hp>20)
		if stage in g.EXTRA:visit(g.stations[stage].secondary.position)
		visit(g.stations[stage].switch.position)
		check("Relay restored "+str(stage),g.online)
		var wing=g.wings[stage]
		visit(wing.points.T)
		if stage==3:
			visit(wing.points.K)
			for k in g.chart:codes[3].append(int(k)-1)
		visit(wing.points.P)
		check("Terminal "+str(stage),g.solving and g.hud.state.panel)
		if stage==0:
			g.save_stop(false)
			g.launch("continue")
			check("Continue inside panel",g.solving and g.hud.state.panel)
			g.invuln=100.
			await process_frame
			await process_frame
			point(Vector2(565,370))
			point(Vector2(865,370))
		elif stage==1:
			for k in codes[stage]:joy([JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_X][k])
			check("Pad terminal inputs",g.unlocked and g.pad.enabled)
		else:
			for k in codes[stage]:press(KEY_1+k)
		check("Interlock cleared "+str(stage),g.unlocked)
		if stage==1:joy(JOY_BUTTON_RIGHT_SHOULDER)
		else:press(KEY_E)
		advance(3)
		if stage<5:
			visit(Vector3(1.7,0,.14))
			check("Board "+str(stage),not g.walking and g.stage==stage+1)
	visit(g.wings[5].points.X)
	check("Intake Hall checkpoint",g.boss_active)
	advance(125)
	g.hp=1
	g.invuln=0.
	g.begin_attack("Spores")
	g.phase_lock=.51
	advance(1)
	check("Death menu",g.mode=="dead")
	g.hud.choose("retry")
	check("Retry keeps ledger",g.tags.size()==6 and g.hp==100 and g.boss_active)
	for phase in 3:
		advance(144)
		g.impact(g.mother,400,false)
	check("Kiln Host falls",g.boss_down)
	g.pos=g.arena_entry+Vector3.FORWARD*.01
	g.pos=g.legal(g.pos+Vector3.BACK*.06)
	visit(Vector3(1.7,0,.14))
	advance(38)
	press(KEY_E)
	advance(1450)
	check("West Bank clears journey",g.phase=="won" and g.mode=="won" and not FileAccess.file_exists("user://journey.dat"))
	check("Crew ending",g.note.contains("six names"))
	check("Crew homecoming on radio","crew" in g.mix.clips or g.mix.transmission=="crew")
	check("West Bank signal assembled",g.art.drums.size()==4 and g.art.indicators.size()==6)
	g.art.set_signal(0.)
	check("Signal starts on hold",g.art.drums.all(func(n):return is_zero_approx(n.rotation.x)) and g.art.indicators.all(func(n):return not n.visible))
	for j in 6:
		g.art.set_signal(.32+.17*j)
		check("Active relay "+str(j+1),g.art.indicators.filter(func(n):return n.visible).size()==j+1)
	for j in 4:
		g.art.set_signal(1.24+.31*j)
		check("Turning drum "+str(j),absf(g.art.drums[j].basis.z.y)>.98)
	g.art.set_signal(3.2)
	check("Signal reads open",g.art.drums.all(func(n):return n.basis.z.z<-.99))
	g.art.reset()
	check("New journey resets signal",g.art.indicators.all(func(n):return not n.visible) and g.art.drums[0].basis.z.z>.99)
	g.arrival.finish(g)
	g.prefs.arrivals=false
	g.arrival.start(g)
	check("Arrivals can be disabled",not g.arrival.active)
	g.open_menu("title")
	g.launch("start")
	g.stage=g.TERMINUS
	g.distance=g.stage*192.-.01
	g.reset_leg()
	g.phase="ride"
	g.throttle=true
	g.speed=.55
	advance(1)
	check("Home without crew tags",g.phase=="won" and g.note.contains("first train") and g.tags.is_empty())
	check("Standard homecoming on radio","clear" in g.mix.clips or g.mix.transmission=="clear")
	var torn=FileAccess.open("user://journey.dat",FileAccess.WRITE)
	torn.store_string("broken\n{}")
	torn.close()
	g.archive.read_save(g)
	check("Broken save is detected",g.archive.journey==null and g.archive.error!="")
	g.open_menu("title")
	g.hud.choose("new")
	check("Protect damaged save until confirmed",g.mode=="confirm")
	g.hud.choose("start")
	check("New journey repairs damaged save",g.archive.error=="" and g.archive.journey.hp==100)
	g.stage=0
	g.distance=0.
	g.reset_leg()
	g.phase="dock"
	g.walking=true
	g.pos=Vector3(5.,0,-3.)
	var f=g.foes[0]
	g.spawn(f,Vector3(5.,0,-6.),true,false)
	check("Rosette spawn and paired gills",f.head.mesh==g.parts.Rosette and f.gills.all(func(n):return n.visible))
	f.wind=.51
	for j in 22:g.animate_actor(f,.016,1.55)
	check("Windup opens both gills",f.opening>.85 and f.gills[1].rotation.z>.16)
	g.colony.hit(g,f)
	g.animate_actor(f,.016,.1)
	check("Hit impulse moves neck",absf(f.response.x)>.01)
	g.spawn(f,Vector3(5.,0,-6.),true,false,true)
	check("Warden reuse resets pose",f.response==Vector2.ZERO and f.vesper.visible and f.gills.all(func(n):return not n.visible))
	g.spawn(g.foes[1],Vector3(5.91,0,-6.),true,false)
	check("Brine has a separate silhouette",g.foes[1].head.mesh==g.parts.Brine)
	g.spawn(f,Vector3(5.,0,-6.),true,false)
	g.aim_target=f
	g.aim_head=false
	g.choir_mag=30
	g.sing()
	g.art.shot(g,true)
	check("Choir arcs only between contacts",g.art.strikes.pending.is_empty() and g.art.strikes.wisps.any(func(b):return b.life>0. and b.kind==3))
	g.art.strikes.reset()
	g.marked=.2
	g.aim_target=null
	g.discharge()
	g.art.shot(g,false)
	check("A miss immediately after a hit still casts",g.art.strikes.pending.size()==1)
	g.art.reset()
	check("Retry clears pooled impacts",g.art.strikes.pending.is_empty() and g.art.strikes.wisps.all(func(b):return not b.node.visible))
	g.mix.stop_all()
	g.set_process(false)
	await create_timer(.22).timeout
	quit(mini(1,errors))
