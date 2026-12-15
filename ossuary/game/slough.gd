extends "res://hollows.gd"

# Six hand-placed anchor walls per wing. A box can sit in front of a host.
# (column, row, outward normal x, outward normal z)
const ANCHORS=[
	[[3,1,0,1],[1,1,1,0],[2,2,-1,0],[1,3,0,1],[6,2,-1,0],[4,3,1,0]],
	[[3,1,0,1],[1,2,-1,0],[1,3,1,0],[4,3,0,-1],[6,4,-1,0],[3,5,-1,0]],
	[[3,1,0,1],[0,2,1,0],[1,3,-1,0],[2,5,1,0],[6,2,-1,0],[5,5,0,1]],
	[[3,1,0,1],[1,1,1,0],[5,1,-1,0],[4,3,1,0],[1,4,1,0],[6,4,-1,0]],
	[[3,1,0,1],[2,2,-1,0],[3,3,0,1],[0,4,1,0],[5,1,-1,0],[6,5,-1,0]],
	[[3,1,0,1],[1,1,1,0],[1,3,1,0],[5,1,-1,0],[5,3,-1,0],[5,4,0,1]]]
const SEVER=1.18
var hosts=[]
var lottery=RandomNumberGenerator.new()
var exposure=0.
var ticks=0
var protection=0
var tearing=false

func infest():
	super.infest()
	lottery.randomize()
	for j in 4:
		var f=new_actor(22+j)
		f.head.mesh=parts.SaltCanticle
		model("SaltShroud",f.body)
		f.alive=false
		f.body.hide()
		folds.append(f)
	for i in 6:
		var batch=[]
		for a in ANCHORS[i]:
			var out=Vector3(a[2],0,a[3])
			var base=bay(i,a[0],a[1])-out*1.94
			var p=base+Vector3.UP*1.26
			var webbing=model("Shuck",wings[i].root,p)
			webbing.rotation.y=atan2(out.x,out.z)
			webbing.visibility_range_end=18.
			var husk=model("Husk",wings[i].root,p)
			husk.material_override=dormant
			husk.rotation.y=webbing.rotation.y
			husk.rotate_object_local(Vector3.BACK,.14*sin(float(i*2+batch.size())*4.1))
			husk.visibility_range_end=18.
			var wobble=float(batch.size()+i*5)
			batch.append({"mesh":husk,"base":base,"at":p,"out":out,"rot":husk.rotation,
				"noise":wobble,"slot":-1,"age":0.,"dose":0.,"spent":false})
		hosts.append(batch)

func setup():
	# Randomness is isolated from puzzles, loot and the fixed scenery.
	# Retry keeps this run's assignments so the player can learn the route.
	for i in hosts.size():
		var bag=hosts[i].duplicate()
		for h in bag:h.slot=-1
		for j in [2,2,3,3,4,4][i]:
			var h=bag.pop_at(lottery.randi_range(0,bag.size()-1))
			h.slot=j+6
	super.setup()

func clear_contact():
	exposure=0.
	ticks=0
	tearing=false

func reset_station():
	super.reset_station()
	clear_contact()
	protection=0
	if stage>=hosts.size():return
	for h in hosts[stage]:
		h.spent=false
		h.age=0.
		h.dose=0.
		h.mesh.material_override=dormant
		h.mesh.position=h.at
		h.mesh.rotation=h.rot
		h.mesh.scale=Vector3.ONE
		h.mesh.show()

func take(token):
	super.take(token)
	if token in ["A","F"]:
		protection+=1
		if token=="A" and choir:
			choir_stock+=30
			say("+10 pistol   /   +30 Choir   /   +2 lures   /   +1 scrap",2.5)
		say(note+"   /   Roots −"+str(protection)+" HP/s",3.)
		snd("seal")

func contact_rate():
	return maxi(1,2+floori(ticks/5.)-protection)

func contact_tick(touching,dt):
	if not touching:
		exposure=0.
		ticks=0
		return
	exposure+=dt
	while exposure+.000001>=ticks+1:
		var loss=contact_rate()
		ticks+=1
		damage(loss)
		if phase=="dead":
			say("The wall took root in you. Keep clear of the tendrils.",500.)
			return
		# Keep the beam and enemies readable through repeated ticks.
		hit=.32

func wing_tick(dt):
	super.wing_tick(dt)
	if not inside() or arena_inside:
		clear_contact()
		return
	var gaze=Vector3(0,sin(pitch),-cos(pitch)).rotated(Vector3.UP,yaw)
	var eye=pos+Vector3.UP*(eye_height+altitude)
	var touching=false
	tearing=false
	for h in hosts[stage]:
		var gap=pos.distance_squared_to(h.base)
		if gap>289. and h.age==0.:continue
		# Even a vacated web remains infectious.
		if gap<1.54*1.54 and hall_visible(pos,h.base):touching=true
		if h.spent:continue
		var mesh=h.mesh
		var phase_offset=elapsed*1.82+h.noise
		var breath=sin(phase_offset)
		mesh.scale=Vector3(1.+.029*breath,.99+.024*breath,1.+.103*breath)
		mesh.rotation.z=h.rot.z+.028*sin(phase_offset*.61)
		if h.slot<0:continue
		if h.age==0.:
			var beam=lamp_on and gap<196. and gaze.dot((h.at-eye).normalized())>.961
			var near=gap<4.41
			if (near or beam) and hall_visible(pos,h.base):
				h.dose+=dt*(3.6 if near else 1.)
			else:h.dose=maxf(0.,h.dose-dt*2.)
			if h.dose<.61:continue
			mesh.material_override=splitting
			snd("tear")
		h.age+=dt
		tearing=true
		var u=clampf(h.age/SEVER,0.,1.)
		var peel=smoothstep(.38,1.,u)
		mesh.position=h.at+h.out*(.71*peel+.04*sin(43.*u))+Vector3.UP*(.12*sin(u*PI)-.25*peel)
		mesh.rotation=h.rot
		mesh.rotate_object_local(Vector3.RIGHT,.57*peel+.096*sin(42.*u))
		mesh.scale.z+=.55*sin(u*PI)
		mesh.scale.y-=.26*peel
		if u>=1.:
			h.spent=true
			mesh.hide()
			var f=folds[h.slot]
			init_fold(h.slot,h.base+h.out*.81,false)
			f.hiding=.49
			f.stun=.14
			f.recover=.59
			f.limit+=16+stage*4
			f.hp=f.limit
			hunt(f,pos,6.5+stage*.48)
			snd("split")
	contact_tick(touching,dt)

func add_wing_state(state):
	super.add_wing_state(state)
	state.contact=contact_rate() if exposure>0. else 0
	state.guards=protection
	state.tearing=tearing
