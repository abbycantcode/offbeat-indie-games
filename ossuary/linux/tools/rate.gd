extends "res://../tools/photo.gd"

func measure(label,frames):
	var costs=[]
	var begin=Time.get_ticks_usec()
	var prev=begin
	for frame in frames+20:
		if label.begins_with("Combat"):
			g.yaw=-.32+.31*cos(frame*.023)
			g.pos.x=5.3+1.62*sin(frame*.036)
			g.pitch=-.049+.07*sin(frame*.067)
			if frame%8==0:
				g.choir_mag=30
				g.trigger_time=.096
		g._process(.0167)
		await RenderingServer.frame_post_draw
		var now=Time.get_ticks_usec()
		if g.prefs.quality==3:g.budget.sample(g,(now-prev)*.000001)
		if frame==19:begin=now
		if frame>=20:costs.append((now-prev)*.001)
		prev=now
	costs.sort()
	print("%s    %.1f fps  /  median %.1f ms  /  p95 %.1f ms  /  %d calls  /  %d prim"%[label,frames*1e6/(prev-begin),costs[frames/2],costs[int(.95*frames)],Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])

func run():
	g=load("res://desktop.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_process_input(false)
	g.prefs.quality=2
	g.configure(false)
	g.launch("start")
	if "--panel-test" in OS.get_cmdline_user_args():
		g.prefs.quality=3
		g.configure(false)
		print("Panel size ",DisplayServer.window_get_size())
		await patrol(3,560)
		g.shutdown()
		return
	g.handle("e")
	settle(90)
	await measure("Viaduct",130)
	for i in [1,2,0]:
		g.prefs.quality=i
		g.configure(false)
		arrive(0)
		await measure("Cistern "+str(i),120)
	g.prefs.quality=1
	g.configure(false)
	arrive(5)
	await measure("Furnace",120)
	g.has_fuse=true
	g.online=true
	g.pos=g.wings[5].points.S+Vector3.BACK*.5
	g.yaw=0.
	g.pitch=-.09
	await measure("Kiln",120)
	for q in [2,3]:await patrol(q,300)
	g.shutdown()

func patrol(q,frames):
	g.prefs.quality=q
	g.configure(false)
	g.rng.seed=2126
	arrive(5)
	g.choir=true
	g.weapon=3
	g.choir_mag=30
	g.art.salvage.stage(5)
	for n in 8:
		g.spawn(g.foes[n],Vector3(4.62+n%4*1.63,0.,-8.-floori(n/4.)*4.6),true,false,n%4==3)
	var start=g.art.pool_index
	await measure("Combat "+str(q),frames)
	print("Furnace, rail patrol under fire: ",g.art.pool_index-start," shots, ",g.art.salvage.fallen.size()," active ragdolls, scale ",g.get_viewport().scaling_3d_scale)
	assert(g.art.pool_index-start>=35)
	g.art.reset()
