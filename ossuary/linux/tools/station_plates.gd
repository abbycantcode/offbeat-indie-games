extends SceneTree
# Flatten render transforms, including instanced vegetation, into interchange
# scenes with a shared mesh per module and no engine-specific dependencies.
var g
var library={}
var materials={}
var scene
var origin
var serial=0
var target=OS.get_environment("PLATES")

func _initialize():call_deferred("run")

func put(mesh,world):
	if not library.has(mesh):return
	serial+=1
	var node=MeshInstance3D.new()
	node.name=library[mesh]+"_%04d"%serial
	node.mesh=materials[mesh]
	node.transform=origin*world
	scene.add_child(node)
	node.owner=scene

func collect(node):
	if node is MeshInstance3D and node.is_visible_in_tree():
		put(node.mesh,node.global_transform)
	elif node is MultiMeshInstance3D and node.is_visible_in_tree():
		var mm=node.multimesh
		if mm:
			for k in mm.instance_count:
				var world=node.global_transform*mm.get_instance_transform(k)
				if (origin*world.origin).length()<90.:put(mm.mesh,world)
	for child in node.get_children():collect(child)

func lamp(pt,color,power,radius):
	var light=OmniLight3D.new()
	light.name="Lantern"+str(scene.get_child_count())
	light.position=pt
	light.light_color=Color(color.x,color.y,color.z)
	light.light_energy=power
	light.omni_range=radius
	scene.add_child(light)
	light.owner=scene

func plate(i):
	g.stage=i
	g.distance=i*192.
	g.reset_leg()
	g.phase="dock" if i<6 else "ride"
	g.animate_city(g.distance,.18,.07,false,i,.01)
	if i<6:
		g.walking=true
		g.populate()
		g.wings[i].root.show()
		g.wings[i].door.hide()
		for f in g.foes:
			if f.alive:g.animate_actor(f,0.,0.)
	if i==6:g.art.set_signal(4.)
	if i==5:
		g.arena.show()
		g.gate.hide()
		g.mother.body.show()
		g.mother.body.position=Vector3(0,3.56,-14.72)
		g.arrange_petals(.7,1.)
	scene=Node3D.new()
	scene.name="Station%02d_"%(i+1)+g.NAMES[i].replace(" ","")
	origin=g.stations[i].node.global_transform.affine_inverse()
	serial=0
	collect(g.stations[i].node)
	g.cab.show()
	collect(g.train)
	if i<6:
		for f in g.foes:
			if f.alive:collect(f.body)
	for sector in g.sectors:
		if sector.visible:collect(sector)
	for z in range(0,-g.DEPTH[i],-8):
		lamp(Vector3((g.WIDTH[i]+1.2)*.5,3.95,z),g.art.LAMPS[i],3.7,9.)
		lamp(Vector3(3.35,1.24,z-4),Vector3(.15,.98,.69),1.2,4.5)
	if i<6:
		for token in g.wings[i].points:
			lamp(g.wings[i].points[token]+Vector3.UP*3.16,g.art.LAMPS[i],2.3,6.)
	var document=GLTFDocument.new()
	var state=GLTFState.new()
	var status=document.append_from_scene(scene,state)
	if status==OK:status=document.write_to_filesystem(state,target+"/"+scene.name+".glb")
	print(scene.name,"   ",serial," instances   ",status)
	scene.free()
	return status==OK and serial>=50

func run():
	if target=="":quit(1);return
	g=load("res://desktop.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_process_input(false)
	var mat=StandardMaterial3D.new()
	mat.resource_name="Line_Painted"
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=.76
	for key in g.parts:
		var mesh=g.parts[key]
		library[mesh]=key
		var copy=mesh.duplicate()
		copy.resource_name=key
		for n in copy.get_surface_count():copy.surface_set_material(n,mat)
		materials[mesh]=copy
	var failed=false
	for i in 7:
		if not plate(i):failed=true
	g.mix.stop_all()
	await create_timer(.24).timeout
	quit(1 if failed else 0)
