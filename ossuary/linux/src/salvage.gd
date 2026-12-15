extends Node3D
# The player and enemies use campaign collision. Secondary debris runs in the
# physics server, against the actual station mesh and its loose furnishings.
var pieces=[]
var fallen=[]
var active_stage=-1
var stage_collision
var index=0
var paused=false
var random=RandomNumberGenerator.new()
var clang_limiter=0.
var game
const RAIL=4
const DEBRIS=8

func setup(g):
	game=g
	random.seed=259
	var shape=CylinderShape3D.new()
	shape.height=.039
	shape.radius=.011
	var metal=PhysicsMaterial.new()
	metal.friction=.59
	metal.bounce=.38
	for i in 36:
		var body=RigidBody3D.new()
		body.collision_layer=DEBRIS
		body.collision_mask=RAIL|DEBRIS
		body.mass=.08
		body.continuous_cd=true
		body.contact_monitor=true
		body.max_contacts_reported=1
		body.physics_material_override=metal
		body.freeze=true
		body.visible=false
		add_child(body)
		var collider=CollisionShape3D.new()
		body.add_child(collider)
		collider.shape=shape
		collider.disabled=true
		body.body_entered.connect(clink.bind(body))
		g.model("Brass",body,Vector3.ZERO,.74)
		pieces.append({"body":body,"shape":collider,"ttl":0.})

func clink(_obstacle,body):
	if clang_limiter<=0. and body.linear_velocity.length()>1.9 and body.visible:
		clang_limiter=.057
		game.mix.sound("click",.12,random.randf_range(1.5,1.82),body.global_position)

func stage(i):
	if i==active_stage or i>=game.TERMINUS:return
	clear()
	active_stage=i
	if stage_collision:stage_collision.queue_free()
	stage_collision=StaticBody3D.new()
	stage_collision.collision_layer=RAIL
	stage_collision.collision_mask=0
	add_child(stage_collision)
	var decks=[game.parts["Deck"+str(i)],game.parts["Wing"+str(i)],game.parts.Intake]
	var root=game.stations[i].node
	for model in root.find_children("*","MeshInstance3D",true,false):
		if not model.mesh in decks:continue
		var collider=CollisionShape3D.new()
		stage_collision.add_child(collider)
		collider.shape=model.mesh.create_trimesh_shape()
		collider.global_transform=model.global_transform
	if i!=1:
		var exhibit=CollisionShape3D.new()
		stage_collision.add_child(exhibit)
		exhibit.shape=BoxShape3D.new()
		exhibit.shape.size=game.art.SOLIDS[i]
		var at=game.art.MARKS[i]+Vector3.UP*exhibit.shape.size.y*.5
		exhibit.global_transform=root.global_transform*Transform3D(Basis(Vector3.UP,game.art.ANGLE[i]),at)
	var board=game.art.relief.boards[i]
	var sheet=CollisionShape3D.new()
	stage_collision.add_child(sheet)
	sheet.shape=BoxShape3D.new()
	sheet.shape.size=Vector3(2.42,1.6,.18)*board.scale
	sheet.global_transform=Transform3D(board.global_basis.orthonormalized(),board.to_global(Vector3(0,0,.03)))
	var block=BoxShape3D.new()
	block.size=Vector3(2.27,1.56,1.52)
	for location in game.CARGO[i]:
		var cargo=CollisionShape3D.new()
		stage_collision.add_child(cargo)
		cargo.shape=block
		cargo.global_transform=root.global_transform.translated_local(game.place(location)+Vector3.UP*.78)

func eject(origin,velocity):
	stage(game.stage)
	var bit=pieces[index%pieces.size()]
	index+=1
	var body=bit.body
	bit.ttl=7.
	body.global_transform=Transform3D(Basis(Vector3.BACK,1.21),origin)
	bit.shape.disabled=false
	body.freeze=false
	body.sleeping=false
	body.linear_velocity=velocity
	body.angular_velocity=Vector3(random.randf_range(-16.,17.),random.randf_range(-8.,7.),random.randf_range(11.,27.))
	body.show()

func park(bit):
	bit.ttl=0.
	bit.body.hide()
	bit.body.freeze=true
	bit.shape.disabled=true

func clear():
	for rag in fallen:rag.root.queue_free()
	fallen.clear()
	for bit in pieces:
		if bit.ttl>0.:park(bit)
	paused=false

func set_paused(flag):
	if flag==paused:return
	paused=flag
	suspend_rigs(flag)
	for bit in pieces:
		if bit.ttl<=0.:continue
		if flag:
			bit.motion=bit.body.linear_velocity
			bit.spin=bit.body.angular_velocity
		bit.body.freeze=flag
		if not flag and bit.has("motion"):
			bit.body.linear_velocity=bit.motion
			bit.body.angular_velocity=bit.spin

func step(dt):
	for i in range(fallen.size()-1,-1,-1):
		var rag=fallen[i]
		rag.ttl-=dt
		if rag.ttl<=0.:
			rag.root.queue_free()
			fallen.remove_at(i)
	clang_limiter-=dt
	for bit in pieces:
		if bit.ttl<=0.:continue
		bit.ttl-=dt
		if bit.ttl<=0. or bit.body.position.y< -9.:park(bit)

# Copy the struck pose into an independent articulated body. The AI pool can
# then reuse the live rig for incoming patrols without dragging a corpse along.
func topple(f,impulse):
	stage(game.stage)
	if fallen.size()>=4:
		var oldest=fallen.pop_front()
		oldest.root.queue_free()
	var rig=Node3D.new()
	add_child(rig)
	var rag={"root":rig,"ttl":15.,"parts":[],"held":[]}
	var anatomy=[f.body,f.head]+f.joints
	for i in anatomy.size():
		var original=anatomy[i]
		var basis=original.global_basis.orthonormalized()
		var scale_vec=original.global_basis.get_scale()
		var limb=(i-2)%4
		var radius=(.235 if i==0 else .201 if i==1 else [.093,.078,.115,.084][limb])*scale_vec.x
		var length=(.72 if i==0 else .43 if i==1 else [.42,.65,.47,.54][limb])*scale_vec.y
		var off=Vector3.UP*(.285*scale_vec.y if i==0 else .034*scale_vec.y if i==1 else -length*.47)
		var body=RigidBody3D.new()
		body.collision_layer=16
		body.collision_mask=RAIL
		body.mass=(8. if i==0 else 3. if i==1 else 2.2)*f.size
		body.angular_damp=2.1
		body.linear_damp=.46
		body.transform=Transform3D(basis,original.global_position+basis*off)
		rig.add_child(body)
		var collider=CollisionShape3D.new()
		collider.shape=CapsuleShape3D.new()
		collider.shape.radius=radius
		collider.shape.height=maxf(radius*2.,length)
		body.add_child(collider)
		var skin=MeshInstance3D.new()
		skin.mesh=original.mesh
		skin.material_override=original.material_override
		skin.transform=Transform3D(Basis.IDENTITY.scaled(scale_vec),-off)
		body.add_child(skin)
		for child in original.get_children():
			if child is MeshInstance3D and not child in anatomy:
				skin.add_child(child.duplicate())
		if i>0:
			var connection=ConeTwistJoint3D.new()
			var parent=rag.parts[i-1] if i>1 and limb%2==1 else rag.parts[0]
			rig.add_child(connection)
			connection.global_transform=Transform3D(basis.rotated(basis.x,PI*.5),original.global_position)
			connection.swing_span=.69 if i==1 else 1.67
			connection.twist_span=.63 if i==1 else .86
			connection.node_a=connection.get_path_to(parent)
			connection.node_b=connection.get_path_to(body)
		body.linear_velocity=impulse*(1. if i<2 else .36)+Vector3.UP*random.randf_range(.0,.38)
		body.angular_velocity=Vector3(random.randf_range(-3.,3.),random.randf_range(-1.,1.),random.randf_range(-2.,2.))
		rag.parts.append(body)
	fallen.append(rag)
	f.fall=0.
	f.body.hide()

func suspend_rigs(flag):
	for rag in fallen:
		if flag:rag.held.clear()
		for i in rag.parts.size():
			var body=rag.parts[i]
			if flag:rag.held.append([body.linear_velocity,body.angular_velocity])
			body.freeze=flag
			if not flag and i<rag.held.size():
				body.linear_velocity=rag.held[i][0]
				body.angular_velocity=rag.held[i][1]
