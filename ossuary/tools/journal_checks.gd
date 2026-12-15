extends SceneTree
var g
var errors=0

func _initialize():call_deferred("run")

func check(label,ok):
	print("PASS " if ok else "FAIL ",label)
	if not ok:errors+=1

func save():
	return JSON.stringify(g.journal_data(),"",false,true)

func resume_snapshot(text):
	g.setup()
	return g.restore_journal(JSON.parse_string(text))

func station(i):
	g.setup()
	g.stage=i
	g.distance=i*192.
	g.reset_leg()
	g.save_leg()
	g.phase="dock"
	g.populate()
	g.walking=true
	g.online=true
	g.released=true
	g.has_fuse=true
	g.pos=g.wings[i].points.S
	g.wing_tick(.1)
	g.pursuit(.1)

func run():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	check("Reject version mismatch",not g.restore_journal({"version":2}))
	g.distance=-88.713
	g.aux=true
	g.throttle=true
	g.charge=15.3
	g.fuel=.27
	g.hp=11
	g.cans=0
	g.hull=8.1
	check("In-transit snapshot",resume_snapshot(save()))
	check("No retry bonus",g.cans==0 and g.hp==11 and g.fuel==.27 and g.charge==15.3 and g.hull==8.1)
	check("Train stopped at same point",g.distance==-88.713 and not g.aux and not g.throttle and g.speed==0.)
	for i in 6:
		station(i)
		var original=g.pharmacy.duplicate()
		var walls=g.journal_data().walls
		g.meds=[100,50]
		g.stock.pop_front()
		var left=g.stock.size()
		g.mag=1
		g.pair=true
		g.reserve=17
		g.weapon=3 if i>=2 else 1
		if i>=2:
			g.choir_mag=7
			g.choir_stock=9
		g.cans=0
		g.hp=29
		g.kills=3
		g.scrap=4
		g.take("A")
		g.take("F")
		g.take("T")
		if i==3:g.take("K")
		g.torch_cell=12.345
		g.folds[0].hp=11
		g.foes[0].alive=false
		g.hosts[i][1].spent=true
		g.exposure=3.4
		g.ticks=3
		g.open_panel()
		g.handle_panel("pin0")
		var puzzle=g.panel_values.duplicate()
		var wanted=g.pos
		check("Wing "+str(i+1)+" loads",resume_snapshot(save()))
		check("Position, lamps and syringe order",g.inside() and g.pos==wanted and g.torch_cell==12.345 and g.pharmacy==original and g.meds==[100,50] and g.stock.size()==left)
		check("Inventory and equipped slot",g.hp==29 and g.mag==1 and g.pair and g.reserve==27 and g.scrap==5 and g.cans==2 and g.kills==3 and g.weapon==(3 if i>=2 else 1))
		check("Choir progress",g.choir==(i>=2) and (i<2 or g.choir_mag==7 and g.choir_stock==39))
		check("Search and spent cases",g.tags==[i] and g.protection==2 and not g.wings[i].items.A.visible and not g.stations[i].cache.visible and g.case_model.visible==(left>0))
		check("Threats and sleepers",not g.foes[0].alive and g.folds[0].alive and g.folds[0].hp==11 and g.journal_data().walls==walls and g.ticks==3 and not g.hosts[i][1].mesh.visible)
		check("Puzzle",g.solving and g.panel_values==puzzle and (i!=3 or g.chart.length()==4))
		if i==2:
			var old=JSON.parse_string(save())
			old.erase("registry")
			old.panel_values=[2,0,1,2]
			check("Prior registry save resets only wheels",resume_snapshot(JSON.stringify(old)) and g.solving and g.panel_values==g.INITIAL_WHEELS and g.tags==[2] and g.hp==29)
			old.unlocked=true
			check("Prior completed terminal remains cleared",resume_snapshot(JSON.stringify(old)) and g.unlocked and g.panel_values==g.FILE_NUMBER)
		g.handle_panel("leave")
		g._process(.016)
		g.retry()
		check("Loaded retry undoes loot and preserves roll",g.tags==[] and g.hp==100 and g.phase=="ride" and g.pharmacy==original and g.journal_data().walls==walls)
	station(2)
	g.weapon=3
	g.choir_mag=9
	g.choir_stock=4
	g.start_job("reload",2.62)
	g.job_tick(1.)
	check("Reload in progress",resume_snapshot(save()) and g.job==1. and g.choir_mag==9)
	g.job_tick(1.63)
	check("Partial reserve consumed once",g.choir_mag==13 and g.choir_stock==0)
	g.damage(101)
	check("Death resumes the retry point",resume_snapshot(save()) and g.phase=="ride" and g.hp>0 and g.stage==2)
	station(5)
	g.unlocked=true
	g.weapon=3
	g.start_boss()
	g.hp=31
	g.choir_mag=6
	g.mother.hp=443
	g.ward_phase=2
	g.phase_lock=1.
	g.begin_attack("Spores")
	check("Intake Hall carries health on both sides",resume_snapshot(save()) and g.hp==31 and g.choir_mag==6 and g.ward_phase==2 and g.mother.hp==443 and g.stain.visible and g.boss_active)
	g._process(.016)
	g.damage(50)
	check("Intake Hall retry",resume_snapshot(save()) and g.boss_active and g.hp==100 and g.weapon==3 and g.choir_mag==30)
	g.phase_lock=0.
	g.ward_phase=3
	g.impact(g.mother,9999,false)
	check("Boss kill persists",resume_snapshot(save()) and g.boss_down and not g.mother.body.visible and not g.gate.visible)
	g.stage=6
	g.walking=false
	g.reset_leg()
	g.save_leg()
	check("Final leg",resume_snapshot(save()) and g.stage==6 and g.phase=="ride")
	quit(1 if errors else 0)
