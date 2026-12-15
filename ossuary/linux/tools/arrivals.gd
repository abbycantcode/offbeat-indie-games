extends SceneTree

var out=OS.get_environment("STILLS")
var movie=OS.get_environment("ARRIVAL_MOVIE")=="1"
func _initialize():call_deferred("run")

func run():
	if OS.get_environment("OSSUARY_CHECK")!="1" or out.is_empty():
		quit(2)
		return
	var g=load("res://desktop.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_process_input(false)
	g.launch("start")
	g.writing=false
	for i in 7:
		g.stage=i
		g.distance=i*192.-.01
		g.phase="ride"
		g.reset_leg()
		g.throttle=true
		g.speed=.55
		g._process(1./30.)
		if not g.arrival.active:
			printerr("FAIL no arrival ",i)
			quit(1)
			return
		var at=g.tide
		var a=g.arrival
		for frame in a.LENGTHS[i]:
			if movie or frame in [15,56,97]:
				await RenderingServer.frame_post_draw
				if not movie:
					var img=root.get_texture().get_image()
					if img.save_jpg(out+"/stop%d_%03d.jpg"%[i,frame],.94)!=OK:
						quit(1)
						return
			if not a.active or not g.camera.global_position.is_finite() or g.tide!=at:
				printerr("FAIL at ",i," frame ",frame," mode ",g.mode," active ",a.active," finite ",g.camera.global_position.is_finite()," tide ",g.tide," expected ",at)
				quit(1)
				return
			g._process(1./30.)
		if a.active:g._process(1./30.)
		if a.active or g.camera.global_transform.origin.distance_to(a.original.origin)>.01:
			printerr("FAIL camera not restored ",i)
			quit(1)
			return
		print("PASS ",i," ",a.NAMES[i]," ",a.LENGTHS[i]," frames")
	g.shutdown()
