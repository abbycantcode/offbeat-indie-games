extends SceneTree
const Dive = preload("res://dive.gd")
var d
var axis = Vector3(0, 0, 1)
var failed = false
const PATHS = [
	[
		"6B",
		[-25, 10, 61],
		0,
		"8A",
		[-25, 12, 4],
		[5, 14, -22],
		"7F",
		1,
		[46, 18, -27],
		[48, 15, 10],
		"3A",
		[26, 14, 34],
		"9E",
		[2, 13, 39],
		2,
	],
	[
		"1G",
		[35, 19, 46],
		[48, 15, 22],
		0,
		"2G",
		[48, 22, -4],
		[28, 21, -40],
		"3G",
		[14, 21, -38],
		[14, 13, -71],
		1,
		[-8, 17, -76],
		[-30, 17, -56],
		"5G",
		2,
		[-53, 22, 14],
		[-33, 21, 36],
		[-24, 18, 62],
		"7G",
		3,
	],
	[
		"1S",
		[-38, 22, 56],
		"2S",
		0,
		"3S",
		[-53, 14, -41],
		"4S",
		1,
		"5S",
		[45, 17, -66],
		"6S",
		2,
		"7S",
		[27, 15, 16],
		[25, 16, 33],
		"8S",
		[5, 16, 40],
		3,
	],
	[
		[2, 22, 68],
		"tape",
		"8P",
		"1P",
		[48, 22, 65],
		[48, 20, 31],
		[51, 12, 5],
		0,
		"2P",
		[46, 15, -21],
		"3P",
		1,
		[7, 21, -74],
		"4P",
		[-27, 21, -73],
		"5P",
		[-50, 14, -55],
		[-67, 11, -46],
		2,
		[-69, 18, -19],
		"6P",
		[-38, 17, -4],
		"7P",
		3,
		[-6, 14, 12],
		[-13, 16, 26],
		"8P",
		[-12, 15, 36],
		[-1, 9, 51],
		[-2, 9, 61],
		4,
	],
]


func verify(ok, msg):
	if not ok:
		print("FAIL ", msg)
		failed = true


func aim(delta):
	d.yaw = atan2(delta.x, -delta.z)
	d.pitch = atan2(delta.y, Vector2(delta.x, delta.z).length())


func fight():
	if not d.ammo or d.time - d.last < .48:
		return
	var old = Vector2(d.yaw, d.pitch)
	var nearby = d.threats.filter(
		func(h):
			return (
				h.hp
				and h.wake <= d.stage
				and d.p.distance_to(h.p) < (5. if h.id == 9 else (23. if h.alert else 12.))
			)
	)
	nearby.sort_custom(func(a, b): return a.p.distance_to(d.p) < b.p.distance_to(d.p))
	for obj in nearby:
		aim(obj.p - d.p)
		d.aim(0., true)
		if d.time == d.last:
			break
	d.yaw = old.x
	d.pitch = old.y


func swim(n, dest):
	var point = dest is Array
	var obj
	if point:
		obj = {"p": Dive.vec(dest)}
	elif dest is int:
		obj = d.jobs[dest]
	elif dest == "tape":
		obj = d.tape
	else:
		obj = d.homes.filter(func(h): return h.name == dest)[0]
	if n == 3 and (dest in ["1P", "4P", "6P"] or (dest is int and dest == 2) or (point and dest[0] == -6)):
		d.interact(KEY_V)
	var count = 0
	while d.p.distance_to(obj.p) > (1.4 if point else 2.02):
		var delta = obj.p - d.p
		delta.x -= d.flow * delta.length() / 6.35
		aim(delta)
		if count % 15 == 0:
			fight()
		d.step(1. / 60, axis, n == 3 and dest in ["4P", "5P"], n == 3 and dest in ["1P"])
		count += 1
		if d.ended or count > 2300:
			print("stopped ", dest, " ", d.p, " ", d.ended)
			return false
	if point:
		return true
	for i in 6:
		d.step(1. / 60, Vector3.ZERO)
	if d.near != obj:
		return false
	if obj.type == "home" and obj.air <= 16.:
		return true
	if obj.type == "code":
		for note in d.code:
			d.interact(KEY_1 + note)
	elif obj.type == "valve":
		for i in 300:
			d.step(1. / 60, Vector3.ZERO)
			if absf(d.cycle - .5) < .06:
				d.interact(KEY_E)
			if d.job != obj:
				break
	else:
		for i in 174 if obj.type == "home" else 272:
			if i % 15 == 0:
				fight()
			d.step(1. / 60, Vector3.ZERO, false, false, true)
	return true


func _init():
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://kit/data.json"))
	for n in 4:
		d = Dive.new(data.districts[n], n, false)
		for dest in PATHS[n]:
			if not swim(n, dest):
				break
		print(
			d.d.name,
			" ",
			d.ended,
			" safe ",
			d.safe,
			" seals ",
			d.seals,
			" distance ",
			roundi(d.distance),
			" m, air ",
			roundi(d.air),
			" s"
		)
		verify(d.ended == "complete" and d.safe == d.homes.size(), d.d.name)
		d = Dive.new(data.districts[n], n, true)
		for e in d.echoes:
			d.p = e.p
			for i in 95:
				d.step(1. / 60, Vector3.ZERO, false, false, true)
			verify(e.done and not d.ended and d.air == 60. and not d.blocked(e.p, .43), e.name)
		verify(d.next_echo() == null, "expedition")
	d = Dive.new(data.districts[0], 0, false)
	d.threats.clear()
	d.air = 37.
	d.p = d.homes[0].p
	for i in 240:
		d.step(1. / 60, Vector3.ZERO, false, false, true)
	verify(d.near.air == 16., "auto stop")
	d.step(1. / 60, Vector3.ZERO)
	for i in 180:
		d.step(1. / 60, Vector3.ZERO, false, false, true)
	verify(d.bubbles.size() == 2 and d.drained == ["Mara"], "bubbles")
	for i in 120:
		d.step(1. / 60, Vector3.ZERO, false, false, false, true)
	verify(d.safe == 6 and d.title() == "Self-interest", "return air")
	d.air = .001
	d.step(1. / 60, Vector3.ZERO)
	verify(d.ended == "Out of air", "death")
	quit(1 if failed else 0)
