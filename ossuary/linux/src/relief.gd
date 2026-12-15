extends RefCounted
var flocks=[]
var signature=[]
var boards=[]
const CALLS=["LAST SERVICE","NO THROUGH CAR","EVACUATION","WARD NINE","GROWERS ONLY","NIGHT SHIFT","RELIEF   04"]
const FAMILIES=["SURI   /   LEN   /   ARNO","KIM   /   VALENTIN","AMAL   /   ANN","OSMAN   /   DELLA","KIRAN   /   RON","GABI   /   MARI","NIGHT ROSTER"]

func letters(root,at,words,scale):
	var label=Label3D.new()
	label.position=at
	label.font=preload("res://media/barlow-condensed.ttf")
	label.font_size=72
	label.pixel_size=scale
	label.text=words
	label.outline_size=5
	label.modulate=Color("fccb75")
	label.visibility_range_end=36.
	root.add_child(label)
	return label

func populate(g,art):
	var rand=RandomNumberGenerator.new()
	rand.seed=6131
	for i in 7:
		var depot=g.stations[i].node
		if i!=6:
			var n=12. if i==0 else 4.
			var board=g.model("RollCall",depot,Vector3(3.29,1.67,-n+ .59),.7)
			# Mount clear of the aisle on the side of a column.
			if i in [3,5]:
				board.position=Vector3(g.WIDTH[i]-1.16,1.68,-8.)
				board.rotation.y=-PI*.5
			board.visibility_range_end=28.
			boards.append(board)
			letters(board,Vector3(0,.694,.127),FAMILIES[i],.00232)
			g.glow(board,Vector3(0,.7,.51),Vector3(.65,.392,.145),1.87)
			for z in range(-7,-g.DEPTH[i],-12):
				art.asset("ServiceRack",Vector3((g.WIDTH[i]+1.)*.5,art.HEIGHTS[i]-.63,z))
			art.pack(g,depot)
		var d=i*192.+[82.,108.,96.,81.,122.,89.,85.][i]
		var sector=g.sectors[roundi(d/48.)%28]
		var island=Node3D.new()
		sector.add_child(island)
		art.trackside.append(island)
		island.transform=g.rail(d).translated_local(Vector3(5.82,-.16,0.))
		var truss=g.model("Trestle",island)
		truss.rotation.x=.038
		var tanker=i in [0,3,4]
		var car=g.model("Reservoir" if tanker else "ReliefCar",island,Vector3(-.28,.23,0.))
		car.rotation=Vector3(.057 if i%2 else -.052,.047,[-.09,.31,-.28,.14,.29,-.15,.175][i])
		if tanker:
			var title=letters(car,Vector3(-1.434,1.43,.68),["WATER BOARD","RINSE","CROP WATER"][[0,3,4].find(i)],.0061)
			title.rotation.y=-PI*.5
			if i==4:
				for k in 4:art.asset("Garden",Vector3(-.48,2.43,k*2.45-3.),1.97,k*2.13)
		else:
			letters(car,Vector3(0,2.571,7.07),CALLS[i],.00345)
			g.glow(car,Vector3(.99,.91,7.21),Vector3(.72,.31,.097),2.54)
			art.asset("Ivy",Vector3(1.28,2.77,7.09),.43)
		if i==2:
			for k in 5:art.asset("Garden",Vector3(-.97,2.86,k*2.2-4.),2.47,k*.9)
		for j in 5:
			art.asset("Ivy",Vector3(-1.09 if tanker else -1.44,2.48 if tanker else 2.74,rand.randf_range(-6.7,6.35)),rand.randf_range(.39,1.11),PI*.5)
		art.pack(g,car)
		if i%2==0:
			var tank=g.model("CisternTower",sector)
			tank.transform=g.rail(d+15.).translated_local(Vector3(7.58,-2.,0.))
			art.trackside.append(tank)
		if i in [0,1,4,5]:
			var crane=g.model("Hoist",sector)
			crane.transform=g.rail(d+13.).translated_local(Vector3(9.61 if i%2 else 12.42,-.78,0.))
			crane.rotate_object_local(Vector3.UP,.37 if i%2 else -.19)
			art.trackside.append(crane)
		# A whole flock uses one draw. The wingbeat and scatter run in the vertex shader.
		var flock=MultiMeshInstance3D.new()
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://rook.gdshader")
		flock.material_override=mat
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=g.parts.Rook
		mm.instance_count=19
		for j in 19:
			var size=rand.randf_range(.78,1.25)
			var t=Transform3D(Basis(Vector3.UP,rand.randf_range(.54,1.4)).scaled(Vector3.ONE*size),Vector3(-.51 if tanker else -1.11,3.68 if tanker else 3.18,6.46-j*.712))
			mm.set_instance_transform(j,t)
		flock.multimesh=mm
		flock.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flock.extra_cull_margin=35.
		car.add_child(flock)
		flocks.append({"at":d,"node":flock,"material":mat,"time":-1.})
		signature.append(car)

func tick(g,dt):
	for f in flocks:
		var ahead=wrapf(f.at-g.distance,-672.,672.)
		if ahead>55. or ahead< -12.:
			f.time=-1.
			f.node.hide()
			continue
		if f.time<0. and ahead<31.:
			f.time=0.
			if g.prefs.motion:g.mix.sound("canvas",.42,1.84,f.node.global_position)
		if f.time>=0.:f.time+=dt
		f.node.visible=f.time<6. and g.prefs.motion
		if f.node.visible:f.material.set_shader_parameter("departure",f.time)
