extends Node3D
var strikes=preload("res://strike.gd").new()
# Seeded dressing is separate from campaign RNG and collision.
var relief=preload("res://relief.gd").new()
var jolt=0.
var spindrift
var rain
var stamen=[]
var coats=[]
var drums=[]
var indicators=[]
var next_rustle=2.
const RELICS=["Catchment","Oilskins","Votives","NightCart","Espalier","Porcelain"]
const MARKS=[Vector3(3.15,.018,-2.96),Vector3(5.8,5.59,-3.91),Vector3(3.49,.016,-2.98),Vector3(4.22,.013,-3.79),Vector3(2.85,.018,-2.89),Vector3(4.23,.02,-4.28)]
const SOLIDS=[Vector3(1.23,.84,.52),Vector3.ZERO,Vector3(1.59,.8,.48),Vector3(.99,.95,.55),Vector3(1.31,.48,.76),Vector3(1.24,.78,.79)]
const ANGLE=[-.28,0.,-.18,-.55,-.29,-.39]
var extras=[]
var film_pass
var surface
var salvage=preload("res://salvage.gd").new()
var chips=[]
var effect_time=0.
var flash_power=0.
var flare_hue=Vector3(1.,.54,.18)
var puddle=Vector4.ZERO
var scene_seed=RandomNumberGenerator.new()
var vfx=RandomNumberGenerator.new()
var groups={}
var pool_index=0
var shadows=[]
var rich=true
var wet=[]
var trackside=[]
var mist
var shake=Vector2.ZERO
var drift=Vector2.ZERO
var lure
var lure_spin=0.
var lure_from
var lure_to
const LAMPS=[Vector3(1.,.62,.29),Vector3(1.,.34,.076),Vector3(.58,.61,1.),Vector3(.36,.82,1.),Vector3(.67,.99,.39),Vector3(1.,.21,.069),Vector3(.98,.66,.25)]
const HEIGHTS=[5.,6.,6.6,4.48,7.5,7.12,5.]
const NOTES=["WATER RATION   /   2 L","CLOCK OUT BEFORE DUSK","CHECK BOTH SIDES OF CARD","WARD 9    +    ISOLATION","GROW BEDS    03–19","COOLANT RETURN","WEST BANK"]
const HINTS=["we drank the rain","last shift never came up","row nine, third from the door","leave a bed for Vale","the peaches survived","restore the west feed","home"]

func asset(id,point,s=1.,angle=0.):
	if not groups.has(id):groups[id]=[]
	groups[id].append(Transform3D(Basis(Vector3.UP,angle).scaled(Vector3.ONE*s),point))

func pack(g,parent,indoor=false):
	for id in groups:
		var node=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=g.parts[id]
		mm.instance_count=groups[id].size()
		for i in groups[id].size():mm.set_instance_transform(i,groups[id][i])
		node.multimesh=mm
		node.material_override=surface
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.visibility_range_end=58. if id in ["Ivy","Birch","Duct"] else 25.
		parent.add_child(node)
		if id in ["Fern","Ivy","Litter","Birch"]:extras.append(node)
		if indoor:trackside.append(node)
	groups.clear()

func add_shaft(parent,pt,tint,size,tilt,fog=false):
	var beam=MeshInstance3D.new()
	var q=QuadMesh.new()
	q.size=size
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://shaft.gdshader")
	mat.set_shader_parameter("tint",tint)
	mat.set_shader_parameter("fog",fog)
	mat.set_shader_parameter("grain",preload("res://decay.webp"))
	mat.set_shader_parameter("seed",scene_seed.randf()*9.)
	q.material=mat
	beam.mesh=q
	beam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(beam)
	beam.position=pt
	beam.rotation.z=tilt
	beam.visibility_range_end=36.
	extras.append(beam)
	return beam

func signage(root,i,x,z):
	var label=Label3D.new()
	root.add_child(label)
	label.position=Vector3(x,2.63,z)
	label.rotation.y=-PI*.5
	label.font=preload("res://media/barlow-condensed.ttf")
	label.text=NOTES[i]
	label.font_size=72
	label.pixel_size=.0031
	label.modulate=Color("e3c68a")
	label.outline_size=6
	label.visibility_range_end=23.
	var sub=label.duplicate()
	root.add_child(sub)
	sub.text=HINTS[i]
	sub.font=preload("res://media/ibm-plex-mono.ttf")
	sub.font_size=43
	sub.position.y=1.2
	sub.rotation.x=-.09
	sub.modulate=Color("daceb2")

func dress(g,i):
	var root=g.stations[i].node
	var w=g.WIDTH[i]
	var mid=(w+1.2)*.5
	var depth=g.DEPTH[i]
	var h=HEIGHTS[i]
	var random=scene_seed
	for z in range(4,-depth+1,-4):
		var t=random.randf_range(-.77,.77)
		asset("Duct",Vector3(mid-2.27,h-.29,z-2))
		if i!=4:
			asset("Ivy",Vector3(2.44+t,h-.14,z),random.randf_range(.4,1.12),t)
		asset("Ivy",Vector3(w-1.14,h-.12,z-.5),random.randf_range(.88,1.58),PI*.5)
		if z%8==0:
			asset("Ivy",Vector3(mid+2.31,h-.08,z-.15),random.randf_range(.5,1.04))
			add_shaft(root,Vector3(3.6,2.79,z-.64),Vector3(.78,.91,1.)*.26,Vector2(3.,7.),.52)
			add_shaft(root,Vector3(mid,2.09,z+.09),LAMPS[i]*.21,Vector2(4.68,4.5),0.)
			if i==4:asset("Birch",Vector3(w-1.83,0,z),1.21,t)
		elif i not in [3,5]:
			asset("Fern",Vector3(3.03,.015,z+.32),random.randf_range(.68,1.14),t*3.)
			asset("Ivy",Vector3(3.25,h-.35,z+.38),.84,t)
		for k in 3:
			asset("Rush",Vector3(random.randf_range(1.28,1.69),.018,z-k*1.47),random.randf_range(.57,1.35),1.55+t*.4)
			asset("Rush",Vector3(w-1.28,.014,z-k*1.49),random.randf_range(.83,1.8),1.63)
			asset("Litter",Vector3(random.randf_range(2.5,w-1.65),.016,z-k*1.52),random.randf_range(.6,1.36),t)
		asset("Fern",Vector3(w-1.45,.012,z-1.6),1.22,t)
		if z%12==0:
			asset("Baggage",Vector3(w-1.6,.02,z-1.),1.,-1.63+t*.46)
			if i in [0,1,3]:signage(root,i,w-(.95 if i==3 else .82),z-1.9)
		if z%8==0:
			add_shaft(root,Vector3(mid,.74,z-2.6),Vector3(.62,.83,.86)*.13,Vector2(w,2.8),.05,true)
	for p in g.CARGO[i]:
		asset("Litter",g.place(p)+Vector3(-.83,.03,.82),1.17)
		asset("Rush",g.place(p)+Vector3(-1.17,.02,.13),1.12,1.57)
		asset("Fern",g.place(p)+Vector3(.51,.01,.94),.8)
	if i==1:
		for n in 4:
			var clothes=g.model("Oilskins",root,MARKS[i]+Vector3(0,0,-n*8))
			clothes.visibility_range_end=33.
			coats.append(clothes)
	elif i<6:
		asset(RELICS[i],MARKS[i],1.,ANGLE[i])
	if i in [1,6]:asset("Baggage",Vector3(4.27,.019,-3.59),.87,-.21)
	if i in [0,1,3,6]:asset("Litter",Vector3(4.27,.018,-2.11))
	if i==2:g.glow(root,MARKS[i]+Vector3.UP,Vector3(.59,.29,.09),1.69)
	pack(g,root)
	if i==6:return
	var wing=g.wings[i].root
	for y in g.Plan.MAPS[i].size():
		for x in 7:
			if g.Plan.MAPS[i][y][x]=="#":continue
			var center=g.bay(i,x,y)
			var dir=1 if random.randf()>.5 else -1
			asset("Litter",center+Vector3(random.randf_range(-1.,1.),.035,.45),1.2,dir*.67)
			if (x+y)%3==0:
				asset("Rush",center+Vector3(dir*1.63,.036,.2),.77,1.57)
				asset("Fern",center+Vector3(dir*1.87,.036,.01),.68,dir*1.33)
			if (x+y)%4==0:asset("Baggage",center+Vector3(dir*1.81,.036,-1.72),.76,dir*1.37)
			if (x+y)%2==0:
				asset("Ivy",center+Vector3(-dir*1.67,4.02,0),.72,dir)
				add_shaft(wing,center+Vector3(0,.65,-1.),LAMPS[i]*.113,Vector2(5.2,2.6),0.,true)
	pack(g,wing)

func weather(count,is_rain):
	var holder=MultiMeshInstance3D.new()
	var m=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.use_custom_data=true
	var q=QuadMesh.new()
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://fall.gdshader")
	mat.set_shader_parameter("rain",is_rain)
	q.material=mat
	m.mesh=q
	m.instance_count=count
	for i in count:
		m.set_instance_transform(i,Transform3D.IDENTITY)
		m.set_instance_custom_data(i,Color(scene_seed.randf(),scene_seed.randf(),scene_seed.randf(),scene_seed.randf()))
	m.custom_aabb=AABB(Vector3.ONE*-18.,Vector3.ONE*36.)
	holder.multimesh=m
	holder.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(holder)
	return holder

func install(g):
	scene_seed.seed=40791
	vfx.randomize()
	for mat in [g.material,g.dormant,g.splitting,g.hand_finish]:
		mat.set_shader_parameter("rust",preload("res://media/rusty_iron_diff.jpg"))
		mat.set_shader_parameter("oxide",preload("res://media/rusty_iron_nor_gl.jpg"))
	for mat in [g.material,g.dormant,g.splitting]:
		mat.set_shader_parameter("moss",preload("res://media/concrete_moss_diff.jpg"))
		mat.set_shader_parameter("stone",preload("res://media/concrete_layers_diff.jpg"))
		mat.set_shader_parameter("bump",preload("res://media/concrete_layers_nor_gl.jpg"))
		mat.set_shader_parameter("roots",preload("res://media/concrete_moss_nor_gl.jpg"))
	surface=g.material.duplicate()
	surface.set_shader_parameter("garden",true)
	wet=[g.material,g.dormant,g.splitting,surface]
	for index in 7:dress(g,index)
	relief.populate(g,self)
	var terminal=g.stations[g.TERMINUS].node
	for obj in terminal.get_children():
		if obj is MeshInstance3D and obj.mesh==g.parts.Gantry:
			obj.mesh=g.parts.SignalBridge
			for i in 4:
				drums.append(g.model("Drum"+str(i),obj,Vector3((i-1.5)*1.19,9.34,0.)))
			for i in 6:
				indicators.append(g.model("LiveLamp",obj,Vector3((i-2.5)*.716,10.56,.865)))
			for side in [-1,1]:
				g.glow(obj,Vector3(side*2.74,10.11,.77),Vector3(.93,.48,.14),3.13)
			set_signal(-1.)
			break
	for i in g.sectors.size():
		var node=Node3D.new()
		g.sectors[i].add_child(node)
		node.transform=g.rail(48*i)
		for j in 4:
			var z=-j*12.-2.
			var bend=-z*z/(2.*g.R)
			var x=-5.23+bend
			var base=Vector3(x,-5.,z)
			var yaw=scene_seed.randf_range(-1.7,1.7)
			var size=scene_seed.randf_range(1.2,1.61)
			asset("Pile",base,1.19,yaw)
			asset("Birch",base,size,yaw)
			for step in 4:
				var canopy=base+Vector3(.78+step*.25,4.7+step*.59,cos(step*3.13)).rotated(Vector3.UP,yaw)*size
				asset("Copse",canopy,1.25+step*.34,yaw+step*1.54)
			asset("Rush",Vector3(bend-.95,0,z),1.12,1.57)
			if j%2==1:
				asset("Ivy",Vector3(bend+1.76,4.2,z+2),.79)
				asset("Ivy",Vector3(bend-1.69,4.2,z+2),.57)
				asset("Garden",Vector3(bend-1.59,-.5,z+3),1.33)
		pack(g,node,true)
	for id in [0,3]:
		for part in ["Sutures","Filigree"]:
			var trim=g.model(part,g.held[id])
			trim.material_override=g.hand_finish
	g.model("Nerves",g.mother.body)
	for k in g.petal_nodes.size():
		var tuft=g.model("Stamen",g.petal_nodes[k])
		tuft.scale=Vector3.ONE*(1. if k%2 else .89)
		stamen.append(tuft)
	for s in [-1,1]:
		for z in range(-1,-21,-3):
			asset("Garden",Vector3(9.78*s,.03,z),2.66,-s*.92)
			asset("Litter",Vector3(8.32*s,.014,z),1.51)
			asset("Ivy",Vector3(9.86*s,6.94,z),1.77,PI*.5)
			add_shaft(g.arena,Vector3(8.2*s,3.2,z),Vector3(.97,.28,.06)*.23,Vector2(5.5,9.2),-.46*s)
	pack(g,g.arena)
	rain=weather(1250,true)
	spindrift=weather(355,false)
	for f in g.foes+g.folds:
		var floor_mark=MeshInstance3D.new()
		var tile=PlaneMesh.new()
		tile.size=Vector2(1.55,1.16)
		var m=ShaderMaterial.new()
		m.shader=preload("res://shade.gdshader")
		tile.material=m
		floor_mark.mesh=tile
		floor_mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(floor_mark)
		shadows.append([f,floor_mark])
	add_child(salvage)
	salvage.setup(g)
	add_child(strikes)
	strikes.setup(g)
	for k in 90:
		var chip=MeshInstance3D.new()
		var mesh=BoxMesh.new()
		mesh.size=Vector3(.013,.046,.016)
		var m=StandardMaterial3D.new()
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color=[Color("ff9653"),Color("ad4726"),Color("ffa756"),Color("63d9b0"),Color("613c27")][k%5]
		mesh.material=m
		chip.mesh=mesh
		add_child(chip)
		chip.hide()
		chips.append({"node":chip,"life":0.})
	lure=g.model("Brass",self)
	lure.scale=Vector3.ONE*3.77
	lure.hide()
	film_pass=MeshInstance3D.new()
	var screen=QuadMesh.new()
	screen.size=Vector2(2,2)
	screen.flip_faces=true
	mist=ShaderMaterial.new()
	mist.shader=preload("res://contact.gdshader")
	mist.render_priority=-120
	screen.material=mist
	film_pass.mesh=screen
	film_pass.extra_cull_margin=64.
	g.camera.add_child(film_pass)
	film_pass.position.z=-1.

func quality(v):
	if not film_pass:return
	rich=v>0
	film_pass.visible=rich
	mist.set_shader_parameter("high",v==2)
	rain.multimesh.visible_instance_count=[480,910,1250][v]
	spindrift.multimesh.visible_instance_count=[130,245,355][v]
	for mat in wet:mat.set_shader_parameter("detail",rich)
	for item in extras:item.visibility_range_end=17. if not rich else 40.

func set_signal(at):
	# Absolute time keeps the latches aligned with the recorded motor, including on skip.
	for i in indicators.size():indicators[i].visible=at>=.31+.17*i
	for i in drums.size():
		var t=at-1.04-.31*i
		var coast=clampf(t-.39,0.,.39)
		var rebound=.081*exp(-13.*coast)*sin(41.*coast)*(1.-smoothstep(.21,.39,coast))
		drums[i].rotation.x=PI*smoothstep(0.,.39,t)+rebound

func reset():
	set_signal(-1.)
	salvage.clear()
	strikes.reset()
	for bit in chips:
		bit.life=0.
		bit.node.hide()
	flash_power=0.
	drift=Vector2.ZERO
	shake=Vector2.ZERO
	lure.hide()
	lure_spin=0.

func launch(bit,p,v,seconds):
	bit.node.position=p
	bit.vel=v
	bit.life=seconds
	bit.spin=Vector3(vfx.randf_range(-19.,19.),vfx.randf_range(-7.,7.),vfx.randf_range(8.,19.))
	bit.node.show()

func shot(g,choir):
	var b=g.camera.global_basis
	pool_index+=1
	salvage.eject(g.hand.to_global(Vector3(.36,.8,-.68)),b*Vector3(vfx.randf_range(1.1,2.63),vfx.randf_range(1.17,1.86),-.38)+g.stations[g.stage].node.basis*g.motion*.45)
	flash_power=1.
	flare_hue=strikes.CHOIR if choir else strikes.EMBER
	shake+=Vector2(vfx.randf_range(-.24,.24),.43)*(.37 if choir else 1.)
	strikes.shot(choir)

func scatter(at,dir,critical,lethal):
	var count=27 if lethal else 17 if critical else 9
	for i in count:
		var bit=chips[(i+int(effect_time*117.))%chips.size()]
		var speed=vfx.randf_range(1.54,4.2)
		var v=Vector3(vfx.randf_range(-1,1),vfx.randf_range(-.32,1.39),vfx.randf_range(-1,1))
		launch(bit,at,(dir*.43+v)*speed,vfx.randf_range(.22,.96))

func toss(g):
	var result=g.pos
	for f in g.combatants():
		if f.alive and f.lure>0.:
			result=f.to
			break
	lure_spin=1.4
	lure_from=g.camera.to_global(Vector3(-.29,-.17,-.43))
	lure_to=g.stations[g.stage].node.to_global(result+Vector3.UP*.08)
	lure.show()

func ballistics(dt,g):
	if lure_spin>0.:
		lure_spin-=dt
		var t=clampf((1.4-lure_spin)*1.15,0.,1.)
		lure.position=lure_from.lerp(lure_to,t)+Vector3.UP*(5.7*t*(1.-t)+maxf(0.,.53-lure_spin)*.27*abs(sin(lure_spin*19.)))
		lure.rotation+=Vector3(5.,1.,7.)*dt*lure_spin
		if lure_spin<=0.:lure.hide()
	salvage.step(dt)
	for bit in chips:
		if bit.life<=0.:continue
		bit.life-=dt
		var piece=bit.node
		if bit.life<=0.:
			piece.hide()
			continue
		piece.scale=Vector3.ONE*minf(1.,bit.life*6.)
		if bit.vel==Vector3.ZERO:continue
		piece.rotation+=bit.spin*dt
		piece.position+=bit.vel*dt+Vector3.DOWN*4.905*dt*dt
		bit.vel.y-=9.81*dt
		if piece.position.y<.053:
			piece.position.y=.054
			if bit.vel.y< -1.6:
				bit.vel*=Vector3(.61,-.36,.61)
				bit.spin*=.66
			else:
				bit.vel=Vector3.ZERO
				piece.rotation.z=PI*.5

func tick(g,dt):
	effect_time+=dt
	puddle.z+=dt
	g.hand_finish.set_shader_parameter("heat",strikes.heat)
	relief.tick(g,dt)
	if g.stage==1 and not g.inside():
		for j in coats.size():
			var coat=coats[j]
			coat.rotation.z=.065*sin(effect_time*2.12+j*.43)+.024*cos(effect_time*3.73+j)
			coat.rotation.x=.037*sin(effect_time*1.53+j*.87)
		next_rustle-=dt
		if next_rustle<=0. and g.walking:
			var nearest=coats[clampi(roundi((-g.pos.z-4.)/8.),0,3)]
			g.mix.sound("canvas",.15,vfx.randf_range(.81,1.21),nearest.to_global(Vector3.DOWN*2.))
			next_rustle=vfx.randf_range(5.,9.)
	if g.boss_active:
		for i in stamen.size():
			stamen[i].rotation.z=sin(g.fight_time*3.9+i)*.152
			stamen[i].rotation.x=cos(g.fight_time*2.76+i)*.17
	ballistics(dt,g)
	strikes.tick(dt)
	var indoors=g.inside()
	for group in trackside:group.visible=not indoors
	rain.visible=not indoors
	rain.global_position=g.camera.global_position
	spindrift.global_position=g.camera.global_position
	for pair in shadows:
		var f=pair[0]
		var node=pair[1]
		node.visible=f.body.is_visible_in_tree() and f.alive
		if node.visible:
			node.position=g.stations[g.stage].node.to_global(f.at+Vector3.UP*.044)
			node.scale=Vector3.ONE*f.size
	var local=g.stations[g.stage].node.global_transform.affine_inverse()
	for mat in wet:
		mat.set_shader_parameter("platform",local)
		mat.set_shader_parameter("sun",g.mix.gust if g.prefs.motion else 0.)
		mat.set_shader_parameter("light_tint",LAMPS[g.stage])
		mat.set_shader_parameter("width",g.WIDTH[g.stage])
		mat.set_shader_parameter("depth",g.DEPTH[g.stage])
		mat.set_shader_parameter("flare",flash_power)
		mat.set_shader_parameter("flare_hue",flare_hue)
		mat.set_shader_parameter("storm_time",effect_time)
		mat.set_shader_parameter("splash",puddle)
		mat.set_shader_parameter("dark",g.night)
		mat.set_shader_parameter("beam",g.shine)
		if mat==surface:
			mat.set_shader_parameter("relay",g.stations[g.stage].switch.global_position+Vector3.UP*1.9)
			mat.set_shader_parameter("online",float(g.online))
			mat.set_shader_parameter("grade",g.TINT[g.stage])
	flash_power*=exp(-dt*33.)
	if g.prefs.motion:
		# Damped spring around the viewmodel pivot. Do not bias the aim ray.
		for i in ceili(dt*160.):
			var step=dt/ceili(dt*160.)
			shake+=(-430.*drift-28.*shake)*step
			drift+=shake*step
		g.hand.rotation.z+=drift.x*2.2
		g.hand.rotation.y+=drift.x
		g.hand.position.y+=drift.y*.26
		if not g.walking:
			g.camera.rotate_object_local(Vector3.RIGHT,sin(jolt*19.)*jolt*.026)
	jolt=maxf(0.,jolt-dt)
	strikes.hands(g,dt)
