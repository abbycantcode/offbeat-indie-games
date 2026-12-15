extends SceneTree
var g
var bad=0
func _initialize():
	call_deferred("run")

func check(label,value):
	print("PASS " if value else "FAIL ",label)
	if not value:bad+=1

func tick(seconds):
	for i in roundi(seconds*60.):
		g._process(1./60.)

func at_station(n):
	g.stage=n
	g.distance=n*192.
	g.reset_leg()
	g.phase="dock"
	g.pos=Vector3(6,0,-3)
	g.populate()
	g.walking=true
	g.yaw=0
	g.pitch=0
	tick(.5)

func run():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	check("Fresh run inventory",g.hp==100 and g.mag==6 and g.reserve==18 and g.meds.is_empty())
	var meds=[]
	for i in 6:
		at_station(i)
		var live=g.foes.filter(func(f):return f.alive)
		check("Station %d population and toughness"%i,live.size()==[2,3,5,6,7,8][i] and live[0].hp==[78,112,142,160,180,198][i])
		meds+=g.stock
	check("Ten distinct draws, seven standard and three full",meds.count(50)==7 and meds.count(100)==3)
	at_station(0)
	var a=g.foes[0]
	var b=g.foes[1]
	a.at=Vector3(6,0,-4.92)
	a.to=a.at
	a.lure=1.8
	g.handle("1")
	tick(.4)
	g.handle("attack")
	tick(.2)
	check("Knife wind-up",a.hp==78 and g.slash>0.)
	g.handle("2")
	check("Swing cannot be swapped out mid-animation",g.weapon==1)
	tick(.34)
	check("First swing staggers",a.hp==2 and a.stun>0.)
	tick(.41)
	g.handle("attack")
	tick(.46)
	check("Knife kill stays local",not a.alive and b.alert<=0 and g.kills==1 and g.arrivals.is_empty())
	at_station(0)
	g.handle("2")
	tick(.4)
	a.at=Vector3(6,0,-8)
	a.to=a.at
	g.handle("attack")
	tick(.05)
	check("Recoil and noise",a.hp==30 and b.alert>0 and g.kick>.2 and g.mag==5)
	tick(.32)
	g.handle("attack")
	tick(.1)
	check("Loud kill schedules another arrival",not a.alive and g.arrivals.size()==2 and g.mag==4 and g.kills==2)
	g.handle("r")
	tick(1.94)
	check("Reload delay",g.busy=="reload" and g.mag==4)
	g.handle("attack")
	tick(.28)
	check("Reload conserves inventory",g.mag==6 and g.reserve==16 and g.busy=="")
	check("Reinforcements emerge",g.foes.filter(func(f):return f.alive).size()==3)
	for i in 4:g.call_pack(true)
	check("Finite first station reinforcements",g.arrivals.size()==1 and g.reinforcements==0)
	at_station(0)
	g.pos=Vector3(9,0,-1)
	a.at=Vector3(9,0,-6)
	g.pitch=-.12
	check("Freight blocks aim",g.target_in_view(false)==null)
	g.handle("jump")
	tick(.33)
	check("Jump gains height",g.altitude>1.3)
	tick(.72)
	check("Jump lands",g.altitude==0 and g.vertical==0.)
	g.handle("jump")
	tick(.36)
	g.walk(Vector2(0,-1),.39)
	tick(.64)
	check("Freight supports the player after a jump",is_equal_approx(g.altitude,1.59) and g.vertical==0.)
	g.walk(Vector2(0,-1),.52)
	tick(.6)
	check("Stepping off freight lands on the platform",g.altitude==0.)
	g.handle("c")
	tick(.33)
	check("Duck lowers camera",g.eye_height<1.16)
	at_station(0)
	g.pos=g.target()+Vector3(0,0,1.)
	g.handle("e")
	check("Station salvage refills reserve",g.reserve==22)
	g.handle("g")
	tick(1.95)
	check("Supply still sealed before two seconds",g.stock.size()==2 and g.meds.is_empty())
	tick(.05)
	check("Only one dose taken at two seconds",g.stock.size()==1 and g.meds.size()==1)
	g.handle("g")
	g.pos+=Vector3.RIGHT*4.
	tick(.1)
	check("Leaving cancels without duplication",g.busy=="" and g.meds.size()==1 and g.stock.size()==1)
	g.pos=g.stations[0].cache.position+Vector3(0,0,1.)
	g.meds=[50,50,100]
	g.handle("g")
	check("Full pouch leaves stock in case",g.busy=="" and g.stock.size()==1)
	g.walking=false
	g.phase="ride"
	g.hp=24
	g.meds=[50]
	g.handle("h")
	tick(1.95)
	check("No healing before two seconds",g.hp==24 and g.meds.size()==1)
	tick(.05)
	check("Standard restores 50 HP",g.hp==74 and g.meds.is_empty())
	g.meds=[100]
	g.handle("h")
	tick(2)
	check("Full restores to cap",g.hp==100 and g.meds.is_empty())
	g.meds=[50,100]
	g.handle("h")
	check("No waste at full health",g.busy=="" and g.meds.size()==2)
	g.hp=20
	g.handle("h")
	check("Full dose selected when critically injured",g.dose==100)
	tick(.4)
	g.handle("h")
	check("Cancelling returns the unused dose",g.busy=="" and g.meds.size()==2 and g.hp==20)
	g.hp=40
	g.meds=[50,100]
	g.save_leg()
	g.walking=true
	g.damage(50)
	check("Player death independent of hull",g.phase=="dead" and g.hull==100 and g.hp==0)
	g.retry()
	check("Retry keeps collected doses",g.meds==[50,100] and g.hp>0)
	g.queue_free()
	quit(1 if bad else 0)
