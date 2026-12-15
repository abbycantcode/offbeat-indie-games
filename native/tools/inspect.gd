extends SceneTree
var game
var out = OS.get_environment("SHOTS")
var errors = 0


func _initialize():
	call_deferred("run")


func frames(n = 4):
	for i in n:
		await process_frame


func shot(label, n = 6):
	await frames(n)
	await RenderingServer.frame_post_draw
	var im = root.get_texture().get_image()
	im.save_png(out + "/" + label + ".png")
	print(
		label,
		"  ",
		game.mode,
		"  ",
		Engine.get_frames_per_second(),
		" FPS  ",
		Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		" triangles"
	)


func press(k):
	var ev = InputEventKey.new()
	ev.keycode = k
	ev.pressed = true
	game._input(ev)
	await frames(3)


func check(value, msg):
	if not value:
		errors += 1
		push_error(msg)


func run():
	if out.is_empty():
		quit(1)
		return
	game = load("res://ocean.tscn").instantiate()
	root.add_child(game)
	game.focus_pause = false
	await shot("title", 45)
	await press(KEY_ENTER)
	await shot("districts")
	await press(KEY_ENTER)
	await shot("brief")
	await press(KEY_ENTER)
	check(game.mode == "play", "enter dive")
	await shot("quay", 88)
	await press(KEY_H)
	check(game.hidden, "toggle visor")
	await shot("panorama")
	await press(KEY_F12)
	check(game.toast.begins_with("Photo saved"), "F12 to user data")
	await press(KEY_H)
	await press(KEY_R)
	check(game.s.time - game.s.ping < 2., "sonar")
	await press(KEY_M)
	var paused = game.s.air
	await shot("chart")
	check(paused == game.s.air, "oxygen paused")
	await press(KEY_ENTER)
	check(game.mode == "play" and game.s.pin == game.s.homes[0], "map pin")
	await press(KEY_J)
	await press(KEY_RIGHT)
	await press(KEY_RIGHT)
	await shot("journal")
	await press(KEY_ESCAPE)
	await press(KEY_ESCAPE)
	await shot("pause")
	game.choose("manual")
	await shot("manual")
	game.back()
	game.choose("options")
	game.choose("sensitivity")
	await shot("options")
	for i in 3:
		game.choose("quality")
		game.choose("resolution")
		await frames(6)
		check(game.world.preset == game.quality, "quality setting")
	game.choose("resolution")
	game.choose("audio")
	check(not game.audio.enabled, "audio toggle")
	game.choose("audio")
	game.back()
	game.choose("play")
	game.s.p = game.s.homes[0].p + Vector3(1., 0., 2.7)
	game.s.pitch = .1
	await shot("home")
	game.s.p = game.s.jobs[0].p + Vector3(0, .15, 3.25)
	game.s.pitch = .01
	await shot("relay")
	game.s.air = .025
	await shot("loss")
	game.choose("start")
	await frames()
	check(game.s.air > 56 and game.mode == "play", "retry")
	game.home()
	await frames()
	game.ui.point(Vector2(229, 514), true)
	await frames()
	check(game.mode == "districts" and game.tour, "mouse selects free dive")
	game.choose("zone0")
	game.choose("start")
	await frames()
	game.change("chart")
	await shot("trench")
	game.back()
	for i in 4:
		var e = game.s.echoes[i]
		game.s.p = (
			e.base
			+ [
				Vector3(17., 34., 55.),
				Vector3(54., 23., 19.),
				Vector3(0., 19., 75.),
				Vector3(26., 38., 60.)
			][i]
		)
		game.s.pitch = .025
		game.s.yaw = [-.32, -1.22, 0., -.41][i]
		game.s.pin = e
		await shot("site" + str(i), 25)
		check(
			not game.s.blocked(e.p, .43) and e.p.y > game.s.floor_at(e.p.x, e.p.z) + 1.2,
			"station clearance"
		)
		if i == 1:
			game.hidden = true
			await shot("wreck", 12)
			game.hidden = false
		game.s.p = e.p
		for j in 93:
			game.s.step(1. / 60, Vector3.ZERO, false, false, true)
		check(e.done, "listening station")
	game.s.p = Vector3(3, 23, -58)
	game.s.yaw = -.08
	game.s.pitch = .08
	await shot("arches")
	for i in [1, 2, 3]:
		game.selected = i
		game.tour = false
		game.start_dive()
		await shot("district" + str(i), 50)
		if i == 1:
			game.s.p = game.s.job.p + Vector3(0, 0, 3.)
			await shot("pressure")
	game.s.p = Vector3(275., -143., 10.)
	await frames(12)
	print("Measured dive depth ", game.s.depth, " m")
	check(game.s.depth > 200., "deep dive")
	game.s.ended = "complete"
	await shot("ending")
	game.save_prefs()
	var reloaded = load("res://ocean.tscn").instantiate()
	reloaded.read_prefs()
	check(reloaded.found.size() == 4 and reloaded.sense == game.sense, "save/load")
	reloaded.inspect_view.free()
	reloaded.display_model.free()
	reloaded.spinner.free()
	reloaded.audio.free()
	reloaded.ui.free()
	reloaded.free()
	game.audio.silence()
	await create_timer(.35).timeout
	print("UI checks failed: ", errors)
	quit(1 if errors else 0)
