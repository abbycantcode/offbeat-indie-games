extends "res://../tools/photo.gd"
func run():
	g=load("res://desktop.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_process_input(false)
	g.launch("start")
	arrive(0)
	g.pos=Vector3(5.4,0,-7.)
	g.yaw=0.
	g.pitch=-.13
	g.spawn(g.foes[0],Vector3(5.84,0,-9.82),true,false)
	for i in 12:
		g._process(1./60.)
		await physics_frame
	g.art.shot(g,false)
	g.impact(g.foes[0],140,false)
	g.report()
	var rig=g.art.salvage.fallen[0]
	for i in 153:
		g._process(1./60.)
		await physics_frame
		if i in [24,136]:
			g.hud.tick(0.)
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg(path_out+"/fall"+str(i)+".jpg",.94)
		if i==37:
			g.open_menu("pause")
			await physics_frame
			var hold=rig.parts[0].global_position
			for n in 8:await physics_frame
			if not hold.is_equal_approx(rig.parts[0].global_position):
				printerr("FAIL physics continued during pause")
				quit(1)
				return
			g.open_menu("play")
	var y=rig.parts[0].global_position.y
	var debris=g.art.salvage.pieces[0].body
	print("Rest height ",y,"   first casing ",debris.global_position)
	for part in rig.parts:
		if part.global_position.distance_to(rig.parts[0].global_position)>2.2 or not part.global_position.is_finite():
			printerr("FAIL disconnected joint")
			quit(1)
			return
	if y<.04 or y>.95 or debris.position.y<.001 or debris.position.y>.36:
		printerr("FAIL floor collision")
		quit(1)
		return
	g.art.strikes.reset()
	g.pos=Vector3(5.13,0,-1.01)
	g.yaw=0.
	g.pitch=-.9
	g.update_cam(.016)
	g.art.strikes.shot(false)
	for n in 3:await physics_frame
	var marks=g.art.strikes.plates.filter(func(p):return p.life>0.)
	if marks.is_empty() or absf(marks.back().origin.y)>.07 or marks.back().axis.y<.94:
		printerr("FAIL Jolt impact point or normal")
		quit(1)
		return
	print("PASS Miss ray lands on the deck with an upward normal")
	print("PASS Jolt pose handoff, pause, connected joints, floor and ejection")
	g.shutdown()
