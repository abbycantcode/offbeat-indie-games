extends RefCounted

signal cue(sound: String, text: String)
const LIMIT = 360.0
const ECHO_NAMES = ["The Sun Clock", "The Postmaster", "Leviathan's Rest", "Cinder Wells"]
const STORIES = [
	[
		"At noon the shadow points to a town that vanished from our charts.",
		"The last mailbag is still dry. Every envelope is addressed to the same child.",
		"Each winter the calf comes back to sing through these ribs.",
		"They drilled beneath the vents for air. Something down there answered."
	],
	[
		"The clock has lost a minute every night since the nursery opened.",
		"I found a child's letter in the hold. It was dated next Thursday.",
		"We strung a feeding line through the ribs. The little ones call it the greenhouse.",
		"The vines lean toward the vents even when the water runs the other way."
	],
	[
		"The clock lost its hands years ago. We still kneel when the shadow reaches the altar.",
		"They shipped the organ in sixteen trunks. Listen. The pipes still play at low tide.",
		"They took one rib for the roof of the chapel. Now it sings with the calf.",
		"I lowered the choir microphone into the well. I heard my own voice asking for air."
	],
	[
		"The minute hand runs backwards every time the lower city takes a breath.",
		"All those bags of undelivered mail. I recognised my mother's handwriting.",
		"We set a pump in the gap where the heart was. It beats twice before each shift.",
		"I tapped our code against the pipe. They answered. We can share the line."
	]
]
const BEARINGS = [Vector2(204, 36), Vector2(-54, -246), Vector2(-263, -42), Vector2(52, 295)]
const TITLES = [
	"Altruism",
	"Self-interest",
	"Rationalization",
	"Moral disengagement",
	"Desensitization",
	"Callousness",
	"Dehumanization",
	"Everyday sadism",
	"Sadism"
]
var d: Dictionary
var index: int
var free_swim: bool
var p: Vector3
var v := Vector3.ZERO
var pitch := .11
var yaw := 0.0
var bank := 0.0
var time := 0.0
var air := 60.0
var seals := 3
var mode := "Drift"
var charge := 0.0
var stage := 0
var deadline := 0.
var ended := ""
var distance := 0.
var hurt := 0.
var invul := 0.
var ping := -100.
var vent := -100.
var origin: Vector3
var bait: Vector3
var last := -100.
var refill := 0.
var ammo := 2
var warning := 0.
var safe_stop := false
var eclipse := -100.
var eclipse_p: Vector3
var noise := 7.
var danger := false
var closest = null
var pin = null
var near = null
var focus = null
var specimen = null
var study := 0.
var survey := []
var code := []
var entered := 0
var defeated := 0
var bubbles := []
var drained := []
var homes := []
var jobs := []
var threats := []
var fauna := []
var blocks: Array[AABB] = []
var cells = {}
var echoes := []
var tape: Dictionary
var job:
	get:
		return jobs[mini(stage, jobs.size() - 1)]
var safe:
	get:
		return homes.filter(func(h): return h.air >= 15.999).size()
var cycle:
	get:
		return .5 + .5 * sin(time * (2.77 + index * .37))
var flow:
	get:
		return d.get("current", 0.) * sin(time * .53) * (.5 + .5 * cos(p.z * .073))
var forward: Vector3:
	get:
		return Vector3(sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))
var depth: float:
	get:
		return d.depth - p.y


static func vec(a, i = 0):
	return Vector3(a[i], a[i + 1], a[i + 2])


static func natural_floor(x: float, z: float) -> float:
	var r = maxf(abs(x), abs(z))
	var shelf = smoothstep(102., 226., r)
	var tide = (
		-.3
		+ .42 * sin(x * .27 + z * .13)
		+ .29 * cos(z * .53 - x * .06)
		+ .12 * sin(z * .27 + x * .96)
		+ .37 * cos(z * .11)
	)
	return (
		tide
		+ (
			shelf
			* (-129. + 12. * sin(x * .043 + z * .011) + 6. * cos(z * .075) + 5. * sin(z * .13 + x * .06))
		)
		+ smoothstep(326., 390., r) * 63.
	)


static func floor_at(x: float, z: float) -> float:
	var bottom = natural_floor(x, z)
	if maxf(absf(x), absf(z)) < 112.:
		return bottom
	# Bedrock plateaus keep the wreck and ribs above the procedural sand.
	for spot in BEARINGS:
		var radius = spot.distance_to(Vector2(x, z))
		if radius < 88.:
			var shelf = natural_floor(spot.x, spot.y) + sin(.16 * x) * .51 + cos(.18 * z) * .44
			return lerpf(shelf, bottom, smoothstep(57., 88., radius))
	return bottom


func add_solid(box: AABB):
	blocks.append(box)
	var padding = box.grow(.65)
	for x in range(floori(padding.position.x / 16.), floori(padding.end.x / 16.) + 1):
		for z in range(floori(padding.position.z / 16.), floori(padding.end.z / 16.) + 1):
			var cell = Vector2i(x, z)
			if not cells.has(cell):
				cells[cell] = []
			cells[cell].append(box)


func add_site(id, base):
	match id:
		0:
			for j in 16:
				var col = base + Vector3(sin(j * TAU / 16.), 0, cos(j * TAU / 16.)) * 22
				add_solid(AABB(col - Vector3(1.32, 0, 1.32), Vector3(2.64, 54, 2.64)))
			for j in range(-20, 21, 4):
				var z = sqrt(23. * 23. - j * j)
				add_solid(AABB(base + Vector3(j - 2, -.5, -z), Vector3(4, 9, z * 2)))
			for j in 4:
				var w = 19. - j * 3.
				add_solid(AABB(base + Vector3(-w, 54 + j * 4, -w), Vector3(w * 2, 4, w * 2)))
		1:
			for j in range(-42, 43, 6):
				var w = 9.8 * sqrt(1. - pow((j + 45) / 90., 4.))
				add_solid(AABB(base + Vector3(-w, -1., j - 3.), Vector3(w * 2., 18., 6.)))
			add_solid(AABB(base + Vector3(-7, 16, -23), Vector3(14, 10, 44)))
			for z in [-11., 9.]:
				add_solid(AABB(base + Vector3(-2.6, 26, z - 2.9), Vector3(5.2, 11, 5.2)))
		2:
			add_solid(AABB(base + Vector3(-2, 2.5, -46), Vector3(4., 5., 92.)))
			for j in 27:
				var r = 4. + 13. * sin(j * PI / 31.)
				for side in [-1., 1.]:
					var x = side * (1. + r)
					add_solid(
						AABB(
							base + Vector3(x - .55, 5. + r * .72, j * 3. - 43.), Vector3(1.1, r * .56, 1.3)
						)
					)
		3:
			for j in 29:
				var r = sqrt(j) * 5.
				add_solid(
					AABB(
						base + Vector3(r * cos(j * 2.4) - 1.3, 0, r * sin(j * 2.4) - 1.3),
						Vector3(2.6, 54. - j * 1.57, 2.6)
					)
				)


func _init(data, zone: int, tour: bool):
	d = data
	index = zone
	free_swim = tour
	p = vec(d.spawn)
	for b in d.blocks:
		add_solid(AABB(Vector3(b.x - b.w, b.base, b.z - b.l), Vector3(2 * b.w, b.h - b.base, 2 * b.l)))
	for h in d.homes:
		homes.append(dict_at(vec(h), h[3], "home", {"resident": h[4], "air": 44., "drained": false}))
	for j in d.jobs:
		jobs.append(
			dict_at(
				vec(j, 2),
				j[1],
				j[0],
				{
					"verb": j[5],
					"clue": j[6] if j.size() > 6 else "",
					"progress": 0,
					"note": randi() % 3,
					"latch": -2.
				}
			)
		)
	tape = dict_at(vec(d.log), "Recorder", "tape")
	for i in 4:
		var spot = BEARINGS[(i + zone) % 4]
		var y = floor_at(spot.x, spot.y)
		var base = Vector3(spot.x, y, spot.y)
		var point = (
			base + [Vector3(0, 32, 16), Vector3(0, 28, 32), Vector3(0, 13, 0), Vector3(9, 37, 24)][i]
		)
		echoes.append(dict_at(point, ECHO_NAMES[i], "echo", {"id": i, "base": base}))
		add_site(i, base)
	for h in d.hunters:
		var wake = h[4] if h.size() > 4 else 0
		threats.append(
			{
				"p": vec(h),
				"base": vec(h),
				"dir": Vector3.FORWARD,
				"range": h[3],
				"wake": wake,
				"phase": threats.size() * 2. + 1.,
				"alert": 0.,
				"retreat": 0.,
				"stuck": 0.,
				"aim": p,
				"hp": 1 if index < 2 else 2,
				"id": 10 if index < 2 else 11,
				"dead": -90.
			}
		)
	for h in d.jellies:
		threats.append(
			{"p": vec(h), "base": vec(h), "phase": h[3], "wake": 0, "hp": 1, "id": 9, "dead": -90.}
		)
	fauna = d.fauna.duplicate(true)
	for i in 22:
		add_fish(8, Vector3(sin(i * 2.4) * 91, 18 + i % 6, cos(i * 2.4) * 91), 14., 9., .16, i * 2.1, 1.3)
	for echo in echoes:
		var h = echo.base
		for i in 16:
			add_fish(
				[0, 8, 8, 1, 3, 3, 3, 4][i % 8],
				h + Vector3(0, 68 + i * 1.7, 0),
				56 - i,
				38 + i,
				.056 + i * .003,
				i * .61,
				1.4 + (i % 3) * .65
			)
		for i in 15:
			add_fish([2, 3, 7][i % 3], echo.p + Vector3(0, i * .45 - 2., 5), 8., 4., .19, i * .67, 1.1)
	for f in fauna:
		f.p = Vector3(f.x, f.y, f.z)
		f.active = false
		f.dir = Vector3.RIGHT
	if tour:
		pin = echoes[(4 - zone) % 4]


func add_fish(id, pos, length, width, speed, angle, sz):
	fauna.append(
		{
			"species": id,
			"x": pos.x,
			"y": pos.y,
			"z": pos.z,
			"len": length,
			"wid": width,
			"speed": speed,
			"angle": angle,
			"scale": sz,
			"alarm": 0.,
			"size": sz * (2.3 if id == 0 else 1.)
		}
	)


func dict_at(pos, label, type, extra = {}):
	var ob = {"p": pos, "name": label, "type": type, "done": false}
	ob.merge(extra)
	return ob


func blocked(pos: Vector3, margin: float) -> bool:
	for box in cells.get(Vector2i(floori(pos.x / 16.), floori(pos.z / 16.)), []):
		if box.grow(margin).has_point(pos):
			return true
	return false


func covered(a: Vector3, b: Vector3) -> bool:
	for box in blocks:
		if box.size.x > 1.6 and box.intersects_segment(a, b) != null:
			return true
	return false


func call_hunters(radius):
	if free_swim:
		return
	for h in threats:
		if h.id != 9 and h.hp and h.wake <= stage and h.retreat <= 0. and h.p.distance_to(p) < radius:
			h.aim = p
			h.alert = 9.


func interact(key: int):
	if ended:
		return
	if key == KEY_R and time - ping >= 10.:
		ping = time
		origin = p
		call_hunters(64.)
		cue.emit("ping", "Sonar active" if free_swim else "Sonar active   /   Noise travels")
	if key == KEY_V and not free_swim:
		if time - vent < 16. or air <= 8.:
			cue.emit("tick", "Vent recharging" if time - vent < 16. else "Insufficient air to vent")
			return
		air -= 8.
		vent = time
		bait = p
		cue.emit("vent", "Decoy released    −8 s")
	if near != job or free_swim:
		return
	if job.type == "valve" and key == KEY_E:
		if absf(cycle - .5) <= .14:
			if time - job.latch < .34:
				return
			job.latch = time
			job.progress += 1
			if job.progress == 2:
				advance()
			else:
				cue.emit("tick", "First latch seated. Match once more.")
		else:
			job.progress = 0
			call_hunters(49)
			air -= 3.
			cue.emit("crush", "Pressure surge    −3 s    /    Latches released")
	elif job.type == "code" and key >= KEY_1 and key <= KEY_3:
		if key - KEY_1 == code[entered]:
			cue.emit("note" + str(code[entered]), "")
			entered += 1
			if entered == 3:
				advance()
		else:
			entered = 0
			air -= 4.
			call_hunters(53)
			cue.emit("crush", "Wrong chord    −4 s    /    Start again")


func advance():
	var s = job
	s.done = true
	stage += 1
	pin = null
	near = null
	charge = 0.
	if stage == jobs.size():
		ended = "complete"
		cue.emit("pressure", "")
		return
	if s.type == "tone":
		code.append(s.note)
		cue.emit("note" + str(s.note), s.clue)
	else:
		cue.emit("knock", s.clue)
	if s.type == "seal":
		deadline = time + 52.
	if s.type == "pump":
		deadline = 0.
		call_hunters(90)
	for h in threats:
		if h.wake == stage:
			h.alert = 11.
			h.aim = p
	call_hunters(34.)
	if stage == jobs.size() - 1:
		eclipse = time
		eclipse_p = p


func transfer(h, draw, give, dt):
	var old = h.air
	var amount = 0.
	if give:
		amount = -maxf(0., minf(minf(air - 1., 44. - old), dt * 10.))
	elif draw:
		if old > 16.001:
			amount = minf(minf(old - 16., dt * 10.), 90. - air)
			if old - amount <= 16.001:
				safe_stop = true
				cue.emit("knock", h.resident + " knocks twice. The last 16 s belong to them.")
		elif not safe_stop:
			amount = minf(minf(old, dt * 10.), 90. - air)
	if amount == 0.:
		return
	h.air = clampf(old - amount, 0., 44.)
	air = clampf(air + amount, 0., 90.)
	if absf(h.air - 16.) < .001:
		h.air = 16.
	if h.air < .00001:
		h.air = 0.
		call_hunters(58)
		if not h.drained:
			h.drained = true
			drained.append(h.resident)
			for side in [-1, 1]:
				bubbles.append({"p": h.p, "h": h, "side": side, "age": 0. if side < 0 else -.32})
			cue.emit("vent", h.resident + " falls silent. Swim through the bubbles for air.")
		else:
			cue.emit("roar", h.resident + " has no air left.")
	elif old >= 16. and h.air < 16.:
		cue.emit("knock", "The knocking gets faster.")
	elif old < 16. and h.air >= 16.:
		cue.emit("knock", h.resident + " knocks twice. The reserve is full again.")


func drift(dt):
	for i in range(bubbles.size() - 1, -1, -1):
		var b = bubbles[i]
		b.age += dt
		var t = b.age
		var a = 1. - pow(1. - clampf(t / 2.8, 0, 1), 2.)
		b.p = (
			b.h.p
			+ Vector3(
				b.side * (.32 + a * (4.4 + .26 * sin(t * .73))),
				.68 + a * (.95 + b.side * .66) + .095 * t + .14 * sin(t * 1.6),
				-.42 + a * (1.9 + .43 * cos(t * .42))
			)
		)
		if t >= 45.:
			bubbles.remove_at(i)
		elif t >= 1.6 and air <= 80. and p.distance_to(b.p) < 1.35:
			air += 10.
			bubbles.remove_at(i)
			cue.emit("tick", "+10 s    /    " + b.h.resident + "’s air")


func wildlife(dt: float):
	for f in fauna:
		var dist = Vector3(f.x, f.y, f.z).distance_squared_to(p)
		if dist > pow((160. if f.species == 0 else 78.) + f.len, 2):
			f.active = false
			continue
		var alarm = (
			(mode == "Burst" and dist < 85. or time - last < 1.75 and dist < 440.) and f.species != 0
		)
		f.alarm = lerpf(f.alarm, float(alarm), 1. - exp(-dt * (6. if alarm else 1.08)))
		f.angle += dt * f.speed * (1. + f.alarm * 3.)
		var a = f.angle
		var low = f.species == 5 or f.species == 6
		var x = f.x + f.len * sin(a)
		var z = f.z + f.wid * cos(a)
		var amp = 1.36 if f.species == 0 else (.36 if f.species == 7 else .71)
		var y = floor_at(x, z) + .06 if low else f.y + amp * sin(2 * a + f.x * .21) + f.alarm * 1.25
		f.p = Vector3(x, y, z)
		f.active = (
			p.distance_to(f.p) < (160. if f.species == 0 else (43. if f.species in [5., 6., 7.] else 78.))
		)
		f.dir = (
			Vector3(f.len * cos(a), 0. if low else 2 * amp * cos(2 * a + f.x * .21), -f.wid * sin(a))
			* signf(f.speed)
		)


func aim(dt, fire):
	var ray = forward
	var reach = 38.
	for b in blocks:
		if absf(b.position.x - p.x) > reach + b.size.x or absf(b.position.z - p.z) > reach + b.size.z:
			continue
		var hit = b.intersects_segment(p, p + ray * reach)
		if hit != null:
			reach = p.distance_to(hit)
	if ray.y < -.02:
		for i in range(1, ceili(reach)):
			var q = p + ray * i
			if q.y < floor_at(q.x, q.z):
				reach = i
				break
	focus = null
	var best = INF
	if not free_swim:
		for h in threats:
			if not h.hp or h.wake > stage or h.p.distance_squared_to(p) > 1900.:
				continue
			var jelly = h.id == 9
			for i in range(-1 if jelly else -3, 1 if jelly else 3):
				var diff = h.p - p + (Vector3.UP * 1.45 if jelly else h.dir) * i
				var along = ray.dot(diff)
				if along <= 0 or along > reach:
					continue
				var err = (
					(diff.length_squared() - along * along)
					/ pow((.96 if jelly else (.76 if i < -1 else 1.33)) + along * .045, 2.)
				)
				if err < 1. and along + err * 5. < best:
					best = along + err * 5.
					focus = h
	if fire and not free_swim and time - last >= .48 and ammo:
		last = time
		if ammo == 2:
			refill = time + 4.5
		ammo -= 1
		call_hunters(48)
		if focus:
			focus.hp -= 1
			if not focus.hp:
				focus.dead = time
				defeated += 1
				cue.emit("beam", ["Stinger", "Raker", "Lantern maw"][focus.id - 9] + " dissolved")
				focus = null
			else:
				focus.retreat = .65
				cue.emit("beam", "Shell broken. One more pulse.")
		else:
			cue.emit("beam", "")
	var seen = null
	best = 1.
	if not focus and not near:
		for f in fauna:
			if not f.active:
				continue
			var diff = f.p - p
			var along = ray.dot(diff)
			if along < 0. or along > minf(29., reach):
				continue
			var score = (diff.length_squared() - along * along) / pow(f.size + .044 * along, 2.)
			if score < best:
				seen = f
				best = score
	if seen != specimen:
		study = 0.
		specimen = seen
	if seen and not survey.has(int(seen.species)):
		study += dt
		if study >= .82:
			survey.append(int(seen.species))
			if survey.size() == 3 and not free_swim:
				seals = mini(3, seals + 1)
				ammo = 2
				cue.emit("note2", "Survey complete. Suit patched and beam charged.")
			else:
				cue.emit("note1", "Sighting recorded    /    %d of 9 species" % survey.size())


func damage(reason, loss):
	if invul > 0. or free_swim:
		return
	seals -= 1
	air -= loss
	invul = 4.1
	hurt = 1.
	cue.emit("crush", reason + "    −%d s    /    Suit ruptured" % loss)
	if seals <= 0 or air <= 0.:
		ended = reason


func hunt(dt):
	closest = null
	var nearest = 80.
	for h in threats:
		if not h.hp or h.wake > stage:
			continue
		if h.id == 9:
			var a = time * .51 + h.phase
			h.p = h.base + Vector3(sin(a * .51) * 3., cos(a) * 1.27, cos(a * .63) * 3.1)
			var diff = p - h.p
			if Vector2(diff.x, diff.z).length() < 1.16 and diff.y < .99 and diff.y > -2.65:
				damage("Jellyfish sting", 7)
			continue
		var dist = p.distance_to(h.p)
		var tricked = time - vent < 6.5 and h.p.distance_to(bait) < 38.
		var hears = (
			not free_swim
			and dist < noise + (9. if index > 1 and mode != "Silent" else 0.)
			and (not covered(p, h.p) or dist < noise * .52)
		)
		h.alert = maxf(0., h.alert - dt)
		h.retreat = maxf(0., h.retreat - dt)
		if tricked:
			h.alert = 2.1
			h.aim = bait + Vector3.UP * 1.3
		elif not free_swim and not h.retreat and (hears or dist < 4.7):
			h.alert = 6.6
			h.aim = p
		var a = time * .109 + h.phase
		var dest = h.base + Vector3(cos(a) * h.range, 4. * sin(a * .73), sin(a) * h.range)
		if h.retreat:
			dest = h.p + (h.p - p).normalized() * 15.
		elif h.alert:
			dest = h.aim
			if dist < nearest:
				closest = h
				nearest = dist
			if tricked:
				dest += Vector3(1.8 * cos(time), 1., 1.8 * sin(time))
			if h.p.distance_squared_to(h.aim) < 2. and not hears:
				h.alert = 0.
		var heading = (dest - h.p).normalized()
		if h.stuck > 0.:
			heading.y = .91
			h.stuck -= dt
		h.dir = h.dir.lerp(heading.normalized(), 1. - exp(-dt * (3.5 if h.alert else 1.81))).normalized()
		var speed = 5.5 if h.retreat else (6.85 + index * .38 if h.alert else 3.5)
		var q = h.p + h.dir * speed * dt
		if h.retreat > 3.32:
			q = h.p + (h.p - p).normalized() * dt * 8.6
		if q.distance_to(p) < 2.72:
			q = p + (q - p).normalized() * 2.72
		if blocked(q, .55):
			h.stuck = 1.32
			q = h.p + Vector3.UP * dt * speed
		q.y = clampf(q.y, floor_at(q.x, q.z) + 1.6, 25.)
		h.p = q
		if dist < 3.04 and not h.retreat and not covered(q, p):
			h.retreat = 4.4
			h.alert = 0.
			damage("Lantern maw" if index > 1 else "Raker bite", 13)
	if nearest < 24. and not danger:
		cue.emit("roar", "A hunter is closing")
	danger = nearest < 24.


func step(dt: float, axis: Vector3, boost = false, quiet = false, work = false, give = false, fire = false):
	if ended:
		return
	time += dt
	hurt = maxf(0., hurt - dt * 1.4)
	invul = maxf(0., invul - dt)
	var moving = axis.length_squared() > .01
	var fast = boost and moving
	mode = "Burst" if fast else ("Silent" if quiet else ("Swim" if moving else "Drift"))
	noise = 43. if fast else (4. if quiet else (16. if moving else 7.))
	var docked = near and (work or give) and not moving
	var speed = (26. if free_swim else 10.8) if fast else (3.25 if quiet else (10.2 if free_swim else 6.35))
	var impulse = (
		(forward * axis.z + Vector3(cos(yaw), 0, sin(yaw)) * axis.x + Vector3.UP * axis.y).limit_length(1.)
		* speed
	)
	impulse.x += flow
	if docked:
		impulse = Vector3.ZERO
	var drag = (
		18. if docked else (11. if v.dot(impulse) < 0. else (7.65 if moving else (9.5 if near else 4.65)))
	)
	v = v.lerp(impulse, 1. - exp(-dt * drag))
	bank = lerpf(bank, -axis.x * .056, 1. - exp(-dt * 5.4))
	var old = p
	for i in [0, 2, 1]:
		p[i] += v[i] * dt
		if blocked(p, .43):
			p[i] = old[i]
			v[i] = 0.
	p.x = clampf(p.x, -LIMIT, LIMIT)
	p.z = clampf(p.z, -LIMIT, LIMIT)
	p.y = clampf(p.y, floor_at(p.x, p.z) + 1.19, d.depth - 2.4)
	distance += old.distance_to(p)
	if not free_swim:
		air -= dt * (3.15 if fast else ((1.02 if quiet else 1.49) if moving else .81))
	if time - last > 0. and ammo < 2 and time >= refill:
		ammo += 1
		refill = time + 4.5
	drift(dt)
	wildlife(dt)
	aim(dt, fire)
	hunt(dt)
	if ended:
		return
	if deadline and time > deadline:
		ended = "Seal hardened"
		return
	var at = null
	if free_swim:
		for ob in echoes:
			if not ob.done and p.distance_to(ob.p) < 5.:
				at = ob
	elif p.distance_to(job.p) < 3.8:
		at = job
	else:
		for h in homes:
			if p.distance_to(h.p) < 3.55:
				at = h
		if not tape.done and p.distance_to(tape.p) < 3.7:
			at = tape
	if at != near:
		charge = 0.
		safe_stop = false
	near = at
	if not work:
		safe_stop = false
	if near and near.type == "home":
		pin = null
		transfer(near, work, give, dt)
	elif near and work and not near.type in ["valve", "code"]:
		charge += dt / {"tape": 2.3, "echo": 1.3, "exit": 2.65, "pump": 4.4}.get(near.type, 3.2)
		if charge >= 1.:
			if near.type == "tape" or near.type == "echo":
				near.done = true
				if near == tape:
					seals = mini(3, seals + 1)
					call_hunters(54)
					cue.emit("note0", d.log[4])
					pin = null
				else:
					cue.emit("ping", STORIES[index][near.id])
					pin = next_echo()
				charge = 0.
				near = null
			else:
				advance()
	else:
		charge = 0.
	if air <= 0.:
		ended = "Out of air"
	if air < 17. and time >= warning:
		warning = time + 8.
		cue.emit("knock", "Air critical. Find an amber window.")


func next_echo():
	var target = null
	for e in echoes:
		if not e.done and (not target or p.distance_to(e.p) < p.distance_to(target.p)):
			target = e
	return target


func title():
	if drained.size() == homes.size():
		return TITLES.back()
	if not drained and safe < homes.size():
		return "Self-preservation"
	return TITLES[mini(7, drained.size())]
