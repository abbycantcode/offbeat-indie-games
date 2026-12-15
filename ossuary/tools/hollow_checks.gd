extends SceneTree

var g
var errors=0

func _initialize():
	call_deferred("run")

func check(title,ok):
	print("PASS " if ok else "FAIL ",title)
	if not ok:errors+=1

func advance(duration):
	for i in roundi(duration*60.):g._process(1./60.)

func enter(i):
	g.setup()
	g.stage=i
	g.distance=i*192.
	g.reset_leg()
	g.phase="dock"
	g.populate()
	g.walking=true
	g.online=true
	g.has_fuse=true
	g.released=true
	g.pos=g.wings[i].points.S
	advance(.33)

func run():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	for i in 6:
		enter(i)
		check("New indoor population at "+str(i+1),g.combatants().filter(func(f):return f.alive).size()==[2,3,3,4,4,5][i])
		check("All ambush positions on floor",g.folds.all(func(f):return not f.alive or g.safe_point(f.at)))
		check("Fungal colonies and filaments",g.roots[i].size()>4 and g.spores[i].size()>1)
		g.call_pack(false)
		g.call_pack(true)
		check("Only one nest per wing",g.folds.filter(func(f):return f.alive).size()==g.DENS[i].size() and g.reserve_used)
		g.pos=g.wings[i].origin+Vector3.BACK*1.5
		advance(.1)
		check("Interior and platform actors separate",g.combatants()==g.foes and g.folds.all(func(f):return not f.body.visible))
		g.pos=g.wings[i].points.S
		advance(.1)
		check("Pursuit resumes on second entry",g.folds.all(func(f):return not f.alive or f.body.visible))
	enter(0)
	check("Automatic light on first entry",g.lamp_on and g.torch_cell<48.)
	g.handle("f")
	var before=g.torch_cell
	advance(.7)
	check("Switched off conserves battery",not g.lamp_on and g.torch_cell==before)
	g.handle("lamp")
	g.torch_cell=.31
	advance(.46)
	check("Battery exhausted",not g.lamp_on and g.torch_cell==0.)
	g.handle("f")
	check("Cannot restart on flat cell",not g.lamp_on)
	g.pos=g.wings[0].points.F+Vector3.BACK
	g.handle("e")
	check("Filter restores 24 seconds",g.torch_cell==24.)
	advance(.36)
	g.handle("e")
	check("Filter cannot be harvested twice",g.torch_cell==24.)
	g.handle("f")
	g.pos=g.wings[0].points.P+Vector3.BACK
	advance(.4)
	g.handle("e")
	before=g.torch_cell
	var old=g.folds[0].at
	advance(2.)
	check("Panel pauses battery and hunters",g.solving and before==g.torch_cell and g.folds[0].at==old)
	g.handle("leave")
	check("Panel exit grace",g.graze>1.4)
	g.lamp_on=false
	g.pos=g.wings[0].origin+Vector3.BACK
	g.torch_cell=11.
	g.unlocked=true
	g.pos=Vector3(1.7,0,.14)
	advance(.5)
	g.handle("e")
	check("Cab restores 14 seconds",g.phase=="ride" and g.torch_cell==25.)
	g.torch_cell=0.
	g.retry()
	check("Checkpoint restores lamp stock",g.torch_cell==25.)
	enter(0)
	g.lamp_on=false
	g.pos=g.bay(0,2,2)
	var f=g.folds[0]
	f.at=g.bay(0,4,2)
	f.to=f.at
	f.den=f.at
	g.yaw=-PI*.5
	advance(.3)
	check("Solid wall occludes the Fold",not g.hall_visible(g.pos,f.at) and g.target_in_view(false)==null)
	g.lamp_on=true
	advance(.71)
	check("Cannot dazzle through a wall",f.dazzle<=0. and not g.alerted)
	g.lamp_on=false
	g.hunt(f,g.pos,14.)
	var path_ok=true
	for i in 640:
		g._process(1./60.)
		if not g.safe_point(f.at):path_ok=false
		if f.at.distance_to(g.pos)<1.89:break
	check("Hunter finds a route around the corner",path_ok and f.at.distance_to(g.pos)<1.89)
	advance(1.83)
	check("Close attack costs health",g.hp<100)
	g.handle("p")
	check("Thrown lure diverts pursuit",f.lure>0. and f.alert<=0.)
	enter(0)
	g.lamp_on=false
	g.pos=g.bay(0,2,1)
	g.crouch=true
	advance(.5)
	f=g.folds[0]
	check("Fold waits quietly in cover",not g.alerted and f.hiding>.5)
	g.yaw=.16
	g.lamp_on=true
	advance(.5)
	check("Exposure startles before pursuit",f.stun>0. and f.alert>0. and f.dazzle>0.)
	advance(1.1)
	check("Steady beam cannot stun lock",f.stun<=0. and f.alert>0.)
	enter(0)
	g.lamp_on=false
	g.pos=g.wings[0].points.A+Vector3.BACK
	g.crouch=true
	g.handle("e")
	check("Careful pickup masks nearby noise",g.folds[0].alert<=0.)
	enter(0)
	g.lamp_on=false
	g.pos=g.wings[0].points.A+Vector3.BACK
	var size0=g.roots[0][0][0].scale.x
	g.handle("e")
	check("Rummaging calls a hunter",g.folds[0].alert>0.)
	advance(1.5)
	check("Loot accelerates wall growth",g.growth_stage>.12 and g.roots[0][0][0].scale.x>size0)
	check("Dark recess has less ambient light",g.night>.94)
	g.queue_free()
	quit(1 if errors else 0)
