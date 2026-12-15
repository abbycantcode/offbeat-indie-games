extends Node3D
# The campaign resolves damage. Cosmetic queries run only on a miss, and only
# during the physics tick, against the platform already prepared for the debris.
var game
var pending=[]
var contacts=[]
var plates=[]
var wisps=[]
var index=0
var burns=0
var offhand
var charge
var arm
var reload_t=0.
var heat=0.
var sway=Vector2.ZERO
var kicks=Vector2.ZERO
var rng=RandomNumberGenerator.new()
const EMBER=Vector3(1.,.476,.087)
const CHOIR=Vector3(.15,1.,.741)
const FLASH=0
const STEAM=1
const MARK=2
const LINK=3

func setup(g):
	game=g
	rng.randomize()
	offhand=g.model("Offhand",g.camera)
	charge=g.model("Ampere",offhand)
	arm=g.model("Cuff",g.camera)
	for skin in [offhand,charge,arm]:skin.material_override=g.hand_finish
	var plane=QuadMesh.new()
	plane.size=Vector2.ONE
	for i in 42:
		var sprite=MeshInstance3D.new()
		sprite.mesh=plane
		sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var material=ShaderMaterial.new()
		material.shader=preload("res://strike.gdshader")
		material.set_shader_parameter("grain",preload("res://decay.webp"))
		sprite.material_override=material
		add_child(sprite)
		var slot={"node":sprite,"mat":material,"life":0.}
		if i<18:plates.append(slot)
		else:wisps.append(slot)
	reset()

func reset():
	offhand.hide()
	arm.hide()
	heat=0.
	reload_t=0.
	sway=Vector2.ZERO
	kicks=Vector2.ZERO
	pending.clear()
	contacts.clear()
	for slot in plates+wisps:
		slot.node.hide()
		slot.life=0.

func paint(kind,at,dye,span,ttl,axis=Vector3.ZERO):
	var slot
	if kind==MARK:
		slot=plates[burns%plates.size()]
		burns+=1
	else:
		slot=wisps[index%wisps.size()]
		index+=1
	slot.mat.set_shader_parameter("kind",kind)
	slot.mat.set_shader_parameter("dye",dye)
	slot.mat.set_shader_parameter("phase",rng.randf_range(-3.,3.))
	slot.mat.set_shader_parameter("age",0.)
	slot.node.show()
	slot.life=ttl
	slot.duration=ttl
	slot.kind=kind
	slot.origin=at
	slot.span=span
	slot.axis=axis
	slot.angle=rng.randf_range(-PI,PI)
	pose(slot,0.)

func pose(bit,t):
	bit.mat.set_shader_parameter("age",t)
	var width=bit.span
	var node=bit.node
	if bit.kind==MARK:
		if t>0.:return
		var ref=Vector3.UP if absf(bit.axis.y)<.95 else Vector3.RIGHT
		var basis=Basis.looking_at(-bit.axis,ref).rotated(bit.axis,bit.angle)
		node.global_transform=Transform3D(basis.scaled(Vector3.ONE*width),bit.origin+bit.axis*.008)
	elif bit.kind==LINK:
		if t>0.:return
		var x=bit.axis.normalized()
		var y=(game.camera.global_position-bit.origin).cross(x).normalized()
		if y.length_squared()<.1:
			node.hide()
			return
		node.global_transform=Transform3D(Basis(x*bit.axis.length(),y*width,x.cross(y)),bit.origin+bit.axis*.5)
	else:
		var rot=game.camera.global_basis.rotated(game.camera.global_basis.z,bit.angle+t*.62)
		var pt=bit.origin+bit.axis*t
		if bit.kind==STEAM:
			pt.y+=width*t*.56
			width*=.26+.87*t
		else:width*=.71+.58*sin(t*PI)
		node.global_transform=Transform3D(rot.scaled(Vector3.ONE*width),pt)

func shot(choir):
	var tint=CHOIR if choir else EMBER
	var nozzle=game.flash.global_position
	var b=game.camera.global_basis
	var active=game.prefs.motion
	heat=minf(1.,heat+.29)
	kicks+=Vector2(rng.randf_range(-.56,.56),.94)*(.65 if choir else 1.)
	if active:
		paint(FLASH,nozzle,tint,.135 if choir else .112,.081,-b.z*.056)
		paint(STEAM,nozzle-b.z*.14,tint,.193+heat*.108,.47,b*Vector3(rng.randf_range(-.12,.06),.04,-.59))
	if contacts.is_empty():
		pending.append([game.stage,game.camera.global_position,-b.z,tint])
	else:
		var primary=contacts.back()
		if choir and active:
			for j in contacts.size()-1:
				var span=contacts[j]-primary
				if span.length_squared()>.001:paint(LINK,primary,CHOIR,.51,.162,span)
		if active:paint(STEAM,primary+b.z*.14,tint,.95,.391,b*Vector3(.26,.11,.27))
	contacts.clear()

func _physics_process(_dt):
	if pending.is_empty() or game.mode not in ["play","reel"] or game.solving:return
	for ray in pending:
		if ray[0]!=game.stage or not game.walking:continue
		var query=PhysicsRayQueryParameters3D.create(ray[1],ray[1]+ray[2]*52.,game.art.salvage.RAIL)
		var hit=get_world_3d().direct_space_state.intersect_ray(query)
		if hit.is_empty() or hit.normal.length_squared()<.1:continue
		var n=hit.normal
		if n.dot(ray[2])>0.:n=-n
		var at=hit.position
		paint(MARK,at,ray[3],rng.randf_range(.139,.218),16.,n)
		if game.prefs.motion:
			paint(FLASH,at+n*.041,ray[3],.54,.093,n*.08)
			paint(STEAM,at+n*.098,Vector3(.68,.52,.33),.74,.65,n*.35)
		game.art.scatter(at+n*.047,n,false,false)
		game.mix.sound("clack" if absf(n.y)<.65 else "thud",.21,rng.randf_range(1.14,1.53),at)
	pending.clear()

func tick(dt):
	for bit in wisps:
		if bit.life>0.:age(bit,dt)
	for bit in plates:
		if bit.life>0.:age(bit,dt)

func age(bit,dt):
	bit.life-=dt
	if bit.life<=0.:bit.node.hide()
	else:pose(bit,1.-bit.life/bit.duration)

func hands(g,dt):
	var active=g.walking and g.busy=="reload"
	var t=g.job/g.duration if active else 0.
	offhand.visible=active
	arm.visible=active
	heat=maxf(0.,heat-dt*.74)
	for j in ceili(dt*170.):
		var step=dt/ceili(dt*170.)
		kicks+=(-455.*sway-25.*kicks)*step
		sway+=kicks*step
	if g.prefs.motion and g.walking and g.weapon in [0,3]:
		g.hand.rotate_object_local(Vector3.BACK,sway.x*1.91)
		g.hand.rotate_object_local(Vector3.RIGHT,sway.y*.86)
		g.hand.position+=Vector3(sway.x*.4,.0,sway.y*.53)
	if active:
		if reload_t<.24 and t>=.24:g.mix.sound("ratchet",.21,1.36)
		if reload_t<.72 and t>=.72:g.mix.sound("interlock",.26,1.27)
		var lift=smoothstep(.046,.4,t)-smoothstep(.75,.972,t)
		var snap=smoothstep(.48,.626,t)-smoothstep(.645,.78,t)
		var palm=Vector3(-2.18,-3.96,-2.21)
		var contact=g.hand.position/.062+Vector3(-.804,.26,-.58)
		var hold=palm.lerp(contact,lift)+Vector3(-.54*sin(PI*lift)+.24*snap,.31*snap,.25*sin(PI*lift))
		offhand.position=hold*.062
		offhand.rotation=Vector3(-.43+.47*lift,-.59+.54*lift,-.53+.47*lift-.35*snap)
		offhand.scale=Vector3.ONE*.062
		charge.visible=t<.66
		charge.position.y=-.084+.19*snap
		attach(arm,offhand.transform*Vector3(-.151,-.12,.317),-1.)
		g.hand.rotation.z+=.104*snap
		g.hand.position.y+=.008*snap
	if g.walking:attach(g.sleeve,g.hand.transform*Vector3(.151,-.12,.317),1.)
	reload_t=t

func attach(sleeve,wrist,side):
	var reach=Vector3(side*2.56,-2.56,-1.6)*.062-wrist
	var frame=Basis.looking_at(-reach.normalized(),Vector3.UP)
	sleeve.transform=Transform3D(frame.scaled_local(Vector3(.062,.062,reach.length())),wrist)
