extends SceneTree
var g
var errors=0
func _initialize():call_deferred("run")
func check(label,ok):
	print("PASS " if ok else "FAIL ",label)
	if not ok:errors+=1

func enter(i):
	g.setup()
	g.stage=i
	g.distance=i*192.
	g.reset_leg()
	g.save_leg()
	g.phase="dock"
	g.populate()
	g.walking=true
	g.online=true
	g.has_fuse=true
	g.released=true
	g.pos=g.wings[i].points.S
	g.chosen_lamp=true
	g.wing_tick(.01)

func wall(seconds):
	for i in roundi(seconds*60.):g.wing_tick(1./60.)

func face(h):
	var ray=h.at-g.pos-Vector3.UP*g.eye_height
	g.yaw=atan2(-ray.x,-ray.z)
	g.pitch=asin(ray.normalized().y)

func run():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	var last=0
	for i in 6:
		enter(i)
		var hosts=g.hosts[i]
		var slots=hosts.map(func(h):return h.slot)
		check("Station "+str(i+1)+" host budget",slots.filter(func(k):return k>=6).size()==[2,2,3,3,4,4][i])
		check("Anchors within wall bays",hosts.all(func(h):return g.safe_point(h.base+h.out*.81) and not g.passable(g.cell_at(h.base-h.out*.65))))
		check("Fold health scales",g.folds[0].hp>last)
		last=g.folds[0].hp
		for h in hosts:
			g.pos=h.base+h.out*1.18
			wall(1.58)
		check("One Fold for each living host",hosts.all(func(h):return h.spent==(h.slot>=6) and h.mesh.visible!=h.spent))
		check("Active Fold count",g.folds.filter(func(f):return f.alive).size()==g.DENS[i].size()-1+[2,2,3,3,4,4][i])
		g.call_pack(false)
		check("Nest independent of wall",g.folds.filter(func(f):return f.alive).size()==g.DENS[i].size()+[2,2,3,3,4,4][i])
		g.retry()
		check("Checkpoint restores same infected walls",slots==hosts.map(func(h):return h.slot) and hosts.all(func(h):return not h.spent and h.mesh.visible))
	var runs={}
	for i in 18:
		g.setup()
		runs[str(g.hosts[0].map(func(h):return h.slot>=0))]=true
	check("New journeys reshuffle live positions",runs.size()>2)
	enter(0)
	var h=g.hosts[0][0]
	for host in g.hosts[0]:host.slot=-1
	h.slot=6
	g.lamp_on=true
	g.pos=g.bay(0,2,2)
	face(h)
	wall(2.)
	check("Beam does not cross concrete",not h.spent and h.age==0.)
	g.pos=g.wings[0].points.S
	face(h)
	wall(.29)
	g.lamp_on=false
	wall(.42)
	check("Fleeting beam is safe",not h.spent and h.age==0.)
	g.lamp_on=true
	wall(.73)
	check("Warning before release",g.tearing and h.mesh.visible and not g.folds[6].alive)
	wall(1.33)
	check("Flashlight releases distant host",h.spent and g.folds[6].alive and g.folds[6].alert>0.)
	g.folds[6].alive=false
	g.pos=h.base+h.out
	g.lamp_on=false
	wall(5.)
	check("5 seconds at 2 HP in vacated roots",g.hp==90 and g.ticks==5 and not g.folds[6].alive)
	wall(5.)
	check("5 seconds at 3 HP",g.hp==75 and g.contact_rate()==4)
	g.take("F")
	wall(1.)
	check("Filter reduces tick by one",g.hp==72 and g.protection==1)
	g.take("A")
	wall(1.)
	check("Supply box stacks",g.hp==70 and g.protection==2)
	g.pos=g.bay(0,3,1)
	wall(2.)
	check("Clear contact resets exposure",g.hp==70 and g.ticks==0)
	g.pos=h.base+h.out
	wall(2.)
	check("Minimum loss 1 HP",g.hp==68)
	g.hp=1
	wall(1.)
	check("Lethal roots and death message",g.phase=="dead" and "root" in g.note)
	for i in 2:
		enter(i)
		g.handle("3")
		check("Choir locked at "+str(i+1),not g.choir and g.weapon==0)
	enter(2)
	g.handle("q")
	g.handle("q")
	check("Q cycle and first grant",g.weapon==3 and g.choir_mag==30 and g.choir_stock==30)
	g.draw_time=0.
	g.attack_cd=0.
	g.pressed=true
	for i in 240:g.platform_tick(1./60.)
	check("Held fire consumes exactly one magazine",g.choir_mag==0 and g.mag==6)
	g.pressed=false
	g.handle("r")
	g.handle("2")
	g.job_tick(2.)
	check("Reload holds slot",g.busy=="reload" and g.weapon==3 and g.choir_mag==0)
	g.job_tick(.63)
	check("Separate ammo",g.choir_mag==30 and g.choir_stock==0 and g.mag==6 and g.reserve==18)
	g.take("A")
	check("Box resupply",g.choir_stock==30 and g.reserve==28)
	var point=g.bay(2,3,1)
	for i in 2:
		g.folds[i].at=point+Vector3.RIGHT*i
	var first=g.folds[0]
	var second=g.folds[1]
	g.aim_target=first
	g.aim_head=true
	g.sing()
	check("Primary and linked damage",first.hp==first.limit-67 and second.hp==second.limit-19 and g.crit)
	g.save_leg()
	g.choir_mag=0
	g.retry()
	check("Retry conserves granted ammo",g.choir_mag==29 and g.choir_stock==30 and g.weapon==3)
	enter(2)
	g.handle("3")
	var corner=g.bay(2,3,1)
	first=g.folds[0]
	second=g.folds[1]
	first.at=corner+Vector3(-1.04,0,-1.69)
	second.at=corner+Vector3(-2.93,0,-3.65)
	g.aim_target=first
	g.aim_head=false
	g.sing()
	check("Concrete stops linked damage across a corner",first.at.distance_to(second.at)<2.8 and first.hp==first.limit-38 and second.hp==second.limit)
	g.choir_mag=21
	g.choir_stock=5
	g.handle("r")
	g.job_tick(2.7)
	check("Partial reload drains only remaining reserve",g.choir_mag==26 and g.choir_stock==0)
	g.handle("r")
	check("No phantom reload with empty reserve",g.busy=="")
	g.handle("2")
	g.handle("b")
	g.handle("attack")
	g.attack_cd=0.
	g.draw_time=0.
	g.platform_tick(.015)
	g.handle("3")
	check("Burst cannot leak into Choir ammo",g.weapon==0 and g.choir_mag==26 and g.next_pulse>0.)
	enter(5)
	g.handle("3")
	g.start_boss()
	g.choir_mag=1
	g.retry()
	check("Kiln Host checkpoint restores Choir",g.boss_active and g.choir_mag==30 and g.weapon==3)
	g.setup()
	check("New journey relocks Choir",not g.choir and g.choir_mag==0 and g.weapon==0)
	quit(1 if errors else 0)
