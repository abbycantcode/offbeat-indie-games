extends "res://wings.gd"

# Each pair is a dark recess on the same grid the player explores.
# The last point is a dormant nest, disturbed only by a loud report.
const DENS=[
	[[2,2],[5,3],[4,1]],
	[[1,2],[4,3],[2,4],[5,3]],
	[[1,3],[5,3],[2,5],[4,2]],
	[[2,2],[4,2],[5,4],[2,4],[4,5]],
	[[2,3],[5,3],[2,5],[4,1],[6,5]],
	[[1,2],[5,2],[2,4],[4,3],[3,1],[1,3]]]
const FULL=48.
var torch_cell=FULL
var stored_cell=FULL
var lamp_on=false
var chosen_lamp=false
var night=0.
var shine=0.
var weak=false
var folds=[]
var nested=false
var reserve_used=false
var growth_clock=0.
var growth_stage=0.
var sound_clock=0.
var graze=0.
var heartbeat=0.
var roots=[]
var spores=[]
var rattle=0.

func infest():
	var art=RandomNumberGenerator.new()
	art.seed=3692
	for i in 6:
		var actor=new_actor(i+16)
		actor.head.mesh=parts.SaltCanticle
		model("SaltShroud",actor.body)
		actor.alive=false
		actor.body.hide()
		folds.append(actor)
		var shell=wings[i].root
		var grid=Plan.MAPS[i]
		var clumps=[]
		var silks=[]
		for v in grid.size():
			for u in 7:
				var token=grid[v][u]
				if token=="#":continue
				var cell=bay(i,u,v)
				var offsets=[Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP]
				for offset in offsets:
					var x=u+offset.x
					var y=v+offset.y
					if x>=0 and x<7 and y>=0 and y<grid.size() and grid[y][x]!="#":continue
					if (token=="S" and offset.y==-1) or (token=="X" and offset.y==1):continue
					var feature=v==1 and u==3 and offset.y==1
					if not feature and art.randf()>.48+i*.052:continue
					var out=Vector3(-offset.x,0,offset.y)
					var tangent=Vector3(out.z,0,-out.x)
					var center=cell-out*1.88+tangent*art.randf_range(-.79,.79)
					center.y=art.randf_range(1.15,2.62)
					if feature or token in ["A","F","T"]:continue
					var kind=art.randi_range(0,2)
					var mesh=model(["SaltBracket","SaltWhorl","SaltReed"][kind],shell,center)
					mesh.rotation.y=atan2(out.x,out.z)
					mesh.rotate_object_local(Vector3.BACK,art.randf_range(-.51,.51))
					mesh.visibility_range_end=19.
					clumps.append([mesh,art.randf_range(.54,1.01),art.randf_range(0.,6.28)])
					if art.randf()<.31:
						var rhizome=model("SaltReed",shell,Vector3(center.x,.024,center.z)+out*.52)
						rhizome.rotation=Vector3(-PI*.5,art.randf_range(-1.,1.),0.)
						rhizome.scale=Vector3.ONE*.81
						rhizome.visibility_range_end=17.
				if token=="S" or token=="P" or (v+u+i)%4==0:
					var chain=model("SaltSilk",shell,cell+Vector3(art.randf_range(-.87,.87),[4.31,5.44,5.8,4.11,5.27,5.12][i],-.87))
					chain.scale.y=([4.31,5.44,5.8,4.11,5.27,5.12][i]-2.33)*.52
					chain.visibility_range_end=19.
					silks.append(chain)
		roots.append(clumps)
		spores.append(silks)

func setup():
	torch_cell=FULL
	super.setup()

func save_leg():
	if stage>0:torch_cell=minf(FULL,torch_cell+14.)
	stored_cell=torch_cell
	super.save_leg()

func retry():
	if not retry_boss:torch_cell=stored_cell
	super.retry()

func reset_station():
	super.reset_station()
	nested=false
	reserve_used=false
	lamp_on=false
	chosen_lamp=false
	weak=false
	sound_clock=0.
	graze=0.
	heartbeat=0.
	growth_clock=0.
	growth_stage=0.
	rattle=0.
	for f in folds:
		f.body.hide()
		f.alive=false
		f.fall=0.

func fold_spawn(k,emerge):
	var t=DENS[stage][k]
	var den=bay(stage,t[0],t[1])+Vector3((.83 if k%2 else -.83),0,-.45)
	init_fold(k,den,emerge)

func init_fold(k,den,emerge):
	var f=folds[k]
	spawn(f,den,false,emerge)
	f.den=den
	f.to=den
	f.limit=72+stage*17
	f.hp=f.limit
	f.size=1.05+.04*(k%3)
	f.home=true
	f.dose=0.
	f.dazzle=0.
	f.hiding=.81
	f.wait=0.
	f.roam=k==1 and stage>0
	f.turn=atan2(pos.x-den.x,pos.z-den.z)
	animate_actor(f,0.,0.)

func handle(act):
	if walking and phase=="dock" and not solving:
		if act in ["f","lamp"]:
			chosen_lamp=true
			lamp_on=not lamp_on and torch_cell>0.
			snd("switcher")
			if torch_cell<=0.:say("Light empty  /  Find a filter",1.8)
			return
		if inside() and act=="p":
			if arena_inside or busy!="":return
			if cans==0:
				say("No lures left",1.)
				return
			cans-=1
			var where=pos
			var ray=Vector3.FORWARD.rotated(Vector3.UP,yaw)
			for k in 34:
				var q=where+ray*.31
				if not safe_point(q) or q.z>=-DEPTH[stage]-.6:break
				where=q
			for f in folds:
				if not f.alive or f.at.distance_to(where)>18.:continue
				f.lure=5.7
				f.alert=0.
				f.wind=0.
				f.to=where
				f.home=false
				f.plan=0.
			snd("tin")
			say("Lure rattling   /   "+str(roundi(pos.distance_to(where)))+" m",1.5)
			return
	super.handle(act)

func take(token):
	super.take(token)
	if token=="F":
		torch_cell=minf(FULL,torch_cell+24.)
		weak=false
		say("Air flushed  /  Light +24s  /  +26% cell  /  +1 coal",2.5)
	growth_clock+=10.
	if token!="K":snd("split")
	if not crouch:rouse(pos,14.)
	else:rouse(pos,5.4)

func handle_panel(act):
	var active=solving
	super.handle_panel(act)
	if active and not solving:
		# Let players get their bearings once pointer lock returns.
		graze=1.64
		for f in folds:
			if f.alive:f.wind=0.
		if unlocked:
			rouse(pos,12.)
			growth_clock+=18.

func start_boss():
	for f in folds:
		f.alive=false
		f.body.hide()
		f.fall=0.
	lamp_on=false
	super.start_boss()

func wing_tick(dt):
	var entering=inside() and not nested
	super.wing_tick(dt)
	if entering:
		nested=true
		for i in DENS[stage].size()-1:fold_spawn(i,false)
		if not chosen_lamp and torch_cell>0.:lamp_on=true
		sound_clock=2.2
		graze=1.8
	if lamp_on:
		torch_cell=maxf(0.,torch_cell-dt)
		if torch_cell<=0.:
			lamp_on=false
			snd("switcher")
			say("Light out  /  Find an air filter",2.4)
		elif torch_cell<8. and not weak:
			weak=true
			say("Light fading  /  8s left",1.55)
	if not inside() or arena_inside:return
	growth_clock+=dt
	growth_stage=move_toward(growth_stage,clampf(growth_clock/72.,0.,1.),dt*.14)
	for patch in roots[stage]:
		var mesh=patch[0]
		if mesh.position.distance_squared_to(pos)>360.:continue
		var size=patch[1]*(.48+growth_stage*.74)
		mesh.scale=Vector3.ONE*size*(1.+.023*sin(elapsed*1.69+patch[2]))
		mesh.scale.z*=1.+.065*sin(elapsed*2.1+patch[2])
	for line in spores[stage]:
		line.rotation.z=.064*sin(elapsed*1.02+line.position.z)
		line.rotation.x=.037*sin(elapsed*1.3+line.position.x)

func light_tick(dt):
	var shade=0.
	if inside() and not arena_inside:
		var loc=cell_at(pos)
		var token=Plan.MAPS[stage][loc.y][loc.x] if passable(loc) else "."
		shade=.54 if token in ["S","P","X"] else (.78 if loc.y==1 else .97)
		if token in ["T","A","F","K"]:shade=1.
	night=lerpf(night,shade,1.-exp(-dt*4.8))
	var power=1. if walking and lamp_on else 0.
	if torch_cell<8.:power*=.81+.075*sin(elapsed*8.2)+.07*sin(elapsed*15.)
	shine=lerpf(shine,power,1.-exp(-dt*22.))
	for surface in [material,dormant,splitting]:
		surface.set_shader_parameter("dark",night)
		surface.set_shader_parameter("beam",shine)
	hand_finish.set_shader_parameter("shade",night*(1.-shine*.63))

func combatants():
	return folds if inside() else foes

# Clip sight, melee and beam exposure to the same solid bays as movement.
func hall_visible(a,b):
	var steps=maxi(1,ceili(a.distance_to(b)/.27))
	for j in range(1,steps+1):
		var c=cell_at(a.lerp(b,float(j)/steps))
		if c.y<0 or not passable(c):return false
	return true

func blocked(origin,direction,reach):
	if inside():return not hall_visible(origin,origin+direction*reach)
	return super.blocked(origin,direction,reach)

func hunt(f,source,seconds):
	if f.alert<=0. and sound_clock<=0.:
		snd("rake")
		sound_clock=2.4
	if f.alert<=0.:f.plan=0.
	f.to=source
	f.home=false
	f.alert=maxf(f.alert,seconds)
	f.lure=0.

func rouse(source,radius):
	for f in folds:
		if not f.alive or (f.lure>0. and radius<=12.):continue
		var gap=f.at.distance_to(source)
		if gap>radius:continue
		if gap<=radius*.70 or hall_visible(f.at,source):
			hunt(f,source,4.5)

func attract(radius):
	if not inside():super.attract(radius)
	elif not arena_inside and radius>1.4:rouse(pos,radius)

func call_pack(lethal):
	if not inside():
		super.call_pack(lethal)
		return
	if arena_inside:return
	if not reserve_used:
		reserve_used=true
		fold_spawn(DENS[stage].size()-1,true)
		rush_note=2.7
		snd("split")
	rouse(pos,60.)

func slide_fold(f,delta):
	var at=f.at
	for step in [Vector3(delta.x,0,0),Vector3(0,0,delta.z)]:
		var q=at+step
		if q.z< -DEPTH[stage]-.67 and safe_point(q):at=q
	for prop in wings[stage].items.values():
		if not prop.visible:continue
		var off=at-prop.position
		if off.length()<.974:
			var p=prop.position+off.normalized()*.974
			if safe_point(p):at=p
	return at

func pursuit(dt):
	if not inside():
		for f in folds:
			if f.body.visible:f.body.hide()
		super.pursuit(dt)
		return
	alerted=false
	if arena_inside:return
	sound_clock-=dt
	graze=maxf(0.,graze-dt)
	heartbeat-=dt
	rattle-=dt
	var closest=INF
	var gaze=Vector3(0,sin(pitch),-cos(pitch)).rotated(Vector3.UP,yaw)
	var eye=pos+Vector3.UP*(eye_height+altitude)
	for f in folds:
		if not f.alive:
			if f.fall>0.:
				f.fall=maxf(0.,f.fall-dt)
				f.body.rotate_object_local(Vector3.RIGHT,-dt*2.61)
				f.body.position.y-=dt*1.2
				f.body.visible=f.fall>0.
			continue
		f.body.show()
		f.rise=maxf(0.,f.rise-dt*1.23)
		f.stun=maxf(0.,f.stun-dt)
		f.stagger*=exp(-dt*12.)
		f.recover=maxf(0.,f.recover-dt)
		f.lure-=dt
		f.alert-=dt
		f.plan-=dt
		f.dazzle-=dt
		f.wait-=dt
		var gap=f.at.distance_to(pos)
		closest=minf(closest,gap)
		var clear=gap<15. and hall_visible(f.at,pos)
		var lit=lamp_on and clear and gaze.dot((f.crown-eye).normalized())>.938
		if lit and f.dazzle<=0.:
			f.dose+=dt
			if f.dose>.35:
				f.dazzle=8.4+.83*stage
				f.dose=0.
				f.wind=0.
				f.stun=.88-.068*stage
				f.stagger=1.
				hunt(f,pos,5.6)
				snd("hiss")
		else:f.dose=maxf(0.,f.dose-dt*2.)
		if clear and f.lure<=0. and gap<(1.9 if crouch else 3.37+stage*.24):
			hunt(f,pos,3.3)
		if f.alert>0.:
			if clear and gap<8.:f.to=pos
			alerted=true
			f.home=false
		if f.wind>0.:
			f.wind=maxf(0.,f.wind-dt)
			if f.wind<=0.:
				if clear and gap<1.95 and invuln<=0. and altitude<1.08 and graze<=0.:
					damage(12+stage*2)
					if phase=="dead":say("A Fold found you in the "+Plan.WINGS[stage]+".",500.)
					invuln=1.84
				f.recover=1.54-.076*stage
		elif clear and gap<1.54 and f.lure<=0. and f.rise==0. and f.stun<=0. and f.recover<=0. and graze<=0.:
			f.wind=.81-.044*stage
			snd("snarl")
		if f.alert<=0. and f.lure<=0. and f.wind==0.:
			if not f.home:
				f.home=true
				f.to=f.den
			if f.roam and f.at.distance_to(f.to)<1.14 and f.wait<=0.:
				f.wait=3.1
				f.to=wings[stage].points.P if f.to==f.den else f.den
		var rush=f.alert>0. or f.lure>0.
		f.hiding=move_toward(f.hiding,.76 if f.home and not f.roam and gap>2. and f.at.distance_to(f.den)<.65 else 0.,dt*2.5)
		if f.plan<=0. or f.route.distance_to(f.at)<.13:
			f.plan=.25
			f.route=bay_waypoint(f.at,f.to)
		var dir=f.route-f.at
		var pace=(2.55+.18*stage if rush else .91)*(1.+.18*sin(f.step*2.))
		if dir.length()<.19 or f.stun>0. or f.wind>0. or f.rise>0. or f.hiding>.45:pace=0.
		f.speed=lerpf(f.speed,pace,1.-exp(-dt*14.))
		f.direction=f.direction.lerp(dir.normalized(),1.-exp(-dt*13.))
		var delta=f.direction*f.speed*dt
		for other in folds:
			if not other.alive or other==f:continue
			var sep=f.at-other.at
			if sep.length()<.82:delta+=sep.normalized()*(.82-sep.length())*dt*6.
		if gap<1.02:delta+=(f.at-pos).normalized()*(1.02-gap)*dt*9.
		var q=slide_fold(f,delta)
		var speed_now=f.at.distance_to(q)/maxf(.001,dt)
		f.at=q
		var face_dir=pos-f.at if clear and (f.wind>0. or f.alert>0. or f.hiding>.3) else f.direction
		if face_dir.length()>.04:f.turn=lerp_angle(f.turn,atan2(face_dir.x,face_dir.z),1.-exp(-dt*8.))
		f.step+=speed_now*dt*4./f.size
		animate_actor(f,dt,speed_now)
		var h=f.hiding
		f.body.position.y-=h*.38
		f.crown.y-=h*.38
		f.head.rotation.z+=.23*sin(elapsed*5.7+f.index)*h
		for j in 2:
			f.joints[4*j+2].rotation.x-=h*1.34
			f.joints[4*j+3].rotation.x+=h*2.5
			f.joints[4*j].rotation.x-=h*.64
	if closest<5.7 and heartbeat<=0. and not alerted:
		snd("skitter")
		heartbeat=6.7
	if rattle<=0. and alerted and closest<5.:
		snd("breath")
		rattle=4.9

func add_wing_state(state):
	super.add_wing_state(state)
	state.lamp=lamp_on
	state.light=ceili(torch_cell/FULL*100.)
	state.blackout=night>.76
	state.bloom=growth_stage
	if inside() and not arena_inside:
		state.incoming=0
		state.stalk=alerted
		state.nest=reserve_used
