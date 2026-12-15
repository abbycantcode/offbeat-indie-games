extends Node3D
# Seven terminals on a ring, including West Bank.
const TERMINUS=6
const LENGTH=1344.0
const NAMES=["Cistern","The Mill","Ossuary","Lazaret","Glasshouse","Furnace","West Bank"]
const WIDTH=[13,15,16,18,19,20,13]
const DEPTH=[27,31,35,35,39,43,23]
const TINT=[Vector3(.96,1.,1.),Vector3(1.12,.92,.78),Vector3(.92,.94,1.13),Vector3(.74,1.05,1.16),Vector3(.83,1.15,.86),Vector3(1.24,.83,.69),Vector3(1,1,1)]
const CACHE=[Vector2(6,6),Vector2(10,9),Vector2(6,11),Vector2(13,8),Vector2(10,15),Vector2(14,13),Vector2(6,6)]
const RELAY=[Vector2(6,21),Vector2(6,26),Vector2(12,28),Vector2(6,29),Vector2(14,34),Vector2(7,37),Vector2(6,18)]
const EXTRA={3:Vector2(14,23),5:Vector2(15,30)}
const CARGO=[
 [Vector2(9,3),Vector2(9,15),Vector2(9,21)],
 [Vector2(6,12),Vector2(11,18),Vector2(10,25),Vector2(11,3)],
 [Vector2(10,5),Vector2(12,13),Vector2(6,19),Vector2(8,26),Vector2(6,33)],
 [Vector2(6,7),Vector2(9,12),Vector2(12,17),Vector2(6,20),Vector2(10,26),Vector2(15,30)],
 [Vector2(11,6),Vector2(14,13),Vector2(7,17),Vector2(15,21),Vector2(7,25),Vector2(10,32),Vector2(6,36)],
 [Vector2(6,11),Vector2(13,5),Vector2(10,16),Vector2(17,19),Vector2(8,24),Vector2(12,27),Vector2(16,36),Vector2(10,40)],
 []]
var fans=[]
var exhaust=[]
func place(p):
	return Vector3(p.x,0,-p.y)
const R=LENGTH/TAU
var parts={}
var hand=Node3D.new()
var held=[]
var sleeve
var case_model
var case_light
var hand_finish=ShaderMaterial.new()
var burst
var burst_left=0.
var flash
var spent=[]
var cloud_at=Vector3.ZERO
var material=ShaderMaterial.new()
var dormant=ShaderMaterial.new()
var splitting=ShaderMaterial.new()
var camera=Camera3D.new()
var train=Node3D.new()
var cab
var cab_light
var giant
var legs=[]
var stations=[]
var growth=[]
var foes=[]
var rng=RandomNumberGenerator.new()
var beds=[]
var roosts=[]
var last_span=-10
var batches={}
var outdoor_rail=[]
var rail_shown=true

func show_track(on):
	if rail_shown==on:return
	rail_shown=on
	for node in outdoor_rail:node.visible=on

var sectors=[]
var switches=[]
var elapsed=0.0

func rail(d:float):
	var a=d/R
	return Transform3D(Basis(Vector3.UP,a),Vector3(R*(cos(a)-1),0,-R*sin(a)))

func local_at(d,x,y,z=0.):
	return rail(d)*Vector3(x,y,z)

func model(id,parent,at=Vector3.ZERO,s=1.):
	var m=MeshInstance3D.new()
	m.mesh=parts[id]
	m.material_override=material
	m.position=at
	m.scale=Vector3.ONE*s
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(m)
	return m

func batch(id,t):
	if not batches.has(id):
		batches[id]=[]
	batches[id].append(t)

func flush(parent):
	for id in batches:
		var group=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=parts[id]
		mm.instance_count=batches[id].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i,batches[id][i])
		group.multimesh=mm
		group.material_override=material
		group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(group)
		if parent in sectors and id in ["Guideway","Gantry","Bloom"]:
			outdoor_rail.append(group)
		if id=="Bed":beds.append(group)
	batches.clear()

func construct():
	rng.seed=834
	var kit=preload("res://models/line.glb").instantiate()
	for part in kit.get_children():
		parts[part.name]=part.mesh
	kit.free()
	kit=preload("res://models/props.glb").instantiate()
	for part in kit.get_children():
		parts[part.name]=part.mesh
	kit.free()
	kit=preload("res://models/depths.glb").instantiate()
	for part in kit.get_children():
		parts[part.name]=part.mesh
	kit.free()
	kit=preload("res://models/interiors.glb").instantiate()
	for part in kit.get_children():
		parts[part.name]=part.mesh
	kit.free()
	kit=preload("res://models/fungal.glb").instantiate()
	for part in kit.get_children():
		parts[part.name]=part.mesh
	kit.free()
	kit=preload("res://models/revenant.glb").instantiate()
	for part in kit.get_children():
		parts[part.name]=part.mesh
	kit.free()
	for surface in [material,dormant,splitting]:
		surface.shader=preload("res://wet.gdshader")
		surface.set_shader_parameter("patina",preload("res://decay.webp"))
	dormant.set_shader_parameter("flesh",1.)
	splitting.set_shader_parameter("flesh",2.)
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	var sm=ShaderMaterial.new()
	sm.shader=preload("res://cloud.gdshader")
	sm.set_shader_parameter("clouds",preload("res://decay.webp"))
	env.sky.sky_material=sm
	env.sky.process_mode=Sky.PROCESS_MODE_QUALITY
	env.sky.radiance_size=Sky.RADIANCE_SIZE_32
	get_viewport().world_3d.environment=env
	add_child(camera)
	camera.near=.022
	camera.far=123.
	camera.current=true
	add_child(train)
	cab=model("Cab",train)
	model("Hood",train)
	cab_light=glow(train,Vector3(-.33,2.62,.2),Vector3(.66,.37,.145),1.8)
	for i in 28:
		var sector=Node3D.new()
		add_child(sector)
		sectors.append(sector)
		for j in 4:
			var k=i*4+j
			var d=k*12.
			batch("Guideway",rail(d+6))
			if k%2==1:
				batch("Gantry",rail(d))
				outdoor_rail.append(glow(sector,local_at(d,1.56,3.51,.24),Vector3(.95,.068,.014),3.7))
			for s in [-1,1]:
				var f=rail(d)
				if k%2==0:
					for row in 2:
						var gap=20.+row*26.+rng.randf_range(-3,4)
						if s==1 and (k%16<9 or k%16==14):gap+=32. if k%16>=2 and k%16<=8 else 15.
						var x=s*gap
						var tr=f.translated_local(Vector3(x,rng.randf_range(-10,8),0))
						tr=tr.rotated_local(Vector3.FORWARD,rng.randf_range(-.115,.115))
						tr=tr.scaled_local(Vector3(1.25,rng.randf_range(1.05,2.34),1.36))
						batch("Tower"+str(rng.randi_range(0,2)),tr)
						if row==0:
							for b in 2:
								batch("Bloom",f.translated_local(Vector3(x-s*8,rng.randf_range(-7,10),rng.randf_range(-6,6))).scaled_local(Vector3.ONE*2.25))
				batch("Bed",f.translated_local(Vector3(s*7,-18.,0)).scaled_local(Vector3.ONE*1.42))
				if s==-1 and k%4==3:
					batch("Bloom",f.translated_local(Vector3(-1.72,-1.13,0)).scaled_local(Vector3.ONE*1.48))
		flush(sector)
	for i in TERMINUS+1:
		make_station(i)
		# An outlying, shorter tower gives the Cantor a perch on each arc.
		var roost=rail(i*192.-131.).translated_local(Vector3(11.8,-17.98,0))
		roosts.append(roost.origin+Vector3.UP*30.)
		var block=model("Tower2",sectors[wrapi(i*4-3,0,28)])
		block.transform=roost
	giant=model("Cantor",self)
	for j in 8:
		var leg=model("Stilt",giant)
		legs.append(leg)
	for i in 16:
		foes.append(new_actor(i))
	setup_props()
	for i in 9:growth.append(model("Bloom",self))

func new_actor(i):
	var body=model("Stalker",self)
	var head=model("Corolla",body,Vector3(0,.749,.192))
	var joints=[]
	for s in [-1,1]:
		var arm=model("Upper",body,Vector3(.26*s,.52,.046))
		var fore=model("Reach",arm,Vector3(0,-.408,0))
		var leg=model("Thigh",body,Vector3(.121*s,0,0))
		var shin=model("Shin",leg,Vector3(0,-.457,0))
		joints.append_array([arm,fore,leg,shin])
	return {"body":body,"head":head,"joints":joints,"at":Vector3.ZERO,"to":Vector3.ZERO,"lure":0.,"alert":0.,"step":0.,"index":i,"big":false}

func make_station(i):
	var root=Node3D.new()
	add_child(root)
	root.transform=rail(i*192.)
	var cx=(WIDTH[i]+1.2)/2.
	var wide=WIDTH[i]-1.
	if i==TERMINUS:
		model("Platform",root)
		model("Gantry",root,Vector3(0,0,-9))
	else:
		model("Deck"+str(i),root)
		if i<3:
			var backdrop=model(["Cistern","Mill","Nest"][i],root)
			backdrop.position.x=WIDTH[i]-13.
	var lamp=[Vector3(.5,.29,.105),Vector3(.57,.18,.04),Vector3(.31,.29,.51),Vector3(.18,.46,.59),Vector3(.25,.55,.19),Vector3(.81,.12,.022),Vector3(.5,.29,.105)][i]
	for z in range(0,-DEPTH[i],-8):
		glow(root,Vector3(cx,3.99,z),lamp,6.7)
	var cache=model("Chest",root,place(CACHE[i]))
	var breaker=model("Breaker",root,place(RELAY[i]))
	var secondary=null
	if i in EXTRA:
		secondary=model("Breaker",root,place(EXTRA[i]))
		glow(secondary,Vector3(0,2.27,.18),Vector3(.94,.32,.06),4.6)
	switches.append([glow(root,breaker.position+Vector3(0,2.27,.18),Vector3(1.,.1,.028),5.),glow(root,breaker.position+Vector3(0,2.27,.18),Vector3(.04,.8,.6),4.)])
	var obstacles=[]
	for point in CARGO[i]:
		var p=place(point)
		model(["Freight","Freight","Freight","Stretcher","Culture","Boiler"][i],root,p)
		obstacles.append(p)
		if i==5:glow(root,p+Vector3.UP*1.15,Vector3(.8,.14,.03),3.3)
	for z in range(4,-DEPTH[i],-8):
		if i not in [3,5]:
			obstacles.append(Vector3(3.3,0,z))
			batch("Bloom",Transform3D(Basis.IDENTITY,Vector3(3.12,0,z)))
			glow(root,Vector3(3.23,1.36,z),Vector3(.06,.44,.337),4.5)
		batch("Bloom",Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*1.81),Vector3(wide,0,z+1)))
		glow(root,Vector3(wide,1.92,z+1),lamp if i in [1,5] else Vector3(.06,.44,.337),5.)
	flush(root)
	if i==4:
		for point in [Vector2(6,7),Vector2(12,23),Vector2(6,30)]:
			var p=place(point)
			model("Bloom",root,p,.53)
			exhaust.append(glow(root,p+Vector3.UP*.53,Vector3(.29,.83,.214),5.6))
	var board=MeshInstance3D.new()
	var plate=BoxMesh.new()
	plate.size=Vector3(5.1,.845,.12)
	var paint=StandardMaterial3D.new()
	paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color=Color("131b1a")
	plate.material=paint
	board.mesh=plate
	board.position=Vector3(cx,3.605,-8.08)
	root.add_child(board)
	var label=Label3D.new()
	label.text="0"+str(i+1)+"   /   "+NAMES[i].to_upper()
	label.pixel_size=.0077
	label.font_size=53
	label.outline_size=13
	label.position=Vector3(cx,3.605,-8)
	label.modulate=Color("e6cf9f")
	root.add_child(label)
	stations.append({"node":root,"cache":cache,"switch":breaker,"secondary":secondary,"walls":obstacles})

func animate_city(d,flood,noise,online,station,dt):
	elapsed+=dt
	var span=roundi(d/48.)
	if last_span!=span:
		last_span=span
		for i in sectors.size():
			var rel=wrapi(i-span,-14,14)
			sectors[i].visible=rel>=-2 and rel<=2
		for i in stations.size():
			stations[i].node.visible=abs(wrapi(i*4-span,-14,14))<=2
	var a=elapsed
	var shadow=Vector4(500.,500.,500.,500.)
	if foes[0].body.visible:
		var one=foes[0].body.global_position
		shadow.x=one.x
		shadow.y=one.z
	if foes[1].body.visible:
		var two=foes[1].body.global_position
		shadow.z=two.x
		shadow.w=two.z
	for surface in [material,dormant,splitting]:
		surface.set_shader_parameter("feet",shadow)
		surface.set_shader_parameter("blink",sin(a*13.)*.041+sin(a*17.)*.018)
		surface.set_shader_parameter("relay",stations[station].switch.global_position+Vector3.UP*1.9)
		surface.set_shader_parameter("online",float(online))
		surface.set_shader_parameter("flood",flood)
		surface.set_shader_parameter("ash",noise)
		surface.set_shader_parameter("grade",TINT[station])
	for fan in fans:fan.rotation.z+=dt*.88
	for i in TERMINUS+1:
		switches[i][0].visible=not (station==i and online)
		switches[i][1].visible=station==i and online
	for bed in beds:
		bed.position.y=flood*16.4
	var advance=smoothstep(.0,.54,noise)
	var aim=local_at(d+lerpf(44.,12.,noise),lerpf(11.,.8,noise),lerpf(11.8,4.3,noise))
	var perch=roosts[station]
	var locus=perch.lerp(aim,advance)
	giant.transform=Transform3D(rail(d).basis,locus+Vector3.UP*(.55*sin(a*1.76)))
	giant.rotate_y(a*.088)
	giant.scale=Vector3.ONE*(1.18+noise*.39)
	for j in 8:
		legs[j].rotation=Vector3(0,j*PI*.25,.23*sin(a*2.3+j*1.31))
	for i in growth.size():
		var h=minf(0.,-5.4+flood*6.-.14*i)
		growth[i].visible=h>-3
		if h>-3:
			growth[i].transform=rail(d+4+i*1.5).translated_local(Vector3(.8 if i%2==0 else -.8,h,0)).scaled_local(Vector3.ONE*1.32)

var halos={}
func glow(parent,at,tint,radius):
	var key=str(tint,radius)
	if not halos.has(key):
		var q=QuadMesh.new()
		var m=ShaderMaterial.new()
		m.shader=preload("res://glow.gdshader")
		m.set_shader_parameter("tint",tint)
		m.set_shader_parameter("radius",radius)
		q.material=m
		halos[key]=q
	var node=MeshInstance3D.new()
	node.mesh=halos[key]
	parent.add_child(node)
	node.extra_cull_margin=radius
	node.position=at
	node.visibility_range_end=70.
	return node

func setup_props():
	camera.add_child(hand)
	hand_finish.shader=preload("res://glove.gdshader")
	hand_finish.set_shader_parameter("patina",preload("res://decay.webp"))
	for id in ["Ember","Shard","Ampoule","Choir"]:
		var obj=model(id,hand)
		obj.material_override=hand_finish
		held.append(obj)
	sleeve=model("Cuff",camera)
	sleeve.material_override=hand_finish
	sleeve.hide()
	hand.hide()
	flash=glow(hand,Vector3(0,.82,-2.02),Vector3(1.,.72,.33),.41)
	flash.hide()
	case_model=model("AidCase",self)
	case_light=glow(case_model,Vector3(0,.76,.03),Vector3(.05,.69,.53),2.1)
	case_model.hide()
	burst=glow(self,Vector3.ZERO,Vector3(.12,.93,.67),1.45)
	burst.hide()
	var chip=BoxMesh.new()
	chip.size=Vector3(.029,.064,.034)
	var lum=StandardMaterial3D.new()
	lum.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	lum.albedo_color=Color("96ffdd")
	chip.material=lum
	for i in 14:
		var bit=MeshInstance3D.new()
		bit.mesh=chip
		add_child(bit)
		bit.hide()
		spent.append(bit)

func burst_at(p):
	cloud_at=p
	burst.global_position=p
	burst_left=.46
	for b in spent:b.show()

func update_burst(dt):
	if burst_left<=0.:return
	burst_left=maxf(0.,burst_left-dt)
	var t=.46-burst_left
	burst.visible=burst_left>.35
	for i in spent.size():
		var bit=spent[i]
		var angle=i*2.4
		var v=Vector3(cos(angle)*2.,(i%7)*.54-1.,sin(angle)*2.1)
		bit.position=cloud_at+v*t+Vector3.DOWN*5.*t*t
		bit.rotation=Vector3(angle,t*7.,angle+t*12.)
		bit.scale=Vector3.ONE*maxf(.01,burst_left*2.2)
		bit.visible=burst_left>0.
