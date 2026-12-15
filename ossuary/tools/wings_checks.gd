extends SceneTree

var game
var failures=0

func _initialize():
	call_deferred("run")

func check(title,valid):
	print("PASS " if valid else "FAIL ",title)
	if not valid:failures+=1

func advance(seconds):
	for i in roundi(seconds*60.):game._process(1./60.)

func arrive(n):
	game.stage=n
	game.distance=n*192.
	game.reset_leg()
	game.phase="dock"
	game.populate()
	game.walking=true
	game.has_fuse=true
	game.released=true
	game.pos=game.stations[n].switch.position+Vector3.BACK
	advance(.45)
	game.handle("e")
	advance(.7)

func reach(where):
	game.pos=where+Vector3.BACK
	advance(.34)
	game.handle("e")

func run():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	for i in 6:
		arrive(i)
		var wing=game.wings[i]
		var level=game.Plan.WINGS[i]+" / "
		check(level+"power opens shutter",game.online and not wing.door.visible)
		reach(Vector3(1.7,0,.14))
		check(level+"cab interlock",game.walking and game.phase=="dock")
		var queue=[Vector2i(3,0)]
		var cells=[]
		while queue:
			var at=queue.pop_back()
			if not game.passable(at) or at in cells or at.y<0:continue
			cells.append(at)
			for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.UP]:
				queue.append(at+d)
		var connected=true
		for pt in wing.points.values():
			if game.cell_at(pt) not in cells:connected=false
		check(level+"all destinations reachable",connected)
		check(level+"entry walls solid",not game.safe_point(wing.points.S+Vector3.RIGHT*2.))
		var ammo=game.reserve
		reach(wing.points.A)
		reach(wing.points.A)
		check(level+"only one supply drop",game.reserve==ammo+10)
		check(level+"indoor track culling",wing.root.visible and not game.rail_shown and game.outdoor_rail.size()>50 and game.outdoor_rail.all(func(n):return not n.visible))
		game.tide=.69
		game.charge=40.
		reach(wing.points.F)
		check(level+"filter restores air and power",game.tide<.3 and game.charge==66.)
		reach(wing.points.T)
		check(level+"crew record",game.tags.size()==i+1 and game.log_clock>0.)
		var codes=[[1,3],[0,0,1],[0,0,0,1,2,2,2],[],[1,2,3],[0,0,2]]
		if i==3:
			reach(wing.points.P)
			check("No ward code bypass",not game.solving and game.next_token()=="K")
			reach(wing.points.K)
			for key in game.chart:codes[3].append(int(key)-1)
		reach(wing.points.P)
		var air=game.tide
		advance(1.)
		check(level+"console suspends exposure",game.solving and game.tide==air)
		if i==2:
			game.handle("pin0")
			check("Registry increments only the selected wheel",game.panel_values==[8,8,0])
			game.handle("pin0")
			game.handle("pin0")
			check("Registry wraps and stays locked",game.panel_values==[0,8,0] and not game.unlocked)
			game.handle("reset")
			check("Registry reset",game.panel_values==game.INITIAL_WHEELS)
		if i==3:
			game.handle("pin"+str((codes[i][0]+1)%3))
			check(level+"wrong order clears input",game.panel_values.is_empty() and game.panel_feedback!="")
		game.handle("reset")
		game.handle("leave")
		check(level+"disconnect leaves lock intact",not game.solving and not game.unlocked)
		reach(wing.points.P)
		for pin in codes[i]:game.handle("pin"+str(pin))
		game.handle("ok")
		check(level+"accepted solution",not game.solving and game.unlocked)
		if i<5:
			reach(Vector3(1.7,0,.14))
			advance(.05)
			check(level+"departure",not game.walking and game.stage==i+1 and game.rail_shown and not wing.root.visible)
	var last=game.wings[5]
	reach(Vector3(1.7,0,.14))
	check("Cannot escape after kiln alone",game.phase=="dock" and game.walking)
	reach(last.points.X)
	check("Checkpoint starts with supplies",game.boss_active and game.hp==100 and game.reserve>=32)
	game.impact(game.mother,1200,false)
	check("Shell blocks damage",game.mother.hp==1080)
	advance(2.1)
	game.impact(game.mother,1200,false)
	check("First phase cannot be skipped",game.mother.hp==720 and game.ward_phase==2)
	advance(2.)
	check("Standing in spores takes damage",game.hp==76)
	game.invuln=0.
	game.deal_boss(110)
	check("Intake Hall death",game.phase=="dead")
	game.retry()
	check("Retry at the intake hall",game.boss_active and game.hp==100 and game.mother.hp==1080 and game.tags.size()==6)
	advance(2.)
	game.impact(game.mother,400,false)
	game.pos.x+=4.1
	advance(2.32)
	check("Sidestepping evades spores",game.hp==100)
	game.impact(game.mother,400,false)
	check("Third phase begins with pulse",game.attack_name=="Pulse" and game.mother.hp==360)
	advance(1.02)
	game.handle("jump")
	advance(1.26)
	check("Jump evades ring",game.hp==100)
	game.impact(game.mother,400,false)
	check("Boss defeat unseals gate",game.boss_down and not game.boss_active and not game.gate.visible)
	game.pos=game.arena_entry+Vector3.FORWARD*.01
	game.pos=game.legal(game.pos+Vector3.BACK*.06)
	check("Arena can be left",not game.arena_inside)
	reach(Vector3(1.7,0,.14))
	advance(.55)
	game.handle("e")
	advance(23.)
	check("All six tags change ending",game.phase=="won" and "six names" in game.note)
	game.queue_free()
	quit(1 if failures else 0)
