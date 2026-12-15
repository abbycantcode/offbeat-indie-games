extends Node3D

const Dive = preload("res://dive.gd")
const World = preload("res://world.gd")
const SAVE = "user://logbook.cfg"
const LEVELS = ["Performance", "Balanced", "Cinematic"]
const SCALES = ["Auto", "70%", "85%", "100%"]
var data = JSON.parse_string(FileAccess.get_file_as_string("res://kit/data.json"))
var s
var world
var audio = preload("res://sound.gd").new()
var ui = preload("res://visor.gd").new()
var mode = "title"
var parent_page = "title"
var selected = 0
var tour = false
var page = 0
var seen = []
var records = [-1, -1, -1, -1]
var tapes = [false, false, false, false]
var found = []
var unlocked = 0
var quality = 1
var resolution = 0
var sense = 1.
var sway = true
var show_fps = false
var fullscreen = false
var save_error = false
var sim_step = 0.
var fps_timer = 0.
var hidden = false
var toast = ""
var ttl = 0.
var moment = 0.
var cooldown = 0.
var focus_pause = true
var inspect_view = SubViewport.new()
var display_model = MeshInstance3D.new()
var spinner = Node3D.new()
var closing = false


func _ready():
	get_tree().auto_accept_quit = false
	read_prefs()
	add_child(audio)
	var layer = CanvasLayer.new()
	add_child(layer)
	ui.game = self
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	setup_viewer()
	load_zone(0, true)
	change("title")
	if fullscreen:
		window_mode()
	print(
		"Borrowed Air    /    ",
		RenderingServer.get_video_adapter_name(),
		"    /    ",
		RenderingServer.get_current_rendering_method()
	)


func read_prefs():
	var file = ConfigFile.new()
	if file.load(SAVE) != OK:
		return
	unlocked = clampi(int(file.get_value("log", "unlocked", 0)), 0, 3)
	for i in 4:
		records[i] = clampi(
			int(file.get_value("log", "record" + str(i), -1)), -1, data.districts[i].homes.size()
		)
		tapes[i] = file.get_value("log", "tape" + str(i), false) == true
	for i in 9:
		if file.get_value("log", "fish" + str(i), false) == true:
			seen.append(i)
	for i in 16:
		if file.get_value("log", "site" + str(i), false) == true:
			found.append(i)
	audio.enabled = file.get_value("options", "sound", true) == true
	sway = file.get_value("options", "sway", true) == true
	fullscreen = file.get_value("options", "fullscreen", false) == true
	show_fps = file.get_value("options", "fps", false) == true
	sense = clampf(float(file.get_value("options", "sensitivity", 1.)), .25, 2.5)
	quality = clampi(int(file.get_value("options", "quality", 1)), 0, 2)
	resolution = clampi(int(file.get_value("options", "scale", 0)), 0, 3)


func save_prefs():
	var file = ConfigFile.new()
	file.set_value("log", "unlocked", unlocked)
	for i in 4:
		file.set_value("log", "record" + str(i), records[i])
		file.set_value("log", "tape" + str(i), tapes[i])
	for i in seen:
		file.set_value("log", "fish" + str(i), true)
	for i in found:
		file.set_value("log", "site" + str(i), true)
	for k in ["quality", "fullscreen", "sway"]:
		file.set_value("options", k, get(k))
	file.set_value("options", "scale", resolution)
	file.set_value("options", "fps", show_fps)
	file.set_value("options", "sensitivity", sense)
	file.set_value("options", "sound", audio.enabled)
	save_error = file.save(SAVE) != OK


func setup_viewer():
	inspect_view.size = Vector2i(810, 540)
	inspect_view.transparent_bg = true
	inspect_view.own_world_3d = true
	inspect_view.msaa_3d = Viewport.MSAA_2X
	inspect_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(inspect_view)
	var cam = Camera3D.new()
	cam.position = Vector3(0, 0, 7.6)
	cam.fov = 33.
	inspect_view.add_child(cam)
	var light = DirectionalLight3D.new()
	light.rotation = Vector3(-.64, -.4, 0)
	light.light_energy = 1.65
	inspect_view.add_child(light)

	inspect_view.add_child(spinner)

	spinner.add_child(display_model)


func journal():
	var mesh = world.models[page][0]
	display_model.mesh = mesh
	var box = mesh.get_aabb()
	display_model.position = -box.get_center()
	var shader = world.wildlife.duplicate()
	shader.set_shader_parameter("specimen", true)
	shader.set_shader_parameter("lamp", .42)
	shader.set_shader_parameter("clarity", 1.)
	shader.set_shader_parameter("station_pos", Vector3(100, 100, 100))
	display_model.material_override = shader
	var e = data.entries[page]
	spinner.rotation = Vector3(e[5], e[6], 0.)
	spinner.scale = Vector3.ONE * minf(4.92 / maxf(box.size.z, box.size.x), 3.12 / box.size.y)
	if page == 8:
		# Leave room for both wingtips at full extension.
		spinner.rotation = Vector3(.38, -.46, 0.)
		spinner.scale *= .89
	inspect_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS


func load_zone(id, explore):
	if world:
		remove_child(world)
		world.queue_free()
	s = Dive.new(data.districts[id], id, explore)
	s.cue.connect(on_cue)
	for e in s.echoes:
		e.done = found.has(id * 4 + e.id)
	if explore:
		s.pin = s.next_echo()
	world = World.new()
	add_child(world)
	world.setup(s, quality)
	apply_options()
	sim_step = 0.
	ttl = 0.
	hidden = false
	cooldown = 0.


func apply_options():
	world.apply_quality(quality)
	world.sway = sway
	var viewport = get_viewport()
	viewport.mesh_lod_threshold = [3., 1.65, 1.][quality]
	viewport.use_debanding = quality > 0
	viewport.msaa_3d = Viewport.MSAA_2X if quality == 2 else Viewport.MSAA_DISABLED
	viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	var target = float([970, 1280, 1660][quality])
	var scale = clampf(target / maxf(640., get_window().size.x), .57, 1.)
	viewport.scaling_3d_scale = [scale, .70, .85, 1.][resolution]
	fps_timer = 0.


func window_mode():
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	)
	await get_tree().process_frame
	apply_options()


func on_cue(sound, text):
	audio.play(sound)
	if text:
		toast = text
		ttl = 6.5 if text.length() > 68 else 3.4
	var changed = false
	for id in s.survey:
		if not seen.has(id):
			seen.append(id)
			changed = true
	if s.tape.done and not tapes[s.index]:
		tapes[s.index] = true
		changed = true
	for e in s.echoes:
		if e.done and not found.has(s.index * 4 + e.id):
			found.append(s.index * 4 + e.id)
			changed = true
	if changed:
		save_prefs()


func change(next):
	if mode == "journal":
		inspect_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if next in ["chart", "journal", "manual", "options"]:
		parent_page = mode
	mode = next
	world.title = (
		mode == "title"
		or (mode in ["districts", "brief", "options", "manual", "journal"] and not ui.in_dive)
	)
	if mode == "title":
		ui.in_dive = false
	if mode == "journal":
		journal()
	if mode == "play":
		ui.in_dive = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if mode == "play" else Input.MOUSE_MODE_VISIBLE
	ui.reset()
	ui.queue_redraw()


func start_dive():
	load_zone(selected, tour)
	change("play")
	audio.play("vent")


func home():
	if ui.in_dive or not s.free_swim or s.index != 0:
		load_zone(0, true)
	selected = unlocked
	change("title")


func back():
	match mode:
		"play":
			change("pause")
		"pause":
			change("play")
		"brief":
			change("districts")
		"chart", "manual", "journal", "options":
			change(parent_page)
		"districts", "result", "leave":
			home()


func choose(action, delta = 1):
	audio.play("tick")
	match action:
		"campaign", "explore":
			tour = action == "explore"
			selected = 0 if tour else unlocked
			change("districts")
			ui.choice = selected
		"back":
			back()
		"play", "pause", "manual", "chart", "journal", "options":
			change(action)
		"home":
			home()
		"start":
			start_dive()
		"next":
			selected = s.index + 1
			ui.in_dive = false
			change("brief")
		"quit":
			close_game()
		"previous_page", "next_page":
			page = posmod(page + (-1 if action == "previous_page" else 1), data.entries.size())
			journal()
		"quality", "resolution", "sensitivity", "sway", "fullscreen", "audio", "fps":
			match action:
				"quality":
					quality = posmod(quality + delta, 3)
				"resolution":
					resolution = posmod(resolution + delta, 4)
				"sensitivity":
					sense = .25 * float(1 + posmod(roundi(sense * 4) - 1 + delta, 10))
				"sway":
					sway = not sway
				"fullscreen":
					fullscreen = not fullscreen
					window_mode()
				"audio":
					audio.enabled = not audio.enabled
					AudioServer.set_bus_mute(0, not audio.enabled)
				"fps":
					show_fps = not show_fps
			apply_options()
			save_prefs()
		_:
			if action.begins_with("zone"):
				selected = int(action.right(1))
				change("brief")
			elif action.begins_with("pin"):
				var i = int(action.substr(3))
				var list = s.echoes if s.free_swim else s.homes + [s.tape, s.job]
				s.pin = list[i]
				change("play")


func close_game():
	if closing:
		return
	closing = true
	audio.silence()
	# Give the mixer a final buffer to release active Vorbis playbacks.
	await get_tree().create_timer(.2).timeout
	get_tree().quit()


func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		close_game()
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and mode == "play" and focus_pause:
		change("pause")


func _input(event):
	if closing:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k = event.keycode
		if k == KEY_F11:
			choose("fullscreen")
			return
		if mode == "play":
			match k:
				KEY_ESCAPE, KEY_P, KEY_TAB:
					change("pause")
				KEY_M:
					change("chart")
				KEY_J:
					change("journal")
				KEY_H:
					hidden = not hidden
				KEY_F12:
					photo()
				KEY_F:
					s.aim(0., true)
				_:
					s.interact(k)
		elif (
			k == KEY_ESCAPE
			or (k == KEY_M and mode == "chart")
			or (k == KEY_J and mode == "journal")
			or (k in [KEY_P, KEY_TAB] and mode == "pause")
		):
			back()
		elif mode == "journal" and k in [KEY_LEFT, KEY_RIGHT]:
			choose("previous_page" if k == KEY_LEFT else "next_page")
		else:
			ui.key(k)
	elif event is InputEventMouseMotion:
		if mode == "play":
			s.yaw += event.screen_relative.x * .00205 * sense
			s.pitch = clampf(s.pitch - event.screen_relative.y * .00205 * sense, -1.535, 1.535)
		elif mode == "journal" and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			spinner.rotation.y += event.relative.x * .009
			spinner.rotation.x = clampf(spinner.rotation.x + event.relative.y * .008, -1.44, 1.44)
		else:
			ui.point(event.position, false)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if mode == "play":
				s.aim(0., true)
			else:
				ui.point(event.position, true)
		elif mode == "journal" and event.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP]:
			choose("previous_page" if event.button_index == MOUSE_BUTTON_WHEEL_UP else "next_page")


func photo():
	ui.visible = false
	await RenderingServer.frame_post_draw
	var path = "user://%s.png" % Time.get_datetime_string_from_system().replace(":", "-")
	var ok = get_viewport().get_texture().get_image().save_png(path) == OK
	ui.visible = true
	toast = "Photo saved   /   " + ProjectSettings.globalize_path(path) if ok else "Could not save photo"
	ttl = 5.


func down(k):
	return Input.is_physical_key_pressed(k)


func axis(a, b):
	return float(down(a)) - float(down(b))


func _process(elapsed):
	if closing:
		return
	var dt = minf(.1, elapsed)
	moment += dt
	audio.update(dt, s, mode)
	if mode == "play":
		ttl -= dt
		s.yaw += axis(KEY_RIGHT, KEY_LEFT) * 2.37 * dt
		s.pitch = clampf(s.pitch + axis(KEY_UP, KEY_DOWN) * 1.76 * dt, -1.535, 1.535)
		var motion = Vector3(
			axis(KEY_D, KEY_A), axis(KEY_SPACE, KEY_Q) - float(down(KEY_CTRL)), axis(KEY_W, KEY_S)
		)
		sim_step += dt
		while sim_step >= 1. / 60.:
			s.step(
				1. / 60.,
				motion,
				down(KEY_SHIFT),
				down(KEY_C),
				down(KEY_E),
				down(KEY_X),
				down(KEY_F) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
			)
			sim_step -= 1. / 60.
		if s.time > cooldown + 4.:
			cooldown = s.time + 24.
			audio.play("whale")
		world.tick(dt)
		if s.ended:
			if s.ended == "complete":
				records[s.index] = maxi(records[s.index], s.safe)
				unlocked = mini(3, maxi(unlocked, s.index + 1))
				save_prefs()
			else:
				audio.play("crush")
			change("result")
	elif not ui.in_dive and not s.ended:
		s.wildlife(dt)
		s.hunt(dt)
		world.tick(dt)
	if mode == "journal":
		display_model.material_override.set_shader_parameter("clock", moment)
		if sway and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			spinner.rotation.y += dt * .084
	# A slow control loop prevents resolution flutter around the frame budget.
	if resolution == 0 and mode == "play":
		fps_timer += dt
		if fps_timer > 3.:
			fps_timer = 0.
			var fps = Engine.get_frames_per_second()
			var scale = get_viewport().scaling_3d_scale
			if fps < 43 and scale > .58:
				get_viewport().scaling_3d_scale = maxf(.57, scale - .075)
			elif fps > 57 and scale < 1.:
				get_viewport().scaling_3d_scale = minf(1., scale + .04)
	ui.queue_redraw()
