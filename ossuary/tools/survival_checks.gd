extends SceneTree
## Isolated simulation checks. Browser tests use the exported release with no hooks.
var game
var failures=0
func _initialize():
	call_deferred("run")
func check(label, truth):
	print("PASS " if truth else "FAIL ",label)
	if not truth:
		failures+=1
func advance(seconds):
	for _i in roundi(seconds*30):
		game._process(1./30.)
func run():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	check("closed monorail",game.rail(0.).origin.distance_to(game.rail(1344.).origin)<.001)
	advance(72)
	check("idle rail overgrown",game.growth[0].visible and game.beds[0].position.y>10.)
	advance(42)
	check("exposure kills",game.phase=="dead" and game.hull==0.)
	game.retry()
	check("checkpoint restores run", game.hull==100 and game.tide==0 and game.stage==0)
	game.handle("f")
	advance(7)
	check("auxiliary power calls Cantor","cantor" in game.event_queue and game.charge>90 and game.fuel<2)
	advance(5)
	check("prolonged noise damages hull", game.hull<100)
	game.handle("f")
	var noise=game.noise
	advance(4)
	check("battery reduces noise",game.noise<noise)
	game.handle("e")
	advance(20)
	check("station stop",game.phase=="dock" and not game.walking)
	game.handle("e")
	advance(.4)
	game.handle("e")
	check("no distant loot",game.walking and not game.has_fuse)
	var actor=game.foes[0]
	actor.at=game.pos+Vector3(4,0,0)
	actor.lure=0.
	actor.alert=0.
	game.handle("c")
	game.walk(Vector2(0,-1),.03)
	check("sneak passes quietly",actor.alert<=0.)
	game.handle("c")
	game.walk(Vector2(0,-1),.62)
	check("footstep attracts Listener",actor.alert>0.)
	game.handle("p")
	check("lure overrides last noise",actor.alert<=0 and actor.lure>5 and game.cans==1)
	advance(.4)
	game.pos=game.target()+Vector3(0,0,1.)
	game.handle("e")
	check("case contains fuse and supplies",game.has_fuse and game.scrap==1 and game.cans==2 and game.fuel>2)
	game.pos=game.target()+Vector3(0,0,1.)
	advance(.4)
	game.handle("e")
	check("relay powered",game.online)
	game.pos=game.target()+Vector3.BACK
	advance(.4)
	game.handle("e")
	for key in ["pin1","pin3","ok"]:game.handle(key)
	check("pumps balanced",game.unlocked and not game.solving)
	game.pos=game.wings[0].origin+Vector3.BACK
	game.pos=game.target()+Vector3(.6,0,0)
	advance(.4)
	game.handle("e")
	check("boarding saves leg",game.stage==1 and game.phase=="ride")
	game.handle("r")
	check("patch consumes scrap",game.scrap==0 and game.hull>90.)
	game.handle("f")
	advance(26)
	check("Cantor kills",game.phase=="dead" and "Cantor" in game.note)
	game.retry()
	check("retry starts at restored station",game.phase=="ride" and game.distance==0 and game.stage==1 and game.hull>0.)
	game.queue_free()
	quit(1 if failures else 0)
