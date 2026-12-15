extends "res://slough.gd"

# The in-memory death checkpoint has resource floors. Continuing a living
# journey uses this separate, exact snapshot and never calls save_leg().
const SAVE_FIELDS=[
	"phase","stage","distance","hull","charge","fuel","cans","scrap","hp","weapon","choir",
	"choir_mag","choir_stock","mag","reserve","pair","meds","pharmacy","stock","kills",
	"checkpoint","saved_tags","stored_cell","tags","torch_cell","lamp_on","chosen_lamp","weak",
	"walking","yaw","pitch","crouch","altitude","vertical","eye_height","tide","noise",
	"has_fuse","online","released","visited","recovered","chart","unlocked","solving",
	"panel_values","panel_feedback","nested","reserve_used","arrivals","reinforcements",
	"growth_clock","growth_stage","protection","exposure","ticks","combat_t","attack_cd",
	"next_pulse","busy","job","duration","dose","reload_click","alert_cd","invuln",
	"boss_active","boss_down","arena_inside","retry_boss","arena_pack","fight_time",
	"ward_phase","cycle","phase_lock","replenish","attack_name","warned","flashed","wave_at"]
const INTEGER_FIELDS=["stage","cans","scrap","hp","weapon","choir_mag","choir_stock","mag",
	"reserve","kills","reinforcements","protection","ticks","dose","ward_phase"]
const ACTOR_FIELDS=["big","hp","limit","size","turn","rise","lure","alert","wind","recover","stun","step",
	"home","dose","dazzle","hiding","wait","roam"]
var save_hook
var save_timer=0.
var writing=false

func install_journal():
	save_hook=JavaScriptBridge.create_callback(_manual_save)
	web.saveNow=save_hook

func _manual_save(_args):
	if writing and phase in ["ride","dock"]:write_journal()

func tick_journal(dt,acted):
	if not web or not writing:return
	save_timer-=dt
	if phase=="won":
		writing=false
		web.finishRun()
	elif phase=="dead" or acted or save_timer<=0. or not event_queue.is_empty() and (
			"hurt" in event_queue or "report" in event_queue or "choir" in event_queue or
			"mend" in event_queue or "click" in event_queue or "lever" in event_queue or
			"collapse" in event_queue or "crack" in event_queue or "split" in event_queue):
		write_journal()
		if phase=="dead":writing=false

func write_journal():
	save_timer=1.
	web.record(JSON.stringify(journal_data(),"",false,true))

func coords(v):
	return [v.x,v.y,v.z]

func point(a):
	return Vector3(a[0],a[1],a[2])

func actor_data(pool):
	var rows=[]
	for f in pool:
		if not f.alive:
			rows.append(null)
			continue
		var row={"at":coords(f.at),"to":coords(f.to)}
		if f.has("den"):row.den=coords(f.den)
		for key in ACTOR_FIELDS:
			if f.has(key):row[key]=f[key]
		rows.append(row)
	return rows

func journal_data():
	var d={"version":1,"registry":true,"name":NAMES[stage],"position":coords(pos),"map":[],"walls":[],
		"patches":[],"mother":mother.hp,"spores":coords(spore_mark),"pulse":coords(shock.position)}
	for key in SAVE_FIELDS:d[key]=get(key)
	for cell in seen:d.map.append([cell.x,cell.y])
	for batch in hosts:
		d.walls.append(batch.map(func(h):return h.slot))
	if stage<TERMINUS:
		for h in hosts[stage]:d.patches.append([h.spent,h.age,h.dose])
	if phase=="dock" or phase=="dead" and walking:
		d.platform=actor_data(foes)
		d.indoor=actor_data(folds)
	return d

func restore_actors(rows,pool,indoor):
	for i in rows.size():
		var row=rows[i]
		var f=pool[i]
		if row==null:
			f.alive=false
			f.body.hide()
			continue
		if indoor:init_fold(i,point(row.den),false)
		else:spawn(f,point(row.at),false,false,row.big)
		f.at=point(row.at)
		f.to=point(row.to)
		f.route=f.at
		f.plan=0.
		for key in ACTOR_FIELDS:
			if row.has(key):f[key]=row[key]
		f.hp=int(f.hp)
		f.limit=int(f.limit)
		animate_actor(f,0.,0.)
		if indoor:f.body.visible=inside() and not arena_inside

func valid_journal(d):
	if not d is Dictionary or d.get("version")!=1:return false
	for key in SAVE_FIELDS:
		if not d.has(key):return false
	if d.phase not in ["ride","dock","dead"] or d.stage<0 or d.stage>TERMINUS:return false
	if d.stage==TERMINUS and (d.walking or d.phase=="dock"):return false
	if int(d.weapon) not in [0,1,3] or d.choir!=(d.stage>=2) or (d.weapon==3 and not d.choir):return false
	if d.pharmacy.size()!=10 or d.walls.size()!=hosts.size() or d.position.size()!=3:return false
	if d.phase=="dock" and (d.platform.size()!=foes.size() or d.indoor.size()!=folds.size()):return false
	for i in hosts.size():
		if d.walls[i].size()!=hosts[i].size():return false
		for slot in d.walls[i]:
			if slot!=-1 and (slot<6 or slot>=folds.size()):return false
	return true

func restore_journal(d):
	if not valid_journal(d):return false
	# JSON numbers return as floats. Restore integer types for indexing,
	# equipment comparisons and the separate checkpoint used after death.
	for key in INTEGER_FIELDS:d[key]=int(d[key])
	for key in ["station","cans","scrap","hp","weapon","rounds","stock","mag","reserve","kills"]:
		d.checkpoint[key]=int(d.checkpoint[key])
	for key in ["tags","saved_tags","pharmacy","meds","stock","panel_values"]:
		d[key]=d[key].map(func(n):return int(n))
	d.checkpoint.meds=d.checkpoint.meds.map(func(n):return int(n))
	if d.retry_boss:
		for key in ["slot","mag","reserve","stock","kills"]:d.arena_pack[key]=int(d.arena_pack[key])
		d.arena_pack.meds=d.arena_pack.meds.map(func(n):return int(n))
	for i in hosts.size():
		for j in hosts[i].size():hosts[i][j].slot=int(d.walls[i][j])
	stage=d.stage
	# Preserve the journey and solved state when resuming a pre-registry save.
	if stage==2 and d.solving and (not d.get("registry",false) or d.panel_values.size()!=3):
		d.panel_values=(FILE_NUMBER if d.unlocked else INITIAL_WHEELS).duplicate()
		d.panel_feedback="Circuit live" if d.unlocked else ""
	distance=d.distance
	pharmacy=d.pharmacy
	reset_leg()
	if d.phase=="dock":populate()
	for key in SAVE_FIELDS:set(key,d[key])
	pos=point(d.position)
	seen=[]
	for cell in d.map:seen.append(Vector2i(int(cell[0]),int(cell[1])))
	if phase=="dead" and not retry_boss:
		retry()
		return true
	# Open doors, spent hosts and empty cases must match the inventory.
	if stage<TERMINUS and walking:
		var wing=wings[stage]
		wing.root.show()
		door_rise=1. if online else 0.
		wing.door.visible=not online
		stations[stage].cache.visible=not has_fuse
		case_model.visible=has_fuse and not stock.is_empty()
		for token in wing.items:wing.items[token].visible=not (token in recovered or token=="P" and unlocked and not solving)
		for j in d.patches.size():
			var h=hosts[stage][j]
			var patch=d.patches[j]
			h.spent=patch[0]
			h.age=patch[1]
			h.dose=patch[2]
			h.mesh.visible=not h.spent
			if h.age>0.:h.mesh.material_override=splitting
		if stage==5 and unlocked:
			arena.show()
			gate.position.y=0. if arena_inside else 4.42
			gate.visible=not boss_down
			mother.body.visible=boss_active
			mother.alive=boss_active
			mother.hp=int(d.mother)
			kill_timer=0.
			spore_mark=point(d.spores)
			stain.position=spore_mark+Vector3.UP*.046
			shock.position=point(d.pulse)
			shock.visible=warned and attack_name=="Pulse"
			stain.visible=warned and attack_name=="Spores"
	if phase=="dead":
		retry()
		return true
	if phase=="dock":
		restore_actors(d.platform,foes,false)
		restore_actors(d.indoor,folds,true)
	# Resume at rest with a short window to get oriented, even if the phone
	# was locked during an attack. No time elapses while the game is closed.
	invuln=maxf(invuln,1.8)
	graze=1.8
	noise=0. if phase=="ride" else noise
	event_queue.clear()
	say("Journey restored  /  "+NAMES[stage],1.8)
	return true
