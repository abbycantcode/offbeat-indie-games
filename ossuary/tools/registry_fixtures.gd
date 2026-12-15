extends "res://../tools/journal_checks.gd"
# Local QA snapshots use the game's real save writer. No shipped profile is touched.
func fixture(label):
	var file=FileAccess.open(OS.get_environment("FIXTURES")+"/"+label+".json",FileAccess.WRITE)
	file.store_string(save())
	file.close()

func run():
	if OS.get_environment("FIXTURES").is_empty():
		quit(2)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	station(2)
	g.choir=true
	g.pos=g.wings[2].points.P
	g.open_panel()
	fixture("registry")
	station(5)
	g.choir=true
	g.unlocked=true
	g.start_boss()
	g.invuln=60.
	fixture("intake")
	for delta in [0,6]:
		g.setup()
		g.stage=6
		g.choir=true
		g.distance=6*192.-.01
		g.reset_leg()
		for i in delta:g.tags.append(i)
		fixture("bank"+str(delta))
	g.queue_free()
	quit()
