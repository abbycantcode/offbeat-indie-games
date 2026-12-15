extends Node3D
const Dive = preload("res://dive.gd")
const Fleet = preload("res://kit/fleet.res")
const Optics = preload("res://media/optics.res")
const Field = preload("res://media/field.res")
const TILES = {
	"siding": "weathered_plank_siding",
	"iron": "rusty_metal_02",
	"moss": "concrete_moss",
	"brick": "castle_brick_02_red",
	"timber": "timber",
	"tenement": "tenement",
	"reef": "reef",
}
var s
var camera = Camera3D.new()
var env = Environment.new()
const MOON_DIRECTION = Vector3(-.146, .492, -.858)
var moon = DirectionalLight3D.new()
var mat = ShaderMaterial.new()
var bloom_mesh = QuadMesh.new()
var bloom = ShaderMaterial.new()
var wildlife = ShaderMaterial.new()
var bottom_material = ShaderMaterial.new()
var school_material = ShaderMaterial.new()
var post = ShaderMaterial.new()
var dust = ShaderMaterial.new()
var spray = ShaderMaterial.new()
var thermal = ShaderMaterial.new()
var models = Fleet.get_meta("models")
var wheel = []
var dials = []
var rotors = []
var rooms = {}
var house_lights = []
var echoes = []
var fauna = []
var enemies = []
var shoals = []
var spheres = []
var leviathan
var recorder
var plume
var light
var beam
var clock = 0.
var title = false
var sway = true
var preset = 1
var station_pos: Vector3
var rng = RandomNumberGenerator.new()
static var seabed = {}


func render_mesh(mesh, pos, limit = 105., cast = true, material = mat):
	var o = MeshInstance3D.new()
	o.mesh = mesh
	o.position = pos
	o.material_override = material
	o.visibility_range_end = limit
	if not cast:
		o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(o)
	return o


func object(id, pos, limit = 105., cast = false):
	var animal = id <= 12
	var o = render_mesh(models[id][0], pos, limit, cast, wildlife if animal else mat)
	if animal:
		o.set_instance_shader_parameter("phase", fposmod(pos.x * .31 + pos.z * .45, TAU))
		o.extra_cull_margin = 1.5
	return o


func halo(pos, radiance, span):
	var veil = render_mesh(bloom_mesh, pos, 104., false, bloom)
	veil.extra_cull_margin = span * .5
	veil.set_instance_shader_parameter("radiance", radiance)
	veil.set_instance_shader_parameter("span", span)
	return veil


func lamp_at(pos, col, strength, r):
	var l = OmniLight3D.new()
	l.position = pos
	l.light_color = col
	l.light_energy = strength
	l.omni_range = r
	l.distance_fade_enabled = true
	l.distance_fade_begin = 105. if r > 10. else 48.
	l.distance_fade_length = 32.
	add_child(l)
	return l


func setup(sim, quality):
	s = sim
	rng.seed = int(s.d.seed)
	station_pos = Dive.vec(s.d.station)
	setup_light()
	city()
	offshore()
	gardens()
	animals()
	migration()
	effects()
	apply_quality(quality)
	tick(.0)


func setup_light():
	camera.near = .075
	camera.far = 650.
	camera.fov = 66.
	add_child(camera)
	camera.current = true
	var environment = WorldEnvironment.new()
	add_child(environment)
	environment.environment = env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("04091b")
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = .92
	env.glow_enabled = true
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.glow_strength = 1.12
	env.glow_intensity = .46
	env.glow_hdr_threshold = .97
	env.glow_bloom = .006
	moon.light_color = Color("84dcff")
	moon.light_energy = .87
	moon.directional_shadow_max_distance = 49.
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	moon.shadow_normal_bias = 1.4
	add_child(moon)
	moon.look_at(-MOON_DIRECTION)
	bloom.shader = preload("res://bloom.gdshader")
	mat.shader = preload("res://patina.gdshader")
	for uniform_name in TILES:
		mat.set_shader_parameter(uniform_name, load("res://media/" + TILES[uniform_name] + ".webp"))
	wildlife.shader = preload("res://wildlife.gdshader")
	bottom_material.shader = preload("res://seabed.gdshader")
	bottom_material.set_shader_parameter("sand", preload("res://media/coast_sand_rocks_02.webp"))
	bottom_material.set_shader_parameter("reef", mat.get_shader_parameter("reef"))
	bottom_material.set_shader_parameter("shade", load("res://media/shade%d.res" % s.index))
	bottom_material.set_shader_parameter("wreck", s.echoes[1].base)
	post.shader = preload("res://water.gdshader")
	for shader in [mat, wildlife, bottom_material, post]:
		shader.set_shader_parameter("grain", Field)
		shader.set_shader_parameter("optics", Optics)
		shader.set_shader_parameter("clarity", s.d.light)
		shader.set_shader_parameter("station_pos", station_pos)
		shader.set_shader_parameter("station_color", Dive.vec(s.d.accent))
	post.set_shader_parameter(
		"water",
		[
			Vector3(.007, .103, .206),
			Vector3(.008, .127, .142),
			Vector3(.036, .074, .202),
			Vector3(.006, .063, .129)
		][s.index]
	)
	post.set_shader_parameter("surface", s.d.depth)
	post.set_shader_parameter("moon_dir", MOON_DIRECTION.normalized())
	post.render_priority = -100
	var quad = QuadMesh.new()
	quad.size = Vector2(2, 2)
	var screen = render_mesh(quad, Vector3.ZERO, 0, false, post)
	screen.extra_cull_margin = 1000.
	var accent = Dive.vec(s.d.accent)
	lamp_at(station_pos, Color(accent.x, accent.y, accent.z), 1.65, 9.)


func apply_quality(level):
	preset = level
	moon.shadow_enabled = level > 0
	env.glow_enabled = level > 0
	env.ssao_enabled = level == 2
	env.ssao_radius = 1.46
	env.ssao_intensity = 1.3


func city():
	var ranges = {"reef": 48., "garden": 78., "joinery": 71.}
	var kit = load("res://kit/port%d.res" % s.index)
	for item in kit.get_meta("models"):
		var mesh = item[0]
		var label = mesh.resource_name
		var o = render_mesh(mesh, item[1], ranges.get(label, 122.), not ranges.has(label))
		if label.begins_with("room"):
			o.scale.x = item[2]
			o.set_instance_shader_parameter("room", true)
			rooms[label.substr(4)] = o
		if label.begins_with("wheel"):
			wheel.append(o)
		if label.begins_with("dial"):
			dials.append(o)
			gauge(o.position)
		if label == "rotor":
			rotors.append(o)
	halo(station_pos + Vector3.UP * .34, Dive.vec(s.d.accent), 4.)
	if s.index == 0:
		for side in [-1, 1]:
			var headlight = station_pos + Vector3(-4.49, 2.05, side * 1.41)
			lamp_at(headlight + Vector3.LEFT * .36, Color("ffe7ad"), 1.54, 5.7)
			halo(headlight, Vector3(.97, .69, .37), 3.6)
	for lamp in s.d.lanterns:
		var pos = Dive.vec(lamp)
		lamp_at(pos + Vector3.UP * .51, Color("ffa550"), 7.4, 8.6)
		halo(pos, Vector3(.79, .31, .053), 5.4)
	for h in s.homes:
		var label = Label3D.new()
		label.text = "FLAT  " + h.name
		label.font_size = 36
		label.pixel_size = .006
		label.modulate = Color("ffd795")
		label.position = h.p + Vector3(0, -.92, .473)
		label.visibility_range_end = 15.
		add_child(label)
		house_lights.append(lamp_at(h.p + Vector3(1.8, 1., -1.), Color("ff9945"), 3.7, 7.5))
	var tape = BoxMesh.new()
	tape.size = Vector3(1.7, 1.3, 1.)
	recorder = render_mesh(tape, s.tape.p, 95., false, plain(Color("aa7041"), .1))
	for i in 2:
		var cross = BoxMesh.new()
		cross.size = Vector3(.22, .99, 1.12)
		var o = render_mesh(cross, s.tape.p, 85., false, plain(Color("a2faff"), 3.))
		o.rotation.z = i * PI / 2.
		o.reparent(recorder)
	var pole = CylinderMesh.new()
	pole.top_radius = .11
	pole.bottom_radius = .18
	pole.height = s.tape.p.y + 1.
	render_mesh(
		pole,
		s.tape.p * .5 + Vector3(s.tape.p.x * .5, 0, s.tape.p.z * .5),
		90.,
		true,
		plain(Color("905937"), 0.)
	)
	for j in s.jobs.slice(0, -1):
		halo(j.p + Vector3(0., 1.05, .34), Vector3(.028, .45, .32), 4.1)
		lamp_at(j.p + Vector3(0, 1., 1.4), Color("54ffdb"), 3., 6.)


func plain(color, power):
	var m = StandardMaterial3D.new()
	m.albedo_color = color
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = power
	return m


func gauge(pos):
	var disc = CylinderMesh.new()
	disc.top_radius = .47
	disc.bottom_radius = .47
	disc.height = .027
	disc.radial_segments = 36
	render_mesh(disc, pos - Vector3(0, 0, .037), 30., false, plain(Color("eddfb1"), .31)).rotation.x = (
		PI / 2.
	)
	var mark = BoxMesh.new()
	mark.size = Vector3(.011, .076, .016)
	var green = plain(Color("11975f"), .19)
	var dark = plain(Color("181c19"), .1)
	for i in 31:
		var a = i / 30. * 4.4 - 2.2
		var o = render_mesh(
			mark,
			pos + Vector3(.378 * sin(a), .378 * cos(a), -.016),
			16.,
			false,
			green if absf(a) < .63 else dark
		)
		o.rotation.z = -a
		if i % 3 == 0:
			o.scale.y = 1.56


func offshore():
	# Tile culling keeps the full trench out of the vertex pipeline at street level.
	for x in range(-5, 5):
		for z in range(-5, 5):
			var base = Vector3(x * 84., 0., z * 84.)
			var density = 48
			terrain(base, density)
	for i in range(-6, 7):
		var pos = Vector3(48. * i, -7., -115.)
		object(13, pos, 212., true)
		s.add_solid(AABB(pos + Vector3(-24, 33, -3), Vector3(48, 2, 6)))
		for dx in [-24, 24]:
			s.add_solid(AABB(pos + Vector3(dx - 2, -93, -3), Vector3(4, 128, 6)))
		if abs(i) < 3:
			var arch = object(13, Vector3(-123., -11., 48. * i), 188., true)
			arch.rotation.y = PI / 2.
			s.add_solid(AABB(arch.position + Vector3(-3, 33, -24), Vector3(6, 2, 48)))
			for dz in [-24, 24]:
				s.add_solid(AABB(arch.position + Vector3(-3, -93, dz - 2), Vector3(6, 128, 4)))
	for i in 158:
		var a = i * 2.4
		var r = rng.randf_range(148., 356.)
		var x = sin(a) * r
		var z = cos(a) * r
		var pos = Vector3(x, Dive.floor_at(x, z), z)
		if s.echoes.any(func(e): return e.base.distance_to(pos) < 67.):
			continue
		var h = rng.randf_range(.33, 1.6)
		var o = object(18, pos, 194.)
		o.scale = Vector3(1, h, 1)
		s.add_solid(AABB(pos + Vector3(-4.75, -18 * h, -4.75), Vector3(9.5, 67 * h, 9.5)))
	for i in 250:
		var x = rng.randf_range(-377., 377.)
		var z = rng.randf_range(-377., 377.)
		if maxf(absf(x), absf(z)) < 112.:
			continue
		var pos = Vector3(x, Dive.floor_at(x, z), z)
		if s.echoes.any(func(e): return e.base.distance_to(pos) < 48.):
			continue
		object(19, pos, 98.).scale = Vector3.ONE * rng.randf_range(.67, 1.85)
	for e in s.echoes:
		var site = object(14 + e.id, e.base, 260., true)
		if e.id == 1:
			site.rotation.z = .052
			for side in [-1, 1]:
				for z in [-15, 13]:
					halo(e.base + Vector3(8.45 * side, 19., z), Vector3(.96, .26, .024), 13.)
					lamp_at(e.base + Vector3(10.4 * side, 19., z), Color("ffa350"), 34., 14.)
				lamp_at(e.base + Vector3(13. * side, 8., 28.), Color("47edff"), 76., 24.)
			lamp_at(e.base + Vector3(0., 23., 26.), Color("ffc383"), 67., 17.)
		if e.id == 3:
			vent_plumes(e.base)
		if e.id == 2:
			for z in [-29, -4, 22, 46]:
				lamp_at(e.base + Vector3(0., 13., z), Color("41ecca"), 172., 27.)
		var beacon = object(20, e.p - Vector3.UP * 1.45, 149.)
		echoes.append(beacon)
		halo(e.p, Vector3(.037, .81, .71), 8.3)
		lamp_at(e.p, Color("33ffe3"), 14., 14.)
		for i in 5:
			var a = i * 2.4
			lamp_at(
				e.base + Vector3(14 * sin(a), 12 + i * 6., 18 * cos(a)),
				Color("ff873f") if i % 2 else Color("07e5ff"),
				86.,
				31.
			)
	# The district's skyline breaks up the water behind the station.
	for x in [-62, -38, 32, 68]:
		var h = clampf((s.d.depth - 4.) / 58., .36, 1.35)
		object(18, Vector3(x, 0., -95.), 168.).scale = Vector3(.92, h, .92)
		s.add_solid(AABB(Vector3(x - 4.5, -1., -99.5), Vector3(9., 48. * h, 9.)))


# Keep decorative growth out of the clear approach to valves and stations.
func gardens():
	var seeds = RandomNumberGenerator.new()
	seeds.seed = int(s.d.seed) + 552
	var patches = []
	for pos in [Vector2(-4.7, 75.), Vector2(5.4, 74.), Vector2(-5., 70.), Vector2(4., 68.)]:
		patches.append(pos)
	for i in 255:
		var point = Vector2(seeds.randf_range(-106., 106.), seeds.randf_range(-105., 101.))
		if absf(point.x) < 4. or point.y > 68. and absf(point.x) < 9.:
			continue
		if s.blocked(Vector3(point.x, 1., point.y), 1.2):
			continue
		patches.append(point)
	for e in s.echoes:
		for j in 43:
			var angle = j * 2.4
			var extent = seeds.randf_range(1., 1.62)
			var bottom = Vector2(e.base.x, e.base.z)
			if e.id == 1:
				bottom += Vector2(signf(sin(angle)) * 11. * extent, cos(angle) * 41.)
			elif e.id == 2:
				bottom += Vector2(sin(angle) * 15., cos(angle) * 54.)
			else:
				bottom += Vector2(sin(angle), cos(angle)) * 24. * extent
			patches.append(bottom)
	for i in patches.size():
		var xy = patches[i]
		var at = Vector3(xy.x, Dive.floor_at(xy.x, xy.y), xy.y)
		var style = 2 if i == 2 else [0, 2, 1, 0][i % 4]
		var size = seeds.randf_range(.72, 1.57) * (1.65 if at.y < -25. else 1.)
		var plant = object(21 + style, at, 49. if style != 1 else 73.)
		plant.rotation.y = seeds.randf_range(0., TAU)
		plant.scale = Vector3.ONE * size


func terrain(base, n):
	if seabed.has(base):
		render_mesh(seabed[base], Vector3.ZERO, 216., false, bottom_material)
		return
	var vertices = PackedVector3Array()
	var normals = PackedVector3Array()
	var indices = PackedInt32Array()
	for i in n + 1:
		for j in n + 1:
			var x = base.x + j * 84. / n
			var z = base.z + i * 84. / n
			var y = Dive.floor_at(x, z)
			vertices.append(Vector3(x, y, z))
			normals.append(
				Vector3(y - Dive.floor_at(x + 1, z), 1., y - Dive.floor_at(x, z + 1)).normalized()
			)
			if i < n and j < n:
				var a = i * (n + 1) + j
				indices.append_array(PackedInt32Array([a, a + 1, a + n + 1, a + 1, a + n + 2, a + n + 1]))
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	seabed[base] = mesh
	render_mesh(mesh, Vector3.ZERO, 216., false, bottom_material)


func animals():
	for f in s.fauna:
		var range_limit = [168., 72., 51., 54., 44., 32., 26., 35., 81.][int(f.species)]
		var o = object(int(f.species), f.p, maxf(33.,range_limit * minf(1., f.scale + .3)))
		o.scale = Vector3.ONE * f.scale
		fauna.append(o)
	for h in s.threats:
		enemies.append(object(h.id, h.p, 54. if h.id == 9 else 89.))
	leviathan = object(11, Vector3.ZERO, 200.)
	leviathan.scale = Vector3(6, 5, 8)
	for i in 63:
		var pos = Vector3(
			rng.randf_range(-110., 110.), rng.randf_range(3., 22.), rng.randf_range(-110., 110.)
		)
		if i < 4:
			pos = Vector3(-5 + i * 5, 12 + i, 37 + i * 6)
		if i > 40:
			var e = s.echoes[i % 4]
			pos = e.p + Vector3(sin(i) * 24, i % 14, cos(i) * 25)
		shoals.append([object(12, pos, 62.), pos])


func vent_plumes(base):
	var group = MultiMeshInstance3D.new()
	var multi = MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_custom_data = true
	multi.mesh = bloom_mesh
	const PUFFS = 13
	multi.instance_count = PUFFS * s.d.vents.size()
	var seeds = RandomNumberGenerator.new()
	seeds.seed = 429
	for i in s.d.vents.size():
		var tip = Dive.vec(s.d.vents[i])
		if i < 12:
			halo(base + tip, Vector3(.71, .22, .015), 13.)
		for j in PUFFS:
			var index = i * PUFFS + j
			multi.set_instance_transform(index, Transform3D(Basis(), tip))
			var age = (j + seeds.randf()) / PUFFS
			multi.set_instance_custom_data(index, Color(age, seeds.randf(), seeds.randf(), seeds.randf()))
	group.multimesh = multi
	group.position = base
	group.extra_cull_margin = 28.
	group.visibility_range_end = 154.
	group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	thermal.shader = preload("res://thermal.gdshader")
	thermal.set_shader_parameter("grain", Field)
	group.material_override = thermal
	add_child(group)


func particles(n, shader, stream = false):
	shader.shader = preload("res://dust.gdshader")
	shader.set_shader_parameter("stream", stream)
	shader.set_shader_parameter("span", 65. if stream else 34.)
	var group = MultiMeshInstance3D.new()
	var multi = MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_custom_data = true
	multi.mesh = QuadMesh.new()
	multi.instance_count = n
	for i in n:
		var pos = Vector3.ZERO
		if stream:
			if i < 160:
				pos = s.homes[i % s.homes.size()].p
			else:
				pos = s.jobs[i % s.jobs.size()].p
		else:
			pos = Vector3(rng.randf(), rng.randf(), rng.randf()) * 34.
		multi.set_instance_transform(i, Transform3D(Basis(), pos))
		multi.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	group.multimesh = multi
	group.material_override = shader
	group.extra_cull_margin = 900
	group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(group)
	return group


func effects():
	particles(4800, dust)
	particles(270, spray, true)
	var bubbles = ShaderMaterial.new()
	plume = particles(155, bubbles, true)
	for i in 155:
		plume.multimesh.set_instance_transform(i, Transform3D())
	var sphere = SphereMesh.new()
	var coat = plain(Color(1., .63, .1, .35), 1.8)
	coat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	coat.rim_enabled = true
	coat.rim = 1.
	for i in 16:
		spheres.append(render_mesh(sphere, Vector3.ZERO, 65., false, coat))
	light = lamp_at(s.p, Color("68ffff"), 0., 15.)
	var line = CylinderMesh.new()
	line.top_radius = .007
	line.bottom_radius = .03
	line.height = 1.
	beam = render_mesh(line, s.p, 62., false, plain(Color("acffff"), 4.))


func tick(dt):
	clock += dt
	var t = clock
	var p = s.p
	if title:
		camera.position = Vector3(
			-1.75 + .76 * sin(t * .18), 8.0 + .35 * sin(t * .31), 78.1 + .9 * cos(t * .2)
		)
		camera.rotation = Vector3(.144, .079 + .024 * sin(t * .17), -.007)
		camera.fov = 58.
	else:
		camera.position = p + Vector3.UP * (.037 * sin(t * 2.) if sway else 0.)
		camera.rotation = Vector3(s.pitch, -s.yaw, s.bank if sway else 0.)
		camera.fov = lerpf(camera.fov, 72. if s.mode == "Burst" and sway else 66., 1. - exp(-dt * 5.))
	for material in [mat, bottom_material, wildlife]:
		material.set_shader_parameter("clock", t)
		material.set_shader_parameter("lamp", .16 if s.mode == "Silent" else 1.)
	school_material.set_shader_parameter("clock", t)
	post.set_shader_parameter("clock", t)
	post.set_shader_parameter("hurt", s.hurt)
	post.set_shader_parameter("origin", s.origin)
	post.set_shader_parameter("wave", (s.time - s.ping) * 26. if s.time - s.ping < 4.2 else -1.)
	var flash = 1. - smoothstep(.0, .24, s.time - s.last)
	post.set_shader_parameter("flash", flash)
	thermal.set_shader_parameter("clock", t)
	spray.set_shader_parameter("clock", t)
	dust.set_shader_parameter("clock", t)
	plume.visible = s.time - s.vent < 6.5
	if plume.visible:
		plume.position = s.bait
		plume.material_override.set_shader_parameter("clock", t)
	light.position = p + s.forward * 3.
	light.light_energy = flash * 26.
	beam.visible = flash > .03
	if beam.visible:
		beam.position = p + s.forward * 10. - Vector3.UP * .08
		beam.basis = Basis.looking_at(s.forward + Vector3.UP * .008) * Basis(Vector3.RIGHT, PI / 2.)
		beam.scale = Vector3(1, 20, 1)
	for i in s.homes.size():
		var h = s.homes[i]
		wheel[i].rotation.z = h.air / 44. * 8.
		rooms[h.name].set_instance_shader_parameter("air", h.air / 44.)
		house_lights[i].light_energy = smoothstep(0., 13., h.air) * (3.6 + .17 * sin(t * 4. + i))
	for i in dials.size():
		var j = s.jobs[i]
		var ratio = 1. if j.done else ((s.cycle if j.type == "valve" else s.charge) if j == s.job else .04)
		dials[i].rotation.z = (.5 - ratio) * 4.4
	for o in rotors:
		o.rotation.z = t * .49 * signf(o.position.x) * (2. if s.stage > 3 else 1.)
	for i in echoes.size():
		echoes[i].rotation.y = t * .39
	recorder.visible = not s.tape.done
	for i in spheres.size():
		spheres[i].visible = i < s.bubbles.size()
		if spheres[i].visible:
			var b = s.bubbles[i]
			spheres[i].position = b.p
			spheres[i].scale = Vector3.ONE * maxf(.001, smoothstep(.0, .53, b.age)) * 1.37
	for i in fauna.size():
		var o = fauna[i]
		var f = s.fauna[i]
		o.visible = f.active
		if not f.active:
			continue
		o.position = f.p
		o.basis = (
			Basis.looking_at(f.dir, Vector3.UP, true) * Basis(Vector3.FORWARD, .12 * sin(f.angle * 2.))
		)
		if f.species == 6:
			o.rotate_y(1.48)
		o.scale = Vector3.ONE * f.scale
	for i in enemies.size():
		var o = enemies[i]
		var h = s.threats[i]
		o.visible = h.wake <= s.stage and (h.hp > 0 or s.time - h.dead < .53)
		if not o.visible:
			continue
		o.position = h.p
		if h.id != 9:
			o.basis = Basis.looking_at(h.dir, Vector3.UP, true)
		o.scale = Vector3.ONE * (1. if h.hp else maxf(.001, 1. - (s.time - h.dead) * 1.87))
	for i in shoals.size():
		var a = i * 1.73 + t * .236
		var o = shoals[i][0]
		o.position = shoals[i][1] + Vector3(sin(a) * 10, cos(a * 2.) * 1.5, cos(a) * 8.)
		o.rotation.y = atan2(10. * cos(a), -8. * sin(a))
	var age = s.time - s.eclipse
	leviathan.visible = age < 15.
	if leviathan.visible:
		leviathan.position = s.eclipse_p + Vector3(10. * (age - 7.), 16., -13.)
		leviathan.rotation.y = PI / 2.


# One shared, double-sided mesh. Positions, schooling and avoidance run on
# the GPU, so the CPU only updates one time uniform for the entire migration.
func migration():
	school_material.shader = preload("res://shoal.gdshader")
	school_material.set_shader_parameter("clarity", s.d.light)
	school_material.set_shader_parameter(
		"glint",
		[Vector3(.43, .81, .89), Vector3(.76, .93, .31), Vector3(.49, .72, .99), Vector3(.98, .48, .19)][
			s.index
		]
	)
	var mesh = ArrayMesh.new()
	var vertices = PackedVector3Array()
	var normals = PackedVector3Array()
	var shape = [
		Vector3(0, 0, .39),
		Vector3(0, .104, .089),
		Vector3(0, .04, -.17),
		Vector3(0, .018, -.31),
		Vector3(0, -.018, -.31),
		Vector3(0, -.08, -.03),
		Vector3(0, -.085, .16)
	]
	for side in [-1, 1]:
		var flank = Vector3(.059 * side, 0, .09)
		for i in shape.size():
			var a = shape[i]
			var b = shape[(i + 1) % shape.size()]
			var n = (b - a).cross(flank - a).normalized() * side
			vertices.append_array(PackedVector3Array([a, b, flank]))
			normals.append_array(PackedVector3Array([n, n, Vector3(side, 0, 0)]))
		vertices.append_array(
			PackedVector3Array([Vector3(0, 0, -.25), Vector3(0, .128 * side, -.48), Vector3(0, 0, -.39)])
		)
		normals.append_array(PackedVector3Array([Vector3.RIGHT, Vector3.RIGHT, Vector3.RIGHT]))
	for side in [-1, 1]:
		vertices.append_array(PackedVector3Array([
			Vector3(0,.065,.082), Vector3(0,.154,-.073), Vector3(0,.044,-.126),
			Vector3(.039*side,0,.13), Vector3(.139*side,-.075,-.053), Vector3(.054*side,-.034,.043)
		]))
		for j in 6:
			normals.append(Vector3(side, .11, 0).normalized())
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	for i in 20:
		var group = MultiMeshInstance3D.new()
		var multi = MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.use_custom_data = true
		multi.mesh = mesh
		multi.instance_count = 580 if i < 12 else 292
		for j in multi.instance_count:
			var offset = rng.randfn(0., .75)
			var r = rng.randfn(16., 2.6)
			var height = rng.randfn(0., 1.57) + offset * 1.82
			multi.set_instance_transform(j, Transform3D.IDENTITY)
			multi.set_instance_custom_data(j, Color(i * 1.77 + offset, r, height, rng.randf()))
		multi.custom_aabb = AABB(Vector3(-39, -16, -39), Vector3(78, 32, 78))
		group.multimesh = multi
		group.material_override = school_material
		group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		group.visibility_range_end = 135.
		if i < 12:
			var e = s.echoes[i % 4]
			group.position = (
				e.base + Vector3(cos(i * 2.4) * 34., 23. + floorf(i / 4.) * 20., sin(i * 2.4) * 34.)
			)
		else:
			var angle = TAU * (i - 12) / 8.
			group.position = Vector3(105. * sin(angle), 20. + 3. * sin(i), 105. * cos(angle))
		add_child(group)
