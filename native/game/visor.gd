extends Control

const Dive = preload("res://dive.gd")
const heading = preload("res://media/BebasNeue-Regular.ttf")
const body = preload("res://media/IBMPlexSans-Regular.ttf")
const emblem = preload("res://air.svg")
const gold = Color("ffca78")
const mint = Color("83f9df")
const ivory = Color("fff6df")
const muted = Color("9fbfc0")
const coral = Color("ff8066")
const ink = Color("04161c")
const hair = Color(.63, .89, .88, .27)
const center = Vector2(720, 405)
const full = Rect2(0, 0, 1440, 810)
var game
var s
var shade = GradientTexture2D.new()
var fringe = GradientTexture2D.new()
var buttons = []
var choice = 0
var in_dive = false
var tags = []


func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.gradient = Gradient.new()
	shade.gradient.offsets = PackedFloat32Array([0., .16, .34, .52, .78, 1.])
	shade.gradient.colors = PackedColorArray(
		[
			Color("010d13f8"),
			Color("011119ed"),
			Color("03151bc2"),
			Color("00111a52"),
			Color("00101a00"),
			Color("00101a00")
		]
	)
	fringe.gradient = Gradient.new()
	fringe.gradient.offsets = PackedFloat32Array([0., .16, .5, .74, 1.])
	fringe.gradient.colors = PackedColorArray(
		[Color("000d18ad"), Color("000d1800"), Color("000d1800"), Color("000d1800"), Color("000b15bb")]
	)
	fringe.fill_to = Vector2(0., 1.)


func reset():
	choice = 0
	buttons.clear()
	tags.clear()


func key(k):
	if buttons.is_empty():
		return
	if k in [KEY_UP, KEY_W, KEY_DOWN, KEY_S, KEY_TAB]:
		choice = posmod(choice + (-1 if k == KEY_UP or k == KEY_W else 1), buttons.size())
		game.audio.play("tick")
	elif k in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_LEFT, KEY_RIGHT]:
		if k in [KEY_LEFT, KEY_RIGHT] and game.mode != "options":
			return
		game.choose(buttons[choice][1], -1 if k == KEY_LEFT else 1)


func point(pos, click):
	for i in buttons.size():
		if buttons[i][0].has_point(pos):
			choice = i
			if click:
				game.choose(buttons[i][1])
			return
	if click:
		for tag in tags:
			if tag[0].distance_to(pos) < 21.:
				game.choose(tag[1])
				return


func txt(x, y, value, sz = 20, col = ivory, font = body, align = 0):
	var label = str(value)
	if align:
		x -= font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x * align * .5
	var pos = Vector2(roundf(x), roundf(y))
	if game.mode == "play":
		draw_string(font, pos + Vector2(1, 2), label, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, Color("00080ac9"))
	draw_string(font, pos, label, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)


func small(x, y, label, col = muted):
	txt(x, y, label, 16, col)


func title(x, y, label, sz = 75, col = ivory):
	txt(x, y, label, sz, col, heading)


func rule(x, y, w, color = hair):
	draw_line(Vector2(x, y), Vector2(x + w, y), color, 1., true)


func para(x, y, label, width, sz = 21, col = ivory):
	var line = ""
	var count = 0
	for word in label.split(" "):
		if body.get_string_size(line + " " + word, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > width:
			txt(x, y + count * sz * 1.39, line, sz, col)
			count += 1
			line = ""
		line += (" " if line else "") + word
	txt(x, y + count * sz * 1.39, line, sz, col)
	return y + (count + 1) * sz * 1.39


func diamond(v, r, c, fill = false):
	var points = PackedVector2Array(
		[
			v + Vector2.UP * r,
			v + Vector2.RIGHT * r,
			v + Vector2.DOWN * r,
			v + Vector2.LEFT * r,
			v + Vector2.UP * r
		]
	)
	if fill:
		draw_colored_polygon(points, c)
	else:
		draw_polyline(points, c, 1.7, true)


func button(x, y, w, label, action, detail = "", h = 55):
	var r = Rect2(x, y, w, h)
	var active = buttons.size() == choice
	buttons.append([r, action])
	var c = gold if active else ivory
	if active:
		draw_rect(r, Color("f2bd651a"))
		draw_rect(Rect2(x, y, 3, h), gold)
		diamond(Vector2(x + 24, y + h * .5), 5.3, gold, true)
	else:
		diamond(Vector2(x + 24, y + h * .5), 4.1, hair)
	rule(x, y + h, w, hair)
	title(x + 45, y + h * .5 + 9., label, 30, c)
	if detail:
		txt(x + w - 17, y + h * .5 + 6., detail, 17, c if active else muted, body, 2)
	elif active:
		var p = Vector2(x + w - 27 + 2. * sin(game.moment * 3.), y + h * .5)
		draw_polyline(PackedVector2Array([p + Vector2(-6, -6), p, p + Vector2(-6, 6)]), gold, 2., true)


func cap(label):
	draw_texture_rect(emblem, Rect2(86, 55, 41, 41), false)
	txt(143, 81, label, 16, gold)
	rule(88, 109, 455)


func _draw():
	if not game or not game.s:
		return
	s = game.s
	buttons.clear()
	tags.clear()
	var page = game.mode
	if page == "play":
		if not game.hidden:
			hud()
		return
	draw_texture_rect(fringe, full, false)
	if page in ["manual", "chart", "journal"]:
		draw_rect(full, Color("021219ef"))
	else:
		draw_texture_rect(shade, full, false)
		if page != "title":
			draw_rect(full, Color("01111768"))
	match page:
		"title":
			cover()
		"districts":
			districts()
		"brief":
			brief()
		"pause":
			pause_page()
		"result":
			result()
		"options":
			options()
		"manual":
			manual()
		"chart":
			chart()
		"journal":
			journal()
	if game.save_error:
		txt(1370, 773, "Could not save the logbook", 17, coral, body, 2)
	if choice >= buttons.size():
		choice = 0


func cover():
	cap("M U N I C I P A L     D I V I N G     S E R V I C E")
	title(83, 247, "Borrowed", 157)
	title(83, 378, "Air", 157, gold)
	var a = Vector2(253, 331)
	for i in 66:
		var x = a.x + i * 4.27
		var h = (
			2.
			+ (
				absf(sin(i * 1.17 + game.moment * .67))
				* pow(.5 + .5 * sin(.26 * i - game.moment * .72), 3.)
				* 16.
			)
		)
		draw_line(Vector2(x, a.y - h), Vector2(x, a.y + h), Color("ffc780a5"), 1.46, true)
	button(
		88, 428, 401, "Start dive" if game.unlocked == 0 and game.records[0] < 0 else "Campaign", "campaign"
	)
	button(88, 483, 401, "Free dive", "explore")
	button(88, 538, 401, "Wildlife journal", "journal", "%02d  /  09" % game.seen.size())
	button(88, 593, 401, "Settings", "options")
	button(88, 648, 401, "Quit", "quit")
	txt(88, 755, "↑ ↓    Select         Enter    Confirm", 16, muted)
	var b = Vector2(1336, 720)
	diamond(b, 17, gold)
	diamond(b, 5, gold, true)
	txt(1292, 719, "LOW QUAY", 29, ivory, heading, 2)
	txt(1292, 744, "01      /      32 M", 15, gold, body, 2)


func districts():
	cap("D I V E    P L A N     /     " + ("S U R V E Y" if game.tour else "C A M P A I G N"))
	title(86, 205, "Free dive" if game.tour else "Choose a district")
	para(
		89,
		253,
		(
			"Explore the trench. Your tank stays full and the hunters leave you alone."
			if game.tour
			else "Follow the diamond to restore each line. Each crossing opens a route deeper into the city."
		),
		493,
		20
	)
	for i in 4:
		var d = game.data.districts[i]
		var y = 345 + i * 68
		if i > game.unlocked and not game.tour:
			title(110, y + 39, "%02d   /   " % (i + 1) + d.name, 28, Color("769295"))
			txt(595, y + 38, "Locked", 16, muted, body, 2)
			rule(88, y + 68, 526)
		else:
			var detail = "%d m" % d.depth
			if game.tour:
				detail = (
					"%d / 4 sites     " % game.found.filter(func(id): return int(id / 4) == i).size()
					+ detail
				)
			elif game.records[i] >= 0:
				detail = "%d / %d safe     " % [game.records[i], d.homes.size()] + detail
			button(88, y, 526, "%02d   /   " % (i + 1) + d.name, "zone" + str(i), detail, 68)
	button(88, 678, 326, "Back", "back", "Esc")


func brief():
	var i = game.selected
	var d = game.data.districts[i]
	cap("D I S T R I C T     %02d       /       %d   M" % [i + 1, d.depth])
	title(86, 200, d.name, 76)
	if game.tour:
		para(
			89,
			246,
			"Head past the outer arches and descend into the trench. Hold E at each of the four listening stations to recover its last transmission.",
			540
		)
		para(
			89,
			373,
			"Press M to pin a station. Hold Shift to cross open water quickly. H hides your visor and F12 saves a photograph.",
			520,
			20,
			mint
		)
		para(
			89,
			491,
			"There is no time limit. Return through the pause menu whenever you like.",
			520,
			19,
			muted
		)
	else:
		para(89, 246, d.story, 528)
		para(89, 386, d.hazard, 545, 20, gold)
		para(
			89,
			502,
			"You have 60 seconds of air. Hold E at an amber wheel to borrow. Leave 16 seconds for the family inside.",
			535,
			19,
			mint
		)
	button(88, 617, 345, "Enter water", "start", "Enter")
	button(88, 672, 345, "Back", "back", "Esc")
	if game.tapes[i]:
		draw_rect(Rect2(864, 496, 506, 242), Color("02131def"))
		title(900, 554, "Tape   /   " + d.log[3], 34, gold)
		para(901, 598, d.log[4], 428, 19)


func pause_page():
	cap("%02d     /     " % (s.index + 1) + s.d.name.to_upper())
	title(86, 209, "Dive paused", 87)
	button(88, 266, 410, "Resume", "play", "Esc")
	button(88, 321, 410, "District chart", "chart", "M")
	button(88, 376, 410, "Wildlife journal", "journal", "J")
	button(88, 431, 410, "Field manual", "manual")
	button(88, 486, 410, "Settings", "options")
	button(88, 541, 410, "Restart dive", "start")
	button(88, 596, 410, "Main menu", "home")
	small(88, 711, "Leaving ends this dive. Discoveries stay in the logbook.")


func result():
	var ok = s.ended == "complete"
	cap(s.d.name.to_upper() + "     /     " + ("LINE RESTORED" if ok else "SIGNAL LOST"))
	title(86, 198, s.d.result if ok else s.ended, 76)
	var copy = "A hunter can hear a burst swim across the street. Break its line of sight and swim silently."
	if s.ended == "Out of air":
		copy = "Pin a flat along your route on the chart. Burst swimming costs more than twice the air."
	if s.ended == "Seal hardened":
		copy = "Fill your tank before lifting the seal. Take a direct route to the turbine."
	if s.ended == "Jellyfish sting":
		copy = "Swim above a jellyfish. Its filaments hang three metres below its body."
	if ok:
		if s.index < 3:
			copy = (
				"The pressure doors unlock below you. The next crossing leads to "
				+ game.data.districts[s.index + 1].name
				+ "."
			)
		elif game.records.reduce(func(a, b): return a + maxi(0, b), 0) == 29 and not s.drained:
			copy = "Every window shines. For the first time in years, the people under the water open their mouths to sing. Beneath the pump, another city sings back."
		else:
			copy = (
				"Across your best crossings, %d of 29 households kept their reserves. The pump begins to turn. Behind the dark windows, pale shapes start to applaud."
				% game.records.reduce(func(a, b): return a + maxi(0, b), 0)
			)
	para(89, 239, copy, 552, 20)
	rule(89, 366, 515)
	small(89, 399, "D I V E    L O G      /      %d m      /      %d s" % [s.distance, s.time], gold)
	title(88, 458, s.title(), 52)
	txt(
		89,
		499,
		"%d / %d households safe      ·      %d threats cleared" % [s.safe, s.homes.size(), s.defeated],
		19,
		mint
	)
	para(
		89,
		535,
		"Reserves emptied    /    " + " · ".join(s.drained) if s.drained else "No household was drained.",
		532,
		18
	)
	var y = 605
	if ok and s.index < 3:
		button(88, y, 375, "Next district", "next")
		y += 55
	button(88, y, 375, "Replay" if ok else "Retry district", "start")
	button(88, y + 55, 375, "Main menu", "home")


func options():
	cap("D I V I N G    S U I T     /     S Y S T E M S")
	title(86, 200, "Settings")
	var rows = [
		["Visual detail", "quality", game.LEVELS[game.quality]],
		["Render scale", "resolution", game.SCALES[game.resolution]],
		["Full screen", "fullscreen", "On" if game.fullscreen else "Off"],
		["Look sensitivity", "sensitivity", "%.2f" % game.sense],
		["Camera sway", "sway", "On" if game.sway else "Off"],
		["Sound", "audio", "On" if game.audio.enabled else "Off"],
		["Frame counter", "fps", "On" if game.show_fps else "Off"]
	]
	for i in rows.size():
		button(88, 234 + 55 * i, 488, rows[i][0], rows[i][1], rows[i][2])
	button(88, 662, 346, "Back", "back", "Esc")
	small(89, 762, "Click or use ← → to adjust     /     F11 toggles full screen")
	txt(1370, 741, RenderingServer.get_video_adapter_name(), 16, muted, body, 2)
	txt(1370, 765, "Vulkan     /     Forward+", 15, gold, body, 2)


func manual():
	cap("M U N I C I P A L     D I V I N G     S E R V I C E")
	title(86, 192, "Field manual")
	var rows = [
		["W A S D", "Swim"],
		["Mouse  /  Arrows", "Look around"],
		["Space  /  Q", "Rise  /  sink"],
		["Shift  /  C", "Burst  /  swim silently"],
		["E  /  X", "Interact or borrow  /  return air"],
		["Click  /  F", "Visor pulse"],
		["R  /  V", "Sonar  /  decoy for 8 seconds of air"],
		["M  /  J", "Chart  /  wildlife journal"],
		["H  /  F12", "Hide visor  /  save photo"],
		["Esc  /  P", "Pause"]
	]
	for i in rows.size():
		var y = 259 + i * 39
		txt(90, y, rows[i][0], 19, gold)
		txt(292, y, rows[i][1], 19)
		rule(90, y + 12, 553)
	var tips = [
		[
			"KEEP THE RESERVE",
			"Hold E at an amber wheel. Release at the knock. Taking the last 16 seconds floods the flat. Two bubbles escape, each worth 10 seconds. Hold X to give air back."
		],
		[
			"REPAIR THE LINE",
			"Follow the diamond. Hold E to work, or tap E on two green passes at a pressure valve. At the pipe organ, repeat the three notes with 1, 2 and 3."
		],
		[
			"WATCH THE WATER",
			"A red arc points to a hunter. Fire when the sight turns red. Lantern maws take two pulses. Silence makes you harder to detect."
		],
		[
			"RECORD WILDLIFE",
			"Keep a harmless animal in sight within 29 m. Record three species in a dive to repair one seal and recharge both pulses. A recorder also repairs a seal."
		]
	]
	for i in tips.size():
		var y = 160 + i * 147
		title(737, y, tips[i][0], 30, mint)
		para(738, y + 31, tips[i][1], 594, 18)
	button(88, 686, 315, "Back", "back", "Esc")


func journal():
	cap("N A T U R A L    H I S T O R Y     /     %02d   O F   12" % (game.page + 1))
	var e = game.data.entries[game.page]
	var hazard = game.page >= 9
	title(86, 260, e[0], 76)
	title(89, 315, e[1], 32, coral if hazard else gold)
	para(89, 386, e[2], 432, 22)
	small(
		89,
		555,
		"HAZARD" if hazard else ("SIGHTING RECORDED" if game.seen.has(game.page) else "NOT YET RECORDED"),
		coral if hazard else mint
	)
	var pivot = Vector2(962, 380)
	for r in [160., 235., 267.]:
		draw_arc(pivot, r, 0., TAU, 130, Color("8ce1d527"), 1.2, true)
	for i in 90:
		var dir = Vector2.from_angle(i * TAU / 90.)
		draw_line(pivot + dir * 272, pivot + dir * (282 if i % 5 == 0 else 276), hair, 1., true)
	draw_texture_rect(game.inspect_view.get_texture(), Rect2(557, 110, 810, 540), false)
	button(88, 679, 225, "Previous", "previous_page", "←")
	button(324, 679, 196, "Next", "next_page", "→")
	button(1135, 679, 215, "Back", "back", "Esc")
	txt(833, 715, "Drag to rotate", 18, muted, body, 1)


func chart():
	cap("N A V I G A T I O N      /      %02d" % [s.index + 1])
	title(86, 192, "Trench chart" if s.free_swim else "District chart", 69)
	var tour = s.free_swim
	var area = Rect2(671, 78, 644, 644)
	var origin = area.get_center()
	var radius = 374. if tour or maxf(absf(s.p.x), absf(s.p.z)) > 108. else 113.
	var factor = 322. / radius
	draw_rect(area, Color("092b34"))
	for j in 17:
		var r = 322 * (j - 8) / 8.
		var tint = hair if j == 8 else Color("56838538")
		rule(area.position.x, origin.y + r, 644., tint)
		draw_line(origin + Vector2(r, -322), origin + Vector2(r, 322), tint)
	for r in [80, 160, 240, 320]:
		draw_arc(origin, r, 0., TAU, 112, hair, 1., true)
	draw_rect(area, hair, false, 1.)
	if tour or radius > 150:
		for i in 8:
			var size = (103. + i * 18.) * factor
			draw_rect(
				Rect2(origin - Vector2.ONE * size, Vector2.ONE * size * 2.), Color("77edf20e"), false, 4.
			)
	for box in s.blocks:
		var r = Rect2(
			origin + Vector2(box.position.x, box.position.z) * factor,
			Vector2(box.size.x, box.size.z) * factor
		)
		if area.encloses(r):
			draw_rect(r, Color("7aafb14f"))
	var items = s.echoes if tour else s.homes + [s.tape, s.job]
	for i in items.size():
		var ob = items[i]
		var point = origin + Vector2(ob.p.x, ob.p.z) * factor
		var color = (
			(muted if ob.done else mint) if ob.type != "home" else (gold if ob.air >= 16. else coral)
		)
		if ob.type == "tape":
			color = ivory
		if ob == s.pin or (not s.pin and ob == s.job):
			draw_circle(point, 15, color, false, 1.5, true)
		if ob.type == "home":
			draw_circle(point, 6, color)
		elif ob.type == "tape":
			txt(point.x, point.y + 7, "+", 25, ivory, body, 1)
		else:
			diamond(point, 8, color, true)
		tags.append([point, "pin" + str(i)])
		if radius < 150. or tour:
			txt(point.x, point.y - 14, ob.name, 16, color, body, 1)
		var detail = "%d m" % s.p.distance_to(ob.p)
		if ob.type == "home":
			detail = "%d s" % (ob.air) + "    /    " + detail
		if ob.done:
			detail = "Logged"
		var label = ob.name + ("   " + ob.resident if ob.type == "home" else "")
		button(88, 226 + i * (63 if tour else 42), 488, label, "pin" + str(i), detail, 63 if tour else 42)
	var me = origin + Vector2(s.p.x, s.p.z) * factor
	var dir = Vector2(sin(s.yaw), -cos(s.yaw))
	draw_colored_polygon(
		PackedVector2Array(
			[
				me + dir * 12,
				me - dir * 8 + dir.orthogonal() * 7,
				me - dir * 4,
				me - dir * 8 - dir.orthogonal() * 7
			]
		),
		ivory
	)
	txt(origin.x, 60, "N", 20, ivory, body, 1)
	txt(
		origin.x,
		759,
		"Your position    /    %.0f m east     %.0f m north     %.1f m deep" % [s.p.x, -s.p.z, s.depth],
		17,
		muted,
		body,
		1
	)
	if tour:
		if choice < 4 and items[choice].done:
			para(89, 529, Dive.STORIES[s.index][items[choice].id], 464, 20, mint)
		else:
			para(
				89,
				529,
				"Select a listening station to pin its bearing. Hold E when you reach the glowing disc.",
				456,
				19,
				muted
			)
	else:
		small(90, 677, "Select a flat, the recorder or your next objective to pin it.")
	button(88, 712, 309, "Resume", "play", "M")


func world_marker(ob, col, primary):
	var dist = s.p.distance_to(ob.p)
	if dist < 3.55 and primary:
		return
	var direction = game.world.camera.global_transform.affine_inverse() * ob.p
	var rel = (
		Vector2(direction.x, -direction.y)
		* 405.
		/ (maxf(.1, -direction.z) * tan(deg_to_rad(game.world.camera.fov * .5)))
	)
	if direction.z >= 0 and rel.length() < 10.:
		rel = Vector2.RIGHT * 1000.
	var clip = maxf(absf(rel.x) / 610., absf(rel.y) / 255.)
	if clip > 1. and not primary:
		return
	var pos = center + rel / maxf(1., clip)
	if clip > 1.:
		var n = rel.normalized()
		var tip = pos + n * 22.
		draw_polyline(
			PackedVector2Array([tip - n * 9 + n.orthogonal() * 5, tip, tip - n * 9 - n.orthogonal() * 5]),
			col,
			2.,
			true
		)
	draw_circle(pos, 13, Color("00101780"))
	diamond(pos, 10 if primary else 7, col)
	if primary:
		diamond(pos, 3., col, true)
		var change = ob.p.y - s.p.y
		var arrow = "↑ " if change > 4. else ("↓ " if change < -4. else "")
		txt(pos.x, pos.y + 37, arrow + str(roundi(dist)) + " m", 17, ivory, body, 1)
	else:
		txt(pos.x, pos.y + 28, ob.name, 15, col, body, 1)


func hud():
	draw_texture_rect(fringe, full, false)
	var tour = s.free_swim
	var target = s.pin if s.pin else (null if tour else s.job)
	var col = gold if target and target.type == "home" else mint
	draw_rect(Rect2(45, 39, 2, 84), col)
	small(62, 53, "%02d    /    " % (s.index + 1) + s.d.name.to_upper(), gold)
	title(61, 92, target.name if target else "Open water", 38)
	var progress = s.echoes.filter(func(e): return e.done).size()
	var goal = (
		"%d / 4  listening stations" % progress
		if tour
		else s.job.verb + "    ·    %d / %d" % [s.stage + 1, s.jobs.size()]
	)
	if s.pin and not tour and s.pin != s.job:
		goal = "Pinned    /    " + s.job.name + " next"
	txt(62, 119, goal, 17, ivory)
	if target:
		world_marker(target, col, true)
	var heading_deg = fposmod(rad_to_deg(s.yaw), 360.)
	for i in range(-6, 7):
		var step = roundi(heading_deg / 5.) + i
		var x = 720 + (step * 5. - heading_deg) * 4.4
		var long_tick = step % 3 == 0
		draw_line(
			Vector2(x, 52),
			Vector2(x, 64 if long_tick else 58),
			Color("c9eee2aa") if long_tick else hair,
			1.5
		)
		if step % 9 == 0:
			txt(
				x,
				42,
				["N", "NE", "E", "SE", "S", "SW", "W", "NW"][posmod(roundi(step / 9.), 8)],
				16,
				ivory,
				body,
				1
			)
	diamond(Vector2(720, 63), 4, gold, true)
	txt(720, 87, "%03d°" % roundi(heading_deg), 16, gold, body, 1)
	txt(1393, 53, "J   Journal       M   Chart       Esc   Pause", 17, ivory, body, 2)
	if game.show_fps:
		txt(
			1393,
			83,
			(
				"%d FPS    /    %d%%"
				% [Engine.get_frames_per_second(), game.get_viewport().scaling_3d_scale * 100]
			),
			16,
			mint,
			body,
			2
		)
	if s.time - s.ping < 5.:
		for h in s.threats:
			if h.hp and h.wake <= s.stage and h.p.distance_to(s.p) < 73.:
				world_marker({"p": h.p, "name": game.data.entries[h.id][0]}, coral, false)
		for h in s.homes:
			if h != target:
				world_marker(h, gold, false)
	if s.closest and s.danger and not tour:
		var diff = s.closest.p - s.p
		var angle = atan2(diff.x, -diff.z) - s.yaw - PI / 2
		draw_arc(center, 131, angle - .32, angle + .32, 38, coral, 3.2, true)
	var reticle = coral if s.focus else (mint if s.specimen else Color("f5fff3ac"))
	draw_circle(center, 2.2, reticle)
	for i in 4:
		draw_arc(center, 14., i * PI / 2. + .24, i * PI / 2. + 1.33, 16, reticle, 1.4, true)
	if s.focus:
		txt(720, 457, game.data.entries[s.focus.id][0] + "   /   %d" % s.focus.hp, 19, coral, body, 1)
	elif s.specimen:
		var id = int(s.specimen.species)
		var logged = s.survey.has(id)
		txt(720, 454, game.data.entries[id][0] + ("   /   Logged" if logged else ""), 18, mint, body, 1)
		if not logged:
			draw_arc(center, 22., -PI / 2., -PI / 2. + TAU * minf(1, s.study / .82), 54, mint, 2., true)
	if s.deadline:
		txt(720, 146, "Seal sets in %d s" % ceili(s.deadline - s.time), 22, coral, body, 1)
	if s.code.size():
		var notes = []
		for note in s.code:
			notes.append(["1  LOW", "2  MID", "3  HIGH"][note])
		txt(720, 121, "      ".join(notes), 18, gold, body, 1)
	if s.near:
		prompt()
	elif maxf(absf(s.p.x), absf(s.p.z)) > 354.:
		txt(720, 591, "Survey boundary    /    Turn back toward the city", 18, gold, body, 1)
	elif s.depth < 2.62:
		txt(720, 591, "Pressure ceiling", 18, mint, body, 1)
	var meter = Vector2(103, 706)
	var color = mint if tour or s.air > 17. else coral
	draw_circle(meter, 57, Color("03151eb8"))
	for i in 45:
		var a = -PI / 2. + i * TAU / 45.
		draw_arc(meter, 54, a, a + .116, 6, color if tour or i < s.air / 2 else hair, 4., true)
	txt(103, 717, "∞" if tour else str(ceili(s.air)), 41, ivory, body if tour else heading, 1)
	txt(103, 740, "O₂  SEC", 14, muted, body, 1)
	title(181, 704, "%.1f m" % s.depth, 34)
	if not tour:
		for i in 3:
			draw_rect(Rect2(182 + i * 27, 716, 22, 5), mint if s.seals > i else hair)
	txt(182, 748, s.mode.to_upper(), 15, muted)
	if not tour:
		txt(
			1391,
			688,
			"F    Pulse     " + ("▰  " if s.ammo else "–  ") + ("▰" if s.ammo == 2 else "–"),
			18,
			mint,
			body,
			2
		)
		txt(
			1391,
			754,
			(
				"V    Decoy     "
				+ ("8 s" if s.time - s.vent >= 16. else "%d s" % ceili(16. - s.time + s.vent))
			),
			17,
			ivory,
			body,
			2
		)
	txt(
		1391,
		721,
		"R    Sonar     " + ("Ready" if s.time - s.ping >= 10. else "%d s" % ceili(10. - s.time + s.ping)),
		17,
		ivory,
		body,
		2
	)
	var message = game.toast if game.ttl > 0 else ""
	if not message and s.time < 8.:
		message = (
			"WASD  Swim     •     Space / Q  Rise or sink     •     Shift  Burst     •     "
			+ ("M  Chart" if tour else "F  Pulse")
		)
	if not message and tour and progress == 4:
		message = "Survey complete     /     Explore freely or press Esc to return"
	if message:
		if message.length() > 86:
			draw_rect(Rect2(345, 682, 750, 77), Color("001018b5"))
			para(367, 712, message, 715, 18)
		else:
			var width = body.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 44.
			draw_rect(Rect2(720 - width * .5, 693, width, 44), Color("001018ae"))
			txt(720, 722, message, 18, ivory, body, 1)


func prompt():
	var ob = s.near
	var line = ""
	var detail = ""
	var f = s.charge
	var color = mint
	match ob.type:
		"home":
			color = gold if ob.air >= 16 else coral
			line = "Flat " + ob.name + "    /    " + ob.resident + "    /    %d s" % ceili(ob.air)
			detail = "Hold E to borrow    ·    X to return    ·    Reserve 16 s"
			if s.safe_stop:
				detail = "Release E to stop. Hold again to take the reserve."
			f = ob.air / 44.
		"valve":
			line = "Tap E on green    /    %d of 2" % ob.progress
			detail = "Match the pressure on two separate passes"
		"code":
			line = "Repeat the call    /    %d of 3" % s.entered
			detail = "1   Low          2   Mid          3   High"
			f = s.entered / 3.
		"tape":
			line = "Hold E    /    Play recorder"
			detail = "Repairs one seal. The sound carries."
		"echo":
			line = "Hold E    /    Listen"
			detail = ob.name
		_:
			line = "Hold E    /    " + ob.verb
			detail = ob.name
	draw_rect(Rect2(461, 512, 518, 112), Color("03151de0"))
	txt(720, 553, line, 32, color, heading, 1)
	txt(720, 585, detail, 17, ivory, body, 1)
	draw_rect(Rect2(491, 603, 458, 5), hair)
	if ob.type == "valve":
		draw_rect(Rect2(491 + 458 * .36, 602, 458 * .28, 7), mint)
		draw_rect(Rect2(488 + s.cycle * 458, 595, 6, 20), ivory)
	elif f:
		draw_rect(Rect2(491, 603, f * 458, 5), color)
		if ob.type == "home":
			draw_rect(Rect2(491 + 458 * 16. / 44., 599, 2, 13), ivory)
