extends SceneTree
var g
var path_out=OS.get_environment("STILLS")
func _initialize():
	call_deferred("run")

func shoot(id,n=4):
	g.hud.tick(0.)
	for t in n:await RenderingServer.frame_post_draw
	var snap=root.get_texture().get_image()
	var status=snap.save_jpg(path_out+"/"+id+".jpg",.95)
	print(id," saved=",status," calls=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," triangles=",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," fps=",Engine.get_frames_per_second())
func settle(n=10):
	for i in n:g._process(1./60.)

func arrive(level):
	g.mix.hush()
	g.stage=level
	g.distance=level*192.
	g.reset_leg()
	g.phase="dock"
	g.populate()
	g.handle("2")
	g.walking=true
	g.pos=Vector3(2.33,0,0)
	g.yaw=-.48
	g.pitch=-.075
	g.save_leg()
	g.invuln=100.
	g.hud.fade=0.
	g.hud.location=0.
	g.cooldown=0.
	settle(28)

func run():
	g=load("res://desktop.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_process_input(false)
	g.prefs.quality=2
	g.configure(false)
	settle(60)
	await shoot("title")
	g.launch("start")
	settle(70)
	await shoot("cab")
	g.handle("e")
	settle(432)
	await shoot("rail")
	g.distance=-124.
	g.train.transform=g.rail(g.distance)
	g.yaw=-.32
	g.animate_city(g.distance,g.tide,0.,false,0,0.)
	g.update_cam(.016)
	await shoot("relief")
	g.stage=1
	g.distance=62.
	g.train.transform=g.rail(g.distance)
	g.yaw=-.28
	g.animate_city(g.distance,g.tide,0.,false,1,0.)
	g.update_cam(.016)
	g.art.tick(g,.016)
	await shoot("siding")
	arrive(0)
	await shoot("cistern")
	g.pos=Vector3(5.,0,-3)
	g.yaw=-.18
	g.pitch=-.1
	g.spawn(g.foes[0],Vector3(5.51,0,-5.46),false,false)
	g.foes[0].turn=PI*.08
	g.foes[0].stun=1.
	g.foes[0].to=g.pos
	g.foes[0].alert=4.
	settle(5)
	await shoot("rosette")
	var enemy=g.foes[0]
	enemy.kind=2
	enemy.head.mesh=g.parts.Brine
	for fin in enemy.gills:fin.hide()
	settle(8)
	await shoot("brine")
	enemy.kind=0
	enemy.head.mesh=g.parts.Receiver
	settle(3)
	await shoot("receiver")
	g.pos=Vector3(4.45,0,-9.24)
	g.yaw=.48
	g.pitch=-.034
	settle(5)
	await shoot("names")
	g.mag=1
	g.start_job("reload",2.2)
	settle(57)
	await shoot("charge")
	settle(82)
	arrive(0)
	g.pos=Vector3(5.,0,-3.)
	g.yaw=-.085
	g.pitch=-.06
	for j in 2:
		g.spawn(g.foes[j],Vector3(5.54-j*1.64,0,-6.23-.37*j),true,false)
		g.foes[j].stun=2.
		g.foes[j].turn=.12
	g.choir=true
	g.weapon=3
	g.choir_mag=30
	settle(25)
	g.trigger_time=.1
	settle(2)
	await shoot("current")
	settle(25)
	g.weapon=0
	g.pos=Vector3(5.,0,-.35)
	g.pitch=-.79
	g.yaw=.18
	settle(4)
	g.trigger_time=.1
	settle(1)
	for u in 3:await physics_frame
	settle(3)
	await shoot("scorch")
	g.pitch=0.
	g.yaw=0.
	g.foes[0].alive=false
	g.foes[0].body.hide()
	g.foes[1].alive=false
	g.foes[1].body.hide()
	g.choir=false
	g.has_fuse=true
	g.online=true
	g.pos=g.wings[0].points.S+Vector3.BACK*.5
	g.yaw=0.
	g.pitch=-.09
	settle(45)
	await shoot("pumpworks")
	g.open_panel()
	g.report()
	await shoot("panel")
	g.handle_panel("leave")
	g.report()
	g.open_menu("guide")
	await shoot("manual")
	g.pad.enabled=true
	await shoot("controller")
	g.pad.enabled=false
	g.open_menu("play")
	for n in [1,2,3,4,5]:
		arrive(n)
		if n>1:
			g.choir=true
			g.choir_mag=30
			g.weapon=3
			settle(7)
		await shoot(g.NAMES[n].to_lower().replace(" ","-"))
		if n==2:
			g.pos=Vector3(6.,0,-4.)
			g.yaw=0.
			g.pitch=.07
			g.spawn(g.foes[1],Vector3(6.,0,-7.8),true,false,true)
			g.foes[1].stun=2.
			settle(12)
			await shoot("warden")
			g.pos=g.wings[2].points.P
			g.yaw=0.
			g.online=true
			g.has_fuse=true
			g.open_panel()
			g.report()
			await shoot("registry")
			g.handle_panel("leave")
			g.report()
	g.online=true
	g.unlocked=true
	g.has_fuse=true
	g.start_boss()
	settle(136)
	await shoot("intake")
	g.shutdown()
