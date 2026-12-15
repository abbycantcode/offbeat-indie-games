extends SceneTree
var game
var errors=0

func _initialize():
	call_deferred("run")

func check(title,valid):
	print("PASS " if valid else "FAIL ",title)
	if not valid:errors+=1

func advance(seconds):
	for i in roundi(seconds*60.):game._process(1./60.)

func stage(n):
	game.setup()
	game.stage=n
	game.distance=n*192.
	game.reset_leg()
	game.phase="dock"
	game.populate()
	game.walking=true
	game.pos=Vector3(6,0,-3)
	game.yaw=0.
	game.pitch=0.
	advance(.44)

func alone(where):
	for foe in game.foes:
		if foe.index!=0:
			foe.alive=false
			foe.body.hide()
	var f=game.foes[0]
	f.at=where
	f.to=where
	f.lure=2.
	f.speed=0.
	f.direction=Vector3.ZERO
	f.route=where
	f.turn=0.
	f.size=1.
	game.animate_actor(f,0.,0.)
	return f

func run():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	check("Seven terminals around the loop",game.stations.size()==7 and game.rail(1344.).origin.distance_to(game.rail(0.).origin)<.001)
	for i in 6:
		stage(i)
		var wardens=game.foes.filter(func(f):return f.alive and f.big)
		check("Warden count at "+game.NAMES[i],wardens.size()==[0,0,1,1,1,2][i])
		if i>=2:check("Warden is larger and tougher",wardens[0].size>1.48 and wardens[0].limit>=game.STRENGTH[i]*2)
		check("Larger platform "+str(i+1),game.legal(Vector3(8,0,-50)).z<-24.)
		if i in game.EXTRA:
			game.pos=game.target()+Vector3.BACK
			game.handle("e")
			check("Override required",game.needs_aux() and game.target()==game.stations[i].secondary.position)
			game.pos=game.target()+Vector3.BACK
			advance(.36)
			game.handle("e")
			check("Override reroutes marker",not game.online and game.target()==game.stations[i].switch.position)
	stage(0)
	game.handle("q")
	check("Q swaps",game.weapon==1)
	game.handle("p")
	check("P distracts",game.cans==1 and game.foes[0].lure>0.)
	game.handle("q")
	advance(.4)
	var f=alone(Vector3(6.,0,-8.))
	game.pitch=-.12
	game.handle("attack")
	advance(.05)
	check("Body hit",not game.crit and game.hit_power==48 and f.hp==30)
	stage(0)
	f=alone(Vector3(6.,0,-8.))
	game.pitch=0.
	game.handle("attack")
	advance(.05)
	check("Crown hit consumes one and deals bonus damage",game.crit and game.hit_power>96 and not f.alive and game.mag==5)
	stage(0)
	f=alone(Vector3(6.,0,-5.1))
	game.pitch=-.23
	game.handle("b")
	check("Two rounds selected without losing reserve",game.pair and game.mag==2 and game.reserve==22)
	game.handle("attack")
	advance(.06667)
	check("First pulse issues independently",game.mag==1 and game.next_pulse>0.)
	var close_power=game.hit_power
	advance(.11)
	check("Second pulse finishes the pair",game.mag==0 and game.next_pulse==0. and close_power==108)
	advance(.5)
	game.handle("attack")
	advance(.3)
	check("Reload required after two",game.mag==0 and game.reserve==22)
	game.handle("r")
	advance(1.55)
	check("Pair reload takes time",game.mag==0 and game.busy=="reload")
	advance(.1)
	check("Pair reload completes",game.mag==2 and game.reserve==20 and game.busy=="")
	game.handle("b")
	check("Returning to single never refills for free",not game.pair and game.mag==2 and game.reserve==20)
	stage(0)
	f=alone(Vector3(6.,0,-18.5))
	game.pitch=-.04
	game.handle("b")
	game.handle("attack")
	advance(.17)
	check("Burst damage falls with distance",game.hit_power<close_power*.45 and f.hp>0 and f.hp<78)
	stage(4)
	for foe in game.foes:
		foe.alive=false
		foe.body.hide()
	game.pos=Vector3(6,0,-7)
	game.combat_t=2.
	advance(.4)
	check("Cool vent",game.hp==100 and not game.fumes)
	advance(1.02)
	check("Vent pulses",game.hp==91 and game.fumes)
	stage(2)
	var boss=game.foes[1]
	var old_joint=boss.joints[3].rotation.x
	boss.alert=4.
	boss.to=game.pos
	advance(.35)
	check("Articulated pursuit",absf(boss.joints[3].rotation.x-old_joint)>.001 and boss.speed>0.)
	stage(0)
	game.walk(Vector2.UP,.016)
	var slow=game.move_speed
	for i in 20:game.walk(Vector2.UP,.016)
	check("Movement eases up to speed",game.move_speed>3.9 and slow<1.)
	for i in 10:game.walk(Vector2.ZERO,.016)
	check("Stops settle",game.move_speed<.4)
	game.queue_free()
	quit(1 if errors else 0)
