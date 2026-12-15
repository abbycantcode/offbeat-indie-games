extends SceneTree
var g
func _initialize():call_deferred("run")
func run():
	g=load("res://desktop.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.reel.start(g)
	var n=0
	for frame in 1060:
		g._process(1./30.)
		if frame in [74,222,401,526,661,789,899,994]:
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image()
			img.save_jpg(OS.get_environment("STILLS")+"/cut"+str(n)+".jpg",.93)
			n+=1
	g.shutdown()
