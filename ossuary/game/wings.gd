extends "res://station.gd"

const Plan=preload("res://plans.gd")
const CELL=Plan.STEP
const TAGS=["OREN • Pump crew","SAVA • Millwright","IRIS • Registrar","NOA • Night nurse","MIRA • Gardener","VALE • Conductor"]
const RECORDS=["We sealed the drains. It came up through the taps.","The line kept running for eleven days without us.","I kept a copy of every name. Check the backs of the cards.","I left the last bed empty for Vale.","I planted mint here. Everything smells like copper.","If you made it this far, carry our names home."]
const ACTIVITIES=["Balance the pumps","Align the gears","Find the burial record","Unlock isolation","Light the nursery","Cool the kiln"]
const STOCK={"A":"Supplies","F":"Air filter","T":"Crew tag","K":"Ward chart"}
var wings=[]
var tags=[]
var saved_tags=[]
var recovered=[]
var unlocked=false
var solving=false
var panel_values=[]
var chart=""
var seen=[]
var visited=false
var tag_note=""
var log_clock=0.
const FILE_NUMBER=[0,9,3]
const INITIAL_WHEELS=[7,8,0]
var panel_feedback=""
var door_rise=0.
var arena_entry=Vector3.ZERO
var boss_active=false
var boss_down=false
var retry_boss=false
var arena_inside=false
var arena_pack={}
var mother={}
var attack_name=""
var fight_time=0.
var wave_at=0.
var ward_phase=0
var cycle=0
var phase_lock=0.
var spore_mark=Vector3.ZERO
var warned=false
var flashed=false
var replenish=0.
var kill_timer=0.
var arena
var petal_nodes=[]
var heart
var shock
var stain
var gate
var tendril_light
var wash
var boss_y=0.
var boss_x=0.

func plaque(parent,text_value,point,size,shade,flip=false):
	var label=Label3D.new()
	parent.add_child(label)
	label.text=text_value
	label.double_sided=false
	label.position=point
	label.pixel_size=size
	label.font_size=48
	label.outline_size=11
	label.modulate=shade
	if flip:label.rotation.y=PI
	label.visibility_range_end=28.
	return label

func bay(i,u,v):
	return Vector3(Plan.ORIGIN[i]+(u-3)*CELL,0,-DEPTH[i]-(v+.5)*CELL)

func build_halls():
	for i in TERMINUS:
		var root=Node3D.new()
		stations[i].node.add_child(root)
		root.hide()
		var origin=Vector3(Plan.ORIGIN[i],0,-DEPTH[i])
		var shell=model("Wing"+str(i),root,origin)
		var shutter=model("Shutter",root,origin)
		var tint=[Vector3(.07,.55,.54),Vector3(.78,.38,.04),Vector3(.74,.29,.07),Vector3(.08,.51,.69),Vector3(.21,.58,.16),Vector3(.89,.14,.037)][i]
		plaque(root,"0"+str(i+1)+"   /   "+Plan.WINGS[i].to_upper(),origin+Vector3(0,4.3,.468),.009,Color("ffdc99"))
		plaque(root,"PLATFORM",origin+Vector3(0,4.3,-.394),.009,Color("a2fddc"),true)
		glow(root,origin+Vector3(0,3.58,.45),Vector3(.15,.78,.56),5.)
		var items={}
		var signs=[]
		var points={}
		var grid=Plan.MAPS[i]
		for v in grid.size():
			for u in grid[v].length():
				var token=grid[v][u]
				if token=="#":continue
				var loc=bay(i,u,v)
				if token in STOCK:
					# Tuck crates against a wall to keep the centre of a crossing open.
					for offset in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.UP]:
						var j=v+offset.y
						var k=u+offset.x
						if j<0 or j>=grid.size() or k<0 or k>=7 or grid[j][k]=="#":
							loc+=Vector3(offset.x,0,-offset.y)*1.22
							break
				if token!=".":points[token]=loc
				if token in ["S","X","P"] or ((u+v)%2==1 and v<=1):
					glow(root,loc+Vector3.UP*3.92,tint,5.7)
				if token in STOCK or token=="P":
					var terminal=token=="P"
					var obj=model("Operator" if terminal else "Salvage",root,loc)
					if token in ["A","F","T","K"]:obj.rotation.y=PI*.22
					var label=ACTIVITIES[i] if terminal else STOCK[token]
					var sign=plaque(obj,label.to_upper(),Vector3(0,2.76 if terminal else 1.57,0),.006,Color("ffdb9b" if terminal else "96ffdd"))
					sign.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
					signs.append(sign)
					glow(obj,Vector3(0,2.22 if terminal else .98,.12),Vector3(.84,.35,.06) if terminal else Vector3(.04,.68,.51),3.45)
					items[token]=obj
		wings.append({"root":root,"deck":shell,"door":shutter,"points":points,"items":items,"signs":signs,"origin":origin})
		if i==5:
			arena_entry=points.X+Vector3.FORWARD*CELL*.5
			construct_arena(root)
		if i in [0,1,5]:
			var rotor=model("Turbine",root,Vector3(WIDTH[i]-2.21,3.11,-DEPTH[i]+.52))
			fans.append(rotor)

func setup():
	tags=[]
	retry_boss=false
	super.setup()

func save_leg():
	saved_tags=tags.duplicate()
	super.save_leg()

func retry():
	if retry_boss:
		hp=100
		mag=arena_pack.mag
		pair=arena_pack.pair
		reserve=arena_pack.reserve
		meds=arena_pack.meds.duplicate()
		kills=arena_pack.kills
		phase="dock"
		walking=true
		start_boss()
		return
	tags=saved_tags.duplicate()
	super.retry()

func reset_station():
	super.reset_station()
	recovered=[]
	seen=[]
	visited=false
	unlocked=false
	solving=false
	panel_values=[]
	tag_note=""
	log_clock=0.
	door_rise=0.
	chart=""
	arena_inside=false
	boss_active=false
	retry_boss=false
	boss_down=false
	if wings.is_empty():return
	arena.hide()
	gate.show()
	gate.position.y=0.
	for wing in wings:
		wing.root.hide()
		wing.door.position.y=0.
		wing.door.show()
		for sign in wing.signs:
			sign.show()
			sign.scale=Vector3.ONE
		for obj in wing.items.values():obj.show()

func inside():
	return walking and stage<TERMINUS and pos.z < -DEPTH[stage]

func cell_at(p):
	return Vector2i(roundi((p.x-Plan.ORIGIN[stage])/CELL)+3,floori((-p.z-DEPTH[stage])/CELL))

func passable(c):
	if c.y==-1:return c.x==3
	var map=Plan.MAPS[stage]
	return c.y>=0 and c.y<map.size() and c.x>=0 and c.x<7 and map[c.y][c.x]!="#"

func safe_point(p):
	var c=cell_at(p)
	if not passable(c):return false
	var step=.465
	for x in [-step,step]:
		for z in [-step,step]:
			if not passable(cell_at(p+Vector3(x,0,z))):return false
	return true

func legal(p,enemy=false):
	if enemy or stage==TERMINUS:return super.legal(p,enemy)
	var z0=-DEPTH[stage]
	var gate_x=Plan.ORIGIN[stage]
	if arena_inside:
		if boss_down and p.z>arena_entry.z-.69 and absf(p.x-arena_entry.x)<1.7:
			if p.z>arena_entry.z:arena_inside=false
			return p
		p.x=clampf(p.x,arena_entry.x-9.54,arena_entry.x+9.54)
		p.z=clampf(p.z,arena_entry.z-20.73,arena_entry.z-.7)
		return p
	if online and p.z<z0+.92:
		if p.z>=z0 and absf(p.x-gate_x)<1.62:return p
		if p.z<z0 or inside():
			var slide=pos
			var q=Vector3(p.x,0,pos.z)
			if safe_point(q):slide.x=p.x
			q=Vector3(slide.x,0,p.z)
			if safe_point(q):slide.z=p.z
			if stage==5:
				slide.z=maxf(slide.z,arena_entry.z+.54)
			for token in wings[stage].items:
				var item=wings[stage].items[token]
				if item.visible and slide.distance_to(item.position)<.873:
					slide=item.position+(slide-item.position).normalized()*.873
			return slide
	return super.legal(p,enemy)

func next_token():
	if not unlocked:
		if stage==3 and chart=="":return "K"
		return "P"
	if stage==5 and not boss_down:return "X"
	return "S"

func target():
	if not walking or not online:return super.target()
	if boss_active:return mother.at
	if arena_inside:return arena_entry+Vector3.BACK*1.9
	var token=next_token()
	if token=="S":
		if not inside():return super.target()
		return wings[stage].origin+Vector3.BACK*1.7
	return wings[stage].points[token]

# Only guide to visible corners. The shortest route is recomputed on each HUD update.
func guide():
	var goal=target()
	if not online or boss_active or arena_inside:return goal
	var threshold=wings[stage].origin
	if not inside():
		if next_token()=="S":return goal
		if absf(pos.x-threshold.x)>1.34 or pos.z>threshold.z+2.6:return threshold+Vector3.BACK*1.37
		return wings[stage].points.S
	return bay_waypoint(pos,goal)

func bay_waypoint(start_at,goal):
	var start=cell_at(start_at)
	var end=cell_at(goal)
	if start==end:return goal
	var queue=[start]
	var prev={start:start}
	var cursor=0
	while cursor<queue.size() and not prev.has(end):
		var at=queue[cursor]
		cursor+=1
		for d in [Vector2i.DOWN,Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP]:
			var n=at+d
			if passable(n) and not prev.has(n):
				prev[n]=at
				queue.append(n)
	if not prev.has(end):return goal
	var n=end
	while n!=start:
		var point=goal if n==end else bay(stage,n.x,n.y)
		var good=true
		for s in range(1,17):
			if not safe_point(start_at.lerp(point,s/16.)):
				good=false
				break
		if good or prev[n]==start:return point
		n=prev[n]
	return goal

func closest_item():
	if not inside() or arena_inside:return ""
	var chosen=""
	var best=2.45
	for token in wings[stage].items:
		if token in recovered or (token=="P" and unlocked):continue
		var d=pos.distance_to(wings[stage].points[token])
		if d<best:
			best=d
			chosen=token
	return chosen

func take(token):
	recovered.append(token)
	wings[stage].items[token].hide()
	snd("lever")
	match token:
		"A":
			reserve+=10
			cans+=2
			scrap+=1
			say("+10 rounds   /   +2 lures   /   +1 scrap",2.5)
		"F":
			tide=maxf(0.,tide-.45)
			charge=minf(100.,charge+26.)
			fuel+=1.
			say("Air flushed   /   +26% cell   /   +1 coal",2.7)
		"T":
			if not stage in tags:tags.append(stage)
			tag_note=TAGS[stage]+"    /    "+RECORDS[stage]
			log_clock=6.5
			say("Crew tag   "+str(tags.size())+" / 6",1.8)
		"K":
			chart=["3142","2431","4123","1324"][rng.randi_range(0,3)]
			tag_note="Bed order   "+chart[0]+" — "+chart[1]+" — "+chart[2]+" — "+chart[3]
			log_clock=10.
			say("Night chart filed",1.4)

func handle(act):
	if solving:
		handle_panel(act)
		return
	if act=="e" and walking and phase=="dock" and online:
		if cooldown>0. or busy!="" or slash>0. or next_pulse>0.:return
		cooldown=.27
		var token=closest_item()
		if token=="P":
			if stage==3 and chart=="":say("Find the ward chart first.")
			else:open_panel()
			return
		if token!="":
			take(token)
			return
		if stage==5 and unlocked and not boss_down and not boss_active and pos.distance_to(wings[stage].points.X)<=2.35:
			start_boss()
			return
		if not unlocked or (stage==5 and not boss_down):
			say("Follow the service lights",1.15)
			return
		if inside() or pos.distance_to(super.target())>2.24:return
		cooldown=0.
	var was_online=online
	super.handle(act)
	if walking and not was_online and online:
		say(Plan.WINGS[stage]+" open  /  Follow the light",2.5)
		for f in foes:
			if f.alive:
				f.alert=0.
				f.lure=4.8
				f.to=Vector3(4.,0,1.)

func target_in_view(close):
	if boss_active:return boss_target(close)
	if arena_inside:return null
	return super.target_in_view(close)

func wing_tick(dt):
	# Service bays are a separate playable interior. Their sealed walls can
	# overlap the bend of the viaduct, which is only drawn outside.
	wings[stage].root.show()
	log_clock=maxf(0.,log_clock-dt)
	if online:
		door_rise=move_toward(door_rise,1.,dt*1.6)
		wings[stage].door.position.y=4.25*smoothstep(.0,1.,door_rise)
		wings[stage].door.visible=door_rise<1.
	if inside():
		if not visited:
			visited=true
			snd("seal")
			say("Light wakes the walls  /  Keep clear of roots" if stage==0 else "Keep low  /  They hear the cases open",2.7)
		if not arena_inside:
			# Preserve a legible size at arm's length without obscuring the prop.
			for sign in wings[stage].signs:
				var metres=pos.distance_to(sign.get_parent().position)
				sign.scale=Vector3.ONE*clampf(metres/5.2,.14,1.)
				sign.visible=metres>1.45
			var c=cell_at(pos)
			for v in [c,c+Vector2i.UP,c+Vector2i.RIGHT,c+Vector2i.LEFT,c+Vector2i.DOWN]:
				if passable(v) and v.y>=0 and not v in seen:seen.append(v)
		if stage==5 and unlocked and not boss_active:
			arena.show()
			gate.position.y=move_toward(gate.position.y,4.42,dt*4.2)
	if boss_active:boss_tick(dt)
	if boss_down and kill_timer>0.:
		kill_timer=maxf(0.,kill_timer-dt)
		mother.body.position.y=-7.+10.56*kill_timer/2.26
		mother.body.rotation.z+=dt*.62
		mother.body.visible=kill_timer>0.

func add_wing_state(state):
	var zone=inside()
	var search=closest_item()
	var token=next_token() if walking and online else ""
	if walking and online:
		var action=""
		var goal="Return to the cab"
		if boss_active:goal="Kill the Kiln Host"
		elif arena_inside:goal="Exit the intake hall"
		elif token=="P":goal=ACTIVITIES[stage]
		elif token=="K":goal="Find the ward chart"
		elif token=="X":
			goal="Enter the intake hall"
			if pos.distance_to(target())<2.35:action="Face the Kiln Host"
		elif not zone and pos.distance_to(target())<=2.24:action="Board"
		if search!="":action="Operate" if search=="P" else STOCK[search]
		state.action=action
		state.goal=goal
	state.merge({"interior":zone,"room":("Intake Hall" if arena_inside else Plan.WINGS[stage]) if zone else "",
		"panel":solving,"values":panel_values,"file_number":FILE_NUMBER,"chart":chart,"feedback":panel_feedback,
		"found":recovered.size()-int("K" in recovered),"tags":tags.size(),"memo":tag_note if log_clock>0. else "",
		"token":token,"loot":search,"cleared":unlocked,"boss":boss_active,"slain":boss_down,"inArena":arena_inside,
		"bossHP":mother.hp,"maxBoss":mother.limit,"attack":attack_name,"cycle":ward_phase,
		"warn":warned,"open":boss_active and phase_lock<=0.})
	if boss_active:
		# The pulse reaches a distant player later than one next to the host.
		var gap=pos.distance_to(shock.position+arena_entry)
		var eta=phase_lock-1.56+maxf(0.,gap-1.)/16.5 if attack_name=="Pulse" else phase_lock-.53
		state.impactIn=0. if flashed else maxf(0.,eta)
		state.safe=attack_name=="Spores" and (pos-arena_entry).distance_to(spore_mark)>=2.69
	if zone and not arena_inside:
		var cells=[]
		for c in seen:
			var mark=Plan.MAPS[stage][c.y][c.x]
			cells.append([c.x,c.y,("." if mark in recovered else mark)])
		state.map=cells
		state.local=[(pos.x-Plan.ORIGIN[stage])/CELL+3.5,(-pos.z-DEPTH[stage])/CELL,yaw]

func reset_panel():
	panel_values=[[0,0,0,0],[2,1,3],INITIAL_WHEELS,[],[0,1,0,1],[4,0,3,1]][stage].duplicate()
	panel_feedback=""
	if stage==2:snd("drawer")

func open_panel():
	solving=true
	trigger_time=0.
	sighted=false
	pressed=false
	motion=Vector3.ZERO
	reset_panel()
	snd("switcher")

func handle_panel(act):
	if act=="leave" or act=="ok":
		solving=false
		cooldown=.32
		if unlocked:
			wings[stage].items.P.hide()
			snd("relay")
			say("Intake Hall unsealed" if stage==5 else "Interlock cleared  /  Return to cab",2.3)
			tide=maxf(0.,tide-.19)
		return
	if unlocked:return
	if act=="reset":
		reset_panel()
		return
	if not act.begins_with("pin"):return
	var k=int(act.substr(3))
	if k<0 or k>=([4,3,3,4,4,4][stage]):return
	panel_feedback=""
	snd("ratchet" if stage==2 else "switcher")
	match stage:
		0:
			panel_values[k]=1-panel_values[k]
			var pressure=0
			for i in 4:pressure+=panel_values[i]*[1,3,4,6][i]
			unlocked=pressure==9
		1:
			for i in range(k,mini(3,k+2)):panel_values[i]=(panel_values[i]+1)%4
			unlocked=panel_values==[0,0,0]
		2:
			panel_values[k]=(panel_values[k]+1)%10
			unlocked=panel_values==FILE_NUMBER
			if unlocked:snd("drawer")
		3:
			var sequence=[int(chart[0])-1,int(chart[1])-1,int(chart[2])-1,int(chart[3])-1]
			if sequence[panel_values.size()]==k:
				panel_values.append(k)
				unlocked=panel_values.size()==sequence.size()
			else:
				panel_values.clear()
				panel_feedback="Sequence broken. Try again."
				snd("static")
		4:
			for i in range(maxi(0,k-1),mini(4,k+2)):panel_values[i]=1-panel_values[i]
			unlocked=not 0 in panel_values
		5:
			var neighbour=(k+1)%4
			if panel_values[k]>0 and panel_values[neighbour]<4:
				panel_values[k]-=1
				panel_values[neighbour]+=1
			else:panel_feedback="No flow. Check the next chamber."
			unlocked=panel_values==[2,2,2,2]
	if unlocked:
		if stage==5:
			mother.body.rotation=Vector3.ZERO
			mother.body.position=Vector3(0,3.56,-14.)
			arrange_petals(0.,0.)
			tendril_light.hide()
			mother.body.show()
			stain.hide()
			shock.hide()
		panel_feedback="Circuit live"
		snd("mend")

# The Kiln Host occupies a sealed hall beyond the last puzzle.
func construct_arena(root):
	arena=model("Intake",root,arena_entry)
	gate=model("Shutter",root,arena_entry)
	var body=model("KilnHost",arena)
	heart=model("Iris",body,Vector3(0,.17,1.02))
	tendril_light=glow(heart,Vector3(0,0,.82),Vector3(.05,.7,.49),5.1)
	for i in 13:
		var petal=model("Calyx",body)
		petal_nodes.append(petal)
	shock=model("Surge",arena)
	stain=model("Blight",arena)
	wash=glow(stain,Vector3(0,.32,0),Vector3(1.,.19,.03),2.9)
	for s in [-1,1]:
		for z in [-3,-10,-17]:
			glow(arena,Vector3(9.92*s,2.42,z),Vector3(.87,.11,.037),6.)
	plaque(arena,"KILN   /   EXIT",Vector3(0,4.94,-.232),.011,Color("6af9ca"),true)
	mother={"body":body,"alive":false,"big":true,"limit":1080,"hp":1080,"at":Vector3.ZERO,"crown":Vector3.ZERO}
	arena.hide()

func start_boss():
	arena.show()
	boss_active=true
	arena_inside=true
	boss_down=false
	attack_name="Awakening"
	if not retry_boss:
		arena_pack={"slot":weapon,"stock":maxi(30,choir_stock),"pair":pair,"mag":capacity(),"reserve":maxi(32,reserve),"meds":meds.duplicate(),"kills":kills}
	retry_boss=true
	hp=100
	reserve=arena_pack.reserve
	mag=capacity()
	choir_mag=30 if choir else 0
	choir_stock=arena_pack.stock if choir else 0
	weapon=3 if choir and arena_pack.slot==3 else 0
	mother.alive=true
	mother.hp=mother.limit
	mother.body.show()
	mother.body.rotation=Vector3.ZERO
	mother.body.position=Vector3(0,3.55,-14.1)
	mother.at=arena_entry+Vector3(0,0,-14.1)
	mother.crown=mother.at+Vector3.UP*3.72
	ward_phase=1
	phase_lock=1.94
	cycle=0
	wave_at=-1.
	shock.hide()
	stain.hide()
	warned=false
	flashed=false
	fight_time=0.
	replenish=0.
	invuln=2.
	air_reset()
	tide=.12
	log_clock=0.
	gate.position.y=0.
	gate.show()
	pos=arena_entry+Vector3.FORWARD*3.3
	yaw=0.
	pitch=.183
	snd("matriarch")
	say("Checkpoint  /  Health and ammo restored",2.15)

func air_reset():
	aim_head=false
	held_latch=false
	focus=0.
	kick_vel=0.
	pitch_impulse=0.
	eye_height=1.67
	altitude=0.
	vertical=0.
	motion=Vector3.ZERO
	crouch=false
	busy=""
	draw_time=0.
	slash=0.
	trigger_time=0.
	next_pulse=0.
	attack_cd=0.
	gait_mix=0.
	move_speed=0.
	pressed=false
	kick=0.
	marked=0.
	hit=0.
	strain=0.
	aim_target=null

func boss_target(close):
	aim_head=false
	if phase_lock>0.:return null
	var eye=pos+Vector3.UP*(eye_height+altitude)
	var angle=pitch+pitch_impulse
	var gaze=Vector3(0,sin(angle),-cos(angle)).rotated(Vector3.UP,yaw)
	var delta=mother.crown-eye
	var d=delta.dot(gaze)
	if d<0.:return null
	if close:
		return mother if pos.distance_to(mother.at)<3.45 else null
	var miss=(delta-gaze*d).length()
	aim_head=miss<1.29+(.18 if tactile else 0.)
	var torso=mother.at+Vector3.UP*2.34-eye
	if aim_head or (torso-gaze*torso.dot(gaze)).length()<2.37:return mother
	return null

func impact(f,power,silent):
	if not boss_active:
		super.impact(f,power,silent)
		return
	if phase_lock>0.:return
	var floor_hp=mother.limit-ward_phase*360
	var before=mother.hp
	mother.hp=maxi(floor_hp,before-power)
	crit=aim_head and not silent
	hit_power=before-mother.hp
	marked=.224
	fatal=mother.hp<=0
	burst_at(stations[stage].node.transform*mother.crown)
	snd("crack" if crit else "thud")
	if mother.hp==floor_hp:
		shock.hide()
		stain.hide()
		aim_target=null
		wave_at=-1.
		warned=false
		if fatal:
			kills+=1
			mother.alive=false
			boss_down=true
			retry_boss=false
			boss_active=false
			kill_timer=2.26
			snd("collapse")
			say("Kiln Host dead  /  The way is open",4.2)
			gate.hide()
			arrivals.clear()
			for foe in foes:
				foe.alive=false
				foe.body.hide()
		else:
			ward_phase+=1
			phase_lock=2.24
			attack_name="Shell closed"
			cycle=0
			reserve=maxi(16,reserve)
			snd("matriarch")
			begin_attack("Pulse" if ward_phase==3 else "Spores")

func begin_attack(kind):
	attack_name=kind
	warned=true
	flashed=false
	spore_mark=pos-arena_entry
	if kind=="Spores":
		stain.position=spore_mark+Vector3.UP*.046
		stain.show()
	else:
		shock.show()
		shock.position=mother.at-arena_entry+Vector3.UP*.057
	snd("warning")

func deal_boss(n):
	if invuln>0.:return
	invuln=1.02
	damage(n)
	if phase=="dead":say("The Kiln Host buried you under the kiln.",300.)

func arrange_petals(t,spread):
	for i in petal_nodes.size():
		var a=TAU*i/float(petal_nodes.size())+t*.129
		var node=petal_nodes[i]
		node.position=Vector3(-sin(a)*1.24,cos(a)*1.24+.17,1.45)
		node.basis=Basis(Vector3.BACK,a)*Basis(Vector3.RIGHT,lerpf(2.98,.27+.144*sin(t*3.1+i),spread))

func boss_tick(dt):
	fight_time+=dt
	var t=fight_time
	var host=mother.body
	var spread=smoothstep(.0,.36,.36-phase_lock)
	host.position=Vector3(sin(t*.49)*(.51+ward_phase*.76),3.56+.205*sin(t*2.27),-14.72+.99*sin(t*.92))
	host.rotation=Vector3(.046*sin(t*1.97),.096*sin(t*.89),.092*sin(t*1.22))
	mother.at=arena_entry+Vector3(host.position.x,0,host.position.z)
	mother.crown=arena_entry+host.transform*heart.position
	heart.scale=Vector3.ONE*(1.+.072*sin(t*6.7))
	tendril_light.visible=spread>.65
	arrange_petals(t,spread)
	if phase_lock>0.:
		phase_lock=maxf(0.,phase_lock-dt)
		if phase_lock==0.:
			warned=false
			attack_name="Eye exposed"
			cycle=0
	else:
		cycle+=dt
		if cycle>3.95-.63*ward_phase:
			begin_attack("Pulse" if (floori(t/3.6)+ward_phase)%2==1 else "Spores")
			phase_lock=2.32-.145*ward_phase
			cycle=0
	if warned:
		var remaining=phase_lock
		if attack_name=="Spores":
			stain.scale=Vector3.ONE*(2.94-.28*minf(1.,remaining))
			if remaining<.53 and not flashed:
				flashed=true
				snd("collapse")
				if (pos-arena_entry).distance_to(spore_mark)<2.69:deal_boss(18+ward_phase*3)
		else:
			var prev=wave_at
			wave_at=1.+maxf(0.,1.56-remaining)*16.5
			shock.scale=Vector3(wave_at,1.,wave_at)
			var gap=pos.distance_to(shock.position+arena_entry)
			if prev<gap and wave_at>=gap and not flashed:
				flashed=true
				if altitude<.41:deal_boss(16+ward_phase*3)
		if remaining<=dt:
			wave_at=-1.
	if not warned:
		stain.hide()
		shock.hide()
	if pos.distance_to(mother.at)<2.66:deal_boss(14)
	if reserve<2 and mag<2:
		replenish+=dt
		if replenish>=2.4:
			reserve+=8
			replenish=0.
			say("Emergency reserve  /  +8",1.85)


func transit(dt):
	super.transit(dt)
	if phase=="won":
		say("Vale reads all six names. She hangs her tag back on the hook." if tags.size()==6 else "The first train in twelve years pulls out of West Bank. Crew tags  "+str(tags.size())+" / 6",500.)
